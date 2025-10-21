import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import '../../../data/models/trip_model.dart';
import '../../../data/models/booking_model.dart';
import '../../../core/theme/app_theme.dart';

class BusManagementScreen extends StatefulWidget {
  @override
  _BusManagementScreenState createState() => _BusManagementScreenState();
}

class _BusManagementScreenState extends State<BusManagementScreen> {
  late Box<TripModel> _tripBox;
  late Box<BookingModel> _bookingBox;
  List<TripModel> _trips = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _tripBox = Hive.box<TripModel>('trips');
    _bookingBox = Hive.box<BookingModel>('bookings');
    _loadTrips();
  }

  Future<void> _loadTrips() async {
    setState(() {
      _isLoading = true;
    });

    try {
      _trips = _tripBox.values.toList();
      _trips.sort((a, b) => a.departureTime.compareTo(b.departureTime));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load trips: ${e.toString()}')),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Bus Management', style: TextStyle(color: Colors.white)),
        backgroundColor: AppTheme.primaryBlue,
        iconTheme: IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh, color: Colors.white),
            onPressed: _loadTrips,
          ),
        ],
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadTrips,
              child: _trips.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.directions_bus, size: 64, color: Colors.grey),
                          SizedBox(height: 16),
                          Text('No trips found', style: TextStyle(fontSize: 18, color: Colors.grey)),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: EdgeInsets.all(16),
                      itemCount: _trips.length,
                      itemBuilder: (context, index) {
                        return _buildTripCard(_trips[index]);
                      },
                    ),
            ),
    );
  }

  Widget _buildTripCard(TripModel trip) {
    final bookingsForTrip = _bookingBox.values
        .where((booking) => booking.tripId == trip.id)
        .toList();
    final totalBookings = bookingsForTrip.length;
    final confirmedBookings = bookingsForTrip
        .where((booking) => booking.status == BookingStatus.confirmed)
        .length;

    return Card(
      margin: EdgeInsets.only(bottom: 16),
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: trip.isActive ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.directions_bus,
                    color: trip.isActive ? Colors.green : Colors.red,
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${trip.from} → ${trip.to}',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Bus: ${trip.busNumber}',
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: trip.isActive ? Colors.green : Colors.red,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    trip.isActive ? 'Active' : 'Inactive',
                    style: TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ),
              ],
            ),
            SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildInfoItem(
                    'Departure',
                    '${trip.departureTime.day}/${trip.departureTime.month}/${trip.departureTime.year}\n${trip.departureTime.hour.toString().padLeft(2, '0')}:${trip.departureTime.minute.toString().padLeft(2, '0')}',
                  ),
                ),
                Expanded(
                  child: _buildInfoItem(
                    'Fare',
                    'L\$${trip.fare.toStringAsFixed(2)}',
                  ),
                ),
              ],
            ),
            SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildInfoItem(
                    'Total Seats',
                    '${trip.totalSeats}',
                  ),
                ),
                Expanded(
                  child: _buildInfoItem(
                    'Available',
                    '${trip.availableSeatCount}',
                  ),
                ),
              ],
            ),
            SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildInfoItem(
                    'Total Bookings',
                    '$totalBookings',
                  ),
                ),
                Expanded(
                  child: _buildInfoItem(
                    'Confirmed',
                    '$confirmedBookings',
                  ),
                ),
              ],
            ),
            if (bookingsForTrip.isNotEmpty) ...[
              SizedBox(height: 16),
              Text(
                'Recent Bookings:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              ...bookingsForTrip.take(3).map((booking) => Padding(
                padding: EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  children: [
                    Icon(
                      Icons.person,
                      size: 16,
                      color: _getStatusColor(booking.status),
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${booking.passengerName} - Seats: ${booking.seatNumbers.join(', ')}',
                        style: TextStyle(fontSize: 12),
                      ),
                    ),
                    Text(
                      booking.status.name.toUpperCase(),
                      style: TextStyle(
                        fontSize: 10,
                        color: _getStatusColor(booking.status),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              )).toList(),
              if (bookingsForTrip.length > 3)
                Padding(
                  padding: EdgeInsets.only(top: 4),
                  child: Text(
                    '... and ${bookingsForTrip.length - 3} more',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildInfoItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Color _getStatusColor(BookingStatus status) {
    switch (status) {
      case BookingStatus.confirmed:
        return Colors.green;
      case BookingStatus.cancelled:
        return Colors.red;
      case BookingStatus.completed:
        return Colors.blue;
      case BookingStatus.pending:
        return Colors.orange;
    }
  }
}