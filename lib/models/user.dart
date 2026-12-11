import 'package:pocketbase/pocketbase.dart';

enum UserRole {
  reader(1, 'Пользователь'),
  librarian(2, 'Сотрудник'),
  admin(3, 'Администратор');

  final int level;
  final String label;
  const UserRole(this.level, this.label);

  static UserRole fromPb(String raw) {
    switch (raw) {
      case 'admin':
        return UserRole.admin;
      case 'staff':
      case 'librarian':
        return UserRole.librarian;
      default:
        return UserRole.reader;
    }
  }

  String get pbValue => switch (this) {
        UserRole.admin => 'admin',
        UserRole.librarian => 'staff',
        UserRole.reader => 'user',
      };
}

class User {
  final String id;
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

  factory User.fromRecord(RecordModel r) => User(
        id: r.id,
        fullName: r.getStringValue('fullName').isEmpty
            ? (r.getStringValue('name').isEmpty ? 'Пользователь' : r.getStringValue('name'))
            : r.getStringValue('fullName'),
        email: r.getStringValue('email'),
        role: UserRole.fromPb(r.getStringValue('role')),
        username: r.getStringValue('username').isEmpty ? null : r.getStringValue('username'),
      );

  factory User.fromJson(Map<String, dynamic> json) => User(
        id: json['id'] as String? ?? '',
        fullName: (json['fullName'] ?? json['name'] ?? '') as String,
        email: json['email'] as String? ?? '',
        role: UserRole.fromPb(json['role'] as String? ?? 'user'),
        username: json['username'] as String?,
      );

  User copyWith({String? fullName, String? email, UserRole? role}) => User(
        id: id,
        fullName: fullName ?? this.fullName,
        email: email ?? this.email,
        role: role ?? this.role,
        username: username,
      );
}