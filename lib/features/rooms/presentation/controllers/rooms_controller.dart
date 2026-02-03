import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/utils/logger_service.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../domain/entities/room_entity.dart';

/// Firestore instance provider
final firestoreProvider = Provider<FirebaseFirestore>((ref) {
  return FirebaseFirestore.instance;
});

/// Rooms collection reference provider
final roomsCollectionProvider = Provider<CollectionReference<Map<String, dynamic>>>((ref) {
  return ref.watch(firestoreProvider).collection(AppConstants.roomsCollection);
});

/// Provider for all rooms
final roomsProvider = StreamProvider<List<RoomEntity>>((ref) {
  final collection = ref.watch(roomsCollectionProvider);

  return collection
      .orderBy('floor')
      .orderBy('number')
      .snapshots()
      .map((snapshot) => snapshot.docs
          .map((doc) => RoomEntity.fromFirestore(doc))
          .toList());
});

/// Provider for available rooms
final availableRoomsProvider = StreamProvider<List<RoomEntity>>((ref) {
  final collection = ref.watch(roomsCollectionProvider);

  return collection
      .where('status', isEqualTo: 'available')
      .where('isActive', isEqualTo: true)
      .orderBy('floor')
      .orderBy('number')
      .snapshots()
      .map((snapshot) => snapshot.docs
          .map((doc) => RoomEntity.fromFirestore(doc))
          .toList());
});

/// Provider for a single room by ID
final roomByIdProvider = StreamProvider.family<RoomEntity?, String>((ref, id) {
  final collection = ref.watch(roomsCollectionProvider);

  return collection.doc(id).snapshots().map((doc) {
    if (!doc.exists) return null;
    return RoomEntity.fromFirestore(doc);
  });
});

/// Provider for rooms by status
final roomsByStatusProvider = StreamProvider.family<List<RoomEntity>, String>((ref, status) {
  final collection = ref.watch(roomsCollectionProvider);

  return collection
      .where('status', isEqualTo: status)
      .orderBy('floor')
      .orderBy('number')
      .snapshots()
      .map((snapshot) => snapshot.docs
          .map((doc) => RoomEntity.fromFirestore(doc))
          .toList());
});

/// Room controller for CRUD operations
class RoomController extends StateNotifier<AsyncValue<void>> {
  final Ref _ref;
  final CollectionReference<Map<String, dynamic>> _collection;

  RoomController(this._ref)
      : _collection = _ref.read(roomsCollectionProvider),
        super(const AsyncData(null));

  /// Create a new room
  Future<String> createRoom(RoomEntity room) async {
    state = const AsyncLoading();

    try {
      final now = DateTime.now();
      final userId = _ref.read(currentUserIdProvider);

      if (userId == null) {
        throw AuthException.sessionExpired();
      }

      // Check if room number already exists
      final existingRoom = await _collection
          .where('number', isEqualTo: room.number)
          .limit(1)
          .get();

      if (existingRoom.docs.isNotEmpty) {
        throw DatabaseException.alreadyExists('Quarto com número ${room.number}');
      }

      final docRef = _collection.doc();
      final newRoom = room.copyWith(
        id: docRef.id,
        createdAt: now,
        updatedAt: now,
      );

      await docRef.set(newRoom.toFirestore());

      LoggerService.info('Room created: ${room.number}');
      state = const AsyncData(null);

      return docRef.id;
    } catch (e, st) {
      LoggerService.error('Failed to create room', error: e, stackTrace: st);
      state = AsyncError(e, st);
      rethrow;
    }
  }

  /// Update an existing room
  Future<void> updateRoom(RoomEntity room) async {
    state = const AsyncLoading();

    try {
      final now = DateTime.now();

      // Check if room number already exists (excluding current room)
      final existingRoom = await _collection
          .where('number', isEqualTo: room.number)
          .limit(2)
          .get();

      for (final doc in existingRoom.docs) {
        if (doc.id != room.id) {
          throw DatabaseException.alreadyExists('Quarto com número ${room.number}');
        }
      }

      final updatedRoom = room.copyWith(updatedAt: now);

      await _collection.doc(room.id).update(updatedRoom.toFirestore());

      LoggerService.info('Room updated: ${room.number}');
      state = const AsyncData(null);
    } catch (e, st) {
      LoggerService.error('Failed to update room', error: e, stackTrace: st);
      state = AsyncError(e, st);
      rethrow;
    }
  }

  /// Delete a room
  Future<void> deleteRoom(String roomId) async {
    state = const AsyncLoading();

    try {
      // Check if room has active reservations
      final reservations = await _ref
          .read(firestoreProvider)
          .collection(AppConstants.reservationsCollection)
          .where('roomId', isEqualTo: roomId)
          .where('status', whereIn: ['pending', 'confirmed', 'checked_in'])
          .limit(1)
          .get();

      if (reservations.docs.isNotEmpty) {
        throw const BusinessException(
          message: 'Não é possível excluir um quarto com reservas ativas',
          code: 'room-has-reservations',
        );
      }

      await _collection.doc(roomId).delete();

      LoggerService.info('Room deleted: $roomId');
      state = const AsyncData(null);
    } catch (e, st) {
      LoggerService.error('Failed to delete room', error: e, stackTrace: st);
      state = AsyncError(e, st);
      rethrow;
    }
  }

  /// Update room status
  Future<void> updateRoomStatus(String roomId, String status, {String? reservationId}) async {
    state = const AsyncLoading();

    try {
      final updateData = {
        'status': status,
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      };

      if (status == 'occupied' && reservationId != null) {
        updateData['currentReservationId'] = reservationId;
      } else if (status == 'available') {
        updateData['currentReservationId'] = FieldValue.delete();
      }

      await _collection.doc(roomId).update(updateData);

      LoggerService.info('Room status updated: $roomId -> $status');
      state = const AsyncData(null);
    } catch (e, st) {
      LoggerService.error('Failed to update room status', error: e, stackTrace: st);
      state = AsyncError(e, st);
      rethrow;
    }
  }

  /// Mark room as cleaned
  Future<void> markRoomAsCleaned(String roomId) async {
    state = const AsyncLoading();

    try {
      final userId = _ref.read(currentUserIdProvider);
      final now = DateTime.now();

      await _collection.doc(roomId).update({
        'status': 'available',
        'lastCleanedAt': Timestamp.fromDate(now),
        'lastCleanedBy': userId,
        'updatedAt': Timestamp.fromDate(now),
      });

      LoggerService.info('Room marked as cleaned: $roomId');
      state = const AsyncData(null);
    } catch (e, st) {
      LoggerService.error('Failed to mark room as cleaned', error: e, stackTrace: st);
      state = AsyncError(e, st);
      rethrow;
    }
  }
}

/// Provider for room controller
final roomControllerProvider = StateNotifierProvider<RoomController, AsyncValue<void>>((ref) {
  return RoomController(ref);
});
