import 'package:dio/dio.dart';
import '../core/api_exceptions.dart';
import '../models/breed.dart';
import '../models/competition.dart';
import '../models/instructor.dart';
import '../models/page_result.dart';
import '../models/training_group.dart';
import '../models/user.dart';
import '../models/venue.dart';

class ApiBreedRepository {
  final Dio _dio;
  ApiBreedRepository(this._dio);
  List<Breed>? _cache;

  Future<List<Breed>> all() async {
    if (_cache != null) return [..._cache!];
    final result = await guard(() async {
      final r = await _dio.get('/breeds', queryParameters: {'size': 100});
      final data = r.data as Map<String, dynamic>;
      return (data['items'] as List)
          .whereType<Map<String, dynamic>>()
          .map(Breed.fromJson)
          .toList();
    });
    _cache = result;
    return [...result];
  }

  Future<PageResult<Breed>> find(String search, int page, int size) =>
      guard(() async {
        final r = await _dio.get('/breeds', queryParameters: {
          if (search.trim().isNotEmpty) 'search': search.trim(),
          'page': page,
          'size': size,
        });
        final data = r.data as Map<String, dynamic>;
        return PageResult(
          items: (data['items'] as List)
              .whereType<Map<String, dynamic>>()
              .map(Breed.fromJson)
              .toList(),
          page: data['page'] as int? ?? 1,
          size: data['size'] as int? ?? size,
          total: data['total'] as int? ?? 0,
        );
      });

  Future<Breed?> byId(int id) => guard(() async {
        final r = await _dio.get('/breeds/$id');
        return Breed.fromJson(r.data as Map<String, dynamic>);
      });

  Future<bool> nameExists(String name, {int? excludeId}) async {
    final list = await all();
    return list.any((b) =>
        b.name.toLowerCase() == name.trim().toLowerCase() && b.id != excludeId);
  }

  Future<Breed> create(Breed b) async {
    final result = await guard(() async {
      final r = await _dio
          .post('/breeds', data: {'name': b.name, 'group': b.group});
      return Breed.fromJson(r.data as Map<String, dynamic>);
    });
    _cache = null;
    return result;
  }

  Future<Breed> update(Breed b) async {
    final result = await guard(() async {
      final r = await _dio
          .put('/breeds/${b.id}', data: {'name': b.name, 'group': b.group});
      return Breed.fromJson(r.data as Map<String, dynamic>);
    });
    _cache = null;
    return result;
  }

  Future<void> delete(int id) async {
    await guard(() => _dio.delete('/breeds/$id'));
    _cache = null;
  }

  Future<int> deleteMany(List<int> ids) async {
    final deleted = await guard(() async {
      final r = await _dio.post('/breeds/bulk-delete', data: {'ids': ids});
      return (r.data as Map<String, dynamic>)['deleted'] as int? ?? 0;
    });
    _cache = null;
    return deleted;
  }
}

class ApiOwnerRepository {
  final Dio _dio;
  ApiOwnerRepository(this._dio);

  Future<List<User>> all() => guard(() async {
        final r = await _dio.get('/owners', queryParameters: {'size': 100});
        final data = r.data as Map<String, dynamic>;
        return (data['items'] as List)
            .whereType<Map<String, dynamic>>()
            .map(_userFromJson)
            .toList();
      });

  Future<PageResult<User>> find(String search, int page, int size) =>
      guard(() async {
        final r = await _dio.get('/owners', queryParameters: {
          if (search.trim().isNotEmpty) 'search': search.trim(),
          'page': page,
          'size': size,
        });
        final data = r.data as Map<String, dynamic>;
        return PageResult(
          items: (data['items'] as List)
              .whereType<Map<String, dynamic>>()
              .map(_userFromJson)
              .toList(),
          page: data['page'] as int? ?? 1,
          size: data['size'] as int? ?? size,
          total: data['total'] as int? ?? 0,
        );
      });

  Future<User?> byId(int id) => guard(() async {
        final r = await _dio.get('/owners/$id');
        return _userFromJson(r.data as Map<String, dynamic>);
      });

  Future<User> create(User o) => guard(() async {
        final r = await _dio.post('/owners', data: {
          'fullName': o.fullName,
          'email': o.email,
        });
        return _userFromJson(r.data as Map<String, dynamic>);
      });

  Future<User> update(User o) => guard(() async {
        final r = await _dio.put('/owners/${o.id}', data: {
          'fullName': o.fullName,
          'email': o.email,
        });
        return _userFromJson(r.data as Map<String, dynamic>);
      });

  Future<void> delete(int id) => guard(() => _dio.delete('/owners/$id'));

