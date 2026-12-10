class Dog {
  final int id;
  final String name;
  final int breedId;
  final DateTime birthDate;
  final int ownerId;
  final String? notes;
  final DateTime? deletedAt;

  const Dog({
    required this.id,
    required this.name,
    required this.breedId,
    required this.birthDate,
    required this.ownerId,
    this.notes,
    this.deletedAt,
  });

  bool get isDeleted => deletedAt != null;

  int get ageMonths {
    final now = DateTime.now();
    return (now.year - birthDate.year) * 12 + now.month - birthDate.month;
  }

  Dog copyWith({
    String? name,
    int? breedId,
    DateTime? birthDate,
    int? ownerId,
    String? notes,
    DateTime? deletedAt,
    bool clearDeletedAt = false,
  }) {
    return Dog(
      id: id,
      name: name ?? this.name,
      breedId: breedId ?? this.breedId,
      birthDate: birthDate ?? this.birthDate,
      ownerId: ownerId ?? this.ownerId,
      notes: notes ?? this.notes,
      deletedAt: clearDeletedAt ? null : (deletedAt ?? this.deletedAt),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'breedId': breedId,
    'birthDate': birthDate.toIso8601String(),
    'ownerId': ownerId,
    'notes': notes,
    'deletedAt': deletedAt?.toIso8601String(),
  };

  factory Dog.fromJson(Map<String, dynamic> json) => Dog(
    id: json['id'] as int? ?? 0,
    name: json['name'] as String? ?? '',
    breedId: json['breedId'] as int? ?? 0,
    birthDate:
        DateTime.tryParse(json['birthDate'] as String? ?? '') ??
        DateTime(2020, 1, 1),
    ownerId: json['ownerId'] as int? ?? 0,
    notes: json['notes'] as String?,
    deletedAt: json['deletedAt'] == null
        ? null
        : DateTime.tryParse(json['deletedAt'] as String),
  );
}
