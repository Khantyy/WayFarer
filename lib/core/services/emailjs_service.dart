import 'package:emailjs/emailjs.dart' as emailjs;
import 'dart:math';
import '../config/email_config.dart';

class EmailJSService {
  static const String _serviceId = EmailConfig.emailJSServiceId;
  static const String _templateId = EmailConfig.emailJSTemplateId;
  static const String _publicKey = EmailConfig.emailJSPublicKey;

  static Future<void> sendOTP(String toEmail, String otp) async {
    try {
      final response = await emailjs.send(
        _serviceId,
        _templateId,
        {
          'to_email': toEmail,
          'otp_code': otp,
          'app_name': 'WayFarer',
          'message': 'Your verification code is: $otp',
        },
        emailjs.Options(
          publicKey: _publicKey,
        ),
      );
      print('OTP sent successfully to $toEmail: $response');
    } catch (e) {
      print('Failed to send OTP via EmailJS: $e');
      print('=== DEMO MODE: OTP for $toEmail is: $otp ===');
      rethrow;
    }
  }

  static String generateOTP() {
    final random = Random();
    return (100000 + random.nextInt(900000)).toString();
  }

  static Future<void> sendPasswordResetOTP(String toEmail, String otp) async {
    try {
      final response = await emailjs.send(
        _serviceId,
        _templateId,
        {
          'to_email': toEmail,
          'otp_code': otp,
          'app_name': 'WayFarer',
          'message': 'Your password reset code is: $otp',
        },
        emailjs.Options(
          publicKey: _publicKey,
        ),
      );
      print('Password reset OTP sent successfully to $toEmail: $response');
    } catch (e) {
      print('Failed to send password reset OTP via EmailJS: $e');
      print('=== DEMO MODE: Password Reset OTP for $toEmail is: $otp ===');
      rethrow;
    }
  }
}