import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

/// User entity representing an authenticated user in the system
class UserEntity extends Equatable {
  final String id;
  final String email;
  final String name;
  final String? photoUrl;
  final String role;
  final bool isActive;
  final DateTime createdAt;
  final DateTime? lastLoginAt;
  final Map<String, dynamic>? metadata;

  const UserEntity({
    required this.id,
    required this.email,
    required this.name,
    this.photoUrl,
    this.role = 'viewer',
    this.isActive = true,
    required this.createdAt,
    this.lastLoginAt,
    this.metadata,
  });

  /// Check if user has admin role
  bool get isAdmin => role == 'admin';

  /// Check if user has manager role
  bool get isManager => role == 'manager' || isAdmin;

  /// Check if user has receptionist role
  bool get isReceptionist => role == 'receptionist' || isManager;

  /// Check if user can edit guests and reservations
  bool get canEditReservations => isReceptionist;

  /// Check if user can manage inventory
  bool get canManageInventory => isManager;

  /// Check if user can manage users
  bool get canManageUsers => isAdmin;

  /// Get display name for the role
  String get roleDisplayName {
    switch (role) {
      case 'admin':
        return 'Administrador';
      case 'manager':
        return 'Gerente';
      case 'receptionist':
        return 'Recepcionista';
      case 'housekeeper':
        return 'Camareira';
      case 'viewer':
      default:
        return 'Visualizador';
    }
  }

  /// Create a copy with updated fields
  UserEntity copyWith({
    String? id,
    String? email,
    String? name,
    String? photoUrl,
    String? role,
    bool? isActive,
    DateTime? createdAt,
    DateTime? lastLoginAt,
    Map<String, dynamic>? metadata,
  }) {
    return UserEntity(
      id: id ?? this.id,
      email: email ?? this.email,
      name: name ?? this.name,
      photoUrl: photoUrl ?? this.photoUrl,
      role: role ?? this.role,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      lastLoginAt: lastLoginAt ?? this.lastLoginAt,
      metadata: metadata ?? this.metadata,
    );
  }

  /// Create from Firestore document
  factory UserEntity.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return UserEntity(
      id: doc.id,
      email: data['email'] as String,
      name: data['name'] as String,
      photoUrl: data['photoUrl'] as String?,
      role: data['role'] as String? ?? 'viewer',
      isActive: data['isActive'] as bool? ?? true,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      lastLoginAt: data['lastLoginAt'] != null
          ? (data['lastLoginAt'] as Timestamp).toDate()
          : null,
      metadata: data['metadata'] as Map<String, dynamic>?,
    );
  }

  /// Convert to Firestore document
  Map<String, dynamic> toFirestore() {
    return {
      'email': email,
      'name': name,
      'photoUrl': photoUrl,
      'role': role,
      'isActive': isActive,
      'createdAt': Timestamp.fromDate(createdAt),
      'lastLoginAt':
          lastLoginAt != null ? Timestamp.fromDate(lastLoginAt!) : null,
      'metadata': metadata,
    };
  }

  @override
  List<Object?> get props => [
        id,
        email,
        name,
        photoUrl,
        role,
        isActive,
        createdAt,
        lastLoginAt,
        metadata,
      ];
}
