import 'package:flutter/material.dart';
import '../services/trip_service.dart';
import '../../data/models/trip_model.dart';

class TripProvider with ChangeNotifier {
  final TripService _tripService;

  List<TripModel> _trips = [];
  List<TripModel> _upcomingTrips = [];
  bool _isLoading = false;
  String? _error;

  TripProvider({required TripService tripService}) : _tripService = tripService;

  List<TripModel> get trips => _trips;
  List<TripModel> get upcomingTrips => _upcomingTrips;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> createTrip({
    required String from,
    required String to,
    required DateTime departureTime,
    required DateTime arrivalTime,
    required int totalSeats,
    required double fare,
    required String busNumber,
    required double distanceKm,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _tripService.createTrip(
        from: from,
        to: to,
        departureTime: departureTime,
        arrivalTime: arrivalTime,
        totalSeats: totalSeats,
        fare: fare,
        busNumber: busNumber,
        distanceKm: distanceKm,
      );
      await loadTrips();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> deactivateTrip(String tripId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _tripService.deleteTrip(tripId);
      await loadTrips();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }



  Future<void> loadTrips() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _trips = _tripService.getAllTrips();
      _upcomingTrips = _tripService.getActiveTrips();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> searchTrips({
    required String from,
    required String to,
    DateTime? date,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _trips = _tripService.searchTrips(
        from: from,
        to: to,
        date: date,
      );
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