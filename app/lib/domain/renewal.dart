import 'dart:math';

import '../data/database.dart';
import '../data/suggestions.dart';
import 'day.dart';

/// Renewal reminder delay before the estimated end of the stock, in days; longer when
/// the pharmacy has to order.
const defaultRenewalDelayDays = 7;
const minRenewalDelayDays = 5;
const maxRenewalDelayDays = 21;

/// Days between two pharmacy visits: what ends before the next visit is bought now.
const defaultPharmacyIntervalDays = 30;
const pharmacyIntervalChoices = [21, 28, 30, 45, 60, 90];

/// "Avez-vous renouvelé ?" this many days before the end of a box.
const renewedCheckDays = 2;

/// Renewal notification ids live above appointment ids.
const renewalIdBase = 2000000000;

int renewalReminderId(int boxId, int index) =>
    renewalIdBase + boxId * 3 + index;

const _massToMg = {
  'µg': 0.001,
  'mcg': 0.001,
  'mg': 1.0,
  'g': 1000.0,
  'kg': 1000000.0,
};

const _countWords = {
  'cp',
  'comprimé',
  'comprimés',
  'gélule',
  'gélules',
  'capsule',
  'capsules',
  'sachet',
  'sachets',
  'unité',
  'unités',
  'u',
};

final _leading = RegExp(r'^\s*(\d+(?:[.,]\d+)?(?:\s*/\s*\d+)?|½|¼|¾)\s*(.*)$');

/// Leading number of a dose text ("1,5 mg" → 1.5, "1/2 cp" → 0.5) and the rest.
({double value, String rest})? leadingNumber(String text) {
  final m = _leading.firstMatch(text);
  if (m == null) return null;
  final raw = m.group(1)!.replaceAll(' ', '');
  final double? value = switch (raw) {
    '½' => 0.5,
    '¼' => 0.25,
    '¾' => 0.75,
    _ when raw.contains('/') => _fraction(raw),
    _ => double.tryParse(raw.replaceAll(',', '.')),
  };
  if (value == null || value <= 0 || !value.isFinite) return null;
  return (value: value, rest: m.group(2)!.trim().toLowerCase());
}

double? _fraction(String raw) {
  final [a, b] = raw.split('/');
  final d = double.tryParse(b);
  return d == null || d == 0 ? null : (double.tryParse(a) ?? 0) / d;
}

/// Unit of a bare number: tablets, capsules… of the box.
const boxUnit = '#';

/// Free text, no unit.
const otherUnit = '*';

const strengthUnits = ['mg', 'g', 'µg', 'UI', 'mL', 'mg/mL', '%', otherUnit];
const doseUnits = [boxUnit, 'mg', 'g', 'µg', otherUnit];

final _numberPart = RegExp(
  r'^\s*(\d+(?:[.,]\d+)?(?:\s*/\s*\d+)?|½|¼|¾)\s*(.*)$',
);

/// "5 mg" → (5, mg), "2 gélules" → (2, [boxUnit]) when [units] allow it; null = free text.
({String number, String unit})? splitAmount(String text, List<String> units) {
  final m = _numberPart.firstMatch(text.trim());
  if (m == null || leadingNumber(text) == null) return null;
  final rest = m.group(2)!.trim().toLowerCase();
  final number = m.group(1)!;
  if (rest.isEmpty || _countWords.contains(rest)) {
    return units.contains(boxUnit) ? (number: number, unit: boxUnit) : null;
  }
  for (final u in units) {
    if (u != boxUnit && u != otherUnit && u.toLowerCase() == rest) {
      return (number: number, unit: u);
    }
  }
  return null;
}

String joinAmount(String number, String unit) =>
    unit == boxUnit ? number.trim() : '${number.trim()} $unit';

/// Mass in mg of "500 mg", "1 g", "0,5 mg"; null for anything else.
double? massInMg(String? text) {
  final n = text == null ? null : leadingNumber(text);
  final factor = n == null ? null : _massToMg[n.rest];
  return factor == null ? null : n!.value * factor;
}

