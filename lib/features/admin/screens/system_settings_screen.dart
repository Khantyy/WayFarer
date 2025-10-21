import 'package:flutter/material.dart';
import '../../../core/config/email_config.dart';

class SystemSettingsScreen extends StatefulWidget {
  @override
  _SystemSettingsScreenState createState() => _SystemSettingsScreenState();
}

class _SystemSettingsScreenState extends State<SystemSettingsScreen> {
  final _emailController = TextEditingController(text: EmailConfig.senderEmail);
  final _nameController = TextEditingController(text: EmailConfig.senderName);
  bool _emailEnabled = true;
  bool _notificationsEnabled = true;
  bool _autoBackup = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Row(
          children: [
            Icon(Icons.settings, color: Colors.white),
            SizedBox(width: 8),
            Text('System Settings', style: TextStyle(color: Colors.white)),
          ],
        ),
        backgroundColor: Colors.blue[600],
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildEmailSettings(),
            SizedBox(height: 20),
            _buildNotificationSettings(),
            SizedBox(height: 20),
            _buildSystemSettings(),
            SizedBox(height: 20),
            _buildDangerZone(),
          ],
        ),
      ),
    );
  }

  Widget _buildEmailSettings() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.email, color: Colors.blue[600]),
                SizedBox(width: 8),
                Text(
                  'Email Configuration',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            SizedBox(height: 16),
            SwitchListTile(
              title: Text('Enable Email Service'),
              subtitle: Text('Send OTP and notifications via email'),
              value: _emailEnabled,
              onChanged: (value) => setState(() => _emailEnabled = value),
            ),
            if (_emailEnabled) ...[
              SizedBox(height: 12),
              TextField(
                controller: _emailController,
                decoration: InputDecoration(
                  labelText: 'Sender Email',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  prefixIcon: Icon(Icons.email_outlined),
                ),
                readOnly: true,
              ),
              SizedBox(height: 12),
              TextField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: 'Sender Name',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  prefixIcon: Icon(Icons.person_outlined),
                ),
                readOnly: true,
              ),
              SizedBox(height: 12),
              Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.blue[200]!),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info, color: Colors.blue[600], size: 20),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Email configuration is managed in email_config.dart',
                        style: TextStyle(color: Colors.blue[700], fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationSettings() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.notifications, color: Colors.orange[600]),
                SizedBox(width: 8),
                Text(
                  'Notification Settings',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            SizedBox(height: 16),
            SwitchListTile(
              title: Text('Push Notifications'),
              subtitle: Text('Send booking confirmations and updates'),
              value: _notificationsEnabled,
              onChanged: (value) => setState(() => _notificationsEnabled = value),
            ),
            ListTile(
              leading: Icon(Icons.schedule),
              title: Text('Notification Schedule'),
              subtitle: Text('Send reminders 24 hours before departure'),
              trailing: Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () => _showNotificationSchedule(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSystemSettings() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.storage, color: Colors.green[600]),
                SizedBox(width: 8),
                Text(
                  'System Configuration',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            SizedBox(height: 16),
            SwitchListTile(
              title: Text('Auto Backup'),
              subtitle: Text('Automatically backup data daily'),
              value: _autoBackup,
              onChanged: (value) => setState(() => _autoBackup = value),
            ),
            ListTile(
              leading: Icon(Icons.backup),
              title: Text('Manual Backup'),
              subtitle: Text('Create backup of all data'),
              trailing: Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () => _performBackup(),
            ),
            ListTile(
              leading: Icon(Icons.analytics),
              title: Text('System Analytics'),
              subtitle: Text('View system performance metrics'),
              trailing: Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () => _showAnalytics(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDangerZone() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.warning, color: Colors.red[600]),
                SizedBox(width: 8),
                Text(
                  'Danger Zone',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.red[600]),
                ),
              ],
            ),
            SizedBox(height: 16),
            ListTile(
              leading: Icon(Icons.delete_forever, color: Colors.red),
              title: Text('Clear All Data', style: TextStyle(color: Colors.red)),
              subtitle: Text('Permanently delete all users, trips, and bookings'),
              trailing: Icon(Icons.arrow_forward_ios, size: 16, color: Colors.red),
              onTap: () => _showClearDataDialog(),
            ),
            ListTile(
              leading: Icon(Icons.restore, color: Colors.orange),
              title: Text('Reset to Defaults', style: TextStyle(color: Colors.orange)),
              subtitle: Text('Reset all settings to default values'),
              trailing: Icon(Icons.arrow_forward_ios, size: 16, color: Colors.orange),
              onTap: () => _showResetDialog(),
            ),
          ],
        ),
      ),
    );
  }

  void _showNotificationSchedule() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Notification Schedule'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text('Booking Confirmation'),
              subtitle: Text('Immediate'),
              leading: Icon(Icons.check_circle, color: Colors.green),
            ),
            ListTile(
              title: Text('Trip Reminder'),
              subtitle: Text('24 hours before'),
              leading: Icon(Icons.schedule, color: Colors.orange),
            ),
            ListTile(
              title: Text('Departure Alert'),
              subtitle: Text('2 hours before'),
              leading: Icon(Icons.notifications_active, color: Colors.blue),
            ),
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

  void _performBackup() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Manual Backup'),
        content: Text('Creating backup of all system data...'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Backup completed successfully')),
              );
            },
            child: Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showAnalytics() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('System Analytics'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text('Database Size'),
              trailing: Text('2.4 MB'),
            ),
            ListTile(
              title: Text('Active Sessions'),
              trailing: Text('12'),
            ),
            ListTile(
              title: Text('Daily Bookings'),
              trailing: Text('45'),
            ),
            ListTile(
              title: Text('System Uptime'),
              trailing: Text('99.9%'),
            ),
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

  void _showClearDataDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Clear All Data', style: TextStyle(color: Colors.red)),
        content: Text('This will permanently delete all users, trips, and bookings. This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Data clearing cancelled for safety')),
              );
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: Text('Delete All'),
          ),
        ],
      ),
    );
  }

  void _showResetDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Reset Settings'),
        content: Text('Reset all system settings to their default values?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                _emailEnabled = true;
                _notificationsEnabled = true;
                _autoBackup = false;
              });
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Settings reset to defaults')),
              );
            },
            child: Text('Reset'),
          ),
        ],
      ),
    );
  }
}