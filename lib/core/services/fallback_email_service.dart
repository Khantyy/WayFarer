import 'dart:math';

class FallbackEmailService {
  static String generateOTP() {
    final random = Random();
    return (100000 + random.nextInt(900000)).toString();
  }

  static Future<void> sendOTP(String toEmail, String otp) async {
    // Simulate email sending delay
    await Future.delayed(Duration(seconds: 1));
    
    // For development/demo purposes, just print to console
    print('=== EMAIL SENT ===');
    print('To: $toEmail');
    print('Subject: WayFarer - OTP Verification');
    print('Message: Your OTP code is: $otp');
    print('This code will expire in 10 minutes.');
    print('==================');
    
    // In a real app, you would integrate with a proper email service here
    // like SendGrid, AWS SES, or similar
  }

  static Future<void> sendPasswordResetOTP(String toEmail, String otp) async {
    // Simulate email sending delay
    await Future.delayed(Duration(seconds: 1));
    
    print('=== PASSWORD RESET EMAIL SENT ===');
    print('To: $toEmail');
    print('Subject: WayFarer - Password Reset');
    print('Message: Your password reset OTP code is: $otp');
    print('This code will expire in 10 minutes.');
    print('==================================');
  }
}