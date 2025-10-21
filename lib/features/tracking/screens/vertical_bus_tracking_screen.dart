import 'package:flutter/material.dart';
import 'dart:async';
import '../../../data/models/trip_model.dart';

class VerticalBusTrackingScreen extends StatefulWidget {
  final TripModel trip;

  const VerticalBusTrackingScreen({Key? key, required this.trip}) : super(key: key);

  @override
  _VerticalBusTrackingScreenState createState() => _VerticalBusTrackingScreenState();
}

class _VerticalBusTrackingScreenState extends State<VerticalBusTrackingScreen> {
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
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    _buildLiveMap(),
                    _buildProgressSection(),
                    _buildRouteTimeline(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: EdgeInsets.all(20),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                icon: Icon(Icons.arrow_back, color: Colors.black),
                onPressed: () => Navigator.pop(context),
              ),
              Expanded(
                child: Text(
                  'Live Tracking',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.green[100],
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: Colors.green,
                        shape: BoxShape.circle,
                      ),
                    ),
                    SizedBox(width: 6),
                    Text(
                      'Live',
                      style: TextStyle(
                        color: Colors.green[700],
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 20),
          Container(
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.blue[50],
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: Colors.blue[600],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.directions_bus, color: Colors.white, size: 24),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${widget.trip.from} → ${widget.trip.to}',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      Text(
                        'Bus ${widget.trip.busNumber}',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.green[600],
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    _currentStatus,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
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

  Widget _buildLiveMap() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 20),
      height: 300,
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Stack(
        children: [
          // Map background
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Colors.blue[50]!, Colors.green[50]!],
              ),
            ),
          ),
          
          // Route line and stations
          CustomPaint(
            size: Size.infinite,
            painter: VerticalRoutePainter(_stations, _busProgress),
          ),
          
          // Bus position
          Positioned(
            left: 50 + (_busProgress * 200),
            top: 50 + (_busProgress * 150),
            child: Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red[600],
                borderRadius: BorderRadius.circular(25),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 8,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Icon(Icons.directions_bus, color: Colors.white, size: 20),
            ),
          ),
          
          // Station markers
          ..._buildVerticalStationMarkers(),
          
          // Map controls
          Positioned(
            top: 16,
            right: 16,
            child: Column(
              children: [
                Container(
                  padding: EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)],
                  ),
                  child: Icon(Icons.zoom_in, size: 20),
                ),
                SizedBox(height: 8),
                Container(
                  padding: EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)],
                  ),
                  child: Icon(Icons.my_location, size: 20),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressSection() {
    return Container(
      margin: EdgeInsets.all(20),
      padding: EdgeInsets.all(20),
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Journey Progress',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              Text(
                '${(_busProgress * 100).toInt()}%',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue[600],
                ),
              ),
            ],
          ),
          SizedBox(height: 16),
          LinearProgressIndicator(
            value: _busProgress,
            backgroundColor: Colors.grey[200],
            valueColor: AlwaysStoppedAnimation<Color>(Colors.blue[600]!),
            minHeight: 8,
          ),
          SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Next Stop',
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                  Text(
                    _nextStation,
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'ETA',
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                  Text(
                    '${_calculateETA()} min',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRouteTimeline() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 20),
      padding: EdgeInsets.all(20),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Route Timeline',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          SizedBox(height: 20),
          ...List.generate(_stations.length, (index) {
            final station = _stations[index];
            final isPassed = _busProgress >= (index / (_stations.length - 1));
            final isCurrent = _currentStationIndex == index;
            
            return _buildTimelineItem(station, isPassed, isCurrent, index == _stations.length - 1);
          }),
        ],
      ),
    );
  }

  Widget _buildTimelineItem(BusStation station, bool isPassed, bool isCurrent, bool isLast) {
    return Row(
      children: [
        Column(
          children: [
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                color: isPassed ? Colors.green[600] : Colors.grey[300],
                shape: BoxShape.circle,
                border: isCurrent ? Border.all(color: Colors.blue[600]!, width: 3) : null,
              ),
              child: isPassed
                  ? Icon(Icons.check, color: Colors.white, size: 12)
                  : null,
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 40,
                color: isPassed ? Colors.green[600] : Colors.grey[300],
              ),
          ],
        ),
        SizedBox(width: 16),
        Expanded(
          child: Container(
            padding: EdgeInsets.only(bottom: isLast ? 0 : 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      station.name,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: isCurrent ? FontWeight.bold : FontWeight.w500,
                        color: isCurrent ? Colors.blue[600] : Colors.black87,
                      ),
                    ),
                    if (station.isOrigin)
                      Text('Departure', style: TextStyle(fontSize: 12, color: Colors.grey[600]))
                    else if (station.isDestination)
                      Text('Arrival', style: TextStyle(fontSize: 12, color: Colors.grey[600]))
                    else
                      Text('Stop', style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                  ],
                ),
                Text(
                  '${station.estimatedTime.hour}:${station.estimatedTime.minute.toString().padLeft(2, '0')}',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  List<Widget> _buildVerticalStationMarkers() {
    return _stations.asMap().entries.map((entry) {
      int index = entry.key;
      BusStation station = entry.value;
      double progress = index / (_stations.length - 1);
      double x = 50 + (progress * 200);
      double y = 50 + (progress * 150);
      
      bool isPassed = _busProgress >= progress;
      
      return Positioned(
        left: x - 8,
        top: y - 8,
        child: Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: isPassed ? Colors.green[600] : Colors.blue[600],
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2),
          ),
        ),
      );
    }).toList();
  }

  int _calculateETA() {
    if (_busProgress >= 1.0) return 0;
    double remainingProgress = 1.0 - _busProgress;
    return (remainingProgress * 90).round(); // Assuming 90 min total journey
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

class VerticalRoutePainter extends CustomPainter {
  final List<BusStation> stations;
  final double progress;

  VerticalRoutePainter(this.stations, this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.blue[300]!
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke;

    final progressPaint = Paint()
      ..color = Colors.green[600]!
      ..strokeWidth = 6
      ..style = PaintingStyle.stroke;

    final path = Path();
    
    for (int i = 0; i < stations.length; i++) {
      double stationProgress = i / (stations.length - 1);
      double x = 50 + (stationProgress * 200);
      double y = 50 + (stationProgress * 150);
      
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    canvas.drawPath(path, paint);

    // Draw progress line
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