  Future<int> deleteMany(List<int> ids) => guard(() async {
        final r = await _dio.post('/owners/bulk-delete', data: {'ids': ids});
        return (r.data as Map<String, dynamic>)['deleted'] as int? ?? 0;
      });

  Future<int> countDogs(int ownerId) => guard(() async {
        final r = await _dio.get('/dogs',
            queryParameters: {'ownerId': ownerId, 'size': 1});
        final data = r.data as Map<String, dynamic>;
        return data['total'] as int? ?? 0;
      });

  Future<bool> emailExists(String email, {int? excludeId}) async {
    final list = await all();
    return list.any((u) =>
        u.email.toLowerCase() == email.trim().toLowerCase() && u.id != excludeId);
  }

  User _userFromJson(Map<String, dynamic> j) => User(
        id: j['id'] as int? ?? 0,
        fullName: j['fullName'] as String? ?? '',
        email: j['email'] as String? ?? '',
        role: UserRole.reader,
      );
}

class ApiVenueRepository {
  final Dio _dio;
  ApiVenueRepository(this._dio);
  List<Venue>? _cache;

  Future<List<Venue>> all() async {
    if (_cache != null) return [..._cache!];
    final result = await guard(() async {
      final r = await _dio.get('/venues', queryParameters: {'size': 100});
      final data = r.data as Map<String, dynamic>;
      return (data['items'] as List)
          .whereType<Map<String, dynamic>>()
          .map(Venue.fromJson)
          .toList();
    });
    _cache = result;
    return [...result];
  }

  Future<Venue?> byId(int id) => guard(() async {
        final r = await _dio.get('/venues/$id');
        return Venue.fromJson(r.data as Map<String, dynamic>);
      });

  Future<Venue> create(Venue v) async {
    final result = await guard(() async {
      final r = await _dio.post('/venues', data: {
        'name': v.name,
        'address': v.address,
        'surface': v.surface,
        'capacity': v.capacity,
      });
      return Venue.fromJson(r.data as Map<String, dynamic>);
    });
    _cache = null;
    return result;
  }

  Future<Venue> update(Venue v) async {
    final result = await guard(() async {
      final r = await _dio.put('/venues/${v.id}', data: {
        'name': v.name,
        'address': v.address,
        'surface': v.surface,
        'capacity': v.capacity,
      });
      return Venue.fromJson(r.data as Map<String, dynamic>);
    });
    _cache = null;
    return result;
  }

  Future<void> delete(int id) async {
    await guard(() => _dio.delete('/venues/$id'));
    _cache = null;
  }

  Future<int> deleteMany(List<int> ids) async {
    final deleted = await guard(() async {
      final r = await _dio.post('/venues/bulk-delete', data: {'ids': ids});
      return (r.data as Map<String, dynamic>)['deleted'] as int? ?? 0;
    });
    _cache = null;
    return deleted;
  }

  Future<int> countGroups(int venueId) => guard(() async {
        final r = await _dio.get('/groups',
            queryParameters: {'venueId': venueId, 'size': 1});
        final data = r.data as Map<String, dynamic>;
        return data['total'] as int? ?? 0;
      });
}

class ApiGroupRepository {
  final Dio _dio;
  ApiGroupRepository(this._dio);

  Future<List<TrainingGroup>> all() => guard(() async {
        final r = await _dio.get('/groups', queryParameters: {'size': 100});
        final data = r.data as Map<String, dynamic>;
        return (data['items'] as List)
            .whereType<Map<String, dynamic>>()
            .map(TrainingGroup.fromJson)
            .toList();
      });

  Future<List<TrainingGroup>> byVenue(int venueId) => guard(() async {
        final r = await _dio.get('/groups',
            queryParameters: {'venueId': venueId, 'size': 100});
        final data = r.data as Map<String, dynamic>;
        return (data['items'] as List)
            .whereType<Map<String, dynamic>>()
            .map(TrainingGroup.fromJson)
            .toList();
      });

  Future<TrainingGroup?> byId(int id) => guard(() async {
        final r = await _dio.get('/groups/$id');
        return TrainingGroup.fromJson(r.data as Map<String, dynamic>);
      });

  Future<TrainingGroup> create(TrainingGroup g) => guard(() async {
        final r = await _dio.post('/groups', data: {
          'name': g.name,
          'instructorId': g.instructorId,
          'venueId': g.venueId,
          'level': g.level,
          'maxDogs': g.maxDogs,
        });
        return TrainingGroup.fromJson(r.data as Map<String, dynamic>);
      });

  Future<TrainingGroup> update(TrainingGroup g) => guard(() async {
        final r = await _dio.put('/groups/${g.id}', data: {
          'name': g.name,
          'instructorId': g.instructorId,
          'venueId': g.venueId,
          'level': g.level,
          'maxDogs': g.maxDogs,
        });
        return TrainingGroup.fromJson(r.data as Map<String, dynamic>);
      });

