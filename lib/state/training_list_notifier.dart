import 'package:flutter/foundation.dart';
import '../models/lesson.dart';
import '../models/training_group.dart';
import '../models/venue.dart';
import '../repositories/training_repository.dart';

class TrainingListNotifier extends ChangeNotifier {
  final TrainingRepository _repository;
  TrainingListNotifier(this._repository);

  List<TrainingGroup> _groups = [];
  List<Lesson> _lessons = [];
  List<Venue> _venues = [];
  int? _selectedGroupId;
  bool _loading = true;

  List<TrainingGroup> get groups => _groups;
  List<Lesson> get lessons => _lessons;
  List<Venue> get venues => _venues;
  int? get selectedGroupId => _selectedGroupId;
  bool get loading => _loading;

  Future<void> load() async {
    _loading = true;
    notifyListeners();
    _groups = await _repository.groups();
    _venues = await _repository.venues();
    _lessons = await _repository.lessons(groupId: _selectedGroupId);
    _loading = false;
    notifyListeners();
  }

  Future<void> selectGroup(int? id) async {
    _selectedGroupId = id;
    _lessons = await _repository.lessons(groupId: id);
    notifyListeners();
  }
}
