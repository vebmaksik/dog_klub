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

  Map<String, dynamic> toJson() => {
    'id': id,
    'fullName': fullName,
    'email': email,
    'role': role.name,
  };

  factory User.fromJson(Map<String, dynamic> json) => User(
    id: json['id'] as int? ?? 0,
    fullName: json['fullName'] as String? ?? '',
    email: json['email'] as String? ?? '',
    role: UserRole.values.firstWhere(
      (r) => r.name == (json['role'] as String? ?? 'owner'),
      orElse: () => UserRole.owner,
    ),
  );

  User copyWith({String? fullName, String? email, UserRole? role}) => User(
    id: id,
    fullName: fullName ?? this.fullName,
    email: email ?? this.email,
    role: role ?? this.role,
  );
}
