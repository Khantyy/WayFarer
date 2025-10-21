import 'package:hive/hive.dart';
import '../../data/models/booking_model.dart';
import '../../data/models/trip_model.dart';
import 'email_service.dart';

class BookingService {
  final Box<BookingModel> _bookingBox;
  final Box<TripModel> _tripBox;
  final EmailService _emailService;

  BookingService({
    required Box<BookingModel> bookingBox,
    required Box<TripModel> tripBox,
    required EmailService emailService,
  })  : _bookingBox = bookingBox,
        _tripBox = tripBox,
        _emailService = emailService;

  Future<String> createBooking({
    required String userId,
    required String tripId,
    required List<String> seatNumbers,
  }) async {
    // Verify trip exists
    final trip = _tripBox.get(tripId);
    if (trip == null) {
      throw Exception('Trip not found');
    }

    // Verify seats are available
    final unavailableSeats = seatNumbers.where(
      (seat) => trip.bookedSeats.contains(seat),
    );
    if (unavailableSeats.isNotEmpty) {
      throw Exception(
        'Seats ${unavailableSeats.join(", ")} are not available',
      );
    }

    // Calculate total fare
    final totalFare = trip.fare * seatNumbers.length;

    // Generate booking ID with timestamp
    final bookingId = 'BKG${DateTime.now().millisecondsSinceEpoch}';

    // Create booking
    final booking = BookingModel(
      id: bookingId,
      userId: userId,
      tripId: tripId,
      seatNumbers: seatNumbers.map((s) => int.parse(s)).toList(),
      bookingDate: DateTime.now(),
      totalAmount: totalFare,
      status: BookingStatus.confirmed,
      passengerName: 'Passenger',
      passengerEmail: 'passenger@example.com',
      passengerPhone: '+1234567890',
    );

    // Save booking
    await _bookingBox.put(bookingId, booking);

    // Update trip's booked seats
    final updatedTrip = trip.copyWith(
      bookedSeats: [...trip.bookedSeats, ...seatNumbers],
    );
    await _tripBox.put(tripId, updatedTrip);

    // TODO: Send confirmation email when user email is available
    print('Booking confirmed: $bookingId');

    return bookingId;
  }

  Future<void> cancelBooking(String bookingId) async {
    final booking = _bookingBox.get(bookingId);
    if (booking == null) {
      throw Exception('Booking not found');
    }

    final trip = _tripBox.get(booking.tripId);
    if (trip == null) {
      throw Exception('Trip not found');
    }

    // Update booking status
    final updatedBooking = booking.copyWith(status: BookingStatus.cancelled);
    await _bookingBox.put(bookingId, updatedBooking);

    // Remove seats from trip's booked seats
    final updatedBookedSeats = trip.bookedSeats
        .where((seat) => !booking.seatNumbers.contains(seat))
        .toList();
    final updatedTrip = trip.copyWith(bookedSeats: updatedBookedSeats);
    await _tripBox.put(trip.id, updatedTrip);
  }

  List<BookingModel> getUserBookings(String userId) {
    return _bookingBox.values
        .where((booking) => booking.userId == userId)
        .toList();
  }

  List<BookingModel> getBookings({
    String? userId,
    String? tripId,
    BookingStatus? status,
    DateTime? startDate,
    DateTime? endDate,
  }) {
    return _bookingBox.values.where((booking) {
      if (userId != null && booking.userId != userId) return false;
      if (tripId != null && booking.tripId != tripId) return false;
      if (status != null && booking.status != status) return false;
      if (startDate != null && booking.bookingDate.isBefore(startDate)) {
        return false;
      }
      if (endDate != null && booking.bookingDate.isAfter(endDate)) {
        return false;
      }
      return true;
    }).toList();
  }

  BookingModel? getBooking(String bookingId) {
    return _bookingBox.get(bookingId);
  }
}