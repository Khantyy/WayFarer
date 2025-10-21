import 'package:hive/hive.dart';
import 'hive_type_ids.dart';

part 'trip_model.g.dart';

@HiveType(typeId: HiveTypeIds.trip)
class TripModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String from;

  @HiveField(2)
  final String to;

  @HiveField(3)
  final DateTime departureTime;

  @HiveField(4)
  final DateTime arrivalTime;

  @HiveField(5)
  final double fare;

  @HiveField(6)
  final int totalSeats;

  @HiveField(7)
  final List<String> bookedSeats;

  @HiveField(8)
  final String busNumber;

  @HiveField(9)
  final bool isActive;

  @HiveField(10)
  final double distanceKm;

  TripModel({
    required this.id,
    required this.from,
    required this.to,
    required this.departureTime,
    required this.arrivalTime,
    required this.fare,
    required this.totalSeats,
    required this.bookedSeats,
    required this.busNumber,
    required this.isActive,
    required this.distanceKm,
  });

  List<String> get availableSeats {
    final allSeats = List.generate(totalSeats, (index) => 'S${index + 1}');
    return allSeats.where((seat) => !bookedSeats.contains(seat)).toList();
  }

  int get availableSeatCount => totalSeats - bookedSeats.length;

  TripModel copyWith({
    String? id,
    String? from,
    String? to,
    DateTime? departureTime,
    DateTime? arrivalTime,
    double? fare,
    int? totalSeats,
    List<String>? bookedSeats,
    String? busNumber,
    bool? isActive,
    double? distanceKm,
  }) {
    return TripModel(
      id: id ?? this.id,
      from: from ?? this.from,
      to: to ?? this.to,
      departureTime: departureTime ?? this.departureTime,
      arrivalTime: arrivalTime ?? this.arrivalTime,
      fare: fare ?? this.fare,
      totalSeats: totalSeats ?? this.totalSeats,
      bookedSeats: bookedSeats ?? List<String>.from(this.bookedSeats),
      busNumber: busNumber ?? this.busNumber,
      isActive: isActive ?? this.isActive,
      distanceKm: distanceKm ?? this.distanceKm,
    );
  }
}