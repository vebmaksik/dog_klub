import 'package:flutter_test/flutter_test.dart';
import 'package:kennel_club/models/user.dart';

void main() {
  test('role levels', () {
    const reader = User(id: '1', fullName: 'R', email: 'r@r.ru', role: UserRole.reader);
    const librarian = User(id: '2', fullName: 'L', email: 'l@l.ru', role: UserRole.librarian);
    const admin = User(id: '3', fullName: 'A', email: 'a@a.ru', role: UserRole.admin);
    expect(reader.role.level < librarian.role.level, isTrue);
    expect(librarian.role.level < admin.role.level, isTrue);
  });
}