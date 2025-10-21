import 'package:flutter/material.dart';
import '../services/booking_service.dart';
import '../../data/models/booking_model.dart';

class BookingProvider with ChangeNotifier {
  final BookingService _bookingService;

  List<BookingModel> _userBookings = [];
  bool _isLoading = false;
  String? _error;

  BookingProvider({
    required BookingService bookingService,
  }) : _bookingService = bookingService;

  List<BookingModel> get userBookings => _userBookings;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> createBooking({
    required String userId,
    required String tripId,
    required List<String> seatNumbers,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _bookingService.createBooking(
        userId: userId,
        tripId: tripId,
        seatNumbers: seatNumbers,
      );
      await loadUserBookings(userId);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> cancelBooking(String bookingId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _bookingService.cancelBooking(bookingId);
      _userBookings = _userBookings.map((booking) {
        if (booking.id == bookingId) {
          return booking.copyWith(status: BookingStatus.cancelled);
        }
        return booking;
      }).toList();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadUserBookings(String userId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _userBookings = _bookingService.getUserBookings(userId);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}