import 'package:hive/hive.dart';
import '../../data/models/user_model.dart';

class UserService {
  final Box<UserModel> _userBox;

  UserService({required Box<UserModel> userBox}) : _userBox = userBox;

  Future<void> updateUser({
    required String userId,
    String? firstName,
    String? lastName,
    String? email,
  }) async {
    final user = _userBox.get(userId);
    if (user == null) {
      throw Exception('User not found');
    }

    final updatedUser = UserModel(
      id: user.id,
      email: email ?? user.email,
      firstName: firstName ?? user.firstName,
      lastName: lastName ?? user.lastName,
      passwordHash: user.passwordHash,
      isVerified: user.isVerified,
      isAdmin: user.isAdmin,
    );

    await _userBox.put(userId, updatedUser);
  }

  Future<void> toggleUserStatus(String userId) async {
    final user = _userBox.get(userId);
    if (user == null) {
      throw Exception('User not found');
    }

    final updatedUser = UserModel(
      id: user.id,
      email: user.email,
      firstName: user.firstName,
      lastName: user.lastName,
      passwordHash: user.passwordHash,
      isVerified: !user.isVerified,
      isAdmin: user.isAdmin,
    );

    await _userBox.put(userId, updatedUser);
  }

  Future<void> setAdminStatus(String userId, bool isAdmin) async {
    final user = _userBox.get(userId);
    if (user == null) {
      throw Exception('User not found');
    }

    final updatedUser = UserModel(
      id: user.id,
      email: user.email,
      firstName: user.firstName,
      lastName: user.lastName,
      passwordHash: user.passwordHash,
      isVerified: user.isVerified,
      isAdmin: isAdmin,
    );

    await _userBox.put(userId, updatedUser);
  }

  UserModel? getUser(String userId) {
    return _userBox.get(userId);
  }

  List<UserModel> searchUsers({
    String? query,
    bool? isVerified,
    bool? isAdmin,
  }) {
    return _userBox.values.where((user) {
      if (query != null) {
        final searchQuery = query.toLowerCase();
        if (!user.firstName.toLowerCase().contains(searchQuery) &&
            !user.lastName.toLowerCase().contains(searchQuery) &&
            !user.email.toLowerCase().contains(searchQuery)) {
          return false;
        }
      }
      if (isVerified != null && user.isVerified != isVerified) return false;
      if (isAdmin != null && user.isAdmin != isAdmin) return false;
      return true;
    }).toList();
  }

  Future<void> deleteUser(String userId) async {
    await _userBox.delete(userId);
  }
}