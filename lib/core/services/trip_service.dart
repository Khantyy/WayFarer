import 'package:hive/hive.dart';
import '../../data/models/trip_model.dart';

class TripService {
  final Box<TripModel> _tripBox;

  TripService({required Box<TripModel> tripBox}) : _tripBox = tripBox;

  Future<void> init() async {
    // Initialize if needed
  }

  Future<String> createTrip({
    required String from,
    required String to,
    required DateTime departureTime,
    required DateTime arrivalTime,
    required int totalSeats,
    required double fare,
    required String busNumber,
    required double distanceKm,
  }) async {
    final tripId = 'TRP${DateTime.now().millisecondsSinceEpoch}';

    final trip = TripModel(
      id: tripId,
      from: from,
      to: to,
      departureTime: departureTime,
      arrivalTime: arrivalTime,
      fare: fare,
      totalSeats: totalSeats,
      bookedSeats: [],
      busNumber: busNumber,
      isActive: true,
      distanceKm: distanceKm,
    );

    await _tripBox.put(tripId, trip);
    return tripId;
  }

  List<TripModel> getAllTrips() {
    return _tripBox.values.toList();
  }

  List<TripModel> getActiveTrips() {
    return _tripBox.values.where((trip) => trip.isActive).toList();
  }

  List<TripModel> searchTrips({
    required String from,
    required String to,
    DateTime? date,
  }) {
    return _tripBox.values.where((trip) {
      if (!trip.isActive) return false;
      if (trip.from.toLowerCase() != from.toLowerCase()) return false;
      if (trip.to.toLowerCase() != to.toLowerCase()) return false;
      if (date != null) {
        final tripDate = DateTime(
          trip.departureTime.year,
          trip.departureTime.month,
          trip.departureTime.day,
        );
        final searchDate = DateTime(date.year, date.month, date.day);
        if (!tripDate.isAtSameMomentAs(searchDate)) return false;
      }
      return true;
    }).toList();
  }

  TripModel? getTrip(String tripId) {
    return _tripBox.get(tripId);
  }

  Future<void> deleteTrip(String tripId) async {
    final trip = _tripBox.get(tripId);
    if (trip != null) {
      final updatedTrip = trip.copyWith(isActive: false);
      await _tripBox.put(tripId, updatedTrip);
    }
  }

  List<TripModel> getAvailableTrips() {
    return _tripBox.values.where((trip) {
      return trip.isActive && trip.availableSeatCount > 0;
    }).toList();
  }

  Map<String, int> getTripStatistics() {
    final trips = _tripBox.values.toList();
    return {
      'total': trips.length,
      'active': trips.where((trip) => trip.isActive).length,
      'inactive': trips.where((trip) => !trip.isActive).length,
    };
  }
}