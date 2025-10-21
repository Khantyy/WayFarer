import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:math';
import '../../../data/models/trip_model.dart';

class BusTrackingScreen extends StatefulWidget {
  final TripModel trip;

  const BusTrackingScreen({Key? key, required this.trip}) : super(key: key);

  @override
  _BusTrackingScreenState createState() => _BusTrackingScreenState();
}

class _BusTrackingScreenState extends State<BusTrackingScreen> {
  Timer? _locationTimer;
  double _busProgress = 0.0;
  String _currentStatus = 'Departed';
  String _nextStation = '';
  List<BusStation> _stations = [];
  int _currentStationIndex = 0;

  @override
  void initState() {
    super.initState();
    _initializeStations();
    _startLocationTracking();
  }

  void _initializeStations() {
    _stations = [
      BusStation(name: widget.trip.from, isOrigin: true, estimatedTime: widget.trip.departureTime),
      BusStation(name: '${widget.trip.from} Central', estimatedTime: widget.trip.departureTime.add(Duration(minutes: 15))),
      BusStation(name: 'Highway Junction', estimatedTime: widget.trip.departureTime.add(Duration(minutes: 45))),
      BusStation(name: '${widget.trip.to} Outskirts', estimatedTime: widget.trip.departureTime.add(Duration(minutes: 75))),
      BusStation(name: widget.trip.to, isDestination: true, estimatedTime: widget.trip.arrivalTime),
    ];
    _nextStation = _stations[1].name;
  }

  void _startLocationTracking() {
    _locationTimer = Timer.periodic(Duration(seconds: 3), (timer) {
      setState(() {
        _busProgress += 0.02;
        if (_busProgress >= 1.0) {
          _busProgress = 1.0;
          _currentStatus = 'Arrived';
          _nextStation = 'Destination Reached';
          timer.cancel();
        } else {
          _updateCurrentStation();
        }
      });
    });
  }

  void _updateCurrentStation() {
    int newStationIndex = (_busProgress * (_stations.length - 1)).floor();
    if (newStationIndex != _currentStationIndex && newStationIndex < _stations.length - 1) {
      _currentStationIndex = newStationIndex;
      _nextStation = _stations[_currentStationIndex + 1].name;
      _currentStatus = _currentStationIndex == 0 ? 'En Route' : 'Approaching ${_stations[_currentStationIndex].name}';
    }
  }

  @override
  void dispose() {
    _locationTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Row(
          children: [
            Icon(Icons.location_on, color: Colors.white),
            SizedBox(width: 8),
            Text('Track Bus ${widget.trip.busNumber}', style: TextStyle(color: Colors.white)),
          ],
        ),
        backgroundColor: Colors.blue[600],
        elevation: 0,
      ),
      body: Column(
        children: [
          _buildStatusCard(),
          Expanded(child: _buildMapView()),
          _buildStationsList(),
        ],
      ),
    );
  }

  Widget _buildStatusCard() {
    return Card(
      margin: EdgeInsets.all(16),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.green[50],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.directions_bus, color: Colors.green[600], size: 24),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${widget.trip.from} → ${widget.trip.to}',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        'Bus ${widget.trip.busNumber}',
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.green[100],
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    _currentStatus,
                    style: TextStyle(color: Colors.green[700], fontWeight: FontWeight.w500),
                  ),
                ),
              ],
            ),
            SizedBox(height: 16),
            Row(
              children: [
                Icon(Icons.location_on, color: Colors.blue[600], size: 20),
                SizedBox(width: 8),
                Text('Next Stop: $_nextStation', style: TextStyle(fontWeight: FontWeight.w500)),
              ],
            ),
            SizedBox(height: 12),
            LinearProgressIndicator(
              value: _busProgress,
              backgroundColor: Colors.grey[300],
              valueColor: AlwaysStoppedAnimation<Color>(Colors.blue[600]!),
            ),
            SizedBox(height: 8),
            Text('${(_busProgress * 100).toInt()}% Complete', style: TextStyle(color: Colors.grey[600])),
          ],
        ),
      ),
    );
  }

  Widget _buildMapView() {
    return Card(
      margin: EdgeInsets.symmetric(horizontal: 16),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        height: 300,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Colors.blue[50]!, Colors.green[50]!],
          ),
        ),
        child: Stack(
          children: [
            CustomPaint(
              size: Size.infinite,
              painter: RoutePainter(_stations, _busProgress),
            ),
            Positioned(
              left: 50 + (_busProgress * 250),
              top: 100 + (sin(_busProgress * pi) * 50),
              child: Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.red[600],
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 4,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: Icon(Icons.directions_bus, color: Colors.white, size: 20),
              ),
            ),
            ..._buildStationMarkers(),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildStationMarkers() {
    return _stations.asMap().entries.map((entry) {
      int index = entry.key;
      BusStation station = entry.value;
      double x = 50 + (index / (_stations.length - 1)) * 250;
      double y = 100 + (sin(index / (_stations.length - 1) * pi) * 50);
      
      bool isPassed = _busProgress >= (index / (_stations.length - 1));
      
      return Positioned(
        left: x - 12,
        top: y - 12,
        child: Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            color: isPassed ? Colors.green[600] : Colors.blue[600],
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2),
          ),
          child: Icon(
            station.isOrigin || station.isDestination ? Icons.location_city : Icons.location_on,
            color: Colors.white,
            size: 12,
          ),
        ),
      );
    }).toList();
  }

  Widget _buildStationsList() {
    return Container(
      height: 200,
      child: Card(
        margin: EdgeInsets.all(16),
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(Icons.list, color: Colors.blue[600]),
                  SizedBox(width: 8),
                  Text('Route Stations', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: _stations.length,
                itemBuilder: (context, index) {
                  final station = _stations[index];
                  bool isPassed = _busProgress >= (index / (_stations.length - 1));
                  bool isCurrent = _currentStationIndex == index;
                  
                  return ListTile(
                    leading: Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: isPassed ? Colors.green[600] : Colors.grey[400],
                        shape: BoxShape.circle,
                      ),
                    ),
                    title: Text(
                      station.name,
                      style: TextStyle(
                        fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
                        color: isCurrent ? Colors.blue[600] : null,
                      ),
                    ),
                    subtitle: Text(
                      '${station.estimatedTime.hour}:${station.estimatedTime.minute.toString().padLeft(2, '0')}',
                      style: TextStyle(fontSize: 12),
                    ),
                    trailing: isCurrent ? Icon(Icons.directions_bus, color: Colors.blue[600]) : null,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class BusStation {
  final String name;
  final DateTime estimatedTime;
  final bool isOrigin;
  final bool isDestination;

  BusStation({
    required this.name,
    required this.estimatedTime,
    this.isOrigin = false,
    this.isDestination = false,
  });
}

class RoutePainter extends CustomPainter {
  final List<BusStation> stations;
  final double progress;

  RoutePainter(this.stations, this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.blue[300]!
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;

    final progressPaint = Paint()
      ..color = Colors.green[600]!
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke;

    final path = Path();
    
    for (int i = 0; i < stations.length; i++) {
      double x = 50 + (i / (stations.length - 1)) * 250;
      double y = 100 + (sin(i / (stations.length - 1) * pi) * 50);
      
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    canvas.drawPath(path, paint);

    final progressPath = Path();
    final pathMetrics = path.computeMetrics();
    for (final metric in pathMetrics) {
      final extractPath = metric.extractPath(0, metric.length * progress);
      progressPath.addPath(extractPath, Offset.zero);
    }
    canvas.drawPath(progressPath, progressPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}