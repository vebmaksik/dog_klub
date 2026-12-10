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
}
