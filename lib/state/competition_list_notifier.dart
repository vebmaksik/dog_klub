import 'package:flutter/foundation.dart';
import '../models/competition.dart';
import '../models/competition_entry.dart';
import '../repositories/persistent_repositories.dart';

class CompetitionListNotifier extends ChangeNotifier {
  final PersistentCompetitionRepository _repository;
  CompetitionListNotifier(this._repository);

  List<Competition> _items = [];
  final Map<int, List<CompetitionEntry>> _entries = {};
  final Set<int> _expanded = {};
  bool _loading = false;

  List<Competition> get result => _items;
  Map<int, List<CompetitionEntry>> get entries => _entries;
  bool get loading => _loading;

  bool isExpanded(int competitionId) => _expanded.contains(competitionId);

  Future<void> load() async {
    _loading = true;
    notifyListeners();
    _items = await _repository.all();
    _loading = false;
    notifyListeners();
  }

  Future<void> toggleEntries(int competitionId) async {
    if (_expanded.contains(competitionId)) {
      _expanded.remove(competitionId);
      notifyListeners();
      return;
    }
    _entries[competitionId] = await _repository.entries(competitionId);
    _expanded.add(competitionId);
    notifyListeners();
  }

  Future<void> refresh() => load();
}
