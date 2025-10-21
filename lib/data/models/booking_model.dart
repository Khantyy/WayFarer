import 'package:hive/hive.dart';
import 'hive_type_ids.dart';

part 'booking_model.g.dart';

@HiveType(typeId: HiveTypeIds.booking)
class BookingModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String userId;

  @HiveField(2)
  final String tripId;

  @HiveField(3)
  final List<int> seatNumbers;

  @HiveField(4)
  final double totalAmount;

  @HiveField(8)
  final String passengerName;

  @HiveField(9)
  final String passengerEmail;

  @HiveField(10)
  final String passengerPhone;

  @HiveField(5)
  final DateTime bookingDate;

  @HiveField(6)
  final BookingStatus status;

  @HiveField(7)
  final String? paymentId;

  BookingModel({
    required this.id,
    required this.userId,
    required this.tripId,
    required this.seatNumbers,
    required this.totalAmount,
    required this.bookingDate,
    required this.status,
    required this.passengerName,
    required this.passengerEmail,
    required this.passengerPhone,
    this.paymentId,
  });

  BookingModel copyWith({
    String? id,
    String? userId,
    String? tripId,
    List<int>? seatNumbers,
    double? totalAmount,
    DateTime? bookingDate,
    BookingStatus? status,
    String? passengerName,
    String? passengerEmail,
    String? passengerPhone,
    String? paymentId,
  }) {
    return BookingModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      tripId: tripId ?? this.tripId,
      seatNumbers: seatNumbers ?? List<int>.from(this.seatNumbers),
      totalAmount: totalAmount ?? this.totalAmount,
      bookingDate: bookingDate ?? this.bookingDate,
      status: status ?? this.status,
      passengerName: passengerName ?? this.passengerName,
      passengerEmail: passengerEmail ?? this.passengerEmail,
      passengerPhone: passengerPhone ?? this.passengerPhone,
      paymentId: paymentId ?? this.paymentId,
    );
  }
}

@HiveType(typeId: 10)
enum BookingStatus {
  @HiveField(0)
  pending,
  
  @HiveField(1)
  confirmed,
  
  @HiveField(2)
  cancelled,
  
  @HiveField(3)
  completed,
}