import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

/// Inventory item entity
class InventoryItemEntity extends Equatable {
  final String id;
  final String name;
  final String description;
  final String category;
  final String unit;
  final int currentQuantity;
  final int minimumQuantity;
  final int maximumQuantity;
  final double? unitCost;
  final String? supplier;
  final String? supplierContact;
  final String? location;
  final String? barcode;
  final String? sku;
  final List<String> photos;
  final bool isActive;
  final bool trackQuantity;
  final String? notes;
  final DateTime? lastRestockedAt;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String createdBy;
  final String? updatedBy;

  const InventoryItemEntity({
    required this.id,
    required this.name,
    this.description = '',
    required this.category,
    required this.unit,
    required this.currentQuantity,
    required this.minimumQuantity,
    this.maximumQuantity = 999999,
    this.unitCost,
    this.supplier,
    this.supplierContact,
    this.location,
    this.barcode,
    this.sku,
    this.photos = const [],
    this.isActive = true,
    this.trackQuantity = true,
    this.notes,
    this.lastRestockedAt,
    required this.createdAt,
    required this.updatedAt,
    required this.createdBy,
    this.updatedBy,
  });

  /// Check if stock is low
  bool get isLowStock => currentQuantity <= minimumQuantity;

  /// Check if out of stock
  bool get isOutOfStock => currentQuantity <= 0;

  /// Check if overstocked
  bool get isOverstocked => currentQuantity > maximumQuantity;

  /// Get stock status
  String get stockStatus {
    if (isOutOfStock) return 'out_of_stock';
    if (isLowStock) return 'low_stock';
    if (isOverstocked) return 'overstocked';
    return 'normal';
  }

  /// Get stock status display name
  String get stockStatusDisplayName {
    switch (stockStatus) {
      case 'out_of_stock':
        return 'Sem Estoque';
      case 'low_stock':
        return 'Estoque Baixo';
      case 'overstocked':
        return 'Excesso';
      default:
        return 'Normal';
    }
  }

  /// Get total value
  double get totalValue => (unitCost ?? 0) * currentQuantity;

  /// Get formatted quantity with unit
  String get formattedQuantity => '$currentQuantity $unit';

  /// Create a copy with updated fields
  InventoryItemEntity copyWith({
    String? id,
    String? name,
    String? description,
    String? category,
    String? unit,
    int? currentQuantity,
    int? minimumQuantity,
    int? maximumQuantity,
    double? unitCost,
    String? supplier,
    String? supplierContact,
    String? location,
    String? barcode,
    String? sku,
    List<String>? photos,
    bool? isActive,
    bool? trackQuantity,
    String? notes,
    DateTime? lastRestockedAt,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? createdBy,
    String? updatedBy,
  }) {
    return InventoryItemEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      category: category ?? this.category,
      unit: unit ?? this.unit,
      currentQuantity: currentQuantity ?? this.currentQuantity,
      minimumQuantity: minimumQuantity ?? this.minimumQuantity,
      maximumQuantity: maximumQuantity ?? this.maximumQuantity,
      unitCost: unitCost ?? this.unitCost,
      supplier: supplier ?? this.supplier,
      supplierContact: supplierContact ?? this.supplierContact,
      location: location ?? this.location,
      barcode: barcode ?? this.barcode,
      sku: sku ?? this.sku,
      photos: photos ?? this.photos,
      isActive: isActive ?? this.isActive,
      trackQuantity: trackQuantity ?? this.trackQuantity,
      notes: notes ?? this.notes,
      lastRestockedAt: lastRestockedAt ?? this.lastRestockedAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      createdBy: createdBy ?? this.createdBy,
      updatedBy: updatedBy ?? this.updatedBy,
    );
  }

  /// Create from Firestore document
  factory InventoryItemEntity.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return InventoryItemEntity(
      id: doc.id,
      name: data['name'] as String,
      description: data['description'] as String? ?? '',
      category: data['category'] as String,
      unit: data['unit'] as String,
      currentQuantity: data['currentQuantity'] as int,
      minimumQuantity: data['minimumQuantity'] as int,
      maximumQuantity: data['maximumQuantity'] as int? ?? 999999,
      unitCost: data['unitCost'] != null
          ? (data['unitCost'] as num).toDouble()
          : null,
      supplier: data['supplier'] as String?,
      supplierContact: data['supplierContact'] as String?,
      location: data['location'] as String?,
      barcode: data['barcode'] as String?,
      sku: data['sku'] as String?,
      photos: List<String>.from(data['photos'] ?? []),
      isActive: data['isActive'] as bool? ?? true,
      trackQuantity: data['trackQuantity'] as bool? ?? true,
      notes: data['notes'] as String?,
      lastRestockedAt: data['lastRestockedAt'] != null
          ? (data['lastRestockedAt'] as Timestamp).toDate()
          : null,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
      createdBy: data['createdBy'] as String,
      updatedBy: data['updatedBy'] as String?,
    );
  }

  /// Convert to Firestore document
  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'description': description,
      'category': category,
      'unit': unit,
      'currentQuantity': currentQuantity,
      'minimumQuantity': minimumQuantity,
      'maximumQuantity': maximumQuantity,
      'unitCost': unitCost,
      'supplier': supplier,
      'supplierContact': supplierContact,
      'location': location,
      'barcode': barcode,
      'sku': sku,
      'photos': photos,
      'isActive': isActive,
      'trackQuantity': trackQuantity,
      'notes': notes,
      'lastRestockedAt': lastRestockedAt != null
          ? Timestamp.fromDate(lastRestockedAt!)
          : null,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'createdBy': createdBy,
      'updatedBy': updatedBy,
      // Searchable fields
      'searchName': name.toLowerCase(),
      'searchCategory': category.toLowerCase(),
      'searchBarcode': barcode?.toLowerCase(),
      'searchSku': sku?.toLowerCase(),
    };
  }

  @override
  List<Object?> get props => [
        id,
        name,
        description,
        category,
        unit,
        currentQuantity,
        minimumQuantity,
        maximumQuantity,
        unitCost,
        supplier,
        supplierContact,
        location,
        barcode,
        sku,
        photos,
        isActive,
        trackQuantity,
        notes,
        lastRestockedAt,
        createdAt,
        updatedAt,
        createdBy,
        updatedBy,
      ];
}

