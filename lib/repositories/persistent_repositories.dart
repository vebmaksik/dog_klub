import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/seed_data.dart';
import '../models/breed.dart';
import '../models/competition.dart';
import '../models/competition_entry.dart';
import '../models/dog.dart';
import '../models/instructor.dart';
import '../models/page_result.dart';
import '../models/queries.dart';
import '../models/training_group.dart';
import '../models/user.dart';
import '../models/venue.dart';
import 'dog_repository.dart';

const _dogsKey = 'dogs_v2';
const _breedsKey = 'breeds_v2';
const _ownersKey = 'owners_v2';
const _venuesKey = 'venues_v2';
const _groupsKey = 'groups_v2';
const _instructorsKey = 'instructors_v2';
const _competitionsKey = 'competitions_v2';
const _entriesKey = 'entries_v2';
const _storageVersionKey = 'storage_version';

class StorageInfo {
  final bool migrated;
  final String message;
  const StorageInfo({required this.migrated, required this.message});
}

/// Сообщение о миграции хранилища — показывается один раз после смены версии ключей.
Future<StorageInfo> checkStorageVersion(SharedPreferences prefs) async {
  final current = prefs.getString(_storageVersionKey);
  if (current == 'v2') {
    return const StorageInfo(migrated: false, message: '');
  }
  await prefs.setString(_storageVersionKey, 'v2');
  return const StorageInfo(
    migrated: true,
    message:
        'Данные обновлены до новой версии формата. Старые записи сброшены.',
  );
}

class PersistentDogRepository implements DogRepository {
  final SharedPreferences _prefs;
  final List<Dog> _dogs = [];
  int _nextId = 1;

  PersistentDogRepository(this._prefs) {
    _restore();
  }

  void _restore() {
    final raw = _prefs.getString(_dogsKey);
    if (raw == null) {
      _dogs.addAll(seedDogs);
      _nextId = seedDogs.length + 1;
      _persist();
      return;
    }
    try {
      final list = jsonDecode(raw) as List;
      _dogs
        ..clear()
        ..addAll(list.map((e) => Dog.fromJson(e as Map<String, dynamic>)));
      _nextId = _dogs.isEmpty
          ? 1
          : _dogs.map((d) => d.id).reduce((a, b) => a > b ? a : b) + 1;
    } catch (_) {
      _dogs
        ..clear()
        ..addAll(seedDogs);
      _nextId = seedDogs.length + 1;
      _persist();
    }
  }

  Future<void> _persist() async {
    await _prefs.setString(
      _dogsKey,
      jsonEncode(_dogs.map((d) => d.toJson()).toList()),
    );
  }

  @override
  Future<PageResult<Dog>> find(DogQuery q) async {
    await Future.delayed(const Duration(milliseconds: 120));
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
    await Future.delayed(const Duration(milliseconds: 80));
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
    await _persist();
    return created;
  }

  @override
  Future<Dog> update(Dog dog) async {
    final i = _dogs.indexWhere((d) => d.id == dog.id);
    if (i == -1) throw StateError('Собака ${dog.id} не найдена');
    _dogs[i] = dog;
    await _persist();
    return dog;
  }

  @override
  Future<void> softDelete(int id) async {
    final i = _dogs.indexWhere((d) => d.id == id);
    if (i == -1) throw StateError('Собака $id не найдена');
    _dogs[i] = _dogs[i].copyWith(deletedAt: DateTime.now());
    await _persist();
  }

  @override
  Future<void> restore(int id) async {
    final i = _dogs.indexWhere((d) => d.id == id);
    if (i == -1) throw StateError('Собака $id не найдена');
    _dogs[i] = _dogs[i].copyWith(clearDeletedAt: true);
    await _persist();
  }

  Future<int> softDeleteMany(List<int> ids) async {
    var count = 0;
    for (var i = 0; i < _dogs.length; i++) {
      if (ids.contains(_dogs[i].id) && !_dogs[i].isDeleted) {
        _dogs[i] = _dogs[i].copyWith(deletedAt: DateTime.now());
        count++;
      }
    }
    if (count > 0) await _persist();
    return count;
  }

