import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/utils/logger_service.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../rooms/presentation/controllers/rooms_controller.dart';
import '../../domain/entities/inventory_entity.dart';

/// Inventory collection reference provider
final inventoryCollectionProvider = Provider<CollectionReference<Map<String, dynamic>>>((ref) {
  return ref.watch(firestoreProvider).collection(AppConstants.inventoryCollection);
});

/// Inventory movements collection reference provider
final inventoryMovementsCollectionProvider = Provider<CollectionReference<Map<String, dynamic>>>((ref) {
  return ref.watch(firestoreProvider).collection(AppConstants.inventoryMovementsCollection);
});

/// Provider for all inventory items
final inventoryProvider = StreamProvider<List<InventoryItemEntity>>((ref) {
  final collection = ref.watch(inventoryCollectionProvider);

  return collection
      .where('isActive', isEqualTo: true)
      .orderBy('category')
      .orderBy('name')
      .snapshots()
      .map((snapshot) => snapshot.docs
          .map((doc) => InventoryItemEntity.fromFirestore(doc))
          .toList());
});

/// Provider for a single inventory item by ID
final inventoryItemByIdProvider = StreamProvider.family<InventoryItemEntity?, String>((ref, id) {
  final collection = ref.watch(inventoryCollectionProvider);

  return collection.doc(id).snapshots().map((doc) {
    if (!doc.exists) return null;
    return InventoryItemEntity.fromFirestore(doc);
  });
});

/// Provider for low stock items
final lowStockItemsProvider = StreamProvider<List<InventoryItemEntity>>((ref) {
  final inventoryAsync = ref.watch(inventoryProvider);

  return inventoryAsync.when(
    data: (items) => Stream.value(
      items.where((item) => item.isLowStock).toList(),
    ),
    loading: () => const Stream.empty(),
    error: (_, __) => const Stream.empty(),
  );
});

/// Provider for items by category
final inventoryByCategoryProvider = StreamProvider.family<List<InventoryItemEntity>, String>((ref, category) {
  final collection = ref.watch(inventoryCollectionProvider);

  return collection
      .where('category', isEqualTo: category)
      .where('isActive', isEqualTo: true)
      .orderBy('name')
      .snapshots()
      .map((snapshot) => snapshot.docs
          .map((doc) => InventoryItemEntity.fromFirestore(doc))
          .toList());
});

/// Provider for inventory movements by item
final itemMovementsProvider = StreamProvider.family<List<InventoryMovementEntity>, String>((ref, itemId) {
  final collection = ref.watch(inventoryMovementsCollectionProvider);

  return collection
      .where('itemId', isEqualTo: itemId)
      .orderBy('createdAt', descending: true)
      .limit(50)
      .snapshots()
      .map((snapshot) => snapshot.docs
          .map((doc) => InventoryMovementEntity.fromFirestore(doc))
          .toList());
});

/// Inventory controller for CRUD operations
class InventoryController extends StateNotifier<AsyncValue<void>> {
  final Ref _ref;
  final CollectionReference<Map<String, dynamic>> _collection;
  final CollectionReference<Map<String, dynamic>> _movementsCollection;

  InventoryController(this._ref)
      : _collection = _ref.read(inventoryCollectionProvider),
        _movementsCollection = _ref.read(inventoryMovementsCollectionProvider),
        super(const AsyncData(null));

  /// Create a new inventory item
  Future<String> createItem(InventoryItemEntity item) async {
    state = const AsyncLoading();

    try {
      final now = DateTime.now();
      final userId = _ref.read(currentUserIdProvider);
      final user = _ref.read(authControllerProvider).valueOrNull;

      if (userId == null || user == null) {
        throw AuthException.sessionExpired();
      }

      final docRef = _collection.doc();
      final newItem = item.copyWith(
        id: docRef.id,
        createdAt: now,
        updatedAt: now,
        createdBy: userId,
      );

      await docRef.set(newItem.toFirestore());

      // Create initial movement if quantity > 0
      if (item.currentQuantity > 0) {
        await _createMovement(
          itemId: docRef.id,
          itemName: item.name,
          type: 'entrada',
          quantity: item.currentQuantity,
          previousQuantity: 0,
          newQuantity: item.currentQuantity,
          reason: 'Estoque inicial',
          userId: userId,
          userName: user.name,
        );
      }

      LoggerService.info('Inventory item created: ${item.name}');
      state = const AsyncData(null);

      return docRef.id;
    } catch (e, st) {
      LoggerService.error('Failed to create inventory item', error: e, stackTrace: st);
      state = AsyncError(e, st);
      rethrow;
    }
  }

  /// Update an existing inventory item
  Future<void> updateItem(InventoryItemEntity item) async {
    state = const AsyncLoading();

    try {
      final now = DateTime.now();
      final userId = _ref.read(currentUserIdProvider);

      final updatedItem = item.copyWith(
        updatedAt: now,
        updatedBy: userId,
      );

      await _collection.doc(item.id).update(updatedItem.toFirestore());

      LoggerService.info('Inventory item updated: ${item.name}');
      state = const AsyncData(null);
    } catch (e, st) {
      LoggerService.error('Failed to update inventory item', error: e, stackTrace: st);
      state = AsyncError(e, st);
      rethrow;
    }
  }

  /// Delete an inventory item (soft delete)
  Future<void> deleteItem(String itemId) async {
    state = const AsyncLoading();

    try {
      await _collection.doc(itemId).update({
        'isActive': false,
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      });

      LoggerService.info('Inventory item deleted: $itemId');
      state = const AsyncData(null);
    } catch (e, st) {
      LoggerService.error('Failed to delete inventory item', error: e, stackTrace: st);
      state = AsyncError(e, st);
      rethrow;
    }
  }

