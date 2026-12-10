import '../models/competition.dart';
import '../models/competition_entry.dart';
import '../models/page_result.dart';
import '../models/queries.dart';

abstract interface class CompetitionRepository {
  Future<PageResult<Competition>> find(CompetitionQuery query);
  Future<List<CompetitionEntry>> entries(int competitionId);
}