  Future<int> countByOwner(int ownerId) async {
    return _dogs.where((d) => d.ownerId == ownerId && !d.isDeleted).length;
  }

  Future<int> countByBreed(int breedId) async {
    return _dogs.where((d) => d.breedId == breedId && !d.isDeleted).length;
  }

  /// Владельцы, у которых есть хотя бы одна не удалённая собака выбранной породы.
  Future<Set<int>> ownersWithBreed(int breedId) async {
    return _dogs
        .where((d) => d.breedId == breedId && !d.isDeleted)
        .map((d) => d.ownerId)
        .toSet();
  }
}

class PersistentBreedRepository {
  final SharedPreferences _prefs;
  final List<Breed> _breeds = [];
  int _nextId = 1;

  PersistentBreedRepository(this._prefs) {
    _restore();
  }

  void _restore() {
    final raw = _prefs.getString(_breedsKey);
    if (raw == null) {
      _breeds.addAll(seedBreeds);
      _nextId = seedBreeds.length + 1;
      _persist();
      return;
    }
    try {
      final list = jsonDecode(raw) as List;
      _breeds
        ..clear()
        ..addAll(list.map((e) => Breed.fromJson(e as Map<String, dynamic>)));
      _nextId = _breeds.isEmpty
          ? 1
          : _breeds.map((b) => b.id).reduce((a, b) => a > b ? a : b) + 1;
    } catch (_) {
      _breeds
        ..clear()
        ..addAll(seedBreeds);
      _nextId = seedBreeds.length + 1;
      _persist();
    }
  }

  Future<void> _persist() async {
    await _prefs.setString(
      _breedsKey,
      jsonEncode(_breeds.map((b) => b.toJson()).toList()),
    );
  }

  Future<List<Breed>> all() async {
    await Future.delayed(const Duration(milliseconds: 60));
    return [..._breeds];
  }

  Future<PageResult<Breed>> find(String search, int page, int size) async {
    await Future.delayed(const Duration(milliseconds: 80));
    var rows = [..._breeds];
    if (search.trim().isNotEmpty) {
      final needle = search.trim().toLowerCase();
      rows = rows
          .where(
            (b) =>
                b.name.toLowerCase().contains(needle) ||
                b.group.toLowerCase().contains(needle),
          )
          .toList();
    }
    rows.sort((a, b) => a.name.compareTo(b.name));
    final total = rows.length;
    final from = (page - 1) * size;
    final to = (from + size) > total ? total : (from + size);
    final items = from >= total ? <Breed>[] : rows.sublist(from, to);
    return PageResult(items: items, page: page, size: size, total: total);
  }

  Future<Breed?> byId(int id) async {
    for (final b in _breeds) {
      if (b.id == id) return b;
    }
    return null;
  }

  Future<bool> nameExists(String name, {int? excludeId}) async {
    final normalized = name.trim().toLowerCase();
    return _breeds.any(
      (b) => b.name.toLowerCase() == normalized && b.id != excludeId,
    );
  }

  Future<Breed> create(Breed breed) async {
    final created = Breed(id: _nextId++, name: breed.name, group: breed.group);
    _breeds.add(created);
    await _persist();
    return created;
  }

  Future<Breed> update(Breed breed) async {
    final i = _breeds.indexWhere((b) => b.id == breed.id);
    if (i == -1) throw StateError('Порода ${breed.id} не найдена');
    _breeds[i] = breed;
    await _persist();
    return breed;
  }

  Future<void> delete(int id) async {
    _breeds.removeWhere((b) => b.id == id);
    await _persist();
  }

  Future<int> deleteMany(List<int> ids) async {
    final before = _breeds.length;
    _breeds.removeWhere((b) => ids.contains(b.id));
    await _persist();
    return before - _breeds.length;
  }
}

class PersistentOwnerRepository {
  final SharedPreferences _prefs;
  final List<User> _owners = [];
  int _nextId = 1;

  PersistentOwnerRepository(this._prefs) {
    _restore();
  }

