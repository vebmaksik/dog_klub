const _unset = Object();

class DogQuery {
  final String search;
  final int? breedId;
  final int? ownerId;
  final bool includeDeleted;
  final String sortField;
  final bool sortAscending;
  final int page;
  final int size;

  const DogQuery({
    this.search = '',
    this.breedId,
    this.ownerId,
    this.includeDeleted = false,
    this.sortField = 'name',
    this.sortAscending = true,
    this.page = 1,
    this.size = 10,
  });

  DogQuery copyWith({
    String? search,
    Object? breedId = _unset,
    Object? ownerId = _unset,
    bool? includeDeleted,
    String? sortField,
    bool? sortAscending,
    int? page,
    int? size,
  }) {
    return DogQuery(
      search: search ?? this.search,
      breedId: breedId == _unset ? this.breedId : breedId as int?,
      ownerId: ownerId == _unset ? this.ownerId : ownerId as int?,
      includeDeleted: includeDeleted ?? this.includeDeleted,
      sortField: sortField ?? this.sortField,
      sortAscending: sortAscending ?? this.sortAscending,
      page: page ?? 1,
      size: size ?? this.size,
    );
  }

  Map<String, String> toQueryParameters() {
    final map = <String, String>{};
    if (search.isNotEmpty) map['search'] = search;
    if (breedId != null) map['breedId'] = '$breedId';
    if (ownerId != null) map['ownerId'] = '$ownerId';
    if (includeDeleted) map['includeDeleted'] = 'true';
    if (sortField != 'name') map['sort'] = sortField;
    if (!sortAscending) map['dir'] = 'desc';
    if (page != 1) map['page'] = '$page';
    if (size != 10) map['size'] = '$size';
    return map;
  }

  factory DogQuery.fromQueryParameters(Map<String, String> p) {
    return DogQuery(
      search: p['search'] ?? '',
      breedId: int.tryParse(p['breedId'] ?? ''),
      ownerId: int.tryParse(p['ownerId'] ?? ''),
      includeDeleted: p['includeDeleted'] == 'true',
      sortField: p['sort'] ?? 'name',
      sortAscending: (p['dir'] ?? 'asc') != 'desc',
      page: int.tryParse(p['page'] ?? '') ?? 1,
      size: int.tryParse(p['size'] ?? '') ?? 10,
    );
  }
}

class CompetitionQuery {
  final String search;
  final int? venueId;
  final String? discipline;
  final int page;
  final int size;

  const CompetitionQuery({
    this.search = '',
    this.venueId,
    this.discipline,
    this.page = 1,
    this.size = 10,
  });

  CompetitionQuery copyWith({
    String? search,
    Object? venueId = _unset,
    Object? discipline = _unset,
    int? page,
    int? size,
  }) {
    return CompetitionQuery(
      search: search ?? this.search,
      venueId: venueId == _unset ? this.venueId : venueId as int?,
      discipline: discipline == _unset
          ? this.discipline
          : discipline as String?,
      page: page ?? 1,
      size: size ?? this.size,
    );
  }
}
