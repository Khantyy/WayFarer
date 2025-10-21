import 'package:hive/hive.dart';
import '../../data/models/user_model.dart';
import '../../data/models/trip_model.dart';
import 'auth_service.dart';
import 'email_service.dart';
import '../utils/secure_storage.dart';
import '../config/email_config.dart';

class AdminService {
  static const String defaultAdminEmail = 'admin@wayfarer.com';
  static const String defaultAdminPassword = 'admin123';

  static Future<void> createDefaultAdmin() async {
    final userBox = Hive.box<UserModel>('users');
    
    // Check if admin already exists
    final existingAdmin = userBox.values.any((user) => 
        user.email == defaultAdminEmail && user.isAdmin);
    
    if (!existingAdmin) {
      final authService = AuthService(
        emailService: EmailService(
          smtpHost: EmailConfig.smtpHost,
          smtpPort: EmailConfig.smtpPort,
          username: EmailConfig.senderEmail,
          password: EmailConfig.senderPassword,
        ),
        userBox: userBox,
        secureStorage: SecureStorage(),
      );

      // Create admin user
      final adminId = 'ADM${DateTime.now().millisecondsSinceEpoch}';
      final admin = UserModel(
        id: adminId,
        email: defaultAdminEmail,
        firstName: 'Admin',
        lastName: 'User',
        passwordHash: authService.hashPassword(defaultAdminPassword),
        isVerified: true,
        isAdmin: true,
      );

      await userBox.put(adminId, admin);
    }
  }

  static Future<void> createSampleTrips() async {
    final tripBox = Hive.box<TripModel>('trips');
    
    if (tripBox.isEmpty) {
      final sampleTrips = [
        TripModel(
          id: 'TRP001',
          from: 'Monrovia',
          to: 'Buchanan',
          departureTime: DateTime.now().add(Duration(days: 1, hours: 8)),
          arrivalTime: DateTime.now().add(Duration(days: 1, hours: 12)),
          fare: 25.0,
          totalSeats: 40,
          bookedSeats: ['1', '2', '15'],
          busNumber: 'BUS001',
          isActive: true,
          distanceKm: 120.0,
        ),
        TripModel(
          id: 'TRP002',
          from: 'Gbarnga',
          to: 'Kakata',
          departureTime: DateTime.now().add(Duration(days: 2, hours: 9)),
          arrivalTime: DateTime.now().add(Duration(days: 2, hours: 15)),
          fare: 15.0,
          totalSeats: 45,
          bookedSeats: ['3', '4'],
          busNumber: 'BUS002',
          isActive: true,
          distanceKm: 85.0,
        ),
        TripModel(
          id: 'TRP003',
          from: 'Voinjama',
          to: 'Monrovia',
          departureTime: DateTime.now().add(Duration(days: 1, hours: 14)),
          arrivalTime: DateTime.now().add(Duration(days: 1, hours: 20)),
          fare: 35.0,
          totalSeats: 38,
          bookedSeats: ['5', '6'],
          busNumber: 'BUS003',
          isActive: true,
          distanceKm: 280.0,
        ),
        TripModel(
          id: 'TRP004',
          from: 'Zwedru',
          to: 'Harper',
          departureTime: DateTime.now().add(Duration(days: 3, hours: 7)),
          arrivalTime: DateTime.now().add(Duration(days: 3, hours: 11)),
          fare: 20.0,
          totalSeats: 42,
          bookedSeats: ['7'],
          busNumber: 'BUS004',
          isActive: true,
          distanceKm: 95.0,
        ),
      ];

      for (final trip in sampleTrips) {
        await tripBox.put(trip.id, trip);
      }
    }
  }
}