  void _restore() {
    final raw = _prefs.getString(_ownersKey);
    if (raw == null) {
      final owners = seedUsers.where((u) => u.role == UserRole.owner).toList();
      _owners.addAll(owners);
      _nextId = owners.isEmpty
          ? 1
          : owners.map((u) => u.id).reduce((a, b) => a > b ? a : b) + 1;
      _persist();
      return;
    }
    try {
      final list = jsonDecode(raw) as List;
      _owners
        ..clear()
        ..addAll(list.map((e) => User.fromJson(e as Map<String, dynamic>)));
      _nextId = _owners.isEmpty
          ? 1
          : _owners.map((u) => u.id).reduce((a, b) => a > b ? a : b) + 1;
    } catch (_) {
      final owners = seedUsers.where((u) => u.role == UserRole.owner).toList();
      _owners
        ..clear()
        ..addAll(owners);
      _nextId = owners.length + 1;
      _persist();
    }
  }

  Future<void> _persist() async {
    await _prefs.setString(
      _ownersKey,
      jsonEncode(_owners.map((u) => u.toJson()).toList()),
    );
  }

  Future<List<User>> all() async {
    await Future.delayed(const Duration(milliseconds: 60));
    return [..._owners];
  }

  Future<PageResult<User>> find(String search, int page, int size) async {
    await Future.delayed(const Duration(milliseconds: 80));
    var rows = [..._owners];
    if (search.trim().isNotEmpty) {
      final needle = search.trim().toLowerCase();
      rows = rows
          .where(
            (u) =>
                u.fullName.toLowerCase().contains(needle) ||
                u.email.toLowerCase().contains(needle),
          )
          .toList();
    }
    rows.sort((a, b) => a.fullName.compareTo(b.fullName));
    final total = rows.length;
    final from = (page - 1) * size;
    final to = (from + size) > total ? total : (from + size);
    final items = from >= total ? <User>[] : rows.sublist(from, to);
    return PageResult(items: items, page: page, size: size, total: total);
  }

  Future<User?> byId(int id) async {
    for (final u in _owners) {
      if (u.id == id) return u;
    }
    return null;
  }

  Future<bool> emailExists(String email, {int? excludeId}) async {
    final normalized = email.trim().toLowerCase();
    return _owners.any(
      (u) => u.email.toLowerCase() == normalized && u.id != excludeId,
    );
  }

  Future<User> create(User owner) async {
    final created = User(
      id: _nextId++,
      fullName: owner.fullName,
      email: owner.email,
      role: UserRole.owner,
    );
    _owners.add(created);
    await _persist();
    return created;
  }

  Future<User> update(User owner) async {
    final i = _owners.indexWhere((u) => u.id == owner.id);
    if (i == -1) throw StateError('Владелец ${owner.id} не найден');
    _owners[i] = owner.copyWith();
    await _persist();
    return owner;
  }

  Future<int> countDogs(int ownerId) async {
    final raw = _prefs.getString(_dogsKey);
    if (raw == null) return 0;
    try {
      final list = jsonDecode(raw) as List;
      return list
          .map((e) => Dog.fromJson(e as Map<String, dynamic>))
          .where((d) => d.ownerId == ownerId && !d.isDeleted)
          .length;
    } catch (_) {
      return 0;
    }
  }

  Future<void> delete(int id) async {
    _owners.removeWhere((u) => u.id == id);
    await _persist();
  }

  Future<int> deleteMany(List<int> ids) async {
    final before = _owners.length;
    _owners.removeWhere((u) => ids.contains(u.id));
    await _persist();
    return before - _owners.length;
  }
}

class PersistentVenueRepository {
  final SharedPreferences _prefs;
  final List<Venue> _venues = [];
  int _nextId = 1;

  PersistentVenueRepository(this._prefs) {
    _restore();
  }

