import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../core/api_exceptions.dart';
import '../models/dog.dart';
import '../models/page_result.dart';
import '../models/queries.dart';
import '../repositories/dog_repository.dart';

enum LoadStatus { idle, loading, success, error }

class DogListNotifier extends ChangeNotifier {
  final DogRepository _repository;
  DogListNotifier(this._repository);

  DogQuery _query = const DogQuery();
  PageResult<Dog> _result = PageResult.empty();
  LoadStatus _status = LoadStatus.idle;
  String? _error;
  final Set<int> _selected = {};
  CancelToken? _cancelToken;

  DogQuery get query => _query;
  PageResult<Dog> get result => _result;
  LoadStatus get status => _status;
  String? get error => _error;
  Set<int> get selected => Set.unmodifiable(_selected);
  bool get hasSelection => _selected.isNotEmpty;

  Future<void> load() async {
    _cancelToken?.cancel('Новый запрос');
    _cancelToken = CancelToken();
    _status = LoadStatus.loading;
    _error = null;
    notifyListeners();
    try {
      _result = await _repository.find(_query, cancelToken: _cancelToken);
      _status = LoadStatus.success;
    } on ApiException catch (e) {
      _error = e.message;
      _status = LoadStatus.error;
    } catch (_) {
      _status = LoadStatus.error;
      _error = 'Не удалось загрузить список';
    }
    notifyListeners();
  }

  Future<void> refresh() => load();

  Future<void> applyQuery(DogQuery next) async {
    _query = next;
    _selected.clear();
    await load();
  }

  Future<void> deleteDog(int id) async {
    await _repository.softDelete(id);
    _selected.remove(id);
    await load();
  }

  Future<void> restoreDog(int id) async {
    await _repository.restore(id);
    await load();
  }

  void toggleSelection(int id) {
    _selected.contains(id) ? _selected.remove(id) : _selected.add(id);
    notifyListeners();
  }

  void clearSelection() {
    _selected.clear();
    notifyListeners();
  }
}