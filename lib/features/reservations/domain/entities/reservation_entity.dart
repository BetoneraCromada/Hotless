import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

/// Reservation entity representing a room reservation
class ReservationEntity extends Equatable {
  final String id;
  final String guestId;
  final String guestName;
  final String roomId;
  final String roomNumber;
  final String roomName;
  final DateTime checkInDate;
  final DateTime checkOutDate;
  final DateTime? actualCheckInAt;
  final DateTime? actualCheckOutAt;
  final String status;
  final int numberOfGuests;
  final int numberOfAdults;
  final int numberOfChildren;
  final double dailyRate;
  final double totalAmount;
  final double? discount;
  final double? additionalCharges;
  final double? paidAmount;
  final String? paymentMethod;
  final String? paymentStatus;
  final List<AdditionalGuest> additionalGuests;
  final String? specialRequests;
  final String? notes;
  final String? cancellationReason;
  final DateTime? cancelledAt;
  final String? cancelledBy;
  final String source;
  final String createdBy;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? updatedBy;

  const ReservationEntity({
    required this.id,
    required this.guestId,
    required this.guestName,
    required this.roomId,
    required this.roomNumber,
    required this.roomName,
    required this.checkInDate,
    required this.checkOutDate,
    this.actualCheckInAt,
    this.actualCheckOutAt,
    this.status = 'pending',
    required this.numberOfGuests,
    required this.numberOfAdults,
    this.numberOfChildren = 0,
    required this.dailyRate,
    required this.totalAmount,
    this.discount,
    this.additionalCharges,
    this.paidAmount,
    this.paymentMethod,
    this.paymentStatus,
    this.additionalGuests = const [],
    this.specialRequests,
    this.notes,
    this.cancellationReason,
    this.cancelledAt,
    this.cancelledBy,
    this.source = 'direct',
    required this.createdBy,
    required this.createdAt,
    required this.updatedAt,
    this.updatedBy,
  });

  /// Get number of nights
  int get numberOfNights {
    return checkOutDate.difference(checkInDate).inDays;
  }

  /// Get final amount after discount
  double get finalAmount {
    return totalAmount - (discount ?? 0) + (additionalCharges ?? 0);
  }

  /// Get remaining amount to pay
  double get remainingAmount {
    return finalAmount - (paidAmount ?? 0);
  }

  /// Check if fully paid
  bool get isFullyPaid => remainingAmount <= 0;

  /// Check if reservation is pending
  bool get isPending => status == 'pending';

  /// Check if reservation is confirmed
  bool get isConfirmed => status == 'confirmed';

  /// Check if guest has checked in
  bool get isCheckedIn => status == 'checked_in';

  /// Check if guest has checked out
  bool get isCheckedOut => status == 'checked_out';

  /// Check if reservation is cancelled
  bool get isCancelled => status == 'cancelled';

  /// Check if reservation is for today
  bool get isToday {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final checkIn = DateTime(checkInDate.year, checkInDate.month, checkInDate.day);
    return checkIn.isAtSameMomentAs(today);
  }

  /// Check if check-out is today
  bool get isCheckOutToday {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final checkOut = DateTime(checkOutDate.year, checkOutDate.month, checkOutDate.day);
    return checkOut.isAtSameMomentAs(today);
  }

  /// Get status display name
  String get statusDisplayName {
    switch (status) {
      case 'pending':
        return 'Pendente';
      case 'confirmed':
        return 'Confirmada';
      case 'checked_in':
        return 'Hospedado';
      case 'checked_out':
        return 'Finalizada';
      case 'cancelled':
        return 'Cancelada';
      case 'no_show':
        return 'Não Compareceu';
      default:
        return status;
    }
  }

  /// Get payment status display name
  String get paymentStatusDisplayName {
    switch (paymentStatus) {
      case 'pending':
        return 'Pendente';
      case 'partial':
        return 'Parcial';
      case 'paid':
        return 'Pago';
      case 'refunded':
        return 'Reembolsado';
      default:
        return paymentStatus ?? 'Pendente';
    }
  }

