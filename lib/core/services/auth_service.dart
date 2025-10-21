import 'package:hive/hive.dart';
import '../utils/secure_storage.dart';
import '../../data/models/user_model.dart';
import 'email_service.dart';
import 'dart:math';
import 'package:crypto/crypto.dart';
import 'dart:convert';

class AuthService {
  final EmailService _emailService;
  final Box<UserModel> _userBox;
  final SecureStorage _secureStorage;

  AuthService({
    required EmailService emailService,
    required Box<UserModel> userBox,
    required SecureStorage secureStorage,
  })  : _emailService = emailService,
        _userBox = userBox,
        _secureStorage = secureStorage;

  Future<String> signUp({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
  }) async {
    // Check if user already exists
    if (_userBox.values.any((user) => user.email == email)) {
      throw Exception('User already exists');
    }

    // Generate user ID
    final userId = 'USR${DateTime.now().millisecondsSinceEpoch}';
    
    // Hash password
    final hashedPassword = _hashPassword(password);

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
    await _userBox.put(userId, user);

    // Generate and send OTP
    final otp = _generateOTP();
    await _secureStorage.saveOTP(email, otp);
    await _emailService.sendOTP(email, otp);

    return userId;
  }

  Future<String> login({
    required String email,
    required String password,
  }) async {
    // Find user
    final user = _userBox.values.firstWhere(
      (user) => user.email == email,
      orElse: () => throw Exception('User not found'),
    );

    // Verify password
    if (user.passwordHash != _hashPassword(password)) {
      throw Exception('Invalid password');
    }

    // Check if email is verified
    if (!user.isVerified) {
      throw Exception('Email not verified');
    }

    // Generate and store auth token
    final token = _generateAuthToken();
    await _secureStorage.saveAuthToken(token);
    await _secureStorage.saveUserId(user.id);

    return token;
  }

  Future<void> verifyEmail({
    required String email,
    required String otp,
  }) async {
    // Get stored OTP
    final storedOTP = await _secureStorage.getOTP(email);
    if (storedOTP != otp) {
      throw Exception('Invalid OTP');
    }

    // Find and update user
    final user = _userBox.values.firstWhere(
      (user) => user.email == email,
      orElse: () => throw Exception('User not found'),
    );

    final updatedUser = UserModel(
      id: user.id,
      email: user.email,
      firstName: user.firstName,
      lastName: user.lastName,
      passwordHash: user.passwordHash,
      isVerified: true,
      isAdmin: user.isAdmin,
    );

    await _userBox.put(user.id, updatedUser);
    await _secureStorage.deleteOTP(email);
  }

  Future<void> forgotPassword(String email) async {
    // Verify user exists
    _userBox.values.firstWhere(
      (user) => user.email == email,
      orElse: () => throw Exception('User not found'),
    );

    // Generate and send OTP
    final otp = _generateOTP();
    await _secureStorage.saveOTP(email, otp);
    await _emailService.sendPasswordResetOTP(email, otp);
  }

  Future<void> resetPassword({
    required String email,
    required String otp,
    required String newPassword,
  }) async {
    // Verify OTP
    final storedOTP = await _secureStorage.getOTP(email);
    if (storedOTP != otp) {
      throw Exception('Invalid OTP');
    }

    // Find and update user
    final user = _userBox.values.firstWhere(
      (user) => user.email == email,
      orElse: () => throw Exception('User not found'),
    );

    final updatedUser = UserModel(
      id: user.id,
      email: user.email,
      firstName: user.firstName,
      lastName: user.lastName,
      passwordHash: _hashPassword(newPassword),
      isVerified: user.isVerified,
      isAdmin: user.isAdmin,
    );

    await _userBox.put(user.id, updatedUser);
    await _secureStorage.deleteOTP(email);
  }

  Future<void> logout() async {
    await _secureStorage.deleteAuthToken();
    await _secureStorage.deleteUserId();
  }

  String _generateOTP() {
    final random = Random();
    return List.generate(6, (_) => random.nextInt(10)).join();
  }

  String _hashPassword(String password) {
    final bytes = utf8.encode(password);
    return sha256.convert(bytes).toString();
  }

  String hashPassword(String password) {
    return _hashPassword(password);
  }

  String _generateAuthToken() {
    final random = Random();
    final bytes = List<int>.generate(32, (_) => random.nextInt(256));
    return base64Url.encode(bytes);
  }
}