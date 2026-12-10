import '../models/competition.dart';
import '../models/competition_entry.dart';
import '../models/dog.dart';
import '../models/lesson.dart';
import '../models/page_result.dart';
import '../models/queries.dart';
import '../models/training_group.dart';
import '../models/venue.dart';
import '../repositories/competition_repository.dart';
import '../repositories/dog_repository.dart';
import '../repositories/training_repository.dart';
import 'seed_data.dart';

class InMemoryDogRepository implements DogRepository {
  final List<Dog> _dogs = [...seedDogs];
  int _nextId = seedDogs.length + 1;

  @override
  Future<PageResult<Dog>> find(DogQuery q) async {
    await Future.delayed(const Duration(milliseconds: 200));
    var rows = _dogs.where((d) => q.includeDeleted || !d.isDeleted).toList();

    if (q.search.trim().isNotEmpty) {
      final needle = q.search.trim().toLowerCase();
      rows = rows.where((d) => d.name.toLowerCase().contains(needle)).toList();
    }
    if (q.breedId != null) {
      rows = rows.where((d) => d.breedId == q.breedId).toList();
    }
    if (q.ownerId != null) {
      rows = rows.where((d) => d.ownerId == q.ownerId).toList();
    }

    rows.sort((a, b) {
      final r = switch (q.sortField) {
        'age' => b.birthDate.compareTo(a.birthDate),
        _ => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
      };
      return q.sortAscending ? r : -r;
    });

    final total = rows.length;
    final from = (q.page - 1) * q.size;
    final to = (from + q.size) > total ? total : (from + q.size);
    final items = from >= total ? <Dog>[] : rows.sublist(from, to);

    return PageResult(items: items, page: q.page, size: q.size, total: total);
  }

  @override
  Future<Dog?> findById(int id) async {
    await Future.delayed(const Duration(milliseconds: 100));
    for (final d in _dogs) {
      if (d.id == id) return d;
    }
    return null;
  }

  @override
  Future<Dog> create(Dog dog) async {
    final created = Dog(
      id: _nextId++,
      name: dog.name,
      breedId: dog.breedId,
      birthDate: dog.birthDate,
      ownerId: dog.ownerId,
      notes: dog.notes,
    );
    _dogs.add(created);
    return created;
  }

  @override
  Future<Dog> update(Dog dog) async {
    final i = _dogs.indexWhere((d) => d.id == dog.id);
    if (i == -1) throw StateError('Собака ${dog.id} не найдена');
    _dogs[i] = dog;
    return dog;
  }

  @override
  Future<void> softDelete(int id) async {
    final i = _dogs.indexWhere((d) => d.id == id);
    if (i == -1) throw StateError('Собака $id не найдена');
    _dogs[i] = _dogs[i].copyWith(deletedAt: DateTime.now());
  }

  @override
  Future<void> restore(int id) async {
    final i = _dogs.indexWhere((d) => d.id == id);
    if (i == -1) throw StateError('Собака $id не найдена');
    _dogs[i] = _dogs[i].copyWith(clearDeletedAt: true);
  }
}

class InMemoryTrainingRepository implements TrainingRepository {
  @override
  Future<List<TrainingGroup>> groups() async => [...seedGroups];

  @override
  Future<List<Lesson>> lessons({int? groupId}) async {
    return seedLessons
        .where((l) => groupId == null || l.groupId == groupId)
        .toList();
  }

  @override
  Future<List<Venue>> venues() async => [...seedVenues];
}

class InMemoryCompetitionRepository implements CompetitionRepository {
  @override
  Future<PageResult<Competition>> find(CompetitionQuery q) async {
    await Future.delayed(const Duration(milliseconds: 200));
    var rows = [...seedCompetitions];

    if (q.search.trim().isNotEmpty) {
      final needle = q.search.trim().toLowerCase();
      rows = rows.where((c) => c.title.toLowerCase().contains(needle)).toList();
    }
    if (q.venueId != null) {
      rows = rows.where((c) => c.venueId == q.venueId).toList();
    }
    if (q.discipline != null) {
      rows = rows.where((c) => c.discipline == q.discipline).toList();
    }

    rows.sort((a, b) => a.date.compareTo(b.date));

    final total = rows.length;
    final from = (q.page - 1) * q.size;
    final to = (from + q.size) > total ? total : (from + q.size);
    final items = from >= total ? <Competition>[] : rows.sublist(from, to);

    return PageResult(items: items, page: q.page, size: q.size, total: total);
  }

  @override
  Future<List<CompetitionEntry>> entries(int competitionId) async {
    return seedEntries.where((e) => e.competitionId == competitionId).toList();
  }
}
