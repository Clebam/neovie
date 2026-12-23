import 'package:drift/drift.dart' show Value;

import '../data/database.dart';
import '../data/suggestions.dart';
import 'renewal.dart';

/// Units taken from one box in an intake line.
typedef BoxPart = ({DrugBox box, double units});

/// Forms that can be split in halves.
const _halvable = {'comprimé'};

/// Upper bound of units per box tried when suggesting a breakdown.
const _maxUnitsPerBox = 20;

/// "1", "½", "1,5", "2,25".
String formatUnits(double units) => switch (units) {
  0.5 => '½',
  0.25 => '¼',
  0.75 => '¾',
  _ when units == units.roundToDouble() => '${units.round()}',
  _ => '$units'.replaceAll('.', ','),
};

/// "1 × 5 mg + 2 × 1 mg"; a box without strength reads "?".
String detailLabel(Iterable<BoxPart> parts) => [
  for (final p in parts)
    if (p.units > 0) '${formatUnits(p.units)} × ${p.box.strength ?? '?'}',
].join(' + ');

/// Number of units of a bare count dose ("2", "2 gélules"); null for an
/// amount (mg, UI, mL) or free text.
double? countDose(String dose) {
  final n = leadingNumber(dose);
  if (n == null || quantityOf(dose) != null) return null;
  return n.rest.isEmpty || unitsPerIntake(dose, null) != null ? n.value : null;
}

/// Tablets that may be halved: their form allows it and the user did not say no.
bool canHalve(String? form, bool? splittable) =>
    _halvable.contains(form) && splittable != false;

/// Form and boxes of [drug] completed from the drug database: a drug saved
/// without form takes the database form, a box never asked follows the
/// database when it says the tablets are not scored.
({String? form, List<DrugBox> boxes}) withCatalog(
  Drug drug,
  List<DrugBox> boxes,
  DrugCatalog catalog,
) {
  final known = catalog.find(drug.name);
  return (
    form: drug.form ?? known?.form,
    boxes: [
      for (final b in boxes)
        b.splittable == null &&
                known?.variant(b.strength ?? '')?.scored == false
            ? b.copyWith(splittable: const Value(false))
            : b,
    ],
  );
}

/// A tablet of [parts] is cut in half though nobody confirmed it can be.
bool halfOfUnconfirmed(List<BoxPart> parts, String? form) => parts.any(
  (p) => p.units != p.units.roundToDouble() && askSplittable(form, p.box),
);

/// Tablet box whose splitting the user has not confirmed yet.
bool askSplittable(String? form, DrugBox box) =>
    _halvable.contains(form) && box.splittable == null;

/// Breakdown with the fewest units among [boxes] for [dose]; null when none fits.
/// A count dose fits only a single box; an amount (mg, UI, mL) needs boxes whose
/// strength is in the same family.
/// Tablets are halved only in boxes that allow it ([canHalve]).
List<BoxPart>? suggestBreakdown(
  String dose,
  List<DrugBox> boxes, {
  String? form,
}) {
  if (countDose(dose) case final n?) {
    return boxes.length == 1 ? [(box: boxes.single, units: n)] : null;
  }
  final amount = quantityOf(dose);
  if (amount == null) return null;
  // Integer arithmetic in half-thousandths (half-µg for a mass) to avoid
  // rounding errors: a count is a half tablet in a box that can be split, a
  // whole one otherwise.
  final target = (amount.value * 2000).round();
  final usable = [
    for (final b in boxes)
      if (quantityOf(b.strength) case final q?
          when q.family == amount.family && q.value > 0)
        (
          box: b,
          ug: (q.value * 1000).round(),
          halves: canHalve(form, b.splittable),
        ),
  ]..sort((a, b) => b.ug.compareTo(a.ug));
  if (usable.isEmpty) return null;

  List<int>? best;
  var bestCost = 1 << 30;
  void search(int index, int remaining, List<int> counts, int cost) {
    if (cost >= bestCost) return;
    if (remaining == 0) {
      best = List.of(counts);
      bestCost = cost;
      return;
    }
    if (index == usable.length) return;
    final u = usable[index];
    final weight = u.halves ? u.ug : 2 * u.ug;
    final perCount = u.halves ? 1 : 2;
    final maxCount = (remaining ~/ weight).clamp(
      0,
      _maxUnitsPerBox * (u.halves ? 2 : 1),
    );
    for (var c = maxCount; c >= 0; c--) {
      counts.add(c);
      search(index + 1, remaining - c * weight, counts, cost + c * perCount);
      counts.removeLast();
    }
  }

  search(0, target, [], 0);
  final counts = best;
  if (counts == null) return null;
  return [
    for (var i = 0; i < usable.length; i++)
      if (i < counts.length && counts[i] > 0)
        (
          box: usable[i].box,
          units: usable[i].halves ? counts[i] / 2 : counts[i].toDouble(),
        ),
  ];
}

