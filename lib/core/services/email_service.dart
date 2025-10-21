import 'package:mailer/mailer.dart';
import 'package:mailer/smtp_server.dart';

class EmailService {
  final String _smtpHost;
  final int _smtpPort;
  final String _username;
  final String _password;

  EmailService({
    required String smtpHost,
    required int smtpPort,
    required String username,
    required String password,
  })  : _smtpHost = smtpHost,
        _smtpPort = smtpPort,
        _username = username,
        _password = password;

  Future<void> sendOTP(String toEmail, String otp) async {
    try {
      final smtpServer = SmtpServer(
        _smtpHost,
        port: _smtpPort,
        username: _username,
        password: _password,
        allowInsecure: false,
        ssl: false,
      );
      
      final message = Message()
        ..from = Address(_username, 'WayFarer')
        ..recipients.add(toEmail)
        ..subject = 'WayFarer - Email Verification Code'
        ..html = '''
          <div style="font-family: Arial, sans-serif; max-width: 600px; margin: 0 auto;">
            <h2 style="color: #1976d2;">Email Verification</h2>
            <p>Hello,</p>
            <p>Your verification code for WayFarer is:</p>
            <div style="background: #f5f5f5; padding: 20px; text-align: center; margin: 20px 0;">
              <h1 style="color: #1976d2; font-size: 32px; margin: 0; letter-spacing: 5px;">$otp</h1>
            </div>
            <p>This code will expire in 10 minutes.</p>
            <p>If you didn't request this verification, please ignore this email.</p>
            <hr>
            <p style="color: #666; font-size: 12px;">WayFarer Bus Booking System</p>
          </div>
        ''';

      await send(message, smtpServer);
      print('OTP sent successfully to $toEmail');
    } catch (e) {
      print('Failed to send OTP: $e');
      // For demo purposes, show OTP in console
      print('=== DEMO MODE: OTP for $toEmail is: $otp ===');
    }
  }

  Future<void> sendPasswordResetOTP(String toEmail, String otp) async {
    try {
      final smtpServer = SmtpServer(
        _smtpHost,
        port: _smtpPort,
        username: _username,
        password: _password,
        allowInsecure: false,
        ssl: false,
      );
      
      final message = Message()
        ..from = Address(_username, 'WayFarer')
        ..recipients.add(toEmail)
        ..subject = 'WayFarer - Password Reset Code'
        ..html = '''
          <div style="font-family: Arial, sans-serif; max-width: 600px; margin: 0 auto;">
            <h2 style="color: #d32f2f;">Password Reset Request</h2>
            <p>Hello,</p>
            <p>You requested to reset your password. Your reset code is:</p>
            <div style="background: #f5f5f5; padding: 20px; text-align: center; margin: 20px 0;">
              <h1 style="color: #d32f2f; font-size: 32px; margin: 0; letter-spacing: 5px;">$otp</h1>
            </div>
            <p>This code will expire in 10 minutes.</p>
            <p>If you didn't request this password reset, please ignore this email.</p>
            <hr>
            <p style="color: #666; font-size: 12px;">WayFarer Bus Booking System</p>
          </div>
        ''';

      await send(message, smtpServer);
      print('Password reset OTP sent successfully to $toEmail');
    } catch (e) {
      print('Failed to send password reset OTP: $e');
      // For demo purposes, show OTP in console
      print('=== DEMO MODE: Password Reset OTP for $toEmail is: $otp ===');
    }
  }

  Future<void> sendBookingConfirmation(
    String toEmail,
    String bookingId,
    String tripDetails,
    List<String> seatNumbers,
    double totalFare,
  ) async {
    final smtpServer = SmtpServer(
      _smtpHost,
      port: _smtpPort,
      username: _username,
      password: _password,
      allowInsecure: false,
      ssl: false,
    );

    final message = Message()
      ..from = Address(_username)
      ..recipients.add(toEmail)
      ..subject = 'WayFarer - Booking Confirmation #$bookingId'
      ..html = '''
        <h1>Booking Confirmation</h1>
        <p>Your booking has been confirmed!</p>
        <h2>Booking Details:</h2>
        <p>Booking ID: <strong>$bookingId</strong></p>
        <p>Trip Details: $tripDetails</p>
        <p>Seat Numbers: ${seatNumbers.join(', ')}</p>
        <p>Total Fare: \$$totalFare</p>
        <p>Thank you for choosing WayFarer!</p>
      ''';

    try {
      await send(message, smtpServer);
    } catch (e) {
      throw Exception('Failed to send booking confirmation: ${e.toString()}');
    }
  }
}