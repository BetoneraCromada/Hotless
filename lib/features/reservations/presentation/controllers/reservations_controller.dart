import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/utils/logger_service.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../rooms/presentation/controllers/rooms_controller.dart';
import '../../domain/entities/reservation_entity.dart';

/// Reservations collection reference provider
final reservationsCollectionProvider = Provider<CollectionReference<Map<String, dynamic>>>((ref) {
  return ref.watch(firestoreProvider).collection(AppConstants.reservationsCollection);
});

/// Provider for all reservations
final reservationsProvider = StreamProvider<List<ReservationEntity>>((ref) {
  final collection = ref.watch(reservationsCollectionProvider);

  return collection
      .orderBy('checkInDate', descending: true)
      .limit(100)
      .snapshots()
      .map((snapshot) => snapshot.docs
          .map((doc) => ReservationEntity.fromFirestore(doc))
          .toList());
});

/// Provider for today's reservations (check-ins and check-outs)
final todayReservationsProvider = StreamProvider<List<ReservationEntity>>((ref) {
  final collection = ref.watch(reservationsCollectionProvider);
  final now = DateTime.now();
  final startOfDay = DateTime(now.year, now.month, now.day);
  final endOfDay = DateTime(now.year, now.month, now.day, 23, 59, 59);

  return collection
      .where('checkInDate', isLessThanOrEqualTo: Timestamp.fromDate(endOfDay))
      .where('checkOutDate', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
      .snapshots()
      .map((snapshot) => snapshot.docs
          .map((doc) => ReservationEntity.fromFirestore(doc))
          .where((r) => r.status != 'cancelled')
          .toList());
});

/// Provider for active reservations (pending, confirmed, checked_in)
final activeReservationsProvider = StreamProvider<List<ReservationEntity>>((ref) {
  final collection = ref.watch(reservationsCollectionProvider);

  return collection
      .where('status', whereIn: ['pending', 'confirmed', 'checked_in'])
      .orderBy('checkInDate')
      .snapshots()
      .map((snapshot) => snapshot.docs
          .map((doc) => ReservationEntity.fromFirestore(doc))
          .toList());
});

/// Provider for a single reservation by ID
final reservationByIdProvider = StreamProvider.family<ReservationEntity?, String>((ref, id) {
  final collection = ref.watch(reservationsCollectionProvider);

  return collection.doc(id).snapshots().map((doc) {
    if (!doc.exists) return null;
    return ReservationEntity.fromFirestore(doc);
  });
});

/// Provider for reservations by guest
final reservationsByGuestProvider = StreamProvider.family<List<ReservationEntity>, String>((ref, guestId) {
  final collection = ref.watch(reservationsCollectionProvider);

  return collection
      .where('guestId', isEqualTo: guestId)
      .orderBy('checkInDate', descending: true)
      .snapshots()
      .map((snapshot) => snapshot.docs
          .map((doc) => ReservationEntity.fromFirestore(doc))
          .toList());
});

/// Provider for reservations by room
final reservationsByRoomProvider = StreamProvider.family<List<ReservationEntity>, String>((ref, roomId) {
  final collection = ref.watch(reservationsCollectionProvider);

  return collection
      .where('roomId', isEqualTo: roomId)
      .orderBy('checkInDate', descending: true)
      .snapshots()
      .map((snapshot) => snapshot.docs
          .map((doc) => ReservationEntity.fromFirestore(doc))
          .toList());
});

/// Reservation controller for CRUD operations
class ReservationController extends StateNotifier<AsyncValue<void>> {
  final Ref _ref;
  final CollectionReference<Map<String, dynamic>> _collection;

  ReservationController(this._ref)
      : _collection = _ref.read(reservationsCollectionProvider),
        super(const AsyncData(null));

  /// Create a new reservation
  Future<String> createReservation(ReservationEntity reservation) async {
    state = const AsyncLoading();

    try {
      final now = DateTime.now();
      final userId = _ref.read(currentUserIdProvider);

      if (userId == null) {
        throw AuthException.sessionExpired();
      }

      // Check room availability
      final isAvailable = await _checkRoomAvailability(
        reservation.roomId,
        reservation.checkInDate,
        reservation.checkOutDate,
        null,
      );

      if (!isAvailable) {
        throw BusinessException.roomNotAvailable();
      }

      final docRef = _collection.doc();
      final newReservation = reservation.copyWith(
        id: docRef.id,
        createdBy: userId,
        createdAt: now,
        updatedAt: now,
        paymentStatus: 'pending',
      );

      await docRef.set(newReservation.toFirestore());

      // Update room status if check-in is today
      if (reservation.checkInDate.isBefore(now) ||
          (reservation.checkInDate.year == now.year &&
           reservation.checkInDate.month == now.month &&
           reservation.checkInDate.day == now.day)) {
        await _ref.read(roomControllerProvider.notifier).updateRoomStatus(
          reservation.roomId,
          'reserved',
        );
      }

      LoggerService.info('Reservation created: ${docRef.id}');
      state = const AsyncData(null);

      return docRef.id;
    } catch (e, st) {
      LoggerService.error('Failed to create reservation', error: e, stackTrace: st);
      state = AsyncError(e, st);
      rethrow;
    }
  }

  /// Update an existing reservation
  Future<void> updateReservation(ReservationEntity reservation) async {
    state = const AsyncLoading();

    try {
      final now = DateTime.now();
      final userId = _ref.read(currentUserIdProvider);

      // Check room availability (excluding current reservation)
      final isAvailable = await _checkRoomAvailability(
        reservation.roomId,
        reservation.checkInDate,
        reservation.checkOutDate,
        reservation.id,
      );

      if (!isAvailable) {
        throw BusinessException.roomNotAvailable();
      }

      final updatedReservation = reservation.copyWith(
        updatedAt: now,
        updatedBy: userId,
      );

      await _collection.doc(reservation.id).update(updatedReservation.toFirestore());

      LoggerService.info('Reservation updated: ${reservation.id}');
      state = const AsyncData(null);
    } catch (e, st) {
      LoggerService.error('Failed to update reservation', error: e, stackTrace: st);
      state = AsyncError(e, st);
      rethrow;
    }
  }

  /// Check-in a reservation
  Future<void> checkIn(String reservationId) async {
    state = const AsyncLoading();

    try {
      final now = DateTime.now();
      final userId = _ref.read(currentUserIdProvider);

      final reservationDoc = await _collection.doc(reservationId).get();
      if (!reservationDoc.exists) {
        throw DatabaseException.notFound('Reserva');
      }

      final reservation = ReservationEntity.fromFirestore(reservationDoc);

      if (reservation.status == 'checked_in') {
        throw BusinessException.guestAlreadyCheckedIn();
      }

      // Update reservation
      await _collection.doc(reservationId).update({
        'status': 'checked_in',
        'actualCheckInAt': Timestamp.fromDate(now),
        'updatedAt': Timestamp.fromDate(now),
        'updatedBy': userId,
      });

      // Update room status
      await _ref.read(roomControllerProvider.notifier).updateRoomStatus(
        reservation.roomId,
        'occupied',
        reservationId: reservationId,
      );

      // Update guest total stays
      await _ref.read(firestoreProvider)
          .collection(AppConstants.guestsCollection)
          .doc(reservation.guestId)
          .update({
        'totalStays': FieldValue.increment(1),
      });

      LoggerService.info('Check-in completed: $reservationId');
      state = const AsyncData(null);
    } catch (e, st) {
      LoggerService.error('Failed to check-in', error: e, stackTrace: st);
      state = AsyncError(e, st);
      rethrow;
    }
  }

  /// Check-out a reservation
  Future<void> checkOut(String reservationId) async {
    state = const AsyncLoading();

    try {
      final now = DateTime.now();
      final userId = _ref.read(currentUserIdProvider);

      final reservationDoc = await _collection.doc(reservationId).get();
      if (!reservationDoc.exists) {
        throw DatabaseException.notFound('Reserva');
      }

      final reservation = ReservationEntity.fromFirestore(reservationDoc);

      if (reservation.status == 'checked_out') {
        throw BusinessException.guestAlreadyCheckedOut();
      }

      // Update reservation
      await _collection.doc(reservationId).update({
        'status': 'checked_out',
        'actualCheckOutAt': Timestamp.fromDate(now),
        'updatedAt': Timestamp.fromDate(now),
        'updatedBy': userId,
      });

      // Update room status to cleaning
      await _ref.read(roomControllerProvider.notifier).updateRoomStatus(
        reservation.roomId,
        'cleaning',
      );

      LoggerService.info('Check-out completed: $reservationId');
      state = const AsyncData(null);
    } catch (e, st) {
      LoggerService.error('Failed to check-out', error: e, stackTrace: st);
      state = AsyncError(e, st);
      rethrow;
    }
  }

  /// Cancel a reservation
  Future<void> cancelReservation(String reservationId, String reason) async {
    state = const AsyncLoading();

    try {
      final now = DateTime.now();
      final userId = _ref.read(currentUserIdProvider);

      final reservationDoc = await _collection.doc(reservationId).get();
      if (!reservationDoc.exists) {
        throw DatabaseException.notFound('Reserva');
      }

      final reservation = ReservationEntity.fromFirestore(reservationDoc);

      if (reservation.status == 'checked_in') {
        throw const BusinessException(
          message: 'Não é possível cancelar uma reserva com check-in realizado',
          code: 'cannot-cancel-checked-in',
        );
      }

      // Update reservation
      await _collection.doc(reservationId).update({
        'status': 'cancelled',
        'cancellationReason': reason,
        'cancelledAt': Timestamp.fromDate(now),
        'cancelledBy': userId,
        'updatedAt': Timestamp.fromDate(now),
        'updatedBy': userId,
      });

      // Update room status if it was reserved
      final room = await _ref.read(firestoreProvider)
          .collection(AppConstants.roomsCollection)
          .doc(reservation.roomId)
          .get();

      if (room.exists && room.data()?['status'] == 'reserved') {
        await _ref.read(roomControllerProvider.notifier).updateRoomStatus(
          reservation.roomId,
          'available',
        );
      }

      LoggerService.info('Reservation cancelled: $reservationId');
      state = const AsyncData(null);
    } catch (e, st) {
      LoggerService.error('Failed to cancel reservation', error: e, stackTrace: st);
      state = AsyncError(e, st);
      rethrow;
    }
  }

  /// Transfer guest to another room
  Future<void> transferRoom(String reservationId, String newRoomId) async {
    state = const AsyncLoading();

    try {
      final now = DateTime.now();
      final userId = _ref.read(currentUserIdProvider);

      final reservationDoc = await _collection.doc(reservationId).get();
      if (!reservationDoc.exists) {
        throw DatabaseException.notFound('Reserva');
      }

      final reservation = ReservationEntity.fromFirestore(reservationDoc);
      final oldRoomId = reservation.roomId;

      // Check if new room is available
      final newRoomDoc = await _ref.read(firestoreProvider)
          .collection(AppConstants.roomsCollection)
          .doc(newRoomId)
          .get();

      if (!newRoomDoc.exists) {
        throw DatabaseException.notFound('Quarto');
      }

      final newRoom = newRoomDoc.data()!;
      if (newRoom['status'] != 'available') {
        throw BusinessException.roomNotAvailable();
      }

      // Update reservation with new room
      await _collection.doc(reservationId).update({
        'roomId': newRoomId,
        'roomNumber': newRoom['number'],
        'roomName': newRoom['name'],
        'updatedAt': Timestamp.fromDate(now),
        'updatedBy': userId,
      });

      // Update old room status
      await _ref.read(roomControllerProvider.notifier).updateRoomStatus(
        oldRoomId,
        'cleaning',
      );

      // Update new room status
      await _ref.read(roomControllerProvider.notifier).updateRoomStatus(
        newRoomId,
        'occupied',
        reservationId: reservationId,
      );

      LoggerService.info('Room transfer completed: $reservationId -> $newRoomId');
      state = const AsyncData(null);
    } catch (e, st) {
      LoggerService.error('Failed to transfer room', error: e, stackTrace: st);
      state = AsyncError(e, st);
      rethrow;
    }
  }

  /// Check room availability for a date range
  Future<bool> _checkRoomAvailability(
    String roomId,
    DateTime checkIn,
    DateTime checkOut,
    String? excludeReservationId,
  ) async {
    var query = _collection
        .where('roomId', isEqualTo: roomId)
        .where('status', whereIn: ['pending', 'confirmed', 'checked_in']);

    final snapshot = await query.get();

    for (final doc in snapshot.docs) {
      if (excludeReservationId != null && doc.id == excludeReservationId) {
        continue;
      }

      final reservation = ReservationEntity.fromFirestore(doc);

      // Check for overlap
      if (checkIn.isBefore(reservation.checkOutDate) &&
          checkOut.isAfter(reservation.checkInDate)) {
        return false;
      }
    }

    return true;
  }

  /// Delete a reservation
  Future<void> deleteReservation(String reservationId) async {
    state = const AsyncLoading();

    try {
      final reservationDoc = await _collection.doc(reservationId).get();
      if (!reservationDoc.exists) {
        throw DatabaseException.notFound('Reserva');
      }

      final reservation = ReservationEntity.fromFirestore(reservationDoc);

      if (reservation.status == 'checked_in') {
        throw const BusinessException(
          message: 'Não é possível excluir uma reserva com check-in realizado',
          code: 'cannot-delete-checked-in',
        );
      }

      await _collection.doc(reservationId).delete();

      LoggerService.info('Reservation deleted: $reservationId');
      state = const AsyncData(null);
    } catch (e, st) {
      LoggerService.error('Failed to delete reservation', error: e, stackTrace: st);
      state = AsyncError(e, st);
      rethrow;
    }
  }
}

/// Provider for reservation controller
final reservationControllerProvider = StateNotifierProvider<ReservationController, AsyncValue<void>>((ref) {
  return ReservationController(ref);
});
