import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import '../../../core/services/simple_trip_service.dart';
import '../../../data/models/trip_model.dart';
import 'modern_seat_selection_screen.dart';
import 'booking_history_screen.dart';
import '../../tracking/screens/vertical_bus_tracking_screen.dart';
import '../../../core/theme/app_theme.dart';

class ModernHomeScreen extends StatefulWidget {
  @override
  _ModernHomeScreenState createState() => _ModernHomeScreenState();
}

class _ModernHomeScreenState extends State<ModernHomeScreen> {
  late SimpleTripService _tripService;
  List<TripModel> _trips = [];
  List<TripModel> _filteredTrips = [];
  bool _isLoading = false;
  
  final _fromController = TextEditingController();
  final _toController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tripService = SimpleTripService(tripBox: Hive.box<TripModel>('trips'));
    _loadTrips();
  }

  void _loadTrips() {
    setState(() => _isLoading = true);
    try {
      final trips = _tripService.getAllTrips().where((trip) => trip.isActive).toList();
      setState(() {
        _trips = trips;
        _filteredTrips = trips;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading trips: $e')),
      );
    }
    setState(() => _isLoading = false);
  }

  void _filterTrips() {
    setState(() {
      _filteredTrips = _trips.where((trip) {
        bool matchesFrom = _fromController.text.isEmpty || 
            trip.from.toLowerCase().contains(_fromController.text.toLowerCase());
        bool matchesTo = _toController.text.isEmpty || 
            trip.to.toLowerCase().contains(_toController.text.toLowerCase());
        return matchesFrom && matchesTo;
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundGrey,
      body: SafeArea(
        child: Column(
          children: [
            _buildModernHeader(),
            Expanded(
              child: _isLoading
                  ? Center(child: CircularProgressIndicator())
                  : _filteredTrips.isEmpty
                      ? _buildEmptyState()
                      : _buildTripsList(),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildModernHeader() {
    return Container(
      padding: EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Good morning',
                    style: TextStyle(
                      fontSize: 16,
                      color: AppTheme.textGrey,
                    ),
                  ),
                  Text(
                    'Where to?',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textDark,
                    ),
                  ),
                ],
              ),
              GestureDetector(
                onTap: () => Navigator.pushNamed(context, '/profile'),
                child: Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: AppTheme.borderGrey,
                    borderRadius: BorderRadius.circular(25),
                  ),
                  child: Icon(Icons.person, color: AppTheme.textGrey),
                ),
              ),
            ],
          ),
          SizedBox(height: 20),
          _buildModernSearchCard(),
        ],
      ),
    );
  }

  Widget _buildModernSearchCard() {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.cardWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.borderGrey),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: Colors.green,
                  shape: BoxShape.circle,
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: _fromController,
                  decoration: InputDecoration(
                    hintText: 'From',
                    border: InputBorder.none,
                    hintStyle: TextStyle(color: AppTheme.textGrey),
                  ),
                  onChanged: (_) => _filterTrips(),
                ),
              ),
            ],
          ),
          Container(
            margin: EdgeInsets.only(left: 6),
            width: 1,
            height: 20,
            color: AppTheme.borderGrey,
          ),
          Row(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: Colors.red,
                  shape: BoxShape.circle,
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: _toController,
                  decoration: InputDecoration(
                    hintText: 'To',
                    border: InputBorder.none,
                    hintStyle: TextStyle(color: AppTheme.textGrey),
                  ),
                  onChanged: (_) => _filterTrips(),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTripsList() {
    return ListView.builder(
      padding: EdgeInsets.symmetric(horizontal: 20),
      itemCount: _filteredTrips.length,
      itemBuilder: (context, index) {
        final trip = _filteredTrips[index];
        return _buildModernTripCard(trip);
      },
    );
  }

  Widget _buildModernTripCard(TripModel trip) {
    return Container(
      margin: EdgeInsets.only(bottom: 16),
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.cardWhite,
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
          Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: AppTheme.lightBlue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.directions_bus, color: AppTheme.primaryBlue),
              ),
              SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${trip.from} → ${trip.to}',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textDark,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Bus ${trip.busNumber}',
                      style: TextStyle(
                        fontSize: 14,
                        color: AppTheme.textGrey,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '\$${trip.fare}',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textDark,
                    ),
                  ),
                  Text(
                    '${trip.availableSeatCount} seats',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppTheme.textGrey,
                    ),
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: 16),
          Row(
            children: [
              Icon(Icons.schedule, size: 16, color: AppTheme.textGrey),
              SizedBox(width: 4),
              Text(
                '${trip.departureTime.hour}:${trip.departureTime.minute.toString().padLeft(2, '0')}',
                style: TextStyle(color: AppTheme.textGrey, fontSize: 14),
              ),
              SizedBox(width: 16),
              Icon(Icons.straighten, size: 16, color: AppTheme.textGrey),
              SizedBox(width: 4),
              Text(
                '${trip.distanceKm.toInt()} km',
                style: TextStyle(color: AppTheme.textGrey, fontSize: 14),
              ),
              Spacer(),
              GestureDetector(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ModernSeatSelectionScreen(trip: trip),
                  ),
                ),
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.blue[600],
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'Book',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
              SizedBox(width: 8),
              GestureDetector(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => VerticalBusTrackingScreen(trip: trip),
                  ),
                ),
                child: Container(
                  padding: EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Icon(Icons.location_on, size: 16, color: Colors.grey[600]),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 20, horizontal: 20),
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
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildNavItem(Icons.home, 'Home', true),
          _buildNavItem(Icons.airplane_ticket, 'Tickets', false, () => Navigator.pushNamed(context, '/tickets')),
          _buildNavItem(Icons.history, 'History', false, () => Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => BookingHistoryScreen()),
          )),
          _buildNavItem(Icons.person, 'Profile', false, () => Navigator.pushNamed(context, '/profile')),
        ],
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, bool isActive, [VoidCallback? onTap]) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            color: isActive ? AppTheme.primaryBlue : Colors.grey[400],
            size: 24,
          ),
          SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: isActive ? AppTheme.primaryBlue : Colors.grey[400],
              fontSize: 12,
              fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off, size: 80, color: Colors.grey),
          SizedBox(height: 16),
          Text('No trips found', style: TextStyle(fontSize: 18, color: Colors.grey)),
          SizedBox(height: 8),
          Text('Try adjusting your search criteria', style: TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }
}