import 'package:flutter/foundation.dart';
import '../core/api_exceptions.dart';
import '../models/training_group.dart';
import '../models/venue.dart';
import '../repositories/api_repositories.dart';

class TrainingListNotifier extends ChangeNotifier {
  final ApiGroupRepository _groups;
  final ApiVenueRepository _venues;
  TrainingListNotifier(this._groups, this._venues);

  List<TrainingGroup> _allGroups = [];
  List<Venue> _venuesList = [];
  int? _selectedVenueId;
  bool _loading = true;
  String? _error;

  List<TrainingGroup> get groups => _selectedVenueId == null
      ? _allGroups
      : _allGroups.where((g) => g.venueId == _selectedVenueId).toList();
  List<Venue> get venues => _venuesList;
  int? get selectedVenueId => _selectedVenueId;
  bool get loading => _loading;
  String? get error => _error;

  Future<void> load() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _allGroups = await _groups.all();
      _venuesList = await _venues.all();
    } on ApiException catch (e) {
      _error = e.message;
    }
    _loading = false;
    notifyListeners();
  }

  void selectVenue(int? id) {
    _selectedVenueId = id;
    notifyListeners();
  }
}