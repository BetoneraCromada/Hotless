import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/utils/logger_service.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../rooms/presentation/controllers/rooms_controller.dart';
import '../../domain/entities/guest_entity.dart';

/// Guests collection reference provider
final guestsCollectionProvider = Provider<CollectionReference<Map<String, dynamic>>>((ref) {
  return ref.watch(firestoreProvider).collection(AppConstants.guestsCollection);
});

/// Provider for all guests
final guestsProvider = StreamProvider<List<GuestEntity>>((ref) {
  final collection = ref.watch(guestsCollectionProvider);

  return collection
      .orderBy('name')
      .limit(100)
      .snapshots()
      .map((snapshot) => snapshot.docs
          .map((doc) => GuestEntity.fromFirestore(doc))
          .toList());
});

/// Provider for a single guest by ID
final guestByIdProvider = StreamProvider.family<GuestEntity?, String>((ref, id) {
  final collection = ref.watch(guestsCollectionProvider);

  return collection.doc(id).snapshots().map((doc) {
    if (!doc.exists) return null;
    return GuestEntity.fromFirestore(doc);
  });
});

/// Provider for VIP guests
final vipGuestsProvider = StreamProvider<List<GuestEntity>>((ref) {
  final collection = ref.watch(guestsCollectionProvider);

  return collection
      .where('isVip', isEqualTo: true)
      .orderBy('name')
      .snapshots()
      .map((snapshot) => snapshot.docs
          .map((doc) => GuestEntity.fromFirestore(doc))
          .toList());
});

/// Provider for searching guests
final guestSearchProvider = FutureProvider.family<List<GuestEntity>, String>((ref, query) async {
  if (query.isEmpty) return [];

  final collection = ref.watch(guestsCollectionProvider);
  final searchQuery = query.toLowerCase();

  // Search by name
  final nameResults = await collection
      .where('searchName', isGreaterThanOrEqualTo: searchQuery)
      .where('searchName', isLessThanOrEqualTo: '$searchQuery\uf8ff')
      .limit(20)
      .get();

  // Search by document
  final docResults = await collection
      .where('searchDocument', isEqualTo: query.replaceAll(RegExp(r'[^\d]'), ''))
      .limit(10)
      .get();

  final results = <String, GuestEntity>{};

  for (final doc in nameResults.docs) {
    results[doc.id] = GuestEntity.fromFirestore(doc);
  }

  for (final doc in docResults.docs) {
    results[doc.id] = GuestEntity.fromFirestore(doc);
  }

  return results.values.toList()..sort((a, b) => a.name.compareTo(b.name));
});

/// Guest controller for CRUD operations
class GuestController extends StateNotifier<AsyncValue<void>> {
  final Ref _ref;
  final CollectionReference<Map<String, dynamic>> _collection;

  GuestController(this._ref)
      : _collection = _ref.read(guestsCollectionProvider),
        super(const AsyncData(null));

  /// Create a new guest
  Future<String> createGuest(GuestEntity guest) async {
    state = const AsyncLoading();

    try {
      final now = DateTime.now();
      final userId = _ref.read(currentUserIdProvider);

      if (userId == null) {
        throw AuthException.sessionExpired();
      }

      // Check if document already exists
      final existingGuest = await _collection
          .where('documentNumber', isEqualTo: guest.documentNumber.replaceAll(RegExp(r'[^\d]'), ''))
          .limit(1)
          .get();

      if (existingGuest.docs.isNotEmpty) {
        throw DatabaseException.alreadyExists('Hóspede com este documento');
      }

      final docRef = _collection.doc();
      final newGuest = guest.copyWith(
        id: docRef.id,
        createdAt: now,
        updatedAt: now,
        createdBy: userId,
      );

      await docRef.set(newGuest.toFirestore());

      LoggerService.info('Guest created: ${guest.name}');
      state = const AsyncData(null);

      return docRef.id;
    } catch (e, st) {
      LoggerService.error('Failed to create guest', error: e, stackTrace: st);
      state = AsyncError(e, st);
      rethrow;
    }
  }

