import 'package:hive_flutter/hive_flutter.dart';
import 'user_model.dart';
import 'trip_model.dart';
import 'booking_model.dart';
import 'bus_model.dart';
import 'hive_type_ids.dart';
import '../../core/services/admin_service.dart';

class ModelInit {
  static Future<void> initialize() async {
    await Hive.initFlutter();

    // Register Adapters
    if (!Hive.isAdapterRegistered(HiveTypeIds.user)) {
      Hive.registerAdapter(UserModelAdapter());
    }
    if (!Hive.isAdapterRegistered(HiveTypeIds.trip)) {
      Hive.registerAdapter(TripModelAdapter());
    }
    if (!Hive.isAdapterRegistered(HiveTypeIds.booking)) {
      Hive.registerAdapter(BookingModelAdapter());
    }
    if (!Hive.isAdapterRegistered(10)) {
      Hive.registerAdapter(BookingStatusAdapter());
    }
    if (!Hive.isAdapterRegistered(4)) {
      Hive.registerAdapter(BusModelAdapter());
    }
    if (!Hive.isAdapterRegistered(5)) {
      Hive.registerAdapter(BusStatusAdapter());
    }

    // Open Boxes
    await Hive.openBox<UserModel>('users');
    await Hive.openBox<TripModel>('trips');
    await Hive.openBox<BookingModel>('bookings');
    await Hive.openBox<BusModel>('buses');

    // Create default admin and sample data
    await AdminService.createDefaultAdmin();
    await AdminService.createSampleTrips();
    await _createSampleTrips();
  }

  static Future<void> _createSampleTrips() async {
    final tripBox = Hive.box<TripModel>('trips');
    
    if (tripBox.isEmpty) {
      final sampleTrips = [
        TripModel(
          id: 'TRP001',
          from: 'Monrovia',
          to: 'Buchanan',
          departureTime: DateTime.now().add(Duration(hours: 2)),
          arrivalTime: DateTime.now().add(Duration(hours: 4)),
          fare: 25.0,
          totalSeats: 40,
          bookedSeats: ['3', '7', '12'],
          busNumber: 'LBR-001',
          isActive: true,
          distanceKm: 120.0,
        ),
        TripModel(
          id: 'TRP002',
          from: 'Monrovia',
          to: 'Gbarnga',
          departureTime: DateTime.now().add(Duration(hours: 1)),
          arrivalTime: DateTime.now().add(Duration(hours: 3)),
          fare: 30.0,
          totalSeats: 40,
          bookedSeats: ['1', '5', '9', '15'],
          busNumber: 'LBR-002',
          isActive: true,
          distanceKm: 150.0,
        ),
        TripModel(
          id: 'TRP003',
          from: 'Buchanan',
          to: 'Monrovia',
          departureTime: DateTime.now().add(Duration(hours: 3)),
          arrivalTime: DateTime.now().add(Duration(hours: 5)),
          fare: 25.0,
          totalSeats: 40,
          bookedSeats: ['2', '8'],
          busNumber: 'LBR-003',
          isActive: true,
          distanceKm: 120.0,
        ),
      ];
      
      for (final trip in sampleTrips) {
        await tripBox.put(trip.id, trip);
      }
    }
  }
}