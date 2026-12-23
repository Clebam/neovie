import 'dart:convert';

/// Minimum delay between two pharmacy visits, in days. The law sets no
/// number (CSP R.5132-14): it is a pharmacy practice.
const defaultMinVisitDelayDays = 21;
const minVisitDelayChoices = [14, 18, 21, 24, 26, 28];

/// « Passage en pharmacie » settings, as JSON in `settings`.
class PharmacyVisitSettings {
  const PharmacyVisitSettings({
    this.lastVisit,
    this.minDelayDays = defaultMinVisitDelayDays,
    this.asked = false,
  });

  /// Day of the last visit; null when unknown (« Je ne sais pas »): no
  /// minimum delay until the first visit validated in Néovie.
  final DateTime? lastVisit;
  final int minDelayDays;

  /// The question was shown once, answered or closed.
  final bool asked;

  /// First day the pharmacy is expected to renew, null when unknown.
  DateTime? get earliestNext => switch (lastVisit) {
    final d? => DateTime(d.year, d.month, d.day + minDelayDays),
    null => null,
  };

  PharmacyVisitSettings copyWith({
    DateTime? lastVisit,
    bool clearLastVisit = false,
    int? minDelayDays,
    bool? asked,
  }) => PharmacyVisitSettings(
    lastVisit: clearLastVisit ? null : lastVisit ?? this.lastVisit,
    minDelayDays: minDelayDays ?? this.minDelayDays,
    asked: asked ?? this.asked,
  );

  String encode() => jsonEncode({
    if (lastVisit case final d?)
      'last':
          '${d.year.toString().padLeft(4, '0')}-'
          '${d.month.toString().padLeft(2, '0')}-'
          '${d.day.toString().padLeft(2, '0')}',
    'minDelay': minDelayDays,
    'asked': asked,
  });

  static PharmacyVisitSettings decode(String? text) {
    if (text == null) return const PharmacyVisitSettings();
    try {
      final json = jsonDecode(text) as Map<String, Object?>;
      return PharmacyVisitSettings(
        lastVisit: switch (json['last']) {
          final String s => DateTime.tryParse(s),
          _ => null,
        },
        minDelayDays: switch (json['minDelay']) {
          final int n when n > 0 => n,
          _ => defaultMinVisitDelayDays,
        },
        asked: json['asked'] == true,
      );
    } on FormatException {
      return const PharmacyVisitSettings();
    } on TypeError {
      return const PharmacyVisitSettings();
    }
  }

  @override
  bool operator ==(Object other) =>
      other is PharmacyVisitSettings &&
      other.lastVisit == lastVisit &&
      other.minDelayDays == minDelayDays &&
      other.asked == asked;

  @override
  int get hashCode => Object.hash(lastVisit, minDelayDays, asked);
}
