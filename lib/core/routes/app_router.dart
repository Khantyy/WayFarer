import 'package:flutter/material.dart';
import '../../features/auth/screens/login_screen.dart';
import '../../features/auth/screens/signup_screen.dart';
import '../../features/auth/screens/verify_email_screen.dart';
import '../../features/auth/screens/forgot_password_screen.dart';
import '../../features/booking/screens/booking_history_screen.dart';
import '../../features/booking/screens/seat_selection_screen.dart';
import '../../features/booking/screens/simple_booking_screen.dart';
import '../../features/admin/screens/admin_dashboard_screen.dart';
import '../../features/admin/screens/manage_trips_screen.dart';
import '../../features/admin/screens/manage_users_screen.dart';
import '../../features/admin/screens/manage_bookings_screen.dart';
import '../../data/models/trip_model.dart';

class AppRouter {
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case '/':
        return MaterialPageRoute(
          builder: (_) => LoginScreen(),
        );
      case '/signup':
        return MaterialPageRoute(
          builder: (_) => SignupScreen(),
        );
      case '/verify-email':
        final email = settings.arguments as String;
        return MaterialPageRoute(
          builder: (_) => VerifyEmailScreen(email: email),
        );
      case '/forgot-password':
        return MaterialPageRoute(
          builder: (_) => ForgotPasswordScreen(),
        );
      case '/booking':
        return MaterialPageRoute(
          builder: (_) => SimpleBookingScreen(),
        );
      case '/booking-history':
        return MaterialPageRoute(
          builder: (_) => BookingHistoryScreen(),
        );
      case '/seat-selection':
        final trip = settings.arguments as TripModel;
        return MaterialPageRoute(
          builder: (_) => SeatSelectionScreen(trip: trip),
        );
      case '/admin/dashboard':
        return MaterialPageRoute(
          builder: (_) => AdminDashboardScreen(),
        );
      case '/admin/trips':
        return MaterialPageRoute(
          builder: (_) => ManageTripsScreen(),
        );
      case '/admin/users':
        return MaterialPageRoute(
          builder: (_) => ManageUsersScreen(),
        );
      case '/admin/bookings':
        return MaterialPageRoute(
          builder: (_) => ManageBookingsScreen(),
        );
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(
              child: Text('Route not found!'),
            ),
          ),
        );
    }
  }
}