  /// Get source display name
  String get sourceDisplayName {
    switch (source) {
      case 'direct':
        return 'Direto';
      case 'booking':
        return 'Booking.com';
      case 'airbnb':
        return 'Airbnb';
      case 'expedia':
        return 'Expedia';
      case 'phone':
        return 'Telefone';
      case 'walkin':
        return 'Walk-in';
      default:
        return source;
    }
  }

  /// Create a copy with updated fields
  ReservationEntity copyWith({
    String? id,
    String? guestId,
    String? guestName,
    String? roomId,
    String? roomNumber,
    String? roomName,
    DateTime? checkInDate,
    DateTime? checkOutDate,
    DateTime? actualCheckInAt,
    DateTime? actualCheckOutAt,
    String? status,
    int? numberOfGuests,
    int? numberOfAdults,
    int? numberOfChildren,
    double? dailyRate,
    double? totalAmount,
    double? discount,
    double? additionalCharges,
    double? paidAmount,
    String? paymentMethod,
    String? paymentStatus,
    List<AdditionalGuest>? additionalGuests,
    String? specialRequests,
    String? notes,
    String? cancellationReason,
    DateTime? cancelledAt,
    String? cancelledBy,
    String? source,
    String? createdBy,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? updatedBy,
  }) {
    return ReservationEntity(
      id: id ?? this.id,
      guestId: guestId ?? this.guestId,
      guestName: guestName ?? this.guestName,
      roomId: roomId ?? this.roomId,
      roomNumber: roomNumber ?? this.roomNumber,
      roomName: roomName ?? this.roomName,
      checkInDate: checkInDate ?? this.checkInDate,
      checkOutDate: checkOutDate ?? this.checkOutDate,
      actualCheckInAt: actualCheckInAt ?? this.actualCheckInAt,
      actualCheckOutAt: actualCheckOutAt ?? this.actualCheckOutAt,
      status: status ?? this.status,
      numberOfGuests: numberOfGuests ?? this.numberOfGuests,
      numberOfAdults: numberOfAdults ?? this.numberOfAdults,
      numberOfChildren: numberOfChildren ?? this.numberOfChildren,
      dailyRate: dailyRate ?? this.dailyRate,
      totalAmount: totalAmount ?? this.totalAmount,
      discount: discount ?? this.discount,
      additionalCharges: additionalCharges ?? this.additionalCharges,
      paidAmount: paidAmount ?? this.paidAmount,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      additionalGuests: additionalGuests ?? this.additionalGuests,
      specialRequests: specialRequests ?? this.specialRequests,
      notes: notes ?? this.notes,
      cancellationReason: cancellationReason ?? this.cancellationReason,
      cancelledAt: cancelledAt ?? this.cancelledAt,
      cancelledBy: cancelledBy ?? this.cancelledBy,
      source: source ?? this.source,
      createdBy: createdBy ?? this.createdBy,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      updatedBy: updatedBy ?? this.updatedBy,
    );
  }

