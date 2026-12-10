import 'package:flutter/foundation.dart';
import '../models/training_group.dart';
import '../models/venue.dart';
import '../repositories/persistent_repositories.dart';

class TrainingListNotifier extends ChangeNotifier {
  final PersistentGroupRepository _groups;
  final PersistentVenueRepository _venues;
  TrainingListNotifier(this._groups, this._venues);

  List<TrainingGroup> _allGroups = [];
  List<Venue> _venuesList = [];
  int? _selectedVenueId;
  bool _loading = true;

  List<TrainingGroup> get groups => _selectedVenueId == null
      ? _allGroups
      : _allGroups.where((g) => g.venueId == _selectedVenueId).toList();
  List<Venue> get venues => _venuesList;
  int? get selectedVenueId => _selectedVenueId;
  bool get loading => _loading;

  Future<void> load() async {
    _loading = true;
    notifyListeners();
    _allGroups = await _groups.all();
    _venuesList = await _venues.all();
    _loading = false;
    notifyListeners();
  }

  void selectVenue(int? id) {
    _selectedVenueId = id;
    notifyListeners();
  }
}
