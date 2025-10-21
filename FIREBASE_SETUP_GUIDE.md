# Firebase Email OTP Setup Guide

## 1. Firebase Project Setup

### Create Firebase Project
1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Click "Create a project"
3. Enter project name: `wayfarer-bus-booking`
4. Enable Google Analytics (optional)
5. Create project

### Enable Authentication
1. In Firebase Console → Authentication
2. Click "Get started"
3. Go to "Sign-in method" tab
4. Enable "Email/Password" provider
5. Save changes

### Enable Firestore
1. In Firebase Console → Firestore Database
2. Click "Create database"
3. Choose "Start in test mode"
4. Select location closest to users
5. Done

## 2. Flutter App Configuration

### Add Firebase to Flutter
1. Install Firebase CLI: `npm install -g firebase-tools`
2. Login: `firebase login`
3. Install FlutterFire CLI: `dart pub global activate flutterfire_cli`
4. Configure: `flutterfire configure`
5. Select your project
6. Choose platforms (web, android, ios)

### Update Firebase Config
Replace values in `lib/core/config/firebase_config.dart`:
```dart
static const FirebaseOptions web = FirebaseOptions(
  apiKey: 'your-web-api-key',
  appId: '1:123456789:web:abcdef123456',
  messagingSenderId: '123456789',
  projectId: 'wayfarer-bus-booking',
  authDomain: 'wayfarer-bus-booking.firebaseapp.com',
  storageBucket: 'wayfarer-bus-booking.appspot.com',
);
```

## 3. Email Template Customization

### Custom Email Templates (Optional)
1. Firebase Console → Authentication → Templates
2. Customize "Email address verification" template
3. Add your branding and styling
4. Save changes

### Template Variables Available:
- `%LINK%` - Verification link
- `%EMAIL%` - User's email
- `%APP_NAME%` - Your app name

## 4. Security Rules

### Firestore Security Rules
```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Users can read/write their own data
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
    
    // Temp users for verification
    match /temp_users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
  }
}
```

## 5. Testing the System

### Test Email Verification
1. Run the app: `flutter run`
2. Navigate to Firebase signup: `/firebase-signup`
3. Fill in user details
4. Click "Send Verification Email"
5. Check email inbox for verification link
6. Click the link to verify
7. App will auto-detect verification and complete registration

### Test Flow:
1. **Signup** → Sends verification email
2. **Email Verification** → User clicks link in email
3. **Auto-Detection** → App detects verification every 3 seconds
4. **Complete Registration** → Updates password and saves user data
5. **Redirect** → Takes user to home screen

## 6. Production Considerations

### Email Delivery
- Configure custom SMTP (optional)
- Set up domain verification
- Monitor email delivery rates

### Security
- Enable App Check for production
- Set up proper Firestore security rules
- Implement rate limiting

### Monitoring
- Enable Firebase Analytics
- Set up Crashlytics
- Monitor authentication metrics

## 7. Troubleshooting

### Common Issues:
1. **Email not received**: Check spam folder, verify email provider settings
2. **Verification not detected**: Ensure user clicks the exact link in email
3. **Firebase config errors**: Double-check all API keys and project IDs
4. **Platform issues**: Ensure Firebase is configured for your target platform

### Debug Mode:
- Check Firebase Console → Authentication → Users
- Monitor Firestore → temp_users collection
- Use Flutter debug console for error messages

## 8. Alternative: Custom Email Service

If you need more control over email templates, you can integrate with:
- SendGrid
- AWS SES
- Mailgun
- Custom SMTP server

The Firebase system provides a complete, production-ready email OTP verification with minimal setup!