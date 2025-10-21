import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorage {
  final FlutterSecureStorage _storage;

  SecureStorage() : _storage = FlutterSecureStorage();

  // Auth Token
  Future<void> saveAuthToken(String token) async {
    await _storage.write(key: 'auth_token', value: token);
  }

  Future<String?> getAuthToken() async {
    return await _storage.read(key: 'auth_token');
  }

  Future<void> deleteAuthToken() async {
    await _storage.delete(key: 'auth_token');
  }

  // User ID
  Future<void> saveUserId(String userId) async {
    await _storage.write(key: 'user_id', value: userId);
  }

  Future<String?> getUserId() async {
    return await _storage.read(key: 'user_id');
  }

  Future<void> deleteUserId() async {
    await _storage.delete(key: 'user_id');
  }

  // OTP Storage
  Future<void> saveOTP(String email, String otp) async {
    await _storage.write(key: 'otp_$email', value: otp);
    // Set expiration time (10 minutes)
    final expirationTime = DateTime.now()
        .add(Duration(minutes: 10))
        .millisecondsSinceEpoch
        .toString();
    await _storage.write(key: 'otp_expiration_$email', value: expirationTime);
  }

  Future<String?> getOTP(String email) async {
    final expirationTime = await _storage.read(key: 'otp_expiration_$email');
    if (expirationTime == null) return null;

    final expired = int.parse(expirationTime) < DateTime.now().millisecondsSinceEpoch;
    if (expired) {
      await deleteOTP(email);
      return null;
    }

    return await _storage.read(key: 'otp_$email');
  }

  Future<void> deleteOTP(String email) async {
    await _storage.delete(key: 'otp_$email');
    await _storage.delete(key: 'otp_expiration_$email');
  }

  Future<void> clearOTP(String email) async {
    await deleteOTP(email);
  }

  // Clear all data
  Future<void> clearAll() async {
    await _storage.deleteAll();
  }
}