import 'package:flutter/foundation.dart';
import '../core/api_exceptions.dart';
import '../models/competition.dart';
import '../models/competition_entry.dart';
import '../repositories/api_repositories.dart';

class CompetitionListNotifier extends ChangeNotifier {
  final ApiCompetitionRepository _repository;
  CompetitionListNotifier(this._repository);

  List<Competition> _items = [];
  final Map<int, List<CompetitionEntry>> _entries = {};
  final Set<int> _expanded = {};
  bool _loading = false;
  String? _error;

  List<Competition> get result => _items;
  Map<int, List<CompetitionEntry>> get entries => _entries;
  bool get loading => _loading;
  String? get error => _error;

  bool isExpanded(int competitionId) => _expanded.contains(competitionId);

  Future<void> load() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _items = await _repository.all();
    } on ApiException catch (e) {
      _error = e.message;
    }
    _loading = false;
    notifyListeners();
  }

  Future<void> toggleEntries(int competitionId) async {
    if (_expanded.contains(competitionId)) {
      _expanded.remove(competitionId);
      notifyListeners();
      return;
    }
    try {
      final raw = await _repository.entries(competitionId);
      _entries[competitionId] = raw
          .map((j) => CompetitionEntry(
                id: j['id'] as int? ?? 0,
                competitionId: j['competitionId'] as int? ?? 0,
                dogId: j['dogId'] as int? ?? 0,
                status: EntryStatus.values.firstWhere(
                  (s) => s.name == (j['status'] as String? ?? 'pending'),
                  orElse: () => EntryStatus.pending,
                ),
                score: (j['score'] as num?)?.toDouble(),
                place: j['place'] as int?,
              ))
          .toList();
      _expanded.add(competitionId);
    } on ApiException catch (e) {
      _error = e.message;
    }
    notifyListeners();
  }

  Future<void> refresh() => load();
}