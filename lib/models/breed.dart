class Breed {
  final int id;
  final String name;
  final String group;

  const Breed({required this.id, required this.name, required this.group});

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'group': group};

  factory Breed.fromJson(Map<String, dynamic> json) => Breed(
    id: json['id'] as int? ?? 0,
    name: json['name'] as String? ?? '',
    group: json['group'] as String? ?? '',
  );

  Breed copyWith({String? name, String? group}) =>
      Breed(id: id, name: name ?? this.name, group: group ?? this.group);
}
