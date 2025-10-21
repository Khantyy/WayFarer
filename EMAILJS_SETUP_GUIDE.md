# EmailJS Setup Guide for WayFarer

## Quick Fix Summary
The app now has a fallback system - if EmailJS fails, the OTP will be displayed in the console/terminal. This ensures you can always test the OTP functionality.

## EmailJS Configuration Steps

### 1. Create EmailJS Account
- Go to https://www.emailjs.com/
- Sign up for a free account

### 2. Add Email Service
- In EmailJS dashboard, go to "Email Services"
- Click "Add New Service"
- Choose "Gmail" 
- Connect your Gmail account (kyantymah2000@gmail.com)

### 3. Create Email Template
- Go to "Email Templates"
- Click "Create New Template"
- Use this template:

**Subject:** {{app_name}} - OTP Verification

**Body:**
```
Hello,

{{message}}

Your OTP Code: {{otp_code}}

This code will expire in 10 minutes.

Best regards,
{{app_name}} Team
```

### 4. Get Your Credentials
- Service ID: Found in "Email Services" section
- Template ID: Found in "Email Templates" section  
- Public Key: Found in "Account" > "General" section

### 5. Update Configuration
Replace the values in `lib/core/config/email_config.dart`:

```dart
static const String emailJSServiceId = 'your_service_id';
static const String emailJSTemplateId = 'your_template_id';
static const String emailJSPublicKey = 'your_public_key';
```

## Template Variables Required
Your EmailJS template MUST include these variables:
- `{{to_email}}` - recipient email
- `{{otp_code}}` - the OTP code
- `{{app_name}}` - application name (WayFarer)
- `{{message}}` - email message content

## Testing
1. Run the app
2. Go to "Test EmailJS" screen
3. Enter an email address
4. Click "Send OTP via EmailJS"
5. If EmailJS works: Check your email
6. If EmailJS fails: Check the console/terminal for the OTP
7. Enter the OTP and click "Verify OTP"

## Troubleshooting
- **400 Error**: Usually means template variables don't match
- **401 Error**: Invalid public key or service ID
- **OTP in console only**: EmailJS configuration issue, but app still works

The app will always work because of the fallback system!