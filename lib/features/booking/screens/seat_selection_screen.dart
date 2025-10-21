import 'package:flutter/material.dart';
import '../../../data/models/trip_model.dart';
import '../../../data/models/booking_model.dart';
import '../../../core/theme/app_theme_new.dart';
import 'booking_confirmation_screen.dart';

class SeatSelectionScreen extends StatefulWidget {
  final TripModel trip;

  const SeatSelectionScreen({Key? key, required this.trip}) : super(key: key);

  @override
  State<SeatSelectionScreen> createState() => _SeatSelectionScreenState();
}

class _SeatSelectionScreenState extends State<SeatSelectionScreen> {
  List<int> selectedSeats = [];
  final int totalSeats = 40; // 4 seats per row, 10 rows

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Select Seats'),
        backgroundColor: AppTheme.primaryBlue,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [AppTheme.primaryBlue, AppTheme.accentOrange],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              children: [
                Text(
                  '${widget.trip.from} → ${widget.trip.to}',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Bus: ${widget.trip.busNumber} | Departure: ${widget.trip.departureTime}',
                  style: const TextStyle(color: Colors.white70),
                ),
                Text(
                  'Fare: L\$${widget.trip.fare} per seat',
                  style: const TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildLegend(Colors.grey[300]!, 'Available'),
                _buildLegend(AppTheme.accentOrange, 'Selected'),
                _buildLegend(Colors.red, 'Occupied'),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  // Driver section
                  Container(
                    margin: const EdgeInsets.only(bottom: 20),
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.grey[200],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.drive_eta),
                        SizedBox(width: 8),
                        Text('Driver'),
                      ],
                    ),
                  ),
                  // Seats grid
                  Expanded(
                    child: GridView.builder(
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 4,
                        childAspectRatio: 1,
                        crossAxisSpacing: 8,
                        mainAxisSpacing: 8,
                      ),
                      itemCount: totalSeats,
                      itemBuilder: (context, index) {
                        final seatNumber = index + 1;
                        final isSelected = selectedSeats.contains(seatNumber);
                        final isOccupied = _isOccupied(seatNumber);
                        
                        return GestureDetector(
                          onTap: isOccupied ? null : () => _toggleSeat(seatNumber),
                          child: Container(
                            decoration: BoxDecoration(
                              color: isOccupied
                                  ? Colors.red
                                  : isSelected
                                      ? AppTheme.accentOrange
                                      : Colors.grey[300],
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: isSelected ? AppTheme.primaryBlue : Colors.transparent,
                                width: 2,
                              ),
                            ),
                            child: Center(
                              child: Text(
                                seatNumber.toString(),
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: isOccupied || isSelected ? Colors.white : Colors.black,
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (selectedSeats.isNotEmpty)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.3),
                    spreadRadius: 1,
                    blurRadius: 5,
                    offset: const Offset(0, -3),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Selected: ${selectedSeats.join(", ")}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        'Total: L\$${selectedSeats.length * widget.trip.fare}',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: AppTheme.accentOrange,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _proceedToBooking,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryBlue,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        'Book ${selectedSeats.length} Seat${selectedSeats.length > 1 ? 's' : ''}',
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildLegend(Color color, String label) {
    return Row(
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }

  bool _isOccupied(int seatNumber) {
    return widget.trip.bookedSeats.contains(seatNumber.toString());
  }

  void _toggleSeat(int seatNumber) {
    setState(() {
      if (selectedSeats.contains(seatNumber)) {
        selectedSeats.remove(seatNumber);
      } else {
        if (selectedSeats.length < 4) { // Max 4 seats per booking
          selectedSeats.add(seatNumber);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Maximum 4 seats can be selected')),
          );
        }
      }
    });
  }

  void _proceedToBooking() {
    final booking = BookingModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      tripId: widget.trip.id,
      userId: 'current_user', // Replace with actual user ID
      seatNumbers: selectedSeats,
      totalAmount: selectedSeats.length * widget.trip.fare,
      bookingDate: DateTime.now(),
      status: BookingStatus.pending,
      passengerName: '', // Will be filled in confirmation screen
      passengerEmail: '',
      passengerPhone: '',
    );

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => BookingConfirmationScreen(
          trip: widget.trip,
          booking: booking,
        ),
      ),
    );
  }
}