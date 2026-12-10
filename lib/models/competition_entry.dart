enum EntryStatus { pending, approved, rejected, completed }

class CompetitionEntry {
  final int id;
  final int competitionId;
  final int dogId;
  final EntryStatus status;
  final double? score;
  final int? place;
  const CompetitionEntry({
    required this.id,
    required this.competitionId,
    required this.dogId,
    required this.status,
    this.score,
    this.place,
  });

  CompetitionEntry copyWith({EntryStatus? status, double? score, int? place}) {
    return CompetitionEntry(
      id: id,
      competitionId: competitionId,
      dogId: dogId,
      status: status ?? this.status,
      score: score ?? this.score,
      place: place ?? this.place,
    );
  }
}
