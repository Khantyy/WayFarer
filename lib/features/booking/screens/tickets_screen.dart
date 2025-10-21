import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hive/hive.dart';
import '../../../data/models/booking_model.dart';
import '../../../data/models/trip_model.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/services/simple_booking_service.dart';
import '../../../core/services/simple_trip_service.dart';
import 'ticket_screen.dart';

class TicketsScreen extends StatefulWidget {
  @override
  _TicketsScreenState createState() => _TicketsScreenState();
}

class _TicketsScreenState extends State<TicketsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<BookingModel> _bookings = [];
  bool _isLoading = false;

  List<BookingModel> get _upcomingTickets {
    final now = DateTime.now();
    return _bookings.where((booking) {
      final trip = _getTripById(booking.tripId);
      if (trip == null) return false;
      final tripDateTime = DateTime(
        now.year, now.month, now.day,
        trip.departureTime.hour, trip.departureTime.minute,
      );
      return booking.status == BookingStatus.confirmed && tripDateTime.isAfter(now);
    }).toList();
  }

  List<BookingModel> get _previousTickets {
    final now = DateTime.now();
    return _bookings.where((booking) {
      final trip = _getTripById(booking.tripId);
      if (trip == null) return false;
      final tripDateTime = DateTime(
        now.year, now.month, now.day,
        trip.departureTime.hour, trip.departureTime.minute,
      );
      return booking.status == BookingStatus.confirmed && tripDateTime.isBefore(now) ||
             booking.status == BookingStatus.completed;
    }).toList();
  }

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadBookings();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text('My Tickets'),
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black87,
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.blue[600],
          unselectedLabelColor: Colors.grey[600],
          indicatorColor: Colors.blue[600],
          tabs: [
            Tab(text: 'Upcoming (${_upcomingTickets.length})'),
            Tab(text: 'Previous (${_previousTickets.length})'),
          ],
        ),
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [
                _buildTicketsList(_upcomingTickets, true),
                _buildTicketsList(_previousTickets, false),
              ],
            ),
    );
  }

  Widget _buildTicketsList(List<BookingModel> tickets, bool isUpcoming) {
    if (tickets.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isUpcoming ? Icons.airplane_ticket : Icons.history,
              size: 80,
              color: Colors.grey[400],
            ),
            SizedBox(height: 16),
            Text(
              isUpcoming ? 'No upcoming tickets' : 'No previous tickets',
              style: TextStyle(fontSize: 18, color: Colors.grey[600]),
            ),
          ],
        ),
      );
    }

    // Create individual tickets for each seat
    List<Widget> individualTickets = [];
    for (BookingModel booking in tickets) {
      for (int seatNumber in booking.seatNumbers) {
        individualTickets.add(_buildIndividualTicketCard(booking, seatNumber, isUpcoming));
      }
    }

    return ListView.builder(
      padding: EdgeInsets.all(16),
      itemCount: individualTickets.length,
      itemBuilder: (context, index) {
        return individualTickets[index];
      },
    );
  }

  Widget _buildIndividualTicketCard(BookingModel booking, int seatNumber, bool isUpcoming) {
    final trip = _getTripById(booking.tripId);
    if (trip == null) return SizedBox();

    final seatFare = booking.totalAmount / booking.seatNumbers.length;

    return Container(
      margin: EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isUpcoming 
                    ? [Colors.blue[400]!, Colors.purple[400]!]
                    : [Colors.grey[400]!, Colors.grey[600]!],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      trip.from.toUpperCase(),
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'From',
                      style: TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                  ],
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'SEAT $seatNumber',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      trip.to.toUpperCase(),
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'To',
                      style: TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.all(20),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Seat: $seatNumber',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    Text(
                      '${trip.departureTime.hour}:${trip.departureTime.minute.toString().padLeft(2, '0')}',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
                SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Bus ${trip.busNumber}',
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                    Text(
                      'L\$${seatFare.toStringAsFixed(2)}',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.green[600],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => _viewIndividualTicket(booking, trip, seatNumber),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isUpcoming ? Colors.blue[600] : Colors.grey[600],
                      padding: EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(
                      'View Ticket',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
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

  TripModel? _getTripById(String tripId) {
    final tripService = SimpleTripService(tripBox: Hive.box<TripModel>('trips'));
    return tripService.getTripById(tripId);
  }

  void _viewIndividualTicket(BookingModel booking, TripModel trip, int seatNumber) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final user = authProvider.currentUser;
    
    if (user != null) {
      // Create individual booking for single seat
      final individualBooking = BookingModel(
        id: '${booking.id}-S$seatNumber',
        userId: booking.userId,
        tripId: booking.tripId,
        seatNumbers: [seatNumber],
        totalAmount: booking.totalAmount / booking.seatNumbers.length,
        bookingDate: booking.bookingDate,
        status: booking.status,
        passengerName: booking.passengerName,
        passengerEmail: booking.passengerEmail,
        passengerPhone: booking.passengerPhone,
        paymentId: booking.paymentId,
      );
      
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => TicketScreen(
            booking: individualBooking,
            trip: trip,
            user: user,
          ),
        ),
      );
    }
  }

  Future<void> _loadBookings() async {
    setState(() => _isLoading = true);

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final user = authProvider.currentUser;
      
      if (user != null) {
        final bookingService = SimpleBookingService(bookingBox: Hive.box('bookings'));
        final allBookings = bookingService.getUserBookings(user.id);
        setState(() => _bookings = allBookings);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load tickets: ${e.toString()}')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }
}