  void _restore() {
    final raw = _prefs.getString(_venuesKey);
    if (raw == null) {
      _venues.addAll(seedVenues);
      _nextId = seedVenues.length + 1;
      _persist();
      return;
    }
    try {
      final list = jsonDecode(raw) as List;
      _venues
        ..clear()
        ..addAll(list.map((e) => Venue.fromJson(e as Map<String, dynamic>)));
      _nextId = _venues.isEmpty
          ? 1
          : _venues.map((v) => v.id).reduce((a, b) => a > b ? a : b) + 1;
    } catch (_) {
      _venues
        ..clear()
        ..addAll(seedVenues);
      _nextId = seedVenues.length + 1;
      _persist();
    }
  }

  Future<void> _persist() async {
    await _prefs.setString(
      _venuesKey,
      jsonEncode(_venues.map((v) => v.toJson()).toList()),
    );
  }

  Future<List<Venue>> all() async {
    await Future.delayed(const Duration(milliseconds: 60));
    return [..._venues];
  }

  Future<Venue?> byId(int id) async {
    for (final v in _venues) {
      if (v.id == id) return v;
    }
    return null;
  }

  Future<Venue> create(Venue venue) async {
    final created = Venue(
      id: _nextId++,
      name: venue.name,
      address: venue.address,
      surface: venue.surface,
      capacity: venue.capacity,
    );
    _venues.add(created);
    await _persist();
    return created;
  }

  Future<Venue> update(Venue venue) async {
    final i = _venues.indexWhere((v) => v.id == venue.id);
    if (i == -1) throw StateError('Площадка ${venue.id} не найдена');
    _venues[i] = venue;
    await _persist();
    return venue;
  }

  Future<int> countGroups(int venueId) async {
    final raw = _prefs.getString(_groupsKey);
    if (raw == null) return 0;
    try {
      final list = jsonDecode(raw) as List;
      return list
          .map((e) => TrainingGroup.fromJson(e as Map<String, dynamic>))
          .where((g) => g.venueId == venueId)
          .length;
    } catch (_) {
      return 0;
    }
  }

  Future<void> delete(int id) async {
    _venues.removeWhere((v) => v.id == id);
    await _persist();
  }

  Future<int> deleteMany(List<int> ids) async {
    final before = _venues.length;
    _venues.removeWhere((v) => ids.contains(v.id));
    await _persist();
    return before - _venues.length;
  }
}

class PersistentGroupRepository {
  final SharedPreferences _prefs;
  final List<TrainingGroup> _groups = [];
  int _nextId = 1;

  PersistentGroupRepository(this._prefs) {
    _restore();
  }

  void _restore() {
    final raw = _prefs.getString(_groupsKey);
    if (raw == null) {
      _groups.addAll(seedGroups);
      _nextId = seedGroups.length + 1;
      _persist();
      return;
    }
    try {
      final list = jsonDecode(raw) as List;
      _groups
        ..clear()
        ..addAll(
          list.map((e) => TrainingGroup.fromJson(e as Map<String, dynamic>)),
        );
      _nextId = _groups.isEmpty
          ? 1
          : _groups.map((g) => g.id).reduce((a, b) => a > b ? a : b) + 1;
    } catch (_) {
      _groups
        ..clear()
        ..addAll(seedGroups);
      _nextId = seedGroups.length + 1;
      _persist();
    }
  }

  Future<void> _persist() async {
    await _prefs.setString(
      _groupsKey,
      jsonEncode(_groups.map((g) => g.toJson()).toList()),
    );
  }

  Future<List<TrainingGroup>> all() async {
    await Future.delayed(const Duration(milliseconds: 60));
    return [..._groups];
  }

  Future<TrainingGroup?> byId(int id) async {
    for (final g in _groups) {
      if (g.id == id) return g;
    }
    return null;
  }

  Future<List<TrainingGroup>> byVenue(int venueId) async {
    return _groups.where((g) => g.venueId == venueId).toList();
  }

  Future<TrainingGroup> create(TrainingGroup group) async {
    final created = TrainingGroup(
      id: _nextId++,
      name: group.name,
      instructorId: group.instructorId,
      venueId: group.venueId,
      level: group.level,
      maxDogs: group.maxDogs,
    );
    _groups.add(created);
    await _persist();
    return created;
  }