  /// Add stock (entrada)
  Future<void> addStock({
    required String itemId,
    required int quantity,
    String? reason,
    String? notes,
  }) async {
    state = const AsyncLoading();

    try {
      final userId = _ref.read(currentUserIdProvider);
      final user = _ref.read(authControllerProvider).valueOrNull;

      if (userId == null || user == null) {
        throw AuthException.sessionExpired();
      }

      final itemDoc = await _collection.doc(itemId).get();
      if (!itemDoc.exists) {
        throw DatabaseException.notFound('Item');
      }

      final item = InventoryItemEntity.fromFirestore(itemDoc);
      final newQuantity = item.currentQuantity + quantity;

      // Update item quantity
      await _collection.doc(itemId).update({
        'currentQuantity': newQuantity,
        'lastRestockedAt': Timestamp.fromDate(DateTime.now()),
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      });

      // Create movement record
      await _createMovement(
        itemId: itemId,
        itemName: item.name,
        type: 'entrada',
        quantity: quantity,
        previousQuantity: item.currentQuantity,
        newQuantity: newQuantity,
        reason: reason,
        notes: notes,
        userId: userId,
        userName: user.name,
      );

      LoggerService.info('Stock added: $itemId (+$quantity)');
      state = const AsyncData(null);
    } catch (e, st) {
      LoggerService.error('Failed to add stock', error: e, stackTrace: st);
      state = AsyncError(e, st);
      rethrow;
    }
  }

  /// Remove stock (saída)
  Future<void> removeStock({
    required String itemId,
    required int quantity,
    String? reason,
    String? notes,
    String? referenceId,
    String? referenceType,
  }) async {
    state = const AsyncLoading();

    try {
      final userId = _ref.read(currentUserIdProvider);
      final user = _ref.read(authControllerProvider).valueOrNull;

      if (userId == null || user == null) {
        throw AuthException.sessionExpired();
      }

      final itemDoc = await _collection.doc(itemId).get();
      if (!itemDoc.exists) {
        throw DatabaseException.notFound('Item');
      }

      final item = InventoryItemEntity.fromFirestore(itemDoc);

      if (item.currentQuantity < quantity) {
        throw BusinessException.insufficientStock(item.name);
      }

      final newQuantity = item.currentQuantity - quantity;

      // Update item quantity
      await _collection.doc(itemId).update({
        'currentQuantity': newQuantity,
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      });

      // Create movement record
      await _createMovement(
        itemId: itemId,
        itemName: item.name,
        type: 'saida',
        quantity: quantity,
        previousQuantity: item.currentQuantity,
        newQuantity: newQuantity,
        reason: reason,
        notes: notes,
        referenceId: referenceId,
        referenceType: referenceType,
        userId: userId,
        userName: user.name,
      );

      LoggerService.info('Stock removed: $itemId (-$quantity)');
      state = const AsyncData(null);
    } catch (e, st) {
      LoggerService.error('Failed to remove stock', error: e, stackTrace: st);
      state = AsyncError(e, st);
      rethrow;
    }
  }

  /// Adjust stock
  Future<void> adjustStock({
    required String itemId,
    required int newQuantity,
    required String reason,
    String? notes,
  }) async {
    state = const AsyncLoading();

    try {
      final userId = _ref.read(currentUserIdProvider);
      final user = _ref.read(authControllerProvider).valueOrNull;

      if (userId == null || user == null) {
        throw AuthException.sessionExpired();
      }

      final itemDoc = await _collection.doc(itemId).get();
      if (!itemDoc.exists) {
        throw DatabaseException.notFound('Item');
      }

      final item = InventoryItemEntity.fromFirestore(itemDoc);
      final difference = newQuantity - item.currentQuantity;

      // Update item quantity
      await _collection.doc(itemId).update({
        'currentQuantity': newQuantity,
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      });

      // Create movement record
      await _createMovement(
        itemId: itemId,
        itemName: item.name,
        type: 'ajuste',
        quantity: difference.abs(),
        previousQuantity: item.currentQuantity,
        newQuantity: newQuantity,
        reason: reason,
        notes: notes,
        userId: userId,
        userName: user.name,
      );

      LoggerService.info('Stock adjusted: $itemId ($difference)');
      state = const AsyncData(null);
    } catch (e, st) {
      LoggerService.error('Failed to adjust stock', error: e, stackTrace: st);
      state = AsyncError(e, st);
      rethrow;
    }
  }

  /// Create movement record
  Future<void> _createMovement({
    required String itemId,
    required String itemName,
    required String type,
    required int quantity,
    required int previousQuantity,
    required int newQuantity,
    String? reason,
    String? notes,
    String? referenceId,
    String? referenceType,
    required String userId,
    required String userName,
  }) async {
    final movement = InventoryMovementEntity(
      id: '',
      itemId: itemId,
      itemName: itemName,
      type: type,
      quantity: quantity,
      previousQuantity: previousQuantity,
      newQuantity: newQuantity,
      reason: reason,
      notes: notes,
      referenceId: referenceId,
      referenceType: referenceType,
      createdAt: DateTime.now(),
      createdBy: userId,
      createdByName: userName,
    );

    await _movementsCollection.add(movement.toFirestore());
  }
}

/// Provider for inventory controller
final inventoryControllerProvider = StateNotifierProvider<InventoryController, AsyncValue<void>>((ref) {
  return InventoryController(ref);
});