/// Total of [parts] when it differs from [dose] ("4 mg", "3"), null when it matches
/// or cannot be compared (empty, free text, box strength not in mass units).
String? breakdownMismatch(String dose, List<BoxPart> parts) {
  final active = [
    for (final p in parts)
      if (p.units > 0) p,
  ];
  if (active.isEmpty) return null;
  if (countDose(dose) case final n?) {
    final total = active.fold(0.0, (s, p) => s + p.units);
    return (total - n).abs() < 1e-9 ? null : formatUnits(total);
  }
  final amount = quantityOf(dose);
  if (amount == null) return null;
  var total = 0.0;
  for (final p in active) {
    final q = quantityOf(p.box.strength);
    if (q == null || q.family != amount.family) return null;
    total += p.units * q.value;
  }
  if ((total - amount.value).abs() < 1e-6) return null;
  return '${formatNumber(total)} ${amount.family}';
}

/// Units offered for the dose: the strength unit of the boxes when they all have
/// one (mg, µg, g / UI / mL), else a count of units of the form.
List<String> doseUnitsFor(List<DrugBox> boxes) {
  final families = {for (final b in boxes) quantityOf(b.strength)?.family};
  if (boxes.isEmpty || families.length != 1 || families.single == null) {
    return const [boxUnit, otherUnit];
  }
  final family = families.single!;
  if (family != 'mg') return [family, otherUnit];
  final first = leadingNumber(boxes.first.strength!)!.rest;
  final unit = first == 'µg' || first == 'mcg'
      ? 'µg'
      : first == 'g'
      ? 'g'
      : 'mg';
  return [
    unit,
    ...const ['mg', 'g', 'µg'].where((u) => u != unit),
    otherUnit,
  ];
}

/// Dose proposed before the user corrects it: one unit of each box ("12 mg"
/// for 10 mg + 2 mg), or "1" unit of the form when the boxes have no amount.
String suggestedDose(List<DrugBox> boxes) {
  final unit = doseUnitsFor(boxes).first;
  if (unit == boxUnit) return '1';
  var total = 0.0;
  for (final b in boxes) {
    total += quantityOf(b.strength)!.value;
  }
  final factor = switch (unit) {
    'µg' => 0.001,
    'g' => 1000.0,
    _ => 1.0,
  };
  return '${formatNumber(total / factor)} $unit';
}

/// « 500 mg », « 1 g » or « 25 µg ».
String massLabel(double mg) => mg >= 1000
    ? '${formatNumber(mg / 1000)} g'
    : mg < 0.25
    ? '${formatNumber(mg * 1000)} µg'
    : '${formatNumber(mg)} mg';

/// "7", "1,5": decimal comma, no trailing zero.
String formatNumber(double v) => v == v.roundToDouble()
    ? '${v.round()}'
    : double.parse(v.toStringAsFixed(3)).toString().replaceAll('.', ',');

/// "12:1,13:2" (box id:units), stored with a tapering step.
String encodeParts(List<BoxPart> parts) =>
    [for (final p in parts) '${p.box.id}:${p.units}'].join(',');

/// Parts of [text] whose box still exists in [boxes].
List<BoxPart> decodeParts(String? text, Map<int, DrugBox> boxes) => [
  for (final item in (text ?? '').split(','))
    if (item.split(':') case [final id, final units])
      if ((boxes[int.tryParse(id)], double.tryParse(units))
          case (final box?, final n?) when n > 0 && n.isFinite)
        (box: box, units: n),
];
