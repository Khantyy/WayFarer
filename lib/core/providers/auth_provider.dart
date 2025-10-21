import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import '../services/auth_service.dart';
import '../services/email_service.dart';
import '../services/emailjs_service.dart';
import '../utils/secure_storage.dart';
import '../config/email_config.dart';
import '../../data/models/user_model.dart';

class AuthProvider with ChangeNotifier {
  late final AuthService _authService;
  late final SecureStorage _secureStorage;

  UserModel? _currentUser;
  bool _isLoading = false;
  String? _error;

  AuthProvider() {
    _secureStorage = SecureStorage();
    _initializeAuthService();
  }

  void _initializeAuthService() {
    // Initialize Hive boxes if not already done
    final userBox = Hive.box<UserModel>('users');
    final emailService = EmailService(
      smtpHost: EmailConfig.smtpHost,
      smtpPort: EmailConfig.smtpPort,
      username: EmailConfig.senderEmail,
      password: EmailConfig.senderPassword,
    );
    
    _authService = AuthService(
      emailService: emailService,
      userBox: userBox,
      secureStorage: _secureStorage,
    );
    
    _initializeAuth();
  }

  // EmailJS OTP methods with fallback
  Future<void> sendOTPViaEmailJS(String email) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final otp = EmailJSService.generateOTP();
      
      try {
        await EmailJSService.sendOTP(email, otp);
        print('OTP sent successfully via EmailJS to $email');
      } catch (e) {
        print('EmailJS failed: $e');
        print('=== TERMINAL OTP for $email: $otp ===');
      }
      
      // Store OTP for verification
      await _secureStorage.saveOTP(email, otp);
    } catch (e) {
      _error = e.toString();
      throw e;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> sendPasswordResetOTPViaEmailJS(String email) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final otp = EmailJSService.generateOTP();
      
      try {
        await EmailJSService.sendPasswordResetOTP(email, otp);
        print('Password reset OTP sent successfully via EmailJS to $email');
      } catch (e) {
        print('EmailJS failed: $e');
        print('=== TERMINAL PASSWORD RESET OTP for $email: $otp ===');
      }
      
      await _secureStorage.saveOTP(email, otp);
    } catch (e) {
      _error = e.toString();
      throw e;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _initializeAuth() async {
    final token = await _secureStorage.getAuthToken();
    if (token != null) {
      final userId = await _secureStorage.getUserId();
      if (userId != null) {
        final userBox = Hive.box<UserModel>('users');
        _currentUser = userBox.get(userId);
        notifyListeners();
      }
    }
  }

  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _currentUser != null;
  bool get isAdmin => _currentUser?.isAdmin ?? false;



  Future<void> signUp({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Create user account first
      final userBox = Hive.box<UserModel>('users');
      
      // Check if user already exists
      if (userBox.values.any((user) => user.email == email)) {
        throw Exception('User already exists');
      }

      // Generate user ID and hash password
      final userId = 'USR${DateTime.now().millisecondsSinceEpoch}';
      final hashedPassword = _authService.hashPassword(password);

      // Create new user
      final user = UserModel(
        id: userId,
        email: email,
        firstName: firstName,
        lastName: lastName,
        passwordHash: hashedPassword,
        isVerified: false,
        isAdmin: false,
      );

      // Save user
      await userBox.put(userId, user);
      
      // Send OTP via EmailJS
      await sendOTPViaEmailJS(email);
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      throw e;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> login({
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final token = await _authService.login(
        email: email,
        password: password,
      );
      await _secureStorage.saveAuthToken(token);
      await _initializeAuth();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      throw e;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();

    try {
      await _authService.logout();
      _currentUser = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> verifyEmail({
    required String email,
    required String otp,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _authService.verifyEmail(
        email: email,
        otp: otp,
      );
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      throw e;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> forgotPassword(String email) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _authService.forgotPassword(email);
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      throw e;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> resetPassword({
    required String email,
    required String otp,
    required String newPassword,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _authService.resetPassword(
        email: email,
        otp: otp,
        newPassword: newPassword,
      );
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      throw e;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // OTP Verification method
  Future<bool> verifyOTP(String email, String enteredOTP) async {
    try {
      final storedOTP = await _secureStorage.getOTP(email);
      if (storedOTP != null && storedOTP == enteredOTP) {
        // Clear the OTP after successful verification
        await _secureStorage.clearOTP(email);
        return true;
      }
      return false;
    } catch (e) {
      print('Error verifying OTP: $e');
      return false;
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}