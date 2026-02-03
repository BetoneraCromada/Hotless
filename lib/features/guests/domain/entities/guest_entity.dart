import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

/// Guest entity representing a hotel guest
class GuestEntity extends Equatable {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String? secondaryPhone;
  final String documentType;
  final String documentNumber;
  final String? photoUrl;
  final AddressInfo? address;
  final DateTime? birthDate;
  final String? nationality;
  final String? occupation;
  final String? company;
  final String? notes;
  final List<String> tags;
  final bool isVip;
  final bool isBlacklisted;
  final String? blacklistReason;
  final int totalStays;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String createdBy;
  final String? updatedBy;

  const GuestEntity({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    this.secondaryPhone,
    required this.documentType,
    required this.documentNumber,
    this.photoUrl,
    this.address,
    this.birthDate,
    this.nationality,
    this.occupation,
    this.company,
    this.notes,
    this.tags = const [],
    this.isVip = false,
    this.isBlacklisted = false,
    this.blacklistReason,
    this.totalStays = 0,
    required this.createdAt,
    required this.updatedAt,
    required this.createdBy,
    this.updatedBy,
  });

  /// Get formatted document
  String get formattedDocument => '$documentType: $documentNumber';

  /// Get initials for avatar
  String get initials {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
    }
    return name.isNotEmpty ? name[0].toUpperCase() : '?';
  }

  /// Create a copy with updated fields
  GuestEntity copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    String? secondaryPhone,
    String? documentType,
    String? documentNumber,
    String? photoUrl,
    AddressInfo? address,
    DateTime? birthDate,
    String? nationality,
    String? occupation,
    String? company,
    String? notes,
    List<String>? tags,
    bool? isVip,
    bool? isBlacklisted,
    String? blacklistReason,
    int? totalStays,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? createdBy,
    String? updatedBy,
  }) {
    return GuestEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      secondaryPhone: secondaryPhone ?? this.secondaryPhone,
      documentType: documentType ?? this.documentType,
      documentNumber: documentNumber ?? this.documentNumber,
      photoUrl: photoUrl ?? this.photoUrl,
      address: address ?? this.address,
      birthDate: birthDate ?? this.birthDate,
      nationality: nationality ?? this.nationality,
      occupation: occupation ?? this.occupation,
      company: company ?? this.company,
      notes: notes ?? this.notes,
      tags: tags ?? this.tags,
      isVip: isVip ?? this.isVip,
      isBlacklisted: isBlacklisted ?? this.isBlacklisted,
      blacklistReason: blacklistReason ?? this.blacklistReason,
      totalStays: totalStays ?? this.totalStays,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      createdBy: createdBy ?? this.createdBy,
      updatedBy: updatedBy ?? this.updatedBy,
    );
  }

  /// Create from Firestore document
  factory GuestEntity.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return GuestEntity(
      id: doc.id,
      name: data['name'] as String,
      email: data['email'] as String,
      phone: data['phone'] as String,
      secondaryPhone: data['secondaryPhone'] as String?,
      documentType: data['documentType'] as String,
      documentNumber: data['documentNumber'] as String,
      photoUrl: data['photoUrl'] as String?,
      address: data['address'] != null
          ? AddressInfo.fromMap(data['address'] as Map<String, dynamic>)
          : null,
      birthDate: data['birthDate'] != null
          ? (data['birthDate'] as Timestamp).toDate()
          : null,
      nationality: data['nationality'] as String?,
      occupation: data['occupation'] as String?,
      company: data['company'] as String?,
      notes: data['notes'] as String?,
      tags: List<String>.from(data['tags'] ?? []),
      isVip: data['isVip'] as bool? ?? false,
      isBlacklisted: data['isBlacklisted'] as bool? ?? false,
      blacklistReason: data['blacklistReason'] as String?,
      totalStays: data['totalStays'] as int? ?? 0,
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
      'email': email,
      'phone': phone,
      'secondaryPhone': secondaryPhone,
      'documentType': documentType,
      'documentNumber': documentNumber,
      'photoUrl': photoUrl,
      'address': address?.toMap(),
      'birthDate': birthDate != null ? Timestamp.fromDate(birthDate!) : null,
      'nationality': nationality,
      'occupation': occupation,
      'company': company,
      'notes': notes,
      'tags': tags,
      'isVip': isVip,
      'isBlacklisted': isBlacklisted,
      'blacklistReason': blacklistReason,
      'totalStays': totalStays,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'createdBy': createdBy,
      'updatedBy': updatedBy,
      // Searchable fields (lowercase for case-insensitive search)
      'searchName': name.toLowerCase(),
      'searchEmail': email.toLowerCase(),
      'searchDocument': documentNumber.replaceAll(RegExp(r'[^\d]'), ''),
    };
  }

  @override
  List<Object?> get props => [
        id,
        name,
        email,
        phone,
        secondaryPhone,
        documentType,
        documentNumber,
        photoUrl,
        address,
        birthDate,
        nationality,
        occupation,
        company,
        notes,
        tags,
        isVip,
        isBlacklisted,
        blacklistReason,
        totalStays,
        createdAt,
        updatedAt,
        createdBy,
        updatedBy,
      ];
}

/// Address information
class AddressInfo extends Equatable {
  final String street;
  final String number;
  final String? complement;
  final String neighborhood;
  final String city;
  final String state;
  final String zipCode;
  final String country;

  const AddressInfo({
    required this.street,
    required this.number,
    this.complement,
    required this.neighborhood,
    required this.city,
    required this.state,
    required this.zipCode,
    this.country = 'Brasil',
  });

  /// Get formatted address
  String get formatted {
    final parts = [
      '$street, $number',
      if (complement != null && complement!.isNotEmpty) complement,
      neighborhood,
      '$city - $state',
      zipCode,
      if (country != 'Brasil') country,
    ];
    return parts.join(', ');
  }

  /// Create from map
  factory AddressInfo.fromMap(Map<String, dynamic> map) {
    return AddressInfo(
      street: map['street'] as String,
      number: map['number'] as String,
      complement: map['complement'] as String?,
      neighborhood: map['neighborhood'] as String,
      city: map['city'] as String,
      state: map['state'] as String,
      zipCode: map['zipCode'] as String,
      country: map['country'] as String? ?? 'Brasil',
    );
  }

  /// Convert to map
  Map<String, dynamic> toMap() {
    return {
      'street': street,
      'number': number,
      'complement': complement,
      'neighborhood': neighborhood,
      'city': city,
      'state': state,
      'zipCode': zipCode,
      'country': country,
    };
  }

  @override
  List<Object?> get props => [
        street,
        number,
        complement,
        neighborhood,
        city,
        state,
        zipCode,
        country,
      ];
}
