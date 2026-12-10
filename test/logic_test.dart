import 'package:flutter_test/flutter_test.dart';
import 'package:kennel_club/data/in_memory_repositories.dart';
import 'package:kennel_club/models/dog.dart';
import 'package:kennel_club/models/queries.dart';

void main() {
  group('DogRepository', () {
    test('поиск по кличке', () async {
      final repo = InMemoryDogRepository();
      final r = await repo.find(const DogQuery(search: 'Рекс'));
      expect(r.total, 1);
      expect(r.items.first.name, 'Рекс');
    });

    test('фильтр по породе', () async {
      final repo = InMemoryDogRepository();
      final r = await repo.find(const DogQuery(breedId: 1, size: 100));
      expect(r.items.isNotEmpty, isTrue);
      expect(r.items.every((d) => d.breedId == 1), isTrue);
    });

    test('сортировка по возрасту', () async {
      final repo = InMemoryDogRepository();
      final r = await repo.find(const DogQuery(sortField: 'age', size: 100));
      final dates = r.items.map((d) => d.birthDate).toList();
      for (var i = 1; i < dates.length; i++) {
        expect(dates[i].isAfter(dates[i - 1]), isFalse);
      }
    });

    test('пагинация', () async {
      final repo = InMemoryDogRepository();
      final r = await repo.find(const DogQuery(page: 1, size: 3));
      expect(r.items.length, 3);
      expect(r.totalPages, greaterThan(1));
    });

    test('мягкое удаление скрывает запись', () async {
      final repo = InMemoryDogRepository();
      await repo.softDelete(1);
      final all = await repo.find(const DogQuery(size: 100));
      expect(all.items.any((d) => d.id == 1), isFalse);
    });

    test('восстановление возвращает запись', () async {
      final repo = InMemoryDogRepository();
      await repo.softDelete(1);
      await repo.restore(1);
      final dog = await repo.findById(1);
      expect(dog, isNotNull);
      expect(dog!.isDeleted, isFalse);
    });

    test('create добавляет запись', () async {
      final repo = InMemoryDogRepository();
      final before = (await repo.find(const DogQuery(size: 100))).total;
      await repo.create(
        Dog(
          id: 0,
          name: 'Тест',
          breedId: 1,
          birthDate: DateTime(2023, 1, 1),
          ownerId: 1,
        ),
      );
      final after = (await repo.find(const DogQuery(size: 100))).total;
      expect(after, before + 1);
    });
  });
}
