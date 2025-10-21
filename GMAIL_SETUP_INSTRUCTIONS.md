# Gmail Setup Instructions for khyy.mah@gmail.com

## Step 1: Enable 2-Factor Authentication
1. Go to https://myaccount.google.com/security
2. Click "2-Step Verification" under "Signing in to Google"
3. Follow the setup process if not already enabled

## Step 2: Generate App Password
1. Go to https://myaccount.google.com/apppasswords
2. Select "Mail" from the dropdown
3. Click "Generate"
4. Copy the 16-character password (format: xxxx xxxx xxxx xxxx)

## Step 3: Update Email Config
1. Open `lib/core/config/email_config.dart`
2. Replace `YOUR_APP_PASSWORD_HERE` with your actual app password
3. Example:
```dart
static const String senderPassword = 'abcd efgh ijkl mnop';
```

## Step 4: Test Email Functionality
1. Run the app
2. Try signing up with any email address
3. Check if OTP is sent to the email

## Important Notes
- Use the App Password, NOT your regular Gmail password
- Keep the App Password secure and don't share it
- The password should be 16 characters with spaces
- Remove spaces when entering in the config file

## Current Configuration
- Email: khyy.mah02@gmail.com
- Password: [TO BE UPDATED]
- SMTP: smtp.gmail.com:587