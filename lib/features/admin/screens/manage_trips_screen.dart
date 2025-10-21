import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import '../../../core/services/simple_trip_service.dart';
import '../../../data/models/trip_model.dart';
import '../../tracking/screens/vertical_bus_tracking_screen.dart';

class ManageTripsScreen extends StatefulWidget {
  @override
  _ManageTripsScreenState createState() => _ManageTripsScreenState();
}

class _ManageTripsScreenState extends State<ManageTripsScreen> {
  late SimpleTripService _tripService;
  List<TripModel> _trips = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _tripService = SimpleTripService(tripBox: Hive.box<TripModel>('trips'));
    _loadTrips();
  }

  void _loadTrips() {
    setState(() => _isLoading = true);
    try {
      final trips = _tripService.getAllTrips();
      setState(() => _trips = trips);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading trips: $e')),
      );
    }
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Row(
          children: [
            Icon(Icons.directions_bus, color: Colors.white),
            SizedBox(width: 8),
            Text('Manage Trips', style: TextStyle(color: Colors.white)),
          ],
        ),
        backgroundColor: Colors.blue[600],
        elevation: 0,
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : _trips.isEmpty
              ? _buildEmptyState()
              : ListView.builder(
                  padding: EdgeInsets.all(16),
                  itemCount: _trips.length,
                  itemBuilder: (context, index) {
                    final trip = _trips[index];
                    return _buildTripCard(trip);
                  },
                ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddTripDialog,
        icon: Icon(Icons.add),
        label: Text('Add Trip'),
        backgroundColor: Colors.blue[600],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.directions_bus_outlined, size: 80, color: Colors.grey),
          SizedBox(height: 16),
          Text('No trips found', style: TextStyle(fontSize: 18, color: Colors.grey)),
          SizedBox(height: 8),
          Text('Add your first trip to get started', style: TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _buildTripCard(TripModel trip) {
    return Card(
      margin: EdgeInsets.only(bottom: 12),
      elevation: 2,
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
                    color: Colors.blue[50],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(Icons.directions_bus, color: Colors.blue[600]),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${trip.from} → ${trip.to}',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        'Bus ${trip.busNumber}',
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: trip.isActive ? Colors.green[50] : Colors.red[50],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    trip.isActive ? 'Active' : 'Inactive',
                    style: TextStyle(
                      color: trip.isActive ? Colors.green[700] : Colors.red[700],
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 12),
            Row(
              children: [
                _buildInfoChip(Icons.schedule, trip.departureTime.toString().split(' ')[0]),
                SizedBox(width: 8),
                _buildInfoChip(Icons.attach_money, '\$${trip.fare}'),
                SizedBox(width: 8),
                _buildInfoChip(Icons.event_seat, '${trip.availableSeatCount}/${trip.totalSeats}'),
              ],
            ),
            SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton.icon(
                  onPressed: () => _showTripDetails(trip),
                  icon: Icon(Icons.visibility, size: 16),
                  label: Text('View'),
                ),
                SizedBox(width: 8),
                TextButton.icon(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => VerticalBusTrackingScreen(trip: trip),
                    ),
                  ),
                  icon: Icon(Icons.location_on, size: 16, color: Colors.green),
                  label: Text('Track', style: TextStyle(color: Colors.green)),
                ),
                SizedBox(width: 8),
                TextButton.icon(
                  onPressed: () => _deleteTrip(trip),
                  icon: Icon(Icons.delete, size: 16, color: Colors.red),
                  label: Text('Delete', style: TextStyle(color: Colors.red)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoChip(IconData icon, String text) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Colors.grey[600]),
          SizedBox(width: 4),
          Text(text, style: TextStyle(fontSize: 12, color: Colors.grey[700])),
        ],
      ),
    );
  }

  void _showTripDetails(TripModel trip) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Trip Details'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Route: ${trip.from} → ${trip.to}'),
            Text('Bus: ${trip.busNumber}'),
            Text('Departure: ${trip.departureTime}'),
            Text('Arrival: ${trip.arrivalTime}'),
            Text('Fare: \$${trip.fare}'),
            Text('Seats: ${trip.availableSeatCount}/${trip.totalSeats} available'),
            Text('Booked Seats: ${trip.bookedSeats.join(', ')}'),
          ],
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

  void _deleteTrip(TripModel trip) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete Trip'),
        content: Text('Are you sure you want to delete this trip?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _tripService.deleteTrip(trip.id);
      _loadTrips();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Trip deleted successfully')),
      );
    }
  }

  void _showAddTripDialog() {
    final _fromController = TextEditingController();
    final _toController = TextEditingController();
    final _busNumberController = TextEditingController();
    final _fareController = TextEditingController();
    final _seatsController = TextEditingController(text: '40');
    DateTime _departureTime = DateTime.now().add(Duration(hours: 1));
    DateTime _arrivalTime = DateTime.now().add(Duration(hours: 3));

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text('Add New Trip'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _fromController,
                decoration: InputDecoration(
                  labelText: 'From',
                  border: OutlineInputBorder(),
                ),
              ),
              SizedBox(height: 12),
              TextField(
                controller: _toController,
                decoration: InputDecoration(
                  labelText: 'To',
                  border: OutlineInputBorder(),
                ),
              ),
              SizedBox(height: 12),
              TextField(
                controller: _busNumberController,
                decoration: InputDecoration(
                  labelText: 'Bus Number',
                  border: OutlineInputBorder(),
                ),
              ),
              SizedBox(height: 12),
              TextField(
                controller: _fareController,
                decoration: InputDecoration(
                  labelText: 'Fare (\$)',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
              ),
              SizedBox(height: 12),
              TextField(
                controller: _seatsController,
                decoration: InputDecoration(
                  labelText: 'Total Seats',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
              ),
              SizedBox(height: 12),
              InkWell(
                onTap: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: _departureTime,
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(Duration(days: 365)),
                  );
                  if (date != null) {
                    final time = await showTimePicker(
                      context: context,
                      initialTime: TimeOfDay.fromDateTime(_departureTime),
                    );
                    if (time != null) {
                      setState(() {
                        _departureTime = DateTime(
                          date.year,
                          date.month,
                          date.day,
                          time.hour,
                          time.minute,
                        );
                      });
                    }
                  }
                },
                child: Container(
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.schedule),
                      SizedBox(width: 12),
                      Text('Departure: ${_departureTime.day}/${_departureTime.month}/${_departureTime.year} ${_departureTime.hour.toString().padLeft(2, '0')}:${_departureTime.minute.toString().padLeft(2, '0')}'),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 12),
              InkWell(
                onTap: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: _arrivalTime,
                    firstDate: _departureTime,
                    lastDate: DateTime.now().add(Duration(days: 365)),
                  );
                  if (date != null) {
                    final time = await showTimePicker(
                      context: context,
                      initialTime: TimeOfDay.fromDateTime(_arrivalTime),
                    );
                    if (time != null) {
                      setState(() {
                        _arrivalTime = DateTime(
                          date.year,
                          date.month,
                          date.day,
                          time.hour,
                          time.minute,
                        );
                      });
                    }
                  }
                },
                child: Container(
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.schedule),
                      SizedBox(width: 12),
                      Text('Arrival: ${_arrivalTime.day}/${_arrivalTime.month}/${_arrivalTime.year} ${_arrivalTime.hour.toString().padLeft(2, '0')}:${_arrivalTime.minute.toString().padLeft(2, '0')}'),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (_fromController.text.isNotEmpty &&
                  _toController.text.isNotEmpty &&
                  _busNumberController.text.isNotEmpty &&
                  _fareController.text.isNotEmpty) {
                if (_arrivalTime.isBefore(_departureTime)) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Arrival time must be after departure time')),
                  );
                  return;
                }
                try {
                  await _tripService.createTrip(
                    from: _fromController.text,
                    to: _toController.text,
                    departureTime: _departureTime,
                    arrivalTime: _arrivalTime,
                    fare: double.parse(_fareController.text),
                    totalSeats: int.parse(_seatsController.text),
                    busNumber: _busNumberController.text,
                    distanceKm: 100.0,
                  );
                  Navigator.pop(context);
                  _loadTrips();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Trip added successfully')),
                  );
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error: ${e.toString()}')),
                  );
                }
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Please fill all fields')),
                );
              }
            },
            child: Text('Add Trip'),
          ),
          ],
        ),
      ),
    );
  }
}