  Future<TrainingGroup> update(TrainingGroup group) async {
    final i = _groups.indexWhere((g) => g.id == group.id);
    if (i == -1) throw StateError('Группа ${group.id} не найдена');
    _groups[i] = group;
    await _persist();
    return group;
  }

  Future<void> delete(int id) async {
    _groups.removeWhere((g) => g.id == id);
    await _persist();
  }

  Future<int> deleteMany(List<int> ids) async {
    final before = _groups.length;
    _groups.removeWhere((g) => ids.contains(g.id));
    await _persist();
    return before - _groups.length;
  }
}

/// Инструктор ↔ пользователь — связь один-к-одному.
class PersistentInstructorRepository {
  final SharedPreferences _prefs;
  final List<Instructor> _instructors = [];
  int _nextId = 1;

  PersistentInstructorRepository(this._prefs) {
    _restore();
  }

  void _restore() {
    final raw = _prefs.getString(_instructorsKey);
    if (raw == null) {
      _instructors.addAll(seedInstructors);
      _nextId = seedInstructors.length + 1;
      _persist();
      return;
    }
    try {
      final list = jsonDecode(raw) as List;
      _instructors
        ..clear()
        ..addAll(
          list.map((e) => Instructor.fromJson(e as Map<String, dynamic>)),
        );
      _nextId = _instructors.isEmpty
          ? 1
          : _instructors.map((i) => i.id).reduce((a, b) => a > b ? a : b) + 1;
    } catch (_) {
      _instructors
        ..clear()
        ..addAll(seedInstructors);
      _nextId = seedInstructors.length + 1;
      _persist();
    }
  }

  Future<void> _persist() async {
    await _prefs.setString(
      _instructorsKey,
      jsonEncode(_instructors.map((i) => i.toJson()).toList()),
    );
  }

  Future<List<Instructor>> all() async {
    await Future.delayed(const Duration(milliseconds: 60));
    return [..._instructors];
  }

  Future<Instructor?> byId(int id) async {
    for (final i in _instructors) {
      if (i.id == id) return i;
    }
    return null;
  }

  Future<Instructor?> byUserId(int userId) async {
    for (final i in _instructors) {
      if (i.userId == userId) return i;
    }
    return null;
  }

  Future<bool> userTaken(int userId, {int? excludeId}) async {
    return _instructors.any((i) => i.userId == userId && i.id != excludeId);
  }

  Future<Instructor> create(Instructor instructor) async {
    final created = Instructor(
      id: _nextId++,
      userId: instructor.userId,
      specialization: instructor.specialization,
      experienceYears: instructor.experienceYears,
    );
    _instructors.add(created);
    await _persist();
    return created;
  }

  Future<Instructor> update(Instructor instructor) async {
    final i = _instructors.indexWhere((x) => x.id == instructor.id);
    if (i == -1) throw StateError('Инструктор ${instructor.id} не найден');
    _instructors[i] = instructor;
    await _persist();
    return instructor;
  }

  Future<void> delete(int id) async {
    _instructors.removeWhere((i) => i.id == id);
    await _persist();
  }

  Future<int> deleteMany(List<int> ids) async {
    final before = _instructors.length;
    _instructors.removeWhere((i) => ids.contains(i.id));
    await _persist();
    return before - _instructors.length;
  }
}

/// Соревнование ↔ собаки — связь многие-ко-многим через [CompetitionEntry].
class PersistentCompetitionRepository {
  final SharedPreferences _prefs;
  final List<Competition> _competitions = [];
  final List<CompetitionEntry> _entries = [];
  int _nextCompId = 1;
  int _nextEntryId = 1;

  PersistentCompetitionRepository(this._prefs) {
    _restore();
  }

