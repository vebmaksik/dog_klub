class Instructor {
  final int id;
  final int userId;
  final String specialization;
  final int experienceYears;

  const Instructor({
    required this.id,
    required this.userId,
    required this.specialization,
    required this.experienceYears,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'userId': userId,
    'specialization': specialization,
    'experienceYears': experienceYears,
  };

  factory Instructor.fromJson(Map<String, dynamic> json) => Instructor(
    id: json['id'] as int? ?? 0,
    userId: json['userId'] as int? ?? 0,
    specialization: json['specialization'] as String? ?? '',
    experienceYears: json['experienceYears'] as int? ?? 0,
  );

  Instructor copyWith({
    int? userId,
    String? specialization,
    int? experienceYears,
  }) => Instructor(
    id: id,
    userId: userId ?? this.userId,
    specialization: specialization ?? this.specialization,
    experienceYears: experienceYears ?? this.experienceYears,
  );
}