  /// Create from Firestore document
  factory ReservationEntity.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ReservationEntity(
      id: doc.id,
      guestId: data['guestId'] as String,
      guestName: data['guestName'] as String,
      roomId: data['roomId'] as String,
      roomNumber: data['roomNumber'] as String,
      roomName: data['roomName'] as String,
      checkInDate: (data['checkInDate'] as Timestamp).toDate(),
      checkOutDate: (data['checkOutDate'] as Timestamp).toDate(),
      actualCheckInAt: data['actualCheckInAt'] != null
          ? (data['actualCheckInAt'] as Timestamp).toDate()
          : null,
      actualCheckOutAt: data['actualCheckOutAt'] != null
          ? (data['actualCheckOutAt'] as Timestamp).toDate()
          : null,
      status: data['status'] as String? ?? 'pending',
      numberOfGuests: data['numberOfGuests'] as int,
      numberOfAdults: data['numberOfAdults'] as int,
      numberOfChildren: data['numberOfChildren'] as int? ?? 0,
      dailyRate: (data['dailyRate'] as num).toDouble(),
      totalAmount: (data['totalAmount'] as num).toDouble(),
      discount:
          data['discount'] != null ? (data['discount'] as num).toDouble() : null,
      additionalCharges: data['additionalCharges'] != null
          ? (data['additionalCharges'] as num).toDouble()
          : null,
      paidAmount: data['paidAmount'] != null
          ? (data['paidAmount'] as num).toDouble()
          : null,
      paymentMethod: data['paymentMethod'] as String?,
      paymentStatus: data['paymentStatus'] as String?,
      additionalGuests: (data['additionalGuests'] as List<dynamic>?)
              ?.map((e) => AdditionalGuest.fromMap(e as Map<String, dynamic>))
              .toList() ??
          [],
      specialRequests: data['specialRequests'] as String?,
      notes: data['notes'] as String?,
      cancellationReason: data['cancellationReason'] as String?,
      cancelledAt: data['cancelledAt'] != null
          ? (data['cancelledAt'] as Timestamp).toDate()
          : null,
      cancelledBy: data['cancelledBy'] as String?,
      source: data['source'] as String? ?? 'direct',
      createdBy: data['createdBy'] as String,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
      updatedBy: data['updatedBy'] as String?,
    );
  }

  /// Convert to Firestore document
  Map<String, dynamic> toFirestore() {
    return {
      'guestId': guestId,
      'guestName': guestName,
      'roomId': roomId,
      'roomNumber': roomNumber,
      'roomName': roomName,
      'checkInDate': Timestamp.fromDate(checkInDate),
      'checkOutDate': Timestamp.fromDate(checkOutDate),
      'actualCheckInAt':
          actualCheckInAt != null ? Timestamp.fromDate(actualCheckInAt!) : null,
      'actualCheckOutAt': actualCheckOutAt != null
          ? Timestamp.fromDate(actualCheckOutAt!)
          : null,
      'status': status,
      'numberOfGuests': numberOfGuests,
      'numberOfAdults': numberOfAdults,
      'numberOfChildren': numberOfChildren,
      'dailyRate': dailyRate,
      'totalAmount': totalAmount,
      'discount': discount,
      'additionalCharges': additionalCharges,
      'paidAmount': paidAmount,
      'paymentMethod': paymentMethod,
      'paymentStatus': paymentStatus,
      'additionalGuests': additionalGuests.map((e) => e.toMap()).toList(),
      'specialRequests': specialRequests,
      'notes': notes,
      'cancellationReason': cancellationReason,
      'cancelledAt':
          cancelledAt != null ? Timestamp.fromDate(cancelledAt!) : null,
      'cancelledBy': cancelledBy,
      'source': source,
      'createdBy': createdBy,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'updatedBy': updatedBy,
      // Searchable fields
      'searchGuestName': guestName.toLowerCase(),
      'searchRoomNumber': roomNumber.toLowerCase(),
    };
  }

  @override
  List<Object?> get props => [
        id,
        guestId,
        guestName,
        roomId,
        roomNumber,
        roomName,
        checkInDate,
        checkOutDate,
        actualCheckInAt,
        actualCheckOutAt,
        status,
        numberOfGuests,
        numberOfAdults,
        numberOfChildren,
        dailyRate,
        totalAmount,
        discount,
        additionalCharges,
        paidAmount,
        paymentMethod,
        paymentStatus,
        additionalGuests,
        specialRequests,
        notes,
        cancellationReason,
        cancelledAt,
        cancelledBy,
        source,
        createdBy,
        createdAt,
        updatedAt,
        updatedBy,
      ];
}

/// Additional guest information
class AdditionalGuest extends Equatable {
  final String name;
  final String? documentType;
  final String? documentNumber;
  final bool isChild;
  final int? age;

  const AdditionalGuest({
    required this.name,
    this.documentType,
    this.documentNumber,
    this.isChild = false,
    this.age,
  });

  factory AdditionalGuest.fromMap(Map<String, dynamic> map) {
    return AdditionalGuest(
      name: map['name'] as String,
      documentType: map['documentType'] as String?,
      documentNumber: map['documentNumber'] as String?,
      isChild: map['isChild'] as bool? ?? false,
      age: map['age'] as int?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'documentType': documentType,
      'documentNumber': documentNumber,
      'isChild': isChild,
      'age': age,
    };
  }

  @override
  List<Object?> get props => [name, documentType, documentNumber, isChild, age];
}
