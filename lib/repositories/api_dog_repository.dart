import 'package:dio/dio.dart';
import '../core/api_exceptions.dart';
import '../models/dog.dart';
import '../models/page_result.dart';
import '../models/queries.dart';
import 'dog_repository.dart';

class ApiDogRepository implements DogRepository {
  final Dio _dio;
  ApiDogRepository(this._dio);

  @override
  Future<PageResult<Dog>> find(DogQuery q, {CancelToken? cancelToken}) =>
      guard(() async {
        final response = await _dio.get(
          '/dogs',
          queryParameters: {
            if (q.search.trim().isNotEmpty) 'search': q.search.trim(),
            if (q.breedId != null) 'breedId': q.breedId,
            if (q.ownerId != null) 'ownerId': q.ownerId,
            'sort': '${q.sortField},${q.sortAscending ? 'asc' : 'desc'}',
            'page': q.page,
            'size': q.size,
            if (q.includeDeleted) 'includeDeleted': true,
          },
          cancelToken: cancelToken,
        );
        final data = response.data as Map<String, dynamic>;
        return PageResult(
          items: (data['items'] as List)
              .whereType<Map<String, dynamic>>()
              .map(Dog.fromJson)
              .toList(),
          page: data['page'] as int? ?? 1,
          size: data['size'] as int? ?? q.size,
          total: data['total'] as int? ?? 0,
        );
      });

  @override
  Future<Dog?> findById(int id) => guard(() async {
        final response = await _dio.get('/dogs/$id');
        return Dog.fromJson(response.data as Map<String, dynamic>);
      });

  @override
  Future<Dog> create(Dog dog) => guard(() async {
        final response = await _dio.post('/dogs', data: {
          'name': dog.name,
          'breedId': dog.breedId,
          'birthDate': dog.birthDate.toIso8601String(),
          'ownerId': dog.ownerId,
          'notes': dog.notes,
        });
        return Dog.fromJson(response.data as Map<String, dynamic>);
      });

  @override
  Future<Dog> update(Dog dog) => guard(() async {
        final response = await _dio.put('/dogs/${dog.id}', data: {
          'name': dog.name,
          'breedId': dog.breedId,
          'birthDate': dog.birthDate.toIso8601String(),
          'ownerId': dog.ownerId,
          'notes': dog.notes,
        });
        return Dog.fromJson(response.data as Map<String, dynamic>);
      });

  @override
  Future<void> softDelete(int id) => guard(() => _dio.delete('/dogs/$id'));

  @override
  Future<void> restore(int id) => guard(() => _dio.post('/dogs/$id/restore'));

  Future<int> softDeleteMany(List<int> ids) => guard(() async {
        final response =
            await _dio.post('/dogs/bulk-delete', data: {'ids': ids});
        return (response.data as Map<String, dynamic>)['deleted'] as int? ?? 0;
      });
}