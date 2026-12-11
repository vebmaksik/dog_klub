import 'package:flutter/foundation.dart';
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
  final Set<String> _selected = {};

  DogQuery get query => _query;
  PageResult<Dog> get result => _result;
  LoadStatus get status => _status;
  String? get error => _error;
  Set<String> get selected => Set.unmodifiable(_selected);
  bool get hasSelection => _selected.isNotEmpty;

  Future<void> load() async {
    _status = LoadStatus.loading;
    _error = null;
    notifyListeners();
    try {
      _result = await _repository.find(_query);
      _status = LoadStatus.success;
    } catch (e) {
      _error = e.toString();
      _status = LoadStatus.error;
    }
    notifyListeners();
  }

  Future<void> refresh() => load();

  Future<void> applyQuery(DogQuery next) async {
    _query = next;
    _selected.clear();
    await load();
  }

  Future<void> deleteDog(String id) async {
    await _repository.softDelete(id);
    _selected.remove(id);
    await load();
  }

  Future<void> restoreDog(String id) async {
    await _repository.restore(id);
    await load();
  }

  Future<void> deleteSelected() async {
    final ids = _selected.toList();
    await _repository.deleteMany(ids);
    _selected.clear();
    await load();
  }

  void toggleSelection(String id) {
    _selected.contains(id) ? _selected.remove(id) : _selected.add(id);
    notifyListeners();
  }

  void clearSelection() {
    _selected.clear();
    notifyListeners();
  }
}