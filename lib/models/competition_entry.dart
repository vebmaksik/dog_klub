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

  Map<String, dynamic> toJson() => {
    'id': id,
    'competitionId': competitionId,
    'dogId': dogId,
    'status': status.name,
    'score': score,
    'place': place,
  };

  factory CompetitionEntry.fromJson(Map<String, dynamic> json) =>
      CompetitionEntry(
        id: json['id'] as int? ?? 0,
        competitionId: json['competitionId'] as int? ?? 0,
        dogId: json['dogId'] as int? ?? 0,
        status: EntryStatus.values.firstWhere(
          (s) => s.name == (json['status'] as String? ?? 'pending'),
          orElse: () => EntryStatus.pending,
        ),
        score: (json['score'] as num?)?.toDouble(),
        place: json['place'] as int?,
      );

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
