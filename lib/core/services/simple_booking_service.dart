import 'package:hive/hive.dart';
import '../../data/models/booking_model.dart';

class SimpleBookingService {
  final Box<BookingModel> _bookingBox;

  SimpleBookingService({required Box<BookingModel> bookingBox}) : _bookingBox = bookingBox;

  Future<String> createBooking(BookingModel booking) async {
    await _bookingBox.put(booking.id, booking);
    return booking.id;
  }

  List<BookingModel> getAllBookings() {
    return _bookingBox.values.toList();
  }

  List<BookingModel> getUserBookings(String userId) {
    return _bookingBox.values.where((booking) => booking.userId == userId).toList();
  }

  BookingModel? getBookingById(String bookingId) {
    return _bookingBox.get(bookingId);
  }

  Future<void> updateBooking(BookingModel updatedBooking) async {
    await _bookingBox.put(updatedBooking.id, updatedBooking);
  }

  Future<void> cancelBooking(String bookingId) async {
    final booking = _bookingBox.get(bookingId);
    if (booking != null) {
      final cancelledBooking = booking.copyWith(status: BookingStatus.cancelled);
      await _bookingBox.put(bookingId, cancelledBooking);
    }
  }
}