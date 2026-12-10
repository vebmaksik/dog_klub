import 'package:flutter_test/flutter_test.dart';
import 'package:kennel_club/models/user.dart';

void main() {
  test('reader не имеет доступа к созданию собак', () {
    const reader = User(id: 1, fullName: 'R', email: 'r@r.ru', role: UserRole.reader);
    expect(reader.role.level >= UserRole.librarian.level, isFalse);
  });

  test('librarian имеет доступ к созданию собак', () {
    const librarian = User(id: 2, fullName: 'L', email: 'l@l.ru', role: UserRole.librarian);
    expect(librarian.role.level >= UserRole.librarian.level, isTrue);
  });

  test('librarian не имеет доступа к управлению пользователями', () {
    const librarian = User(id: 2, fullName: 'L', email: 'l@l.ru', role: UserRole.librarian);
    expect(librarian.role.level >= UserRole.admin.level, isFalse);
  });

  test('admin имеет доступ ко всем ролям', () {
    const admin = User(id: 3, fullName: 'A', email: 'a@a.ru', role: UserRole.admin);
    expect(admin.role.level >= UserRole.reader.level, isTrue);
    expect(admin.role.level >= UserRole.librarian.level, isTrue);
    expect(admin.role.level >= UserRole.admin.level, isTrue);
  });

  test('reader не имеет доступа к управлению владельцами', () {
    const reader = User(id: 1, fullName: 'R', email: 'r@r.ru', role: UserRole.reader);
    expect(reader.role.level >= UserRole.librarian.level, isFalse);
  });
}