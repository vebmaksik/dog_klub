class TrainingGroup {
  final int id;
  final String name;
  final int instructorId;
  final int venueId;
  final String level;
  final int maxDogs;

  const TrainingGroup({
    required this.id,
    required this.name,
    required this.instructorId,
    required this.venueId,
    required this.level,
    required this.maxDogs,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'instructorId': instructorId,
    'venueId': venueId,
    'level': level,
    'maxDogs': maxDogs,
  };

  factory TrainingGroup.fromJson(Map<String, dynamic> json) => TrainingGroup(
    id: json['id'] as int? ?? 0,
    name: json['name'] as String? ?? '',
    instructorId: json['instructorId'] as int? ?? 0,
    venueId: json['venueId'] as int? ?? 0,
    level: json['level'] as String? ?? '',
    maxDogs: json['maxDogs'] as int? ?? 0,
  );

  TrainingGroup copyWith({
    String? name,
    int? instructorId,
    int? venueId,
    String? level,
    int? maxDogs,
  }) => TrainingGroup(
    id: id,
    name: name ?? this.name,
    instructorId: instructorId ?? this.instructorId,
    venueId: venueId ?? this.venueId,
    level: level ?? this.level,
    maxDogs: maxDogs ?? this.maxDogs,
  );
}