/// Amount of "500 mg", "1 g", "1000 UI", "2,5 mL" in its family's base unit
/// (mg, UI or mL); null for a count or free text.
({double value, String family})? quantityOf(String? text) {
  final n = text == null ? null : leadingNumber(text);
  if (n == null) return null;
  if (_massToMg[n.rest] case final f?) {
    return (value: n.value * f, family: 'mg');
  }
  return switch (n.rest) {
    'ui' => (value: n.value, family: 'UI'),
    'ml' => (value: n.value, family: 'mL'),
    _ => null,
  };
}

/// Units (tablets, capsules…) taken per intake; null when it cannot be computed.
double? unitsPerIntake(String dose, String? strength) {
  final n = leadingNumber(dose);
  if (n == null) return null;
  if (n.rest.isEmpty || _countWords.contains(n.rest)) return n.value;
  final doseMg = massInMg(dose);
  final strengthMg = massInMg(strength);
  if (doseMg == null || strengthMg == null) return null;
  return doseMg / strengthMg;
}

bool _farFromAll(double mg, List<double> references) =>
    references.isNotEmpty &&
    references.every((r) => mg / r < 0.25 || mg / r > 20);

/// A box strength far from the usual ones of this drug, or from its doses.
bool implausibleStrength(
  String strength,
  Drug drug,
  List<IntakeWithDrugs> intakes,
  DrugCatalog catalog,
) {
  final mg = massInMg(strength);
  if (mg == null) return false;
  if (_farFromAll(mg, catalog.usualStrengthsMg(drug.name))) return true;
  return intakes.any(
    (i) => i.lines.any((l) {
      final dose = massInMg(l.line.dose);
      return l.drug.id == drug.id && dose != null && _farFromAll(dose, [mg]);
    }),
  );
}

/// Units per intake above this are implausible.
const maxUnitsPerIntake = 20;

/// A mass dose far from every box strength or from the usual strengths
/// (typically mg typed for g), or too many units per intake.
bool implausibleDose(
  String dose,
  Drug drug,
  List<DrugBox> boxes,
  DrugCatalog catalog,
) {
  final doseMg = massInMg(dose);
  if (doseMg == null) {
    final units = unitsPerIntake(dose, null);
    return units != null && units > maxUnitsPerIntake;
  }
  return _farFromAll(doseMg, _strengthsMg(boxes)) ||
      _farFromAll(doseMg, catalog.usualStrengthsMg(drug.name));
}

List<double> _strengthsMg(List<DrugBox> boxes) => [
  for (final b in boxes) ?massInMg(b.strength),
];

/// Strengths of the user's boxes and of the usual ones of [drug].
List<double> knownStrengthsMg(
  Drug drug,
  List<DrugBox> boxes,
  DrugCatalog catalog,
) => [..._strengthsMg(boxes), ...catalog.usualStrengthsMg(drug.name)];

/// Units of the boxes in reserve, in order ("30,90" → [30, 90]).
List<int> reserveOf(DrugBox box) => [
  for (final s in (box.reserve ?? '').split(','))
    if (int.tryParse(s.trim()) case final n? when n > 0) n,
];

String? reserveText(List<int> sizes) => sizes.isEmpty ? null : sizes.join(',');

sealed class BoxEstimate {
  const BoxEstimate();
}

/// Box size or opening date not entered, or box not used in any intake.
class BoxUnknown extends BoxEstimate {
  const BoxUnknown();
}

/// A line of this drug has no breakdown per box (free text dose, detail not filled).
class BoxNotComputable extends BoxEstimate {
  const BoxNotComputable(this.dose);
  final String dose;
}

class BoxEnd extends BoxEstimate {
  const BoxEnd(this.day, this.unitsPerDay, this.stockEnd);

  /// Last day covered by the current box.
  final DateTime day;
  final double unitsPerDay;

