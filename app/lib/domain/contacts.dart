import 'dart:convert';

/// Kind of care contact (21-reglages-retenus).
enum ContactRole {
  nephrologist,
  nurse,
  dietitian,
  pharmacy,
  laboratory,
  psychologist,
  gp,
  socialWorker,
  other,
}

/// A care contact other than the main transplant team.
class Contact {
  const Contact({
    required this.id,
    required this.role,
    required this.name,
    required this.phone,
    this.note = '',
    this.email = '',
    this.usual = false,
  });

  final int id;
  final ContactRole role;
  final String name;
  final String phone;
  final String note;
  final String email;

  /// Usual pharmacy, offered by « Appeler la pharmacie ».
  final bool usual;

  Contact get notUsual => Contact(
    id: id,
    role: role,
    name: name,
    phone: phone,
    note: note,
    email: email,
  );

  Map<String, Object> toJson() => {
    'id': id,
    'role': role.name,
    'name': name,
    'phone': phone,
    'note': note,
    if (email.isNotEmpty) 'email': email,
    'usual': usual,
  };

  static Contact? fromJson(Object? json) {
    if (json is! Map) return null;
    final role = ContactRole.values.asNameMap()[json['role']];
    final id = json['id'];
    if (role == null || id is! int) return null;
    return Contact(
      id: id,
      role: role,
      name: '${json['name'] ?? ''}',
      phone: '${json['phone'] ?? ''}',
      note: '${json['note'] ?? ''}',
      email: '${json['email'] ?? ''}',
      usual: json['usual'] == true,
    );
  }
}

String encodeContacts(List<Contact> contacts) =>
    jsonEncode([for (final c in contacts) c.toJson()]);

List<Contact> decodeContacts(String? raw) {
  if (raw == null || raw.isEmpty) return const [];
  try {
    final list = jsonDecode(raw);
    if (list is! List) return const [];
    return [for (final e in list) ?Contact.fromJson(e)];
  } on FormatException {
    return const [];
  }
}

/// An optional e-mail: empty, or something on both sides of one « @ ».
bool validEmail(String text) =>
    text.trim().isEmpty || RegExp(r'^[^\s@]+@[^\s@]+$').hasMatch(text.trim());

/// The usual pharmacy, else the first pharmacy with a number.
Contact? usualPharmacy(List<Contact> contacts) {
  final pharmacies = [
    for (final c in contacts)
      if (c.role == ContactRole.pharmacy && c.phone.trim().isNotEmpty) c,
  ];
  return pharmacies.where((c) => c.usual).firstOrNull ?? pharmacies.firstOrNull;
}

/// Main transplant team: number during opening hours (Monday to Friday) and the
/// out-of-hours number (HNO), or one number reachable at any time.
typedef Team = ({
  String name,
  String place,
  String phone,
  String afterHoursPhone,
  String email,
  int opens,
  int closes,
  bool alwaysOpen,
});

const defaultOpens = 9 * 60;
const defaultCloses = 17 * 60;

bool isOpeningHours(Team team, DateTime at) {
  if (team.alwaysOpen) return true;
  final minutes = at.hour * 60 + at.minute;
  return at.weekday <= DateTime.friday &&
      minutes >= team.opens &&
      minutes < team.closes;
}

/// Number to call at [at]; falls back on the other one when one is missing.
({String phone, bool afterHours})? teamNumberAt(Team team, DateTime at) {
  final day = team.phone.trim();
  final night = afterHoursOf(team).trim();
  if (day.isEmpty && night.isEmpty) return null;
  final open = isOpeningHours(team, at);
  if (open && day.isNotEmpty || night.isEmpty) {
    return (phone: day, afterHours: false);
  }
  return (phone: night, afterHours: true);
}

/// Out-of-hours number in force: none while the team is reachable 24/7 (the
/// stored number is kept for when the option is turned off).
String afterHoursOf(Team team) => team.alwaysOpen ? '' : team.afterHoursPhone;
