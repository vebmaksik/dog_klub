import '../models/dog.dart';
import '../models/page_result.dart';
import '../models/queries.dart';

abstract interface class DogRepository {
  Future<PageResult<Dog>> find(DogQuery query);
  Future<Dog?> findById(String id);
  Future<Dog> create(Dog dog);
  Future<Dog> update(Dog dog);
  Future<void> softDelete(String id);
  Future<void> deleteMany(List<String> ids);
  Future<void> restore(String id);
}