  /// Last day covered by the current box and the reserve.
  final DateTime stockEnd;
}

/// Every intake using the box ends (course) before the stock does: nothing to renew.
class BoxCovers extends BoxEstimate {
  const BoxCovers(this.lastDay, this.unitsLeft);

  /// Last day of the treatment.
  final DateTime lastDay;

  /// Units left in the current box today.
  final int unitsLeft;
}

/// Box used only for as-needed doses: what is left, no end date.
class BoxLeft extends BoxEstimate {
  const BoxLeft(this.units);
  final int units;
}

/// Units logged from [box] as as-needed doses since [since] (its opening day).
double asNeededUsed(DrugBox box, List<AsNeededDose> doses, DateTime since) {
  var used = 0.0;
  for (final d in doses) {
    if (d.boxId == box.id && !d.takenAt.isBefore(dateOf(since))) {
      used += d.units ?? 0;
    }
  }
  return used;
}

/// Units taken per day from [box] (average over the rhythm, with the dose in
/// force [today]), the dose that prevents it, and the last day of treatment when
/// every intake using the box has an end date.
({double perDay, String? notComputable, DateTime? lastDay}) _unitsPerDay(
  DrugBox box,
  List<IntakeWithDrugs> intakes,
  DateTime today,
) {
  var perDay = 0.0;
  DateTime? lastDay;
  var open = false;
  for (final i in intakes) {
    if (!i.intake.active) continue;
    for (final prescribed in i.lines) {
      if (prescribed.drug.id != box.drugId) continue;
      final rhythm = Rhythm.of(prescribed.line);
      final end = rhythm.endOn;
      if (end != null && dateOf(end).isBefore(dateOf(today))) continue;
      final start = rhythm.startOn;
      final from = start != null && start.isAfter(today) ? start : today;
      final l = i
          .withStepsOn(from)
          .lines
          .where((l) => l.drug.id == box.drugId)
          .firstOrNull;
      if (l == null) continue;
      if (l.parts.isEmpty) {
        return (perDay: 0, notComputable: l.line.dose, lastDay: null);
      }
      var uses = false;
      for (final p in l.parts) {
        if (p.box.id == box.id) {
          perDay += p.units * rhythm.share;
          uses = true;
        }
      }
      if (!uses) continue;
      if (end == null) {
        open = true;
      } else if (lastDay == null || end.isAfter(lastDay)) {
        lastDay = dateOf(end);
      }
    }
  }
  return (perDay: perDay, notComputable: null, lastDay: open ? null : lastDay);
}

DateTime _lastDay(DateTime opened, num units, double perDay) => DateTime(
  opened.year,
  opened.month,
  opened.day + (units / perDay).floor() - 1,
);

/// Estimated end of [box] and of its reserve, from the units its drug's active
/// intake lines take from it and the as-needed [doses] logged since its opening.
BoxEstimate estimateBoxEnd(
  DrugBox box,
  List<IntakeWithDrugs> intakes, {
  List<AsNeededDose> doses = const [],
  DateTime? today,
}) {
  final now = today ?? DateTime.now();
  final (:perDay, :notComputable, :lastDay) = _unitsPerDay(box, intakes, now);
  if (notComputable != null) return BoxNotComputable(notComputable);
  final size = box.size;
  final opened = box.openedOn;
  if (size == null || opened == null) return const BoxUnknown();
  final left = size - asNeededUsed(box, doses, opened);
  if (perDay == 0) {
    return doses.any((d) => d.boxId == box.id)
        ? BoxLeft(max(0, left.floor()))
        : const BoxUnknown();
  }
  final reserve = reserveOf(box).fold(0, (a, b) => a + b);
  final stockEnd = _lastDay(opened, left + reserve, perDay);
  if (lastDay != null && !stockEnd.isBefore(lastDay)) {
    final elapsed = max(0, daysBetween(opened, now));
    return BoxCovers(lastDay, max(0, (left - elapsed * perDay).floor()));
  }
  return BoxEnd(_lastDay(opened, left, perDay), perDay, stockEnd);
}

