import 'package:flutter/foundation.dart';
import '../models/competition.dart';
import '../models/competition_entry.dart';
import '../models/page_result.dart';
import '../models/queries.dart';
import '../repositories/competition_repository.dart';

class CompetitionListNotifier extends ChangeNotifier {
  final CompetitionRepository _repository;
  CompetitionListNotifier(this._repository);

  CompetitionQuery _query = const CompetitionQuery();
  PageResult<Competition> _result = PageResult.empty();
  final Map<int, List<CompetitionEntry>> _entries = {};
  final Set<int> _expanded = {};
  bool _loading = false;

  CompetitionQuery get query => _query;
  PageResult<Competition> get result => _result;
  Map<int, List<CompetitionEntry>> get entries => _entries;
  bool get loading => _loading;

  bool isExpanded(int competitionId) => _expanded.contains(competitionId);

  Future<void> load() async {
    _loading = true;
    notifyListeners();
    _result = await _repository.find(_query);
    _loading = false;
    notifyListeners();
  }

  Future<void> applyQuery(CompetitionQuery next) async {
    _query = next;
    await load();
  }

  Future<void> toggleEntries(int competitionId) async {
    if (_expanded.contains(competitionId)) {
      _expanded.remove(competitionId);
      notifyListeners();
      return;
    }
    if (!_entries.containsKey(competitionId)) {
      _entries[competitionId] = await _repository.entries(competitionId);
    }
    _expanded.add(competitionId);
    notifyListeners();
  }
}
