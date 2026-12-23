import '../data/database.dart';
import 'breakdown.dart';
import 'day.dart';
import 'renewal.dart';

/// Pill box compartments of a day.
enum PillSlot { morning, noon, evening, night }

enum PillFormat { twoSlots, fourSlots }

List<PillSlot> slotsOf(PillFormat format) => switch (format) {
  PillFormat.twoSlots => const [PillSlot.morning, PillSlot.evening],
  PillFormat.fourSlots => PillSlot.values,
};

/// Compartment of an intake at [minutes] past midnight.
PillSlot slotOf(int minutes, PillFormat format) => switch (format) {
  PillFormat.twoSlots =>
    minutes < 14 * 60 ? PillSlot.morning : PillSlot.evening,
  PillFormat.fourSlots =>
    minutes < 11 * 60
        ? PillSlot.morning
        : minutes < 16 * 60
        ? PillSlot.noon
        : minutes < 21 * 60
        ? PillSlot.evening
        : PillSlot.night,
};

/// Saved pill box settings; [format] null until the first use.
typedef PillBoxSettings = ({
  PillFormat? format,

  /// Days as columns (L M M J V S D across), else as rows.
  bool daysAcross,
  bool reminder,
  int reminderMinutes,

  /// Monday of each prepared week, with the preparation day.
  Map<DateTime, DateTime> prepared,

  /// What each prepared week held, by Monday.
  Map<DateTime, PillContents> contents,
});

/// Doses of a drug per compartment, with its name (it can be deleted later).
typedef PillDrugContents = ({String name, Map<PillCell, String> doses});

/// What a week held when it was prepared, by drug id.
typedef PillContents = ({PillFormat format, Map<int, PillDrugContents> drugs});

const defaultPillReminderMinutes = 18 * 60;

DateTime mondayOf(DateTime d) =>
    DateTime(d.year, d.month, d.day - d.weekday + 1);

/// First week from the current one that is not prepared yet.
/// On a weekend, an unprepared current week is ending: the next one is offered.
DateTime weekToPrepare(DateTime now, Map<DateTime, DateTime> prepared) {
  var monday = mondayOf(now);
  if (!prepared.containsKey(monday) && now.weekday >= DateTime.saturday) {
    monday = DateTime(monday.year, monday.month, monday.day + 7);
  }
  while (prepared.containsKey(monday)) {
    monday = DateTime(monday.year, monday.month, monday.day + 7);
  }
  return monday;
}

/// Prepared week containing [now], if any.
DateTime? currentPillWeek(DateTime now, Map<DateTime, DateTime> prepared) {
  final monday = mondayOf(now);
  return prepared.containsKey(monday) ? monday : null;
}

/// A drug line in a compartment.
class PillLine {
  const PillLine({
    required this.drug,
    required this.dose,
    required this.parts,
    this.previousDose,
    this.stepFrom,
    this.partsTotal,
  });
  final Drug drug;
  final String dose;
  final List<BoxPart> parts;

  /// Dose of the same compartment the day before, when different.
  final String? previousDose;

  /// First day of the tapering step that brings the change, when it is one.
  final DateTime? stepFrom;

  /// What [parts] add up to when it is not [dose] (a box deleted since the
  /// breakdown was made): the compartment would get a wrong dose.
  final String? partsTotal;

  bool get changed => previousDose != null;
}

typedef PillCell = ({int day, PillSlot slot});

/// What goes into the pill box for the week starting on [monday].
class PillWeek {
  PillWeek(
    this.monday,
    this.format,
    this.cells,
    this.outside, [
    this.unsplit = const [],
  ]);
  final DateTime monday;
  final PillFormat format;

  /// Lines per compartment; days 0 (Monday) to 6.
  final Map<PillCell, List<PillLine>> cells;

  /// Drugs taken this week whose dose is not split into boxes: they stay
  /// out of the pill box (liquid, injection, free text dose).
  final List<Drug> outside;

  /// Tablets or capsules left out because no box breakdown gives their dose
  /// (no box, or strengths that cannot make it): easy to forget.
  final List<Drug> unsplit;

  /// Drugs whose breakdown does not add up to the dose in some compartment.
  List<Drug> get wrongParts => {
    for (final lines in cells.values)
      for (final l in lines)
        if (l.partsTotal != null) l.drug.id: l.drug,
  }.values.toList();

  DateTime get sunday => DateTime(monday.year, monday.month, monday.day + 6);

  List<PillCell> get orderedCells => [
    for (var d = 0; d < 7; d++)
      for (final s in slotsOf(format))
        if (cells[(day: d, slot: s)]?.isNotEmpty ?? false) (day: d, slot: s),
  ];

  /// Drugs in order of first appearance, each with its boxes by strength.
  List<(Drug, List<DrugBox>)> get drugs {
    final order = <int, (Drug, Map<int, DrugBox>)>{};
    for (final c in orderedCells) {
      for (final l in cells[c]!) {
        final entry = order.putIfAbsent(l.drug.id, () => (l.drug, {}));
        for (final p in l.parts) {
          if (p.units > 0) entry.$2[p.box.id] = p.box;
        }
      }
    }
    return [
      for (final (drug, boxes) in order.values)
        (
          drug,
          boxes.values.toList()..sort(
            (a, b) => (quantityOf(b.strength)?.value ?? 0).compareTo(
              quantityOf(a.strength)?.value ?? 0,
            ),
          ),
        ),
    ];
  }

