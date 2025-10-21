class User {
  final String id;
  final String email;
  final String firstName;
  final String lastName;
  final bool isVerified;
  final bool isAdmin;
  
  User({
    required this.id,
    required this.email,
    required this.firstName,
    required this.lastName,
    this.isVerified = false,
    this.isAdmin = false,
  });
}