/// Inventory movement entity
class InventoryMovementEntity extends Equatable {
  final String id;
  final String itemId;
  final String itemName;
  final String type;
  final int quantity;
  final int previousQuantity;
  final int newQuantity;
  final String? reason;
  final String? notes;
  final String? referenceId;
  final String? referenceType;
  final DateTime createdAt;
  final String createdBy;
  final String createdByName;

  const InventoryMovementEntity({
    required this.id,
    required this.itemId,
    required this.itemName,
    required this.type,
    required this.quantity,
    required this.previousQuantity,
    required this.newQuantity,
    this.reason,
    this.notes,
    this.referenceId,
    this.referenceType,
    required this.createdAt,
    required this.createdBy,
    required this.createdByName,
  });

  /// Get type display name
  String get typeDisplayName {
    switch (type) {
      case 'entrada':
        return 'Entrada';
      case 'saida':
        return 'Saída';
      case 'ajuste':
        return 'Ajuste';
      case 'perda':
        return 'Perda';
      case 'devolucao':
        return 'Devolução';
      default:
        return type;
    }
  }

  /// Check if is entry movement
  bool get isEntry => type == 'entrada' || type == 'devolucao';

  /// Check if is exit movement
  bool get isExit => type == 'saida' || type == 'perda';

  /// Create from Firestore document
  factory InventoryMovementEntity.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return InventoryMovementEntity(
      id: doc.id,
      itemId: data['itemId'] as String,
      itemName: data['itemName'] as String,
      type: data['type'] as String,
      quantity: data['quantity'] as int,
      previousQuantity: data['previousQuantity'] as int,
      newQuantity: data['newQuantity'] as int,
      reason: data['reason'] as String?,
      notes: data['notes'] as String?,
      referenceId: data['referenceId'] as String?,
      referenceType: data['referenceType'] as String?,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      createdBy: data['createdBy'] as String,
      createdByName: data['createdByName'] as String,
    );
  }

  /// Convert to Firestore document
  Map<String, dynamic> toFirestore() {
    return {
      'itemId': itemId,
      'itemName': itemName,
      'type': type,
      'quantity': quantity,
      'previousQuantity': previousQuantity,
      'newQuantity': newQuantity,
      'reason': reason,
      'notes': notes,
      'referenceId': referenceId,
      'referenceType': referenceType,
      'createdAt': Timestamp.fromDate(createdAt),
      'createdBy': createdBy,
      'createdByName': createdByName,
    };
  }

  @override
  List<Object?> get props => [
        id,
        itemId,
        itemName,
        type,
        quantity,
        previousQuantity,
        newQuantity,
        reason,
        notes,
        referenceId,
        referenceType,
        createdAt,
        createdBy,
        createdByName,
      ];
}
