import 'package:hive_flutter/hive_flutter.dart';
import '../../data/models/user_model.dart';
import '../../data/models/trip_model.dart';
import '../../data/models/booking_model.dart';

class HiveConfig {
  static const String userBox = 'users';
  static const String tripBox = 'trips';
  static const String bookingBox = 'bookings';
  
  static Future<void> init() async {
    await Hive.initFlutter();
    // Register adapters
    Hive.registerAdapter(UserModelAdapter());
    Hive.registerAdapter(TripModelAdapter());
    Hive.registerAdapter(BookingModelAdapter());
    Hive.registerAdapter(BookingStatusAdapter());
    
    // Open boxes
    await Hive.openBox<UserModel>(userBox);
    await Hive.openBox<TripModel>(tripBox);
    await Hive.openBox<BookingModel>(bookingBox);
  }
}