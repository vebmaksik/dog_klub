enum UserRole { owner, instructor, admin }

class User {
  final int id;
  final String fullName;
  final String email;
  final UserRole role;
  const User({
    required this.id,
    required this.fullName,
    required this.email,
    required this.role,
  });
}
