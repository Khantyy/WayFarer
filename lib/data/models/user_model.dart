import 'package:hive/hive.dart';
import 'hive_type_ids.dart';

part 'user_model.g.dart';

@HiveType(typeId: HiveTypeIds.user)
class UserModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String email;

  @HiveField(2)
  final String firstName;

  @HiveField(3)
  final String lastName;

  @HiveField(4)
  final String passwordHash;

  @HiveField(5)
  final bool isVerified;

  @HiveField(6)
  final bool isAdmin;

  UserModel({
    required this.id,
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.passwordHash,
    required this.isVerified,
    required this.isAdmin,
  });
}