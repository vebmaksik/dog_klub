import 'package:dio/dio.dart';
import '../models/dog.dart';
import '../models/page_result.dart';
import '../models/queries.dart';

abstract interface class DogRepository {
  Future<PageResult<Dog>> find(DogQuery query, {CancelToken? cancelToken});
  Future<Dog?> findById(int id);
  Future<Dog> create(Dog dog);
  Future<Dog> update(Dog dog);
  Future<void> softDelete(int id);
  Future<void> restore(int id);
}