  /// Units of [box] in each compartment that has some.
  Map<PillCell, double> unitsOf(DrugBox box) => {
    for (final c in orderedCells)
      for (final l in cells[c]!)
        for (final p in l.parts)
          if (p.box.id == box.id && p.units > 0) c: p.units,
  };

  double totalOf(DrugBox box) => unitsOf(box).values.fold(0.0, (a, b) => a + b);

  /// Last filled compartment of the week.
  PillCell? get lastCell => orderedCells.lastOrNull;

  /// First tapering change of the week, with its day.
  (Drug, DateTime)? get firstChange {
    for (final c in orderedCells) {
      for (final l in cells[c]!) {
        if (l.changed) {
          return (
            l.drug,
            DateTime(monday.year, monday.month, monday.day + c.day),
          );
        }
      }
    }
    return null;
  }
}

/// Builds the pill box week from the intakes, with the tapering steps of
/// each day; a change against the day before is marked on the line.
/// The days before [from] are left empty.
PillWeek buildPillWeek(
  List<IntakeWithDrugs> intakes,
  DateTime monday,
  PillFormat format, {
  DateTime? from,
}) {
  final cells = <PillCell, List<PillLine>>{};
  final outside = <int, Drug>{};
  final unsplit = <int, Drug>{};
  final skipped = from == null ? 0 : daysBetween(monday, dateOf(from));
  for (var d = skipped < 0 ? 0 : skipped; d < 7; d++) {
    final day = DateTime(monday.year, monday.month, monday.day + d);
    final before = _dosesOn(
      intakes,
      DateTime(day.year, day.month, day.day - 1),
    );
    for (final p in intakes) {
      if (!occursOn(p, day)) continue;
      final slot = slotOf(minutesOn(p.intake, day), format);
      for (final l in p.on(day).lines) {
        if (!fitsPillBox(l.drug)) {
          outside[l.drug.id] = l.drug;
        } else if (!l.parts.any((part) => part.units > 0)) {
          unsplit[l.drug.id] = l.drug;
        } else {
          cells
              .putIfAbsent((day: d, slot: slot), () => [])
              .add(_pillLine(p, l, day, before[(p.intake.id, l.drug.id)]));
        }
      }
    }
  }
  return PillWeek(
    monday,
    format,
    cells,
    outside.values.toList(),
    unsplit.values.toList(),
  );
}

/// Doses of [day], by intake and drug id.
Map<(int, int), String> _dosesOn(
  List<IntakeWithDrugs> intakes,
  DateTime day,
) => {
  for (final p in intakes)
    if (occursOn(p, day))
      for (final l in p.on(day).lines) (p.intake.id, l.drug.id): l.line.dose,
};

PillLine _pillLine(
  IntakeWithDrugs intake,
  IntakeLine line,
  DateTime day,
  String? previous,
) {
  final parts = [
    for (final part in line.parts)
      if (part.units > 0) part,
  ];
  final dose = line.line.dose;
  final step = intake.stepOn(line.drug.id, day);
  return PillLine(
    drug: line.drug,
    dose: dose,
    parts: parts,
    previousDose: previous != dose ? previous : null,
    stepFrom: step != null && dateOf(step.step.startOn) == day ? day : null,
    partsTotal: breakdownMismatch(dose, parts),
  );
}

/// First day to fill when preparing [monday]'s week: today in the current one.
DateTime firstPillDay(DateTime monday, DateTime now) {
  final today = dateOf(now);
  return today.isAfter(monday) ? today : monday;
}

bool fitsPillBox(Drug drug) => switch (drug.form) {
  'solution buvable' || 'injection' || 'sachet' => false,
  _ => true,
};

/// Units of [box] still in stock on [today], when the stock is known.
int? unitsInStock(
  DrugBox box,
  List<IntakeWithDrugs> intakes,
  DateTime today, {
  List<AsNeededDose> doses = const [],
}) => switch (estimateBoxEnd(box, intakes, doses: doses, today: today)) {
  BoxEnd(:final stockEnd, :final unitsPerDay) =>
    ((daysBetween(dateOf(today), stockEnd) + 1) * unitsPerDay).floor().clamp(
      0,
      1 << 30,
    ),
  BoxCovers(:final unitsLeft) =>
    unitsLeft + reserveOf(box).fold(0, (a, b) => a + b),
  BoxLeft(:final units) => units,
  _ => null,
};

/// End-of-pill-box reminders: from the day of the last compartment at
/// [minutes], then each day until the next week is prepared (« Plus tard »
/// leaves the next day's one).
List<DateTime> planPillBoxReminders(
  PillBoxSettings settings,
  List<IntakeWithDrugs> intakes,
  DateTime now,
) {
  final format = settings.format;
  if (!settings.reminder || format == null || settings.prepared.isEmpty) {
    return const [];
  }
  final last = settings.prepared.keys.reduce((a, b) => a.isAfter(b) ? a : b);
  final next = DateTime(last.year, last.month, last.day + 7);
  if (settings.prepared.containsKey(next)) return const [];
  final week = buildPillWeek(intakes, last, format);
  final lastDay = DateTime(
    last.year,
    last.month,
    last.day + (week.lastCell?.day ?? 6),
  );
  // Long past: the series goes on from today, at each new sync.
  final today = dateOf(now);
  final from = lastDay.isBefore(today) ? today : lastDay;
  return [
    for (var i = 0; i < 7; i++)
      if (DateTime(
            from.year,
            from.month,
            from.day + i,
            settings.reminderMinutes ~/ 60,
            settings.reminderMinutes % 60,
          )
          case final at when at.isAfter(now))
        at,
  ];
}