  /// Update an existing guest
  Future<void> updateGuest(GuestEntity guest) async {
    state = const AsyncLoading();

    try {
      final now = DateTime.now();
      final userId = _ref.read(currentUserIdProvider);

      // Check if document already exists (excluding current guest)
      final existingGuest = await _collection
          .where('documentNumber', isEqualTo: guest.documentNumber.replaceAll(RegExp(r'[^\d]'), ''))
          .limit(2)
          .get();

      for (final doc in existingGuest.docs) {
        if (doc.id != guest.id) {
          throw DatabaseException.alreadyExists('Hóspede com este documento');
        }
      }

      final updatedGuest = guest.copyWith(
        updatedAt: now,
        updatedBy: userId,
      );

      await _collection.doc(guest.id).update(updatedGuest.toFirestore());

      LoggerService.info('Guest updated: ${guest.name}');
      state = const AsyncData(null);
    } catch (e, st) {
      LoggerService.error('Failed to update guest', error: e, stackTrace: st);
      state = AsyncError(e, st);
      rethrow;
    }
  }

  /// Delete a guest
  Future<void> deleteGuest(String guestId) async {
    state = const AsyncLoading();

    try {
      // Check if guest has active reservations
      final reservations = await _ref
          .read(firestoreProvider)
          .collection(AppConstants.reservationsCollection)
          .where('guestId', isEqualTo: guestId)
          .where('status', whereIn: ['pending', 'confirmed', 'checked_in'])
          .limit(1)
          .get();

      if (reservations.docs.isNotEmpty) {
        throw const BusinessException(
          message: 'Não é possível excluir um hóspede com reservas ativas',
          code: 'guest-has-reservations',
        );
      }

      await _collection.doc(guestId).delete();

      LoggerService.info('Guest deleted: $guestId');
      state = const AsyncData(null);
    } catch (e, st) {
      LoggerService.error('Failed to delete guest', error: e, stackTrace: st);
      state = AsyncError(e, st);
      rethrow;
    }
  }

  /// Toggle VIP status
  Future<void> toggleVipStatus(String guestId, bool isVip) async {
    state = const AsyncLoading();

    try {
      await _collection.doc(guestId).update({
        'isVip': isVip,
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      });

      LoggerService.info('Guest VIP status updated: $guestId -> $isVip');
      state = const AsyncData(null);
    } catch (e, st) {
      LoggerService.error('Failed to toggle VIP status', error: e, stackTrace: st);
      state = AsyncError(e, st);
      rethrow;
    }
  }

  /// Add to blacklist
  Future<void> addToBlacklist(String guestId, String reason) async {
    state = const AsyncLoading();

    try {
      await _collection.doc(guestId).update({
        'isBlacklisted': true,
        'blacklistReason': reason,
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      });

      LoggerService.info('Guest added to blacklist: $guestId');
      state = const AsyncData(null);
    } catch (e, st) {
      LoggerService.error('Failed to add guest to blacklist', error: e, stackTrace: st);
      state = AsyncError(e, st);
      rethrow;
    }
  }

  /// Remove from blacklist
  Future<void> removeFromBlacklist(String guestId) async {
    state = const AsyncLoading();

    try {
      await _collection.doc(guestId).update({
        'isBlacklisted': false,
        'blacklistReason': FieldValue.delete(),
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      });

      LoggerService.info('Guest removed from blacklist: $guestId');
      state = const AsyncData(null);
    } catch (e, st) {
      LoggerService.error('Failed to remove guest from blacklist', error: e, stackTrace: st);
      state = AsyncError(e, st);
      rethrow;
    }
  }
}

/// Provider for guest controller
final guestControllerProvider = StateNotifierProvider<GuestController, AsyncValue<void>>((ref) {
  return GuestController(ref);
});
