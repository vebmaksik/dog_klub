enum UserRole {
  reader(1, 'Читатель'),
  librarian(2, 'Библиотекарь'),
  admin(3, 'Администратор');

  final int level;
  final String label;
  const UserRole(this.level, this.label);

  static UserRole fromString(String? value) {
    return switch (value) {
      'librarian' => UserRole.librarian,
      'admin' => UserRole.admin,
      _ => UserRole.reader,
    };
  }
}

class User {
  final int id;
  final String fullName;
  final String email;
  final UserRole role;
  final String? username;

  const User({
    required this.id,
    required this.fullName,
    required this.email,
    required this.role,
    this.username,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'fullName': fullName,
        'email': email,
        'role': role.name,
        'username': username,
      };

  factory User.fromJson(Map<String, dynamic> json) => User(
        id: json['id'] as int? ?? 0,
        fullName: json['fullName'] as String? ?? '',
        email: json['email'] as String? ?? '',
        role: UserRole.fromString(json['role'] as String?),
        username: json['username'] as String?,
      );

  User copyWith({
    String? fullName,
    String? email,
    UserRole? role,
    String? username,
  }) =>
      User(
        id: id,
        fullName: fullName ?? this.fullName,
        email: email ?? this.email,
        role: role ?? this.role,
        username: username ?? this.username,
      );
}