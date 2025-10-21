import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class EmailJSSetupScreen extends StatelessWidget {
  const EmailJSSetupScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundGrey,
      appBar: AppBar(
        title: Text('EmailJS Setup'),
        backgroundColor: AppTheme.cardWhite,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Card(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.email_outlined,
                  size: 48,
                  color: AppTheme.primaryBlue,
                ),
                SizedBox(height: 16),
                Text(
                  'EmailJS Configuration',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textDark,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Follow these steps to set up EmailJS for OTP functionality:',
                  style: TextStyle(
                    fontSize: 16,
                    color: AppTheme.textGrey,
                  ),
                ),
                SizedBox(height: 24),
                
                _buildStep(
                  '1',
                  'Create EmailJS Account',
                  'Go to https://www.emailjs.com/ and create a free account',
                ),
                
                _buildStep(
                  '2',
                  'Add Email Service',
                  'Connect your Gmail account as an email service in EmailJS dashboard',
                ),
                
                _buildStep(
                  '3',
                  'Create Email Template',
                  'Create a template with these variables:\n• {{to_email}} - Recipient email\n• {{otp_code}} - The OTP code\n• {{app_name}} - App name (WayFarer)\n• {{message}} - OTP message',
                ),
                
                _buildStep(
                  '4',
                  'Get Credentials',
                  'Copy your Service ID, Template ID, and Public Key from EmailJS dashboard',
                ),
                
                _buildStep(
                  '5',
                  'Update Configuration',
                  'Replace the placeholder values in lib/core/config/email_config.dart:\n• emailJSServiceId\n• emailJSTemplateId\n• emailJSPublicKey',
                ),
                
                SizedBox(height: 24),
                Container(
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.lightBlue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppTheme.lightBlue.withOpacity(0.3)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.info_outline, color: AppTheme.primaryBlue),
                          SizedBox(width: 8),
                          Text(
                            'Template Example',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: AppTheme.primaryBlue,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Subject: {{app_name}} - Verification Code\n\nHello,\n\nYour verification code is: {{otp_code}}\n\n{{message}}\n\nThis code expires in 10 minutes.\n\nBest regards,\n{{app_name}} Team',
                        style: TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 12,
                          color: AppTheme.textDark,
                        ),
                      ),
                    ],
                  ),
                ),
                
                SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text('Got it!'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStep(String number, String title, String description) {
    return Container(
      margin: EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: AppTheme.primaryBlue,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Center(
              child: Text(
                number,
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textDark,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 14,
                    color: AppTheme.textGrey,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}