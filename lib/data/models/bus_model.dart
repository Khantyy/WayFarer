import 'package:hive/hive.dart';

part 'bus_model.g.dart';

@HiveType(typeId: 4)
class BusModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String licensePlate; // Liberian format: ABC-123

  @HiveField(2)
  final String driverName;

  @HiveField(3)
  final String driverLicense;

  @HiveField(4)
  final int seatCapacity;

  @HiveField(5)
  final BusStatus status;

  @HiveField(6)
  final double totalRevenue;

  @HiveField(7)
  final int totalBookings;

  @HiveField(8)
  final String? currentRoute;

  @HiveField(9)
  final DateTime lastMaintenance;

  @HiveField(10)
  final String busModel;

  @HiveField(11)
  final int year;

  BusModel({
    required this.id,
    required this.licensePlate,
    required this.driverName,
    required this.driverLicense,
    required this.seatCapacity,
    required this.status,
    this.totalRevenue = 0.0,
    this.totalBookings = 0,
    this.currentRoute,
    required this.lastMaintenance,
    required this.busModel,
    required this.year,
  });

  BusModel copyWith({
    String? id,
    String? licensePlate,
    String? driverName,
    String? driverLicense,
    int? seatCapacity,
    BusStatus? status,
    double? totalRevenue,
    int? totalBookings,
    String? currentRoute,
    DateTime? lastMaintenance,
    String? busModel,
    int? year,
  }) {
    return BusModel(
      id: id ?? this.id,
      licensePlate: licensePlate ?? this.licensePlate,
      driverName: driverName ?? this.driverName,
      driverLicense: driverLicense ?? this.driverLicense,
      seatCapacity: seatCapacity ?? this.seatCapacity,
      status: status ?? this.status,
      totalRevenue: totalRevenue ?? this.totalRevenue,
      totalBookings: totalBookings ?? this.totalBookings,
      currentRoute: currentRoute ?? this.currentRoute,
      lastMaintenance: lastMaintenance ?? this.lastMaintenance,
      busModel: busModel ?? this.busModel,
      year: year ?? this.year,
    );
  }
}

@HiveType(typeId: 5)
enum BusStatus {
  @HiveField(0)
  parked,
  
  @HiveField(1)
  onRoute,
  
  @HiveField(2)
  maintenance,
  
  @HiveField(3)
  outOfService,
}