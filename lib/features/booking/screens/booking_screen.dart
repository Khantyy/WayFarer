// In BookingScreen build method
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wayfarer/core/providers/auth_provider.dart';

Widget build(BuildContext context) {
  final authProvider = Provider.of<AuthProvider>(context);
  final user = authProvider.currentUser;

  if (user == null) {
    return Scaffold(
      body: Center(
        child: Text('Please login to continue'),
      ),
    );
  }

  if (!user.isVerified) {
    return Scaffold(
      body: Center(
        child: Text('Please verify your email to continue'),
      ),
    );
  }

  // Rest of the booking screen implementation
  return Scaffold(
    // ... existing implementation
  );
}