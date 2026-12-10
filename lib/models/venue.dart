class Venue {
  final int id;
  final String name;
  final String address;
  final String surface;
  final int capacity;

  const Venue({
    required this.id,
    required this.name,
    required this.address,
    required this.surface,
    required this.capacity,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'address': address,
    'surface': surface,
    'capacity': capacity,
  };

  factory Venue.fromJson(Map<String, dynamic> json) => Venue(
    id: json['id'] as int? ?? 0,
    name: json['name'] as String? ?? '',
    address: json['address'] as String? ?? '',
    surface: json['surface'] as String? ?? '',
    capacity: json['capacity'] as int? ?? 0,
  );

  Venue copyWith({
    String? name,
    String? address,
    String? surface,
    int? capacity,
  }) => Venue(
    id: id,
    name: name ?? this.name,
    address: address ?? this.address,
    surface: surface ?? this.surface,
    capacity: capacity ?? this.capacity,
  );
}
