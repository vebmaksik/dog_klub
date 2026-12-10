class Competition {
  final int id;
  final String title;
  final DateTime date;
  final int venueId;
  final String discipline;

  const Competition({
    required this.id,
    required this.title,
    required this.date,
    required this.venueId,
    required this.discipline,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'date': date.toIso8601String(),
    'venueId': venueId,
    'discipline': discipline,
  };

  factory Competition.fromJson(Map<String, dynamic> json) => Competition(
    id: json['id'] as int? ?? 0,
    title: json['title'] as String? ?? '',
    date:
        DateTime.tryParse(json['date'] as String? ?? '') ??
        DateTime(2026, 1, 1),
    venueId: json['venueId'] as int? ?? 0,
    discipline: json['discipline'] as String? ?? '',
  );

  Competition copyWith({
    String? title,
    DateTime? date,
    int? venueId,
    String? discipline,
  }) => Competition(
    id: id,
    title: title ?? this.title,
    date: date ?? this.date,
    venueId: venueId ?? this.venueId,
    discipline: discipline ?? this.discipline,
  );
}
