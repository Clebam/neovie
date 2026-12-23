import 'dart:convert';

import '../data/database.dart';
import 'breakdown.dart';
import 'day.dart';
import 'pill_box.dart';
import 'renewal.dart';

/// Names of the drugs that differ from what was put in the pill box.
typedef PillChanges = ({
  List<String> changed,
  List<String> added,
  List<String> stopped,
});

/// Contents of the week starting on [monday], with or without a breakdown.
PillContents pillContentsOf(
  List<IntakeWithDrugs> intakes,
  DateTime monday,
  PillFormat format,
) {
  final drugs = <int, PillDrugContents>{};
  for (var d = 0; d < 7; d++) {
    final day = DateTime(monday.year, monday.month, monday.day + d);
    for (final p in intakes) {
      if (!occursOn(p, day)) continue;
      final cell = (day: d, slot: slotOf(minutesOn(p.intake, day), format));
      for (final l in p.on(day).lines) {
        if (!fitsPillBox(l.drug)) continue;
        drugs
            .putIfAbsent(l.drug.id, () => (name: l.drug.name, doses: {}))
            .doses
            .update(
              cell,
              (before) => '$before + ${_doseMark(l.line.dose, l.parts)}',
              ifAbsent: () => _doseMark(l.line.dose, l.parts),
            );
      }
    }
  }
  return (format: format, drugs: drugs);
}

/// Two equal marks put the same dose in the compartment.
String _doseMark(String dose, List<BoxPart> parts) {
  if (countDose(dose) != null) {
    final strengths = [
      for (final p in parts)
        if (p.units > 0) '${p.units}×${p.box.strength ?? ''}',
    ]..sort();
    return [dose, ...strengths].join(' ');
  }
  final quantity = quantityOf(dose);
  return quantity == null ? dose : '${quantity.value} ${quantity.family}';
}

/// Differences from today on: the compartments of the past days are over.
PillChanges pillChangesSince(
  PillContents before,
  List<IntakeWithDrugs> intakes,
  DateTime monday,
  DateTime now,
) {
  final today = daysBetween(monday, dateOf(now));
  Map<int, PillDrugContents> left(PillContents contents) => {
    for (final MapEntry(key: id, value: drug) in contents.drugs.entries)
      if ({
            for (final MapEntry(key: cell, value: dose) in drug.doses.entries)
              if (cell.day >= today) cell: dose,
          }
          case final doses when doses.isNotEmpty)
        id: (name: drug.name, doses: doses),
  };
  final old = left(before);
  final current = left(pillContentsOf(intakes, monday, before.format));
  bool same(Map<PillCell, String> a, Map<PillCell, String> b) =>
      a.length == b.length && a.entries.every((e) => b[e.key] == e.value);
  bool goesOn(PillDrugContents? drug) =>
      drug?.doses.keys.any((cell) => cell.day > today) ?? false;
  // Stopped today, its doses of this morning stay in the current contents.
  bool stopped(int id) =>
      !current.containsKey(id) || goesOn(old[id]) && !goesOn(current[id]);
  return (
    changed: [
      for (final MapEntry(key: id, value: drug) in current.entries)
        if (old[id] case final o?
            when !stopped(id) && !same(o.doses, drug.doses))
          drug.name,
    ],
    added: [
      for (final MapEntry(key: id, value: drug) in current.entries)
        if (!old.containsKey(id)) drug.name,
    ],
    stopped: [
      for (final MapEntry(key: id, value: drug) in old.entries)
        if (stopped(id)) drug.name,
    ],
  );
}

String encodePillContents(Map<DateTime, PillContents> weeks) => jsonEncode({
  for (final MapEntry(key: monday, value: week) in weeks.entries)
    monday.toIso8601String().substring(0, 10): {
      'format': week.format.name,
      'drugs': {
        for (final MapEntry(key: id, value: drug) in week.drugs.entries)
          '$id': {
            'name': drug.name,
            'doses': {
              for (final MapEntry(key: cell, value: dose) in drug.doses.entries)
                '${cell.day} ${cell.slot.name}': dose,
            },
          },
      },
    },
});

/// Unreadable contents are ignored: nothing is compared then.
Map<DateTime, PillContents> decodePillContents(String? text) {
  if (text == null || text.isEmpty) return const {};
  PillCell cell(String key) {
    final [day, slot] = key.split(' ');
    return (day: int.parse(day), slot: PillSlot.values.byName(slot));
  }

  try {
    return {
      for (final MapEntry(key: monday, value: week)
          in (jsonDecode(text) as Map<String, dynamic>).entries)
        DateTime.parse(monday): (
          format: PillFormat.values.byName(week['format'] as String),
          drugs: {
            for (final MapEntry(key: id, value: drug)
                in (week['drugs'] as Map<String, dynamic>).entries)
              int.parse(id): (
                name: drug['name'] as String,
                doses: {
                  for (final MapEntry(key: key, value: dose)
                      in (drug['doses'] as Map<String, dynamic>).entries)
                    cell(key): dose as String,
                },
              ),
          },
        ),
    };
  } on Object {
    return const {};
  }
}
