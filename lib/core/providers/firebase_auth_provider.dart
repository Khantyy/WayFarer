import 'package:flutter/material.dart';

// Firebase Auth Provider disabled - using local auth instead
class FirebaseAuthProvider with ChangeNotifier {
  bool get isAuthenticated => false;
  
  void signOut() {
    // Placeholder
  }
}