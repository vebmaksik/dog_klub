import '../core/pb_client.dart';
import '../models/dog.dart';
import '../models/page_result.dart';
import '../models/queries.dart';
import 'dog_repository.dart';

class PbDogRepository implements DogRepository {
  @override
  Future<PageResult<Dog>> find(DogQuery q) async {
    final filters = <String>[];
    if (q.search.isNotEmpty) {
      final s = q.search.replaceAll('"', '\\"');
      filters.add('(name ~ "$s" || notes ~ "$s")');
    }
    if (q.breedId != null && q.breedId!.isNotEmpty) {
      filters.add('breed = "${q.breedId}"');
    }
    if (q.ownerId != null && q.ownerId!.isNotEmpty) {
      filters.add('owner = "${q.ownerId}"');
    }

    final sortField = q.sortField == 'age' ? 'birthDate' : q.sortField;
    final records = await pb.collection('dogs').getList(
          page: q.page,
          perPage: q.size,
          filter: filters.join(' && '),
          sort: '${q.sortAscending ? '' : '-'}$sortField',
          expand: 'breed,owner',
        );
    return PageResult(
      items: records.items.map(Dog.fromRecord).toList(),
      page: records.page,
      size: records.perPage,
      total: records.totalItems,
    );
  }

  @override
  Future<Dog?> findById(String id) async {
    try {
      final r = await pb.collection('dogs').getOne(id, expand: 'breed,owner');
      return Dog.fromRecord(r);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<Dog> create(Dog dog) async {
    final r = await pb.collection('dogs').create(body: {
      'name': dog.name,
      'birthDate': dog.birthDate.toIso8601String().split('T').first,
      'notes': dog.notes ?? '',
      'breed': dog.breedId,
      'owner': dog.ownerId,
    });
    return Dog.fromRecord(r);
  }

  @override
  Future<Dog> update(Dog dog) async {
    final r = await pb.collection('dogs').update(dog.id, body: {
      'name': dog.name,
      'birthDate': dog.birthDate.toIso8601String().split('T').first,
      'notes': dog.notes ?? '',
      'breed': dog.breedId,
      'owner': dog.ownerId,
    });
    return Dog.fromRecord(r);
  }

  @override
  Future<void> softDelete(String id) async {
    await pb.collection('dogs').delete(id);
  }

  @override
  Future<void> restore(String id) async {
    // Восстановление недоступно без мягкого удаления
  }

  @override
  Future<void> deleteMany(List<String> ids) async {
    for (final id in ids) {
      await pb.collection('dogs').delete(id);
    }
  }
}