  Future<void> delete(int id) => guard(() => _dio.delete('/groups/$id'));

  Future<int> deleteMany(List<int> ids) => guard(() async {
        final r = await _dio.post('/groups/bulk-delete', data: {'ids': ids});
        return (r.data as Map<String, dynamic>)['deleted'] as int? ?? 0;
      });
}

class ApiInstructorRepository {
  final Dio _dio;
  ApiInstructorRepository(this._dio);
  List<Instructor>? _cache;

  Future<List<Instructor>> all() async {
    if (_cache != null) return [..._cache!];
    final result = await guard(() async {
      final r = await _dio.get('/instructors', queryParameters: {'size': 100});
      final data = r.data as Map<String, dynamic>;
      return (data['items'] as List)
          .whereType<Map<String, dynamic>>()
          .map(Instructor.fromJson)
          .toList();
    });
    _cache = result;
    return [...result];
  }

  Future<Instructor?> byId(int id) => guard(() async {
        final r = await _dio.get('/instructors/$id');
        return Instructor.fromJson(r.data as Map<String, dynamic>);
      });

  Future<Instructor> create(Instructor i) async {
    final result = await guard(() async {
      final r = await _dio.post('/instructors', data: {
        'userId': i.userId,
        'specialization': i.specialization,
        'experienceYears': i.experienceYears,
      });
      return Instructor.fromJson(r.data as Map<String, dynamic>);
    });
    _cache = null;
    return result;
  }

  Future<Instructor> update(Instructor i) async {
    final result = await guard(() async {
      final r = await _dio.put('/instructors/${i.id}', data: {
        'userId': i.userId,
        'specialization': i.specialization,
        'experienceYears': i.experienceYears,
      });
      return Instructor.fromJson(r.data as Map<String, dynamic>);
    });
    _cache = null;
    return result;
  }

  Future<void> delete(int id) async {
    await guard(() => _dio.delete('/instructors/$id'));
    _cache = null;
  }

  Future<int> deleteMany(List<int> ids) async {
    final deleted = await guard(() async {
      final r =
          await _dio.post('/instructors/bulk-delete', data: {'ids': ids});
      return (r.data as Map<String, dynamic>)['deleted'] as int? ?? 0;
    });
    _cache = null;
    return deleted;
  }

  Future<bool> userTaken(int userId, {int? excludeId}) async {
    final list = await all();
    return list.any((i) => i.userId == userId && i.id != excludeId);
  }
}

class ApiCompetitionRepository {
  final Dio _dio;
  ApiCompetitionRepository(this._dio);

  Future<List<Competition>> all() => guard(() async {
        final r = await _dio.get('/competitions', queryParameters: {'size': 100});
        final data = r.data as Map<String, dynamic>;
        return (data['items'] as List)
            .whereType<Map<String, dynamic>>()
            .map(Competition.fromJson)
            .toList();
      });

  Future<Competition?> byId(int id) => guard(() async {
        final r = await _dio.get('/competitions/$id');
        return Competition.fromJson(r.data as Map<String, dynamic>);
      });

  Future<List<Map<String, dynamic>>> entries(int competitionId) =>
      guard(() async {
        final r = await _dio.get('/competition_entries', queryParameters: {
          'competitionId': competitionId,
          'size': 100,
        });
        final data = r.data as Map<String, dynamic>;
        return (data['items'] as List).whereType<Map<String, dynamic>>().toList();
      });

  Future<Competition> create(Competition c, List<int> dogIds) =>
      guard(() async {
        final r = await _dio.post('/competitions', data: {
          'title': c.title,
          'date': c.date.toIso8601String(),
          'venueId': c.venueId,
          'discipline': c.discipline,
          'dogIds': dogIds,
        });
        return Competition.fromJson(r.data as Map<String, dynamic>);
      });

  Future<Competition> update(Competition c, List<int> dogIds) =>
      guard(() async {
        final r = await _dio.put('/competitions/${c.id}', data: {
          'title': c.title,
          'date': c.date.toIso8601String(),
          'venueId': c.venueId,
          'discipline': c.discipline,
          'dogIds': dogIds,
        });
        return Competition.fromJson(r.data as Map<String, dynamic>);
      });

  Future<void> delete(int id) => guard(() => _dio.delete('/competitions/$id'));

  Future<int> deleteMany(List<int> ids) => guard(() async {
        final r =
            await _dio.post('/competitions/bulk-delete', data: {'ids': ids});
        return (r.data as Map<String, dynamic>)['deleted'] as int? ?? 0;
      });
}