  void _restore() {
    final rawC = _prefs.getString(_competitionsKey);
    final rawE = _prefs.getString(_entriesKey);
    if (rawC == null) {
      _competitions.addAll(seedCompetitions);
      _nextCompId = seedCompetitions.length + 1;
      _persist();
    } else {
      try {
        final list = jsonDecode(rawC) as List;
        _competitions
          ..clear()
          ..addAll(
            list.map((e) => Competition.fromJson(e as Map<String, dynamic>)),
          );
        _nextCompId = _competitions.isEmpty
            ? 1
            : _competitions.map((c) => c.id).reduce((a, b) => a > b ? a : b) +
                  1;
      } catch (_) {
        _competitions
          ..clear()
          ..addAll(seedCompetitions);
        _nextCompId = seedCompetitions.length + 1;
        _persist();
      }
    }
    if (rawE == null) {
      _entries.addAll(seedEntries);
      _nextEntryId = seedEntries.length + 1;
      _persist();
    } else {
      try {
        final list = jsonDecode(rawE) as List;
        _entries
          ..clear()
          ..addAll(
            list.map(
              (e) => CompetitionEntry.fromJson(e as Map<String, dynamic>),
            ),
          );
        _nextEntryId = _entries.isEmpty
            ? 1
            : _entries.map((e) => e.id).reduce((a, b) => a > b ? a : b) + 1;
      } catch (_) {
        _entries
          ..clear()
          ..addAll(seedEntries);
        _nextEntryId = seedEntries.length + 1;
        _persist();
      }
    }
  }

  Future<void> _persist() async {
    await _prefs.setString(
      _competitionsKey,
      jsonEncode(_competitions.map((c) => c.toJson()).toList()),
    );
    await _prefs.setString(
      _entriesKey,
      jsonEncode(_entries.map((e) => e.toJson()).toList()),
    );
  }

  Future<List<Competition>> all() async {
    await Future.delayed(const Duration(milliseconds: 60));
    return [..._competitions];
  }

  Future<Competition?> byId(int id) async {
    for (final c in _competitions) {
      if (c.id == id) return c;
    }
    return null;
  }

  Future<List<CompetitionEntry>> entries(int competitionId) async {
    return _entries.where((e) => e.competitionId == competitionId).toList();
  }

  Future<int> countEntries(int competitionId) async {
    return _entries.where((e) => e.competitionId == competitionId).length;
  }

  Future<Competition> create(Competition competition, List<int> dogIds) async {
    final created = Competition(
      id: _nextCompId++,
      title: competition.title,
      date: competition.date,
      venueId: competition.venueId,
      discipline: competition.discipline,
    );
    _competitions.add(created);
    for (final dogId in dogIds) {
      _entries.add(
        CompetitionEntry(
          id: _nextEntryId++,
          competitionId: created.id,
          dogId: dogId,
          status: EntryStatus.pending,
        ),
      );
    }
    await _persist();
    return created;
  }

  Future<Competition> update(Competition competition, List<int> dogIds) async {
    final i = _competitions.indexWhere((c) => c.id == competition.id);
    if (i == -1) throw StateError('Соревнование ${competition.id} не найдено');
    _competitions[i] = competition;

    final existing = _entries
        .where((e) => e.competitionId == competition.id)
        .toList();
    final existingDogIds = existing.map((e) => e.dogId).toSet();
    final newDogIds = dogIds.toSet();

    for (final e in existing) {
      if (!newDogIds.contains(e.dogId)) {
        _entries.remove(e);
      }
    }
    for (final dogId in newDogIds) {
      if (!existingDogIds.contains(dogId)) {
        _entries.add(
          CompetitionEntry(
            id: _nextEntryId++,
            competitionId: competition.id,
            dogId: dogId,
            status: EntryStatus.pending,
          ),
        );
      }
    }
    await _persist();
    return competition;
  }

  Future<void> delete(int id) async {
    _competitions.removeWhere((c) => c.id == id);
    _entries.removeWhere((e) => e.competitionId == id);
    await _persist();
  }

  Future<int> deleteMany(List<int> ids) async {
    final before = _competitions.length;
    _competitions.removeWhere((c) => ids.contains(c.id));
    _entries.removeWhere((e) => ids.contains(e.competitionId));
    await _persist();
    return before - _competitions.length;
  }
}