/// Current box once the reserve took over every box ended before [today], with the
/// units left in the ended box; null when nothing changes.
({int size, DateTime openedOn, List<int> reserve})? rollOver(
  DrugBox box,
  List<IntakeWithDrugs> intakes,
  DateTime today, {
  List<AsNeededDose> doses = const [],
}) {
  var size = box.size;
  var opened = box.openedOn;
  final reserve = reserveOf(box);
  if (size == null || opened == null || reserve.isEmpty) return null;
  final (:perDay, :notComputable, lastDay: _) = _unitsPerDay(
    box,
    intakes,
    today,
  );
  if (notComputable != null || perDay == 0) return null;
  final day = DateTime(today.year, today.month, today.day);
  var changed = false;
  var used = asNeededUsed(box, doses, opened);
  while (reserve.isNotEmpty) {
    final available = size! - used;
    final end = _lastDay(opened!, available, perDay);
    if (!end.isBefore(day)) break;
    final left = available - (available / perDay).floor() * perDay;
    opened = DateTime(end.year, end.month, end.day + 1);
    size = reserve.removeAt(0) + (max(0, left) + 1e-9).floor();
    used = 0;
    changed = true;
  }
  return changed ? (size: size!, openedOn: opened!, reserve: reserve) : null;
}

enum RenewalKind {
  /// [delayDays] before the first stock end of a pharmacy visit: renew.
  renew,

  /// [renewedCheckDays] before that end: "avez-vous renouvelé ?".
  renewedCheck,

  /// Every day after a stock end until new boxes are recorded.
  ended,
}

/// A box with its estimated stock end (current box and reserve).
typedef BoxToRenew = ({Drug drug, DrugBox box, DateTime end});

typedef RenewalReminder = ({
  int id,
  DateTime fireAt,
  List<BoxToRenew> items,
  RenewalKind kind,
});

/// Pharmacy visit on day [on]: everything whose renewal would fall before the
/// next visit ([intervalDays] later) is bought at the same time.
typedef PharmacyVisit = ({DateTime on, List<BoxToRenew> items});

/// First stock end among the items of [visit].
DateTime firstEndOf(PharmacyVisit visit) =>
    visit.items.map((r) => r.end).reduce((a, b) => a.isBefore(b) ? a : b);

/// The minimum delay since the last visit ends after the first stock end of
/// [visit]: no day lets the user renew in time.
bool visitConflict(PharmacyVisit visit) =>
    visit.items.isNotEmpty && visit.on.isAfter(firstEndOf(visit));

///
/// [lastVisit] + [minDelayDays]: the pharmacy may refuse to renew before, so
/// no visit is advised earlier; the next visit comes at least [minDelayDays]
/// later. Boxes in [ordered] are on their way: not renewed again.
List<PharmacyVisit> pharmacyVisits(
  List<Drug> drugs,
  List<DrugBox> boxes,
  List<IntakeWithDrugs> intakes,
  int delayDays,
  int intervalDays, {
  List<AsNeededDose> doses = const [],
  DateTime? today,
  DateTime? lastVisit,
  int minDelayDays = 0,
  Set<int> ordered = const {},
}) {
  final byId = {
    for (final d in drugs)
      if (d.active) d.id: d,
  };
  final all = <BoxToRenew>[
    for (final b in boxes)
      if (byId[b.drugId] case final drug? when !ordered.contains(b.id))
        if (estimateBoxEnd(b, intakes, doses: doses, today: today) case BoxEnd(
          :final stockEnd,
        ))
          (drug: drug, box: b, end: stockEnd),
  ]..sort((a, b) => a.end.compareTo(b.end));
  DateTime minus(DateTime d, int days) =>
      DateTime(d.year, d.month, d.day - days);
  final visits = <PharmacyVisit>[];
  var previous = lastVisit;
  final cycle = max(intervalDays, minDelayDays);
  for (var i = 0; i < all.length;) {
    var on = minus(all[i].end, delayDays);
    if (previous != null) {
      final earliest = DateTime(
        previous.year,
        previous.month,
        previous.day + minDelayDays,
      );
      if (on.isBefore(earliest)) on = earliest;
    }
    final limit = DateTime(on.year, on.month, on.day + cycle);
    final items = [
      for (final r in all.skip(i))
        if (minus(r.end, delayDays).isBefore(limit)) r,
    ];
    visits.add((on: on, items: items));
    previous = on;
    i += items.length;
  }
  return visits;
}

