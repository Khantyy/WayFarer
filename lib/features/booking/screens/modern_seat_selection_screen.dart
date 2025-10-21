import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hive/hive.dart';

import '../../../data/models/trip_model.dart';
import '../../../data/models/booking_model.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/services/simple_booking_service.dart';
import '../../../core/services/simple_trip_service.dart';
import '../../../core/theme/app_theme.dart';
import 'ticket_screen.dart';

class ModernSeatSelectionScreen extends StatefulWidget {
  final TripModel trip;

  const ModernSeatSelectionScreen({Key? key, required this.trip}) : super(key: key);

  @override
  _ModernSeatSelectionScreenState createState() => _ModernSeatSelectionScreenState();
}

class _ModernSeatSelectionScreenState extends State<ModernSeatSelectionScreen> {
  Set<String> _selectedSeats = {};
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundGrey,
      appBar: AppBar(
        backgroundColor: AppTheme.cardWhite,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: AppTheme.textDark),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Select Seat',
          style: TextStyle(color: AppTheme.textDark, fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          _buildSeatLegend(),
          Expanded(child: _buildSeatMap()),
          _buildBottomSection(),
        ],
      ),
    );
  }

  Widget _buildSeatLegend() {
    return Container(
      padding: EdgeInsets.all(20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildLegendItem('Available', Colors.grey[300]!),
          _buildLegendItem('Selected', AppTheme.accentYellow),
          _buildLegendItem('Unavailable', Colors.red[400]!),
        ],
      ),
    );
  }

  Widget _buildLegendItem(String label, Color color) {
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
        SizedBox(width: 8),
        Text(
          label,
          style: TextStyle(fontSize: 12, color: AppTheme.textGrey),
        ),
      ],
    );
  }

  Widget _buildSeatMap() {
    return Container(
      margin: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.cardWhite,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.borderGrey, width: 2),
      ),
      child: Column(
        children: [
          // Driver section
          Container(
            margin: EdgeInsets.all(16),
            padding: EdgeInsets.symmetric(vertical: 12, horizontal: 20),
            decoration: BoxDecoration(
              color: AppTheme.lightBlue.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.lightBlue.withOpacity(0.3)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.drive_eta, color: AppTheme.primaryBlue, size: 20),
                SizedBox(width: 8),
                Text('Driver', style: TextStyle(color: AppTheme.primaryBlue, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
          
          // Bus seats layout
          Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: _buildBusSeats(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBusSeats() {
    final rows = (widget.trip.totalSeats / 4).ceil();
    
    return ListView.builder(
      itemCount: rows,
      itemBuilder: (context, rowIndex) {
        return Container(
          margin: EdgeInsets.only(bottom: 16),
          child: Row(
            children: [
              // Left side seats (2 seats)
              Expanded(
                flex: 2,
                child: Row(
                  children: [
                    _buildSeatForRow(rowIndex, 0),
                    SizedBox(width: 8),
                    _buildSeatForRow(rowIndex, 1),
                  ],
                ),
              ),
              
              // Aisle
              Container(
                width: 40,
                child: Center(
                  child: Container(
                    width: 2,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppTheme.borderGrey,
                      borderRadius: BorderRadius.circular(1),
                    ),
                  ),
                ),
              ),
              
              // Right side seats (2 seats)
              Expanded(
                flex: 2,
                child: Row(
                  children: [
                    _buildSeatForRow(rowIndex, 2),
                    SizedBox(width: 8),
                    _buildSeatForRow(rowIndex, 3),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSeatForRow(int rowIndex, int seatInRow) {
    final seatIndex = (rowIndex * 4) + seatInRow;
    if (seatIndex >= widget.trip.totalSeats) {
      return Expanded(child: SizedBox());
    }
    
    final seatNumber = (seatIndex + 1).toString();
    final isBooked = widget.trip.bookedSeats.contains(seatNumber);
    final isSelected = _selectedSeats.contains(seatNumber);
    
    return Expanded(
      child: _buildSeatButton(seatNumber, isBooked, isSelected),
    );
  }

  Widget _buildSeatButton(String seatNumber, bool isBooked, bool isSelected) {
    Color seatColor;
    Color textColor;
    
    if (isBooked) {
      seatColor = Colors.red[400]!;
      textColor = Colors.white;
    } else if (isSelected) {
      seatColor = AppTheme.accentYellow;
      textColor = AppTheme.textDark;
    } else {
      seatColor = Colors.grey[300]!;
      textColor = AppTheme.textDark;
    }

    return GestureDetector(
      onTap: isBooked ? null : () => _toggleSeatSelection(seatNumber),
      child: Container(
        height: 40,
        decoration: BoxDecoration(
          color: seatColor,
          borderRadius: BorderRadius.circular(8),
          border: isSelected ? Border.all(color: AppTheme.primaryBlue, width: 2) : Border.all(color: AppTheme.borderGrey, width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 2,
              offset: Offset(0, 1),
            ),
          ],
        ),
        child: Center(
          child: Text(
            seatNumber,
            style: TextStyle(
              color: textColor,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomSection() {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.cardWhite,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: Column(
        children: [
          if (_selectedSeats.isNotEmpty) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Your Seat',
                  style: TextStyle(fontSize: 14, color: AppTheme.textGrey),
                ),
                Text(
                  'Total Price',
                  style: TextStyle(fontSize: 14, color: AppTheme.textGrey),
                ),
              ],
            ),
            SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Exec ${_selectedSeats.join(', ')} / Seat ${_selectedSeats.length}${_selectedSeats.length > 1 ? 's' : ''}',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
                Text(
                  '\$${_calculateTotalAmount().toStringAsFixed(2)}',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            SizedBox(height: 20),
          ],
          
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: _isLoading ? null : () {
                if (_selectedSeats.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Please select at least one seat')),
                  );
                } else {
                  _showConfirmationDialog();
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: _selectedSeats.isEmpty ? Colors.grey[300] : AppTheme.primaryBlue,
                foregroundColor: _selectedSeats.isEmpty ? AppTheme.textGrey : Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(25),
                ),
                elevation: 2,
              ),
              child: _isLoading
                  ? CircularProgressIndicator(color: Colors.white, strokeWidth: 2)
                  : Text(
                      _selectedSeats.isEmpty ? 'Select Seats' : 'Continue (${_selectedSeats.length} seat${_selectedSeats.length > 1 ? 's' : ''})',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  void _toggleSeatSelection(String seatNumber) {
    setState(() {
      if (_selectedSeats.contains(seatNumber)) {
        _selectedSeats.remove(seatNumber);
      } else {
        _selectedSeats.add(seatNumber);
      }
    });
    print('Selected seats: $_selectedSeats');
  }

  double _calculateTotalAmount() {
    return _selectedSeats.length * widget.trip.fare;
  }

  void _showConfirmationDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Confirm Booking'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Trip: ${widget.trip.from} → ${widget.trip.to}'),
              Text('Seats: ${_selectedSeats.join(', ')}'),
              Text('Total: \$${_calculateTotalAmount().toStringAsFixed(2)}'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                _handleBooking();
              },
              child: Text('Confirm Booking'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _handleBooking() async {
    print('_handleBooking called');
    setState(() => _isLoading = true);

    try {
      final bookingService = SimpleBookingService(bookingBox: Hive.box<BookingModel>('bookings'));
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final user = authProvider.currentUser;
      
      if (user == null) throw Exception('User not logged in');
      
      final booking = BookingModel(
        id: 'BKG${DateTime.now().millisecondsSinceEpoch}',
        userId: user.id,
        tripId: widget.trip.id,
        seatNumbers: _selectedSeats.map((s) => int.parse(s)).toList(),
        bookingDate: DateTime.now(),
        totalAmount: _calculateTotalAmount(),
        status: BookingStatus.confirmed,
        passengerName: '${user.firstName} ${user.lastName}',
        passengerEmail: user.email,
        passengerPhone: '',
      );
      
      await bookingService.createBooking(booking);
      
      // Update trip with booked seats
      final tripService = SimpleTripService(tripBox: Hive.box<TripModel>('trips'));
      final updatedTrip = widget.trip.copyWith(
        bookedSeats: [...widget.trip.bookedSeats, ..._selectedSeats],
      );
      await tripService.updateTrip(updatedTrip);
      
      // Navigate to ticket screen
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => TicketScreen(
            booking: booking,
            trip: updatedTrip,
            user: user,
          ),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Booking failed: ${e.toString()}')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }
}