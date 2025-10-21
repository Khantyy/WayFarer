import 'package:flutter/material.dart';
import '../../../core/theme/app_theme_new.dart';

class SimpleBusTrackingScreen extends StatefulWidget {
  @override
  _SimpleBusTrackingScreenState createState() => _SimpleBusTrackingScreenState();
}

class _SimpleBusTrackingScreenState extends State<SimpleBusTrackingScreen> {
  final List<Map<String, dynamic>> _buses = [
    {
      'id': 'WF001',
      'route': 'Monrovia → Buchanan',
      'status': 'On Route',
      'progress': 0.6,
      'eta': '45 min',
      'currentStop': 'Kakata Junction',
    },
    {
      'id': 'WF002', 
      'route': 'Gbarnga → Kakata',
      'status': 'Boarding',
      'progress': 0.0,
      'eta': '2 hr 15 min',
      'currentStop': 'Gbarnga Terminal',
    },
    {
      'id': 'WF003',
      'route': 'Voinjama → Kolahun', 
      'status': 'Completed',
      'progress': 1.0,
      'eta': 'Arrived',
      'currentStop': 'Kolahun Station',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: AppTheme.primaryGradient,
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Container(
                padding: EdgeInsets.all(24),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: Icon(Icons.arrow_back, color: Colors.white),
                    ),
                    SizedBox(width: 16),
                    Text(
                      'Track Your Bus',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              
              // Content
              Expanded(
                child: Container(
                  margin: EdgeInsets.only(top: 20),
                  decoration: BoxDecoration(
                    color: AppTheme.backgroundLight,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(32),
                      topRight: Radius.circular(32),
                    ),
                  ),
                  child: ListView.builder(
                    padding: EdgeInsets.all(24),
                    itemCount: _buses.length,
                    itemBuilder: (context, index) {
                      return _buildBusCard(_buses[index]);
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBusCard(Map<String, dynamic> bus) {
    Color statusColor;
    IconData statusIcon;
    
    switch (bus['status']) {
      case 'On Route':
        statusColor = AppTheme.accentGreen;
        statusIcon = Icons.directions_bus;
        break;
      case 'Boarding':
        statusColor = AppTheme.accentYellow;
        statusIcon = Icons.people;
        break;
      case 'Completed':
        statusColor = AppTheme.success;
        statusIcon = Icons.check_circle;
        break;
      default:
        statusColor = AppTheme.textMedium;
        statusIcon = Icons.help;
    }

    return Container(
      margin: EdgeInsets.only(bottom: 16),
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.cardWhite,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.surfaceColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(statusIcon, size: 16, color: statusColor),
                    SizedBox(width: 4),
                    Text(
                      bus['id'],
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: statusColor,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                bus['status'],
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: statusColor,
                ),
              ),
            ],
          ),
          
          SizedBox(height: 16),
          
          // Route
          Text(
            bus['route'],
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppTheme.textDark,
            ),
          ),
          
          SizedBox(height: 8),
          
          // Current Stop
          Row(
            children: [
              Icon(Icons.location_on, size: 16, color: AppTheme.accentOrange),
              SizedBox(width: 8),
              Text(
                'Current: ${bus['currentStop']}',
                style: TextStyle(
                  fontSize: 14,
                  color: AppTheme.textMedium,
                ),
              ),
            ],
          ),
          
          SizedBox(height: 16),
          
          // Progress Bar
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Progress',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppTheme.textMedium,
                    ),
                  ),
                  Text(
                    'ETA: ${bus['eta']}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.primaryBlue,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 8),
              LinearProgressIndicator(
                value: bus['progress'],
                backgroundColor: AppTheme.surfaceColor,
                valueColor: AlwaysStoppedAnimation<Color>(statusColor),
                minHeight: 6,
              ),
              SizedBox(height: 8),
              Text(
                '${(bus['progress'] * 100).toInt()}% Complete',
                style: TextStyle(
                  fontSize: 12,
                  color: AppTheme.textLight,
                ),
              ),
            ],
          ),
          
          SizedBox(height: 16),
          
          // Action Buttons
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Calling driver...')),
                    );
                  },
                  icon: Icon(Icons.phone, size: 16),
                  label: Text('Call Driver'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.primaryBlue,
                    side: BorderSide(color: AppTheme.primaryBlue),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Opening live map...')),
                    );
                  },
                  icon: Icon(Icons.map, size: 16),
                  label: Text('Live Map'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryBlue,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}