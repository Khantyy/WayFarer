# Email Setup for WayFarer

To receive OTP codes via email, follow these steps:

## 1. Gmail Account Setup

1. **Enable 2-Factor Authentication**
   - Go to [Google Account Security](https://myaccount.google.com/security)
   - Enable 2-Step Verification

2. **Generate App Password**
   - Go to [App Passwords](https://myaccount.google.com/apppasswords)
   - Select "Mail" as the app
   - Generate a 16-character app password

## 2. Update Configuration

Edit `lib/core/config/email_config.dart`:

```dart
class EmailConfig {
  static const String smtpHost = 'smtp.gmail.com';
  static const int smtpPort = 587;
  
  // Replace with your actual Gmail credentials
  static const String senderEmail = 'your.actual.email@gmail.com';
  static const String senderPassword = 'your-16-char-app-password';
  
  static const String senderName = 'WayFarer Support';
}
```

## 3. Test Email Functionality

1. Run the app
2. Try signing up with a real email address
3. Check your email for the OTP code

## Demo Mode

If email is not configured, OTP codes will be displayed in the console/debug output.

## Troubleshooting

- Ensure 2FA is enabled on your Gmail account
- Use App Password, not your regular Gmail password
- Check spam folder for emails
- Verify SMTP settings are correct