/// What to buy at the next pharmacy visit when it is due ([now] past its day), else empty.
List<BoxToRenew> boxesToRenew(
  List<Drug> drugs,
  List<DrugBox> boxes,
  List<IntakeWithDrugs> intakes,
  int delayDays,
  int intervalDays,
  DateTime now, {
  List<AsNeededDose> doses = const [],
  DateTime? lastVisit,
  int minDelayDays = 0,
  Set<int> ordered = const {},
}) {
  final next = pharmacyVisits(
    drugs,
    boxes,
    intakes,
    delayDays,
    intervalDays,
    doses: doses,
    today: now,
    lastVisit: lastVisit,
    minDelayDays: minDelayDays,
    ordered: ordered,
  ).firstOrNull;
  final today = DateTime(now.year, now.month, now.day);
  return next == null || next.on.isAfter(today) ? const [] : next.items;
}

/// Boxes of [size] units that last one pharmacy interval at [unitsPerDay]: the
/// one-tap refill of a stable treatment (same boxes every month or three months).
int refillCount(int size, double unitsPerDay, int intervalDays) {
  if (size <= 0 || unitsPerDay <= 0) return 1;
  return max(1, (unitsPerDay * intervalDays / size - 1e-9).ceil());
}

/// Stock end passed: [end] is before [now]'s day.
bool boxEnded(DateTime end, DateTime now) =>
    end.isBefore(DateTime(now.year, now.month, now.day));

/// Future renewal reminders at 10:00: one per pharmacy visit on its day and
/// [renewedCheckDays] before its first stock end, then a daily one per box from the
/// day after its stock end.
List<RenewalReminder> planRenewalReminders(
  List<Drug> drugs,
  List<DrugBox> boxes,
  List<IntakeWithDrugs> intakes,
  int delayDays,
  int intervalDays,
  DateTime now, {
  List<AsNeededDose> doses = const [],
  DateTime? lastVisit,
  int minDelayDays = 0,
  Set<int> ordered = const {},
}) {
  DateTime at10(DateTime d, int plusDays) =>
      DateTime(d.year, d.month, d.day + plusDays, 10);
  final next10 = at10(now, 0).isAfter(now) ? at10(now, 0) : at10(now, 1);
  final visits = pharmacyVisits(
    drugs,
    boxes,
    intakes,
    delayDays,
    intervalDays,
    doses: doses,
    today: now,
    lastVisit: lastVisit,
    minDelayDays: minDelayDays,
    ordered: ordered,
  );
  return [
    for (final v in visits) ...[
      if (at10(v.on, 0) case final at when at.isAfter(now))
        (
          id: renewalReminderId(v.items.first.box.id, 0),
          fireAt: at,
          items: v.items,
          kind: RenewalKind.renew,
        ),
      if (at10(v.items.first.end, -renewedCheckDays) case final at
          when at.isAfter(now))
        (
          id: renewalReminderId(v.items.first.box.id, 1),
          fireAt: at,
          items: v.items,
          kind: RenewalKind.renewedCheck,
        ),
      for (final r in v.items)
        (
          id: renewalReminderId(r.box.id, 2),
          fireAt: at10(r.end, 1).isAfter(now) ? at10(r.end, 1) : next10,
          items: [r],
          kind: RenewalKind.ended,
        ),
    ],
  ];
}
