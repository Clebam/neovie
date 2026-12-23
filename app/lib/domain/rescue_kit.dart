import 'dart:convert';

/// Units of one box carried in the rescue dose.
typedef RescueItem = ({int boxId, double units});

/// Days between two checks of the rescue dose.
const rescueCheckInterval = Duration(days: 30);

/// Time of day of the check reminder.
const rescueCheckHour = 10;

/// The rescue dose carried away from home (wallet, bag, car): what it holds,
/// when it was last checked and when it was used. Néovie only notes it; it
/// never says when to take it.
class RescueKit {
  const RescueKit({
    this.place = '',
    this.items = const [],
    required this.checkedAt,
    this.usedAt,
    this.lastUsedAt,
    this.remind = true,
  });

  final String place;
  final List<RescueItem> items;
  final DateTime checkedAt;

  /// Set once used, until the user says it is made again.
  final DateTime? usedAt;

  /// Last use, kept once the dose is made again.
  final DateTime? lastUsedAt;

  /// Monthly check reminder, on by default.
  final bool remind;

  RescueKit copyWith({
    String? place,
    List<RescueItem>? items,
    DateTime? checkedAt,
    DateTime? Function()? usedAt,
    DateTime? lastUsedAt,
    bool? remind,
  }) => RescueKit(
    place: place ?? this.place,
    items: items ?? this.items,
    checkedAt: checkedAt ?? this.checkedAt,
    usedAt: usedAt == null ? this.usedAt : usedAt(),
    lastUsedAt: lastUsedAt ?? this.lastUsedAt,
    remind: remind ?? this.remind,
  );

  /// Next check reminder: [rescueCheckInterval] after the last check, at
  /// [rescueCheckHour]; null when off or while the dose is to be made again.
  DateTime? nextCheck() {
    if (!remind || usedAt != null) return null;
    final day = checkedAt.add(rescueCheckInterval);
    return DateTime(day.year, day.month, day.day, rescueCheckHour);
  }

  Map<String, Object?> toJson() => {
    'place': place,
    'items': [
      for (final i in items) {'box': i.boxId, 'units': i.units},
    ],
    'checked': checkedAt.toIso8601String(),
    'used': usedAt?.toIso8601String(),
    'lastUsed': lastUsedAt?.toIso8601String(),
    'remind': remind,
  };

  static RescueKit? fromJson(Object? json) {
    if (json is! Map) return null;
    final checked = DateTime.tryParse('${json['checked']}');
    if (checked == null) return null;
    final items = <RescueItem>[
      for (final e in json['items'] is List ? json['items'] as List : const [])
        if (e case {'box': final int box, 'units': final num units})
          (boxId: box, units: units.toDouble()),
    ];
    return RescueKit(
      place: json['place'] is String ? json['place'] as String : '',
      items: items,
      checkedAt: checked,
      usedAt: json['used'] is String
          ? DateTime.tryParse(json['used'] as String)
          : null,
      lastUsedAt: json['lastUsed'] is String
          ? DateTime.tryParse(json['lastUsed'] as String)
          : null,
      remind: json['remind'] != false,
    );
  }
}

String encodeRescueKit(RescueKit kit) => jsonEncode(kit.toJson());

RescueKit? decodeRescueKit(String? raw) {
  if (raw == null || raw.isEmpty) return null;
  try {
    return RescueKit.fromJson(jsonDecode(raw));
  } on FormatException {
    return null;
  }
}
