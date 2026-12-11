import 'package:pocketbase/pocketbase.dart';

class Dog {
  final String id;
  final String name;
  final String breedId;
  final DateTime birthDate;
  final String ownerId;
  final String? notes;
  final String breedName;
  final String ownerName;

  const Dog({
    required this.id,
    required this.name,
    required this.breedId,
    required this.birthDate,
    required this.ownerId,
    this.notes,
    this.breedName = '',
    this.ownerName = '',
  });

  int get ageMonths {
    final now = DateTime.now();
    return (now.year - birthDate.year) * 12 + now.month - birthDate.month;
  }

  factory Dog.fromRecord(RecordModel r) {
    // В PocketBase 0.26+ get<T> возвращает non-nullable значение
    final breed = r.get<RecordModel>('expand.breed');
    final owner = r.get<RecordModel>('expand.owner');
    
    DateTime parsedBirthDate = DateTime.now();
    final dateStr = r.getStringValue('birthDate');
    if (dateStr.isNotEmpty) {
      parsedBirthDate = DateTime.tryParse(dateStr) ?? DateTime.now();
    }

    // Проверка breed != null больше не нужна, так как breed теперь non-nullable,
    // но если связанное поле пустое, SDK может вернуть пустую модель.
    return Dog(
      id: r.id,
      name: r.getStringValue('name'),
      breedId: r.getStringValue('breed').isEmpty ? breed.id : r.getStringValue('breed'),
      birthDate: parsedBirthDate,
      ownerId: r.getStringValue('owner').isEmpty ? owner.id : r.getStringValue('owner'),
      notes: r.getStringValue('notes').isEmpty ? null : r.getStringValue('notes'),
      breedName: breed.getStringValue('name'),
      ownerName: owner.getStringValue('fullName'),
    );
  }

  Dog copyWith({
    String? name,
    String? breedId,
    DateTime? birthDate,
    String? ownerId,
    String? notes,
  }) =>
      Dog(
        id: id,
        name: name ?? this.name,
        breedId: breedId ?? this.breedId,
        birthDate: birthDate ?? this.birthDate,
        ownerId: ownerId ?? this.ownerId,
        notes: notes ?? this.notes,
        breedName: breedName,
        ownerName: ownerName,
      );
}