import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

/// Room entity representing a hotel room
class RoomEntity extends Equatable {
  final String id;
  final String number;
  final String name;
  final String type;
  final String status;
  final int floor;
  final int capacity;
  final int beds;
  final double dailyRate;
  final double? weeklyRate;
  final double? monthlyRate;
  final String? description;
  final List<String> amenities;
  final List<String> photos;
  final bool hasAirConditioning;
  final bool hasWifi;
  final bool hasTv;
  final bool hasMinibar;
  final bool hasSafe;
  final bool hasBalcony;
  final bool hasSeaView;
  final bool isAccessible;
  final bool isActive;
  final String? notes;
  final String? currentReservationId;
  final DateTime? lastCleanedAt;
  final String? lastCleanedBy;
  final DateTime createdAt;
  final DateTime updatedAt;

  const RoomEntity({
    required this.id,
    required this.number,
    required this.name,
    required this.type,
    this.status = 'available',
    required this.floor,
    required this.capacity,
    required this.beds,
    required this.dailyRate,
    this.weeklyRate,
    this.monthlyRate,
    this.description,
    this.amenities = const [],
    this.photos = const [],
    this.hasAirConditioning = true,
    this.hasWifi = true,
    this.hasTv = true,
    this.hasMinibar = false,
    this.hasSafe = false,
    this.hasBalcony = false,
    this.hasSeaView = false,
    this.isAccessible = false,
    this.isActive = true,
    this.notes,
    this.currentReservationId,
    this.lastCleanedAt,
    this.lastCleanedBy,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Check if room is available
  bool get isAvailable => status == 'available';

  /// Check if room is occupied
  bool get isOccupied => status == 'occupied';

  /// Check if room needs cleaning
  bool get needsCleaning => status == 'cleaning';

  /// Check if room is under maintenance
  bool get isUnderMaintenance => status == 'maintenance';

  /// Check if room is reserved
  bool get isReserved => status == 'reserved';

  /// Get status display name
  String get statusDisplayName {
    switch (status) {
      case 'available':
        return 'Disponível';
      case 'occupied':
        return 'Ocupado';
      case 'maintenance':
        return 'Em Manutenção';
      case 'cleaning':
        return 'Em Limpeza';
      case 'reserved':
        return 'Reservado';
      default:
        return status;
    }
  }

  /// Get type display name
  String get typeDisplayName {
    switch (type.toLowerCase()) {
      case 'standard':
        return 'Standard';
      case 'superior':
        return 'Superior';
      case 'luxo':
        return 'Luxo';
      case 'suite':
        return 'Suíte';
      case 'suite master':
        return 'Suíte Master';
      case 'chalé':
        return 'Chalé';
      default:
        return type;
    }
  }

  /// Get display title
  String get displayTitle => '$number - $name';

  /// Get all amenities as a formatted string
  String get amenitiesFormatted => amenities.join(', ');

  /// Create a copy with updated fields
  RoomEntity copyWith({
    String? id,
    String? number,
    String? name,
    String? type,
    String? status,
    int? floor,
    int? capacity,
    int? beds,
    double? dailyRate,
    double? weeklyRate,
    double? monthlyRate,
    String? description,
    List<String>? amenities,
    List<String>? photos,
    bool? hasAirConditioning,
    bool? hasWifi,
    bool? hasTv,
    bool? hasMinibar,
    bool? hasSafe,
    bool? hasBalcony,
    bool? hasSeaView,
    bool? isAccessible,
    bool? isActive,
    String? notes,
    String? currentReservationId,
    DateTime? lastCleanedAt,
    String? lastCleanedBy,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return RoomEntity(
      id: id ?? this.id,
      number: number ?? this.number,
      name: name ?? this.name,
      type: type ?? this.type,
      status: status ?? this.status,
      floor: floor ?? this.floor,
      capacity: capacity ?? this.capacity,
      beds: beds ?? this.beds,
      dailyRate: dailyRate ?? this.dailyRate,
      weeklyRate: weeklyRate ?? this.weeklyRate,
      monthlyRate: monthlyRate ?? this.monthlyRate,
      description: description ?? this.description,
      amenities: amenities ?? this.amenities,
      photos: photos ?? this.photos,
      hasAirConditioning: hasAirConditioning ?? this.hasAirConditioning,
      hasWifi: hasWifi ?? this.hasWifi,
      hasTv: hasTv ?? this.hasTv,
      hasMinibar: hasMinibar ?? this.hasMinibar,
      hasSafe: hasSafe ?? this.hasSafe,
      hasBalcony: hasBalcony ?? this.hasBalcony,
      hasSeaView: hasSeaView ?? this.hasSeaView,
      isAccessible: isAccessible ?? this.isAccessible,
      isActive: isActive ?? this.isActive,
      notes: notes ?? this.notes,
      currentReservationId: currentReservationId ?? this.currentReservationId,
      lastCleanedAt: lastCleanedAt ?? this.lastCleanedAt,
      lastCleanedBy: lastCleanedBy ?? this.lastCleanedBy,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Create from Firestore document
  factory RoomEntity.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return RoomEntity(
      id: doc.id,
      number: data['number'] as String,
      name: data['name'] as String,
      type: data['type'] as String,
      status: data['status'] as String? ?? 'available',
      floor: data['floor'] as int,
      capacity: data['capacity'] as int,
      beds: data['beds'] as int,
      dailyRate: (data['dailyRate'] as num).toDouble(),
      weeklyRate: data['weeklyRate'] != null
          ? (data['weeklyRate'] as num).toDouble()
          : null,
      monthlyRate: data['monthlyRate'] != null
          ? (data['monthlyRate'] as num).toDouble()
          : null,
      description: data['description'] as String?,
      amenities: List<String>.from(data['amenities'] ?? []),
      photos: List<String>.from(data['photos'] ?? []),
      hasAirConditioning: data['hasAirConditioning'] as bool? ?? true,
      hasWifi: data['hasWifi'] as bool? ?? true,
      hasTv: data['hasTv'] as bool? ?? true,
      hasMinibar: data['hasMinibar'] as bool? ?? false,
      hasSafe: data['hasSafe'] as bool? ?? false,
      hasBalcony: data['hasBalcony'] as bool? ?? false,
      hasSeaView: data['hasSeaView'] as bool? ?? false,
      isAccessible: data['isAccessible'] as bool? ?? false,
      isActive: data['isActive'] as bool? ?? true,
      notes: data['notes'] as String?,
      currentReservationId: data['currentReservationId'] as String?,
      lastCleanedAt: data['lastCleanedAt'] != null
          ? (data['lastCleanedAt'] as Timestamp).toDate()
          : null,
      lastCleanedBy: data['lastCleanedBy'] as String?,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
    );
  }

  /// Convert to Firestore document
  Map<String, dynamic> toFirestore() {
    return {
      'number': number,
      'name': name,
      'type': type,
      'status': status,
      'floor': floor,
      'capacity': capacity,
      'beds': beds,
      'dailyRate': dailyRate,
      'weeklyRate': weeklyRate,
      'monthlyRate': monthlyRate,
      'description': description,
      'amenities': amenities,
      'photos': photos,
      'hasAirConditioning': hasAirConditioning,
      'hasWifi': hasWifi,
      'hasTv': hasTv,
      'hasMinibar': hasMinibar,
      'hasSafe': hasSafe,
      'hasBalcony': hasBalcony,
      'hasSeaView': hasSeaView,
      'isAccessible': isAccessible,
      'isActive': isActive,
      'notes': notes,
      'currentReservationId': currentReservationId,
      'lastCleanedAt':
          lastCleanedAt != null ? Timestamp.fromDate(lastCleanedAt!) : null,
      'lastCleanedBy': lastCleanedBy,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      // Searchable fields
      'searchNumber': number.toLowerCase(),
      'searchName': name.toLowerCase(),
    };
  }

  @override
  List<Object?> get props => [
        id,
        number,
        name,
        type,
        status,
        floor,
        capacity,
        beds,
        dailyRate,
        weeklyRate,
        monthlyRate,
        description,
        amenities,
        photos,
        hasAirConditioning,
        hasWifi,
        hasTv,
        hasMinibar,
        hasSafe,
        hasBalcony,
        hasSeaView,
        isAccessible,
        isActive,
        notes,
        currentReservationId,
        lastCleanedAt,
        lastCleanedBy,
        createdAt,
        updatedAt,
      ];
}
