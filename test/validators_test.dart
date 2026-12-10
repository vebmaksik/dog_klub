import 'package:flutter_test/flutter_test.dart';
import 'package:kennel_club/core/validators.dart';
import 'package:kennel_club/models/dog.dart';
import 'package:kennel_club/models/user.dart';

void main() {
  group('Валидаторы', () {
    test('пустое значение отклоняется', () {
      expect(Validators.required(''), isNotNull);
      expect(Validators.required('   '), isNotNull);
    });

    test('непустое значение принимается', () {
      expect(Validators.required('Рекс'), isNull);
    });

    test('длина больше максимума отклоняется', () {
      expect(Validators.maxLength('a' * 50, 40), isNotNull);
      expect(Validators.maxLength('a' * 30, 40), isNull);
    });

    test('некорректная почта отклоняется', () {
      expect(Validators.email('не почта'), isNotNull);
      expect(Validators.email('anna@mail.ru'), isNull);
    });

    test('нечисловое значение отклоняется', () {
      expect(Validators.intInRange('abc', 1, 10), isNotNull);
      expect(Validators.intInRange('5', 1, 10), isNull);
    });

    test('значение вне диапазона отклоняется', () {
      expect(Validators.intInRange('0', 1, 10), isNotNull);
      expect(Validators.intInRange('11', 1, 10), isNotNull);
    });
  });

  group('Разбор моделей', () {
    test('Dog.fromJson не падает на пустом объекте', () {
      final dog = Dog.fromJson({});
      expect(dog.name, '');
      expect(dog.breedId, 0);
      expect(dog.ownerId, 0);
    });

    test('User.fromJson не падает на пустом объекте', () {
      final user = User.fromJson({});
      expect(user.fullName, '');
      expect(user.role, UserRole.reader);
    });
  });
}