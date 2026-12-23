import 'dart:convert';

/// A place where appointments happen (hospital, laboratory), with an
/// optional address for « Itinéraire ».
class CarePlace {
  const CarePlace({required this.id, required this.name, this.address = ''});

  final int id;
  final String name;
  final String address;

  /// What the maps app searches for: the address, else the name.
  String get query => address.trim().isEmpty ? name.trim() : address.trim();

  Map<String, Object> toJson() => {
    'id': id,
    'name': name,
    if (address.isNotEmpty) 'address': address,
  };

  static CarePlace? fromJson(Object? json) {
    if (json is! Map) return null;
    final id = json['id'];
    if (id is! int) return null;
    return CarePlace(
      id: id,
      name: '${json['name'] ?? ''}',
      address: '${json['address'] ?? ''}',
    );
  }
}

String encodeCarePlaces(List<CarePlace> places) =>
    jsonEncode([for (final p in places) p.toJson()]);

List<CarePlace> decodeCarePlaces(String? raw) {
  if (raw == null || raw.isEmpty) return const [];
  try {
    final list = jsonDecode(raw);
    if (list is! List) return const [];
    return [for (final e in list) ?CarePlace.fromJson(e)];
  } on FormatException {
    return const [];
  }
}

/// The saved place named [name] (case and spaces ignored), if any.
CarePlace? placeNamed(List<CarePlace> places, String? name) {
  final key = name?.trim().toLowerCase() ?? '';
  if (key.isEmpty) return null;
  for (final p in places) {
    if (p.name.trim().toLowerCase() == key) return p;
  }
  return null;
}
