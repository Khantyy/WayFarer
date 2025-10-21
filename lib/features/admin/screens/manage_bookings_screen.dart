import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import '../../../data/models/booking_model.dart';
import '../../../data/models/trip_model.dart';
import '../../../data/models/user_model.dart';
import '../../../core/theme/app_theme.dart';

class ManageBookingsScreen extends StatefulWidget {
  @override
  _ManageBookingsScreenState createState() => _ManageBookingsScreenState();
}

class _ManageBookingsScreenState extends State<ManageBookingsScreen> {
  List<BookingModel> _bookings = [];
  List<BookingModel> _filteredBookings = [];
  bool _isLoading = false;
  String _filterStatus = 'all';
  DateTime? _startDate;
  DateTime? _endDate;
  
  late Box<BookingModel> _bookingBox;
  late Box<TripModel> _tripBox;
  late Box<UserModel> _userBox;

  @override
  void initState() {
    super.initState();
    _bookingBox = Hive.box<BookingModel>('bookings');
    _tripBox = Hive.box<TripModel>('trips');
    _userBox = Hive.box<UserModel>('users');
    _loadBookings();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Manage Bookings', style: TextStyle(color: Colors.white)),
        backgroundColor: AppTheme.primaryBlue,
        iconTheme: IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh, color: Colors.white),
            onPressed: _loadBookings,
          ),
          IconButton(
            icon: Icon(Icons.filter_list, color: Colors.white),
            onPressed: _showFilterDialog,
          ),
        ],
      ),
      body: Column(
        children: [
          if (_startDate != null && _endDate != null)
            Padding(
              padding: EdgeInsets.all(8.0),
              child: Chip(
                label: Text(
                  'Date Range: ${_startDate!.toString().split(' ')[0]} - ${_endDate!.toString().split(' ')[0]}',
                ),
                onDeleted: () {
                  setState(() {
                    _startDate = null;
                    _endDate = null;
                    _loadBookings();
                  });
                },
              ),
            ),
          Expanded(
            child: _isLoading
                ? Center(child: CircularProgressIndicator())
                : RefreshIndicator(
                    onRefresh: _loadBookings,
                    child: _filteredBookings.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.confirmation_number, size: 64, color: Colors.grey),
                                SizedBox(height: 16),
                                Text('No bookings found', style: TextStyle(fontSize: 18, color: Colors.grey)),
                                SizedBox(height: 8),
                                Text('Bookings will appear here when users make reservations'),
                              ],
                            ),
                          )
                        : ListView.builder(
                            itemCount: _filteredBookings.length,
                            itemBuilder: (context, index) {
                              return _buildBookingCard(_filteredBookings[index]);
                            },
                          ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildBookingCard(BookingModel booking) {
    final trip = _tripBox.get(booking.tripId);
    final tripInfo = trip != null ? '${trip.from} → ${trip.to}' : 'Trip ${booking.tripId}';
    
    return Card(
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ExpansionTile(
        leading: Container(
          padding: EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: _getStatusColor(booking.status).withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            Icons.confirmation_number,
            color: _getStatusColor(booking.status),
          ),
        ),
        title: Text(
          'Booking #${booking.id.substring(booking.id.length - 6)}',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(tripInfo, style: TextStyle(color: Colors.grey[600])),
            Text(
              'Status: ${booking.status.name.toUpperCase()}',
              style: TextStyle(
                color: _getStatusColor(booking.status),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        children: [
          Padding(
            padding: EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildInfoRow('Passenger', booking.passengerName),
                _buildInfoRow('Email', booking.passengerEmail),
                _buildInfoRow('Phone', booking.passengerPhone),
                _buildInfoRow('Trip Route', tripInfo),
                _buildInfoRow('Bus Number', trip?.busNumber ?? 'N/A'),
                _buildInfoRow('Departure', trip?.departureTime.toString().split('.')[0] ?? 'N/A'),
                _buildInfoRow('Booking Date', booking.bookingDate.toString().split(' ')[0]),
                _buildInfoRow('Seats', booking.seatNumbers.join(', ')),
                _buildInfoRow('Total Amount', 'L\$${booking.totalAmount.toStringAsFixed(2)}'),
                SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    ElevatedButton.icon(
                      onPressed: () => _showBookingDetailsDialog(booking),
                      icon: Icon(Icons.visibility),
                      label: Text('View Details'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryBlue,
                        foregroundColor: Colors.white,
                      ),
                    ),
                    if (booking.status == BookingStatus.confirmed)
                      ElevatedButton.icon(
                        onPressed: () => _cancelBooking(booking),
                        icon: Icon(Icons.cancel),
                        label: Text('Cancel'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: TextStyle(
                fontWeight: FontWeight.w500,
                color: Colors.grey[700],
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(color: Colors.black87),
            ),
          ),
        ],
      ),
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
      default:
        return Colors.grey;
    }
  }

  Future<void> _loadBookings() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Load all bookings from Hive
      _bookings = _bookingBox.values.toList();
      
      // Sort by booking date (newest first)
      _bookings.sort((a, b) => b.bookingDate.compareTo(a.bookingDate));
      
      // Apply filters
      _applyFilters();
      
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load bookings: ${e.toString()}')),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }
  
  void _applyFilters() {
    _filteredBookings = _bookings.where((booking) {
      // Status filter
      if (_filterStatus != 'all') {
        if (booking.status.name != _filterStatus) return false;
      }
      
      // Date range filter
      if (_startDate != null && booking.bookingDate.isBefore(_startDate!)) {
        return false;
      }
      if (_endDate != null && booking.bookingDate.isAfter(_endDate!.add(Duration(days: 1)))) {
        return false;
      }
      
      return true;
    }).toList();
  }

  Future<void> _showFilterDialog() async {
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text('Filter Bookings'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                initialValue: _filterStatus,
                decoration: InputDecoration(labelText: 'Status'),
                items: [
                  DropdownMenuItem(value: 'all', child: Text('All')),
                  DropdownMenuItem(value: 'pending', child: Text('Pending')),
                  DropdownMenuItem(value: 'confirmed', child: Text('Confirmed')),
                  DropdownMenuItem(value: 'cancelled', child: Text('Cancelled')),
                  DropdownMenuItem(value: 'completed', child: Text('Completed')),
                ],
                onChanged: (value) {
                  setState(() {
                    _filterStatus = value!;
                  });
                },
              ),
              SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () async {
                        final date = await showDatePicker(
                          context: context,
                          initialDate: _startDate ?? DateTime.now(),
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2030),
                        );
                        if (date != null) {
                          setState(() {
                            _startDate = date;
                          });
                        }
                      },
                      child: Text(
                        _startDate == null
                            ? 'Start Date'
                            : _startDate!.toString().split(' ')[0],
                      ),
                    ),
                  ),
                  SizedBox(width: 16),
                  Expanded(
                    child: TextButton(
                      onPressed: () async {
                        final date = await showDatePicker(
                          context: context,
                          initialDate: _endDate ?? DateTime.now(),
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2030),
                        );
                        if (date != null) {
                          setState(() {
                            _endDate = date;
                          });
                        }
                      },
                      child: Text(
                        _endDate == null
                            ? 'End Date'
                            : _endDate!.toString().split(' ')[0],
                      ),
                    ),
                  ),
                ],
              ),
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
                _applyFilters();
                setState(() {});
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryBlue,
                foregroundColor: Colors.white,
              ),
              child: Text('Apply'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showBookingDetailsDialog(BookingModel booking) async {
    final trip = _tripBox.get(booking.tripId);
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: Row(
          children: [
            Icon(Icons.confirmation_number, color: AppTheme.primaryBlue),
            SizedBox(width: 8),
            Text('Booking Details'),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildDetailItem('Booking ID', booking.id),
              _buildDetailItem('Status', booking.status.name.toUpperCase()),
              _buildDetailItem('Passenger Name', booking.passengerName),
              _buildDetailItem('Email', booking.passengerEmail),
              _buildDetailItem('Phone', booking.passengerPhone),
              _buildDetailItem('Trip Route', trip != null ? '${trip.from} → ${trip.to}' : 'N/A'),
              _buildDetailItem('Bus Number', trip?.busNumber ?? 'N/A'),
              _buildDetailItem('Departure Time', trip?.departureTime.toString().split('.')[0] ?? 'N/A'),
              _buildDetailItem('Booking Date', booking.bookingDate.toString().split(' ')[0]),
              _buildDetailItem('Selected Seats', booking.seatNumbers.join(', ')),
              _buildDetailItem('Total Amount', 'L\$${booking.totalAmount.toStringAsFixed(2)}'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Close'),
          ),
        ],
      ),
    );
  }
  
  Widget _buildDetailItem(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(
            child: Text(value),
          ),
        ],
      ),
    );
  }

  Future<void> _cancelBooking(BookingModel booking) async {
    // Show confirmation dialog
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Cancel Booking'),
        content: Text('Are you sure you want to cancel this booking?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('No'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: Text('Yes, Cancel'),
          ),
        ],
      ),
    );
    
    if (confirmed != true) return;
    
    try {
      // Update booking status to cancelled
      final cancelledBooking = booking.copyWith(status: BookingStatus.cancelled);
      await _bookingBox.put(booking.id, cancelledBooking);
      
      // Free up the seats in the trip
      final trip = _tripBox.get(booking.tripId);
      if (trip != null) {
        final updatedBookedSeats = trip.bookedSeats
            .where((seat) => !booking.seatNumbers.any((seatNum) => seat.contains(seatNum.toString())))
            .toList();
        
        final updatedTrip = trip.copyWith(bookedSeats: updatedBookedSeats);
        await _tripBox.put(trip.id, updatedTrip);
      }
      
      await _loadBookings(); // Reload bookings after cancellation
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Booking cancelled successfully'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to cancel booking: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}