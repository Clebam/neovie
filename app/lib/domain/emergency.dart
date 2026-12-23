import 'dart:convert';

/// What the user types for the « En cas d'urgence » sheet; the treatment and the
/// team come from the rest of the app. Never anything medical written by the app.
class EmergencyInfo {
  const EmergencyInfo({
    this.transplantDate,
    this.centre = '',
    this.allergies = '',
    this.bloodGroup = '',
    this.centreInstructions = '',
    this.contactName = '',
    this.contactPhone = '',
    this.contactEmail = '',
    this.updatedAt,
    this.fieldCopies = const {},
  });

  final DateTime? transplantDate;

  /// Transplant centre (hospital, department).
  final String centre;
  final String allergies;
  final String bloodGroup;

  /// « Consignes de mon centre », copied by the user from their centre.
  final String centreInstructions;

  /// Person to call.
  final String contactName;
  final String contactPhone;
  final String contactEmail;

  /// Last save, shown on the sheet (stale information is a risk).
  final DateTime? updatedAt;

  /// Last copy of each Android field ([AndroidField.name]): day and text.
  final Map<String, ({DateTime at, String text})> fieldCopies;

  bool get isEmpty =>
      transplantDate == null &&
      [
        centre,
        allergies,
        bloodGroup,
        centreInstructions,
        contactName,
        contactPhone,
        contactEmail,
      ].every((s) => s.trim().isEmpty);

  EmergencyInfo copyWith({
    DateTime? Function()? transplantDate,
    String? centre,
    String? allergies,
    String? bloodGroup,
    String? centreInstructions,
    String? contactName,
    String? contactPhone,
    String? contactEmail,
    DateTime? updatedAt,
    Map<String, ({DateTime at, String text})>? fieldCopies,
  }) => EmergencyInfo(
    transplantDate: transplantDate == null
        ? this.transplantDate
        : transplantDate(),
    centre: centre ?? this.centre,
    allergies: allergies ?? this.allergies,
    bloodGroup: bloodGroup ?? this.bloodGroup,
    centreInstructions: centreInstructions ?? this.centreInstructions,
    contactName: contactName ?? this.contactName,
    contactPhone: contactPhone ?? this.contactPhone,
    contactEmail: contactEmail ?? this.contactEmail,
    updatedAt: updatedAt ?? this.updatedAt,
    fieldCopies: fieldCopies ?? this.fieldCopies,
  );

  Map<String, Object?> toJson() => {
    'transplantDate': transplantDate?.toIso8601String(),
    'centre': centre,
    'allergies': allergies,
    'bloodGroup': bloodGroup,
    'centreInstructions': centreInstructions,
    'contactName': contactName,
    'contactPhone': contactPhone,
    'contactEmail': contactEmail,
    'updatedAt': updatedAt?.toIso8601String(),
    'fieldCopies': {
      for (final MapEntry(:key, :value) in fieldCopies.entries)
        key: {'at': value.at.toIso8601String(), 'text': value.text},
    },
  };

  static EmergencyInfo fromJson(Object? json) {
    if (json is! Map) return const EmergencyInfo();
    String text(String key) => json[key] is String ? json[key] as String : '';
    DateTime? date(String key) =>
        json[key] is String ? DateTime.tryParse(json[key] as String) : null;
    return EmergencyInfo(
      transplantDate: date('transplantDate'),
      centre: text('centre'),
      allergies: text('allergies'),
      bloodGroup: text('bloodGroup'),
      centreInstructions: text('centreInstructions'),
      contactName: text('contactName'),
      contactPhone: text('contactPhone'),
      contactEmail: text('contactEmail'),
      updatedAt: date('updatedAt'),
      fieldCopies: _copies(json['fieldCopies']),
    );
  }
}

Map<String, ({DateTime at, String text})> _copies(Object? json) => {
  if (json is Map)
    for (final MapEntry(:key, :value) in json.entries)
      if (key is String && value is Map && value['text'] is String)
        if (DateTime.tryParse('${value['at']}') case final at?)
          key: (at: at, text: value['text'] as String),
};

String encodeEmergencyInfo(EmergencyInfo info) => jsonEncode(info.toJson());

EmergencyInfo decodeEmergencyInfo(String? raw) {
  if (raw == null || raw.isEmpty) return const EmergencyInfo();
  try {
    return EmergencyInfo.fromJson(jsonDecode(raw));
  } on FormatException {
    return const EmergencyInfo();
  }
}

/// One drug of the current treatment, as shown on the sheet: « Prograf 5 mg :
/// 5 mg à 09:00, 10 mg à 21:00 ».
typedef TreatmentLine = ({String drug, List<String> doses});

/// Android « Informations médicales » fields Néovie can fill by copy.
enum AndroidField { treatment, allergies, conditions }

enum CopyState { never, upToDate, outdated }

/// Whether [field] was copied, and whether its [text] changed since.
CopyState copyState(EmergencyInfo info, AndroidField field, String text) =>
    switch (info.fieldCopies[field.name]) {
      null => CopyState.never,
      final c when c.text == text => CopyState.upToDate,
      _ => CopyState.outdated,
    };
