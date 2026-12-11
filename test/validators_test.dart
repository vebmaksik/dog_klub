import 'package:flutter_test/flutter_test.dart';
import 'package:kennel_club/core/validators.dart';
import 'package:kennel_club/models/queries.dart';
import 'package:kennel_club/models/user.dart';

void main() {
  group('Validators', () {
    test('required', () {
      expect(Validators.required(null), isNotNull);
      expect(Validators.required('  '), isNotNull);
      expect(Validators.required('ok'), isNull);
    });
    test('email', () {
      expect(Validators.email('bad'), isNotNull);
      expect(Validators.email('a@b.ru'), isNull);
    });
    test('intInRange', () {
      expect(Validators.intInRange('0', 1, 10), isNotNull);
      expect(Validators.intInRange('5', 1, 10), isNull);
    });
  });

  group('DogQuery', () {
    test('round-trip', () {
      const q = DogQuery(search: 'rex', breedId: 'b1', page: 2, size: 20);
      final params = q.toQueryParameters();
      final restored = DogQuery.fromQueryParameters(params);
      expect(restored.search, 'rex');
      expect(restored.breedId, 'b1');
    });
  });

  group('User', () {
    test('fromJson parses role', () {
      final u = User.fromJson({
        'id': 'u1',
        'fullName': 'Test',
        'email': 't@t.ru',
        'role': 'admin',
      });
      expect(u.id, 'u1');
      expect(u.role, UserRole.admin);
    });
  });
}