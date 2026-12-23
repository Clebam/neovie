import '../data/database.dart';
import 'intake_time.dart';
import 'rhythm.dart';

export 'intake_time.dart';
export 'rhythm.dart';

/// Whether [intake] existed on the [home] day: occurrences before its creation are ignored.
bool intakeActiveOn(
  Intake intake,
  DateTime day, [
  HomeTime home = HomeTime.phone,
]) {
  final created = intake.createdAt;
  return created == null || !dateOf(day).isBefore(home.dayOf(created));
}

/// Drug line whose last day is more than a month ago.
bool lineEndedLongAgo(IntakeDrug line, DateTime now) {
  final end = line.endOn;
  return end != null &&
      DateTime(end.year, end.month + 1, end.day).isBefore(dateOf(now));
}

/// Intake whose drugs all ended more than a month ago: moved to « Prises de médicaments terminées ».
bool endedLongAgo(IntakeWithDrugs p, DateTime now) =>
    p.lines.isNotEmpty && p.lines.every((l) => lineEndedLongAgo(l.line, now));

/// Drug line still current on [day]: no end date, or not before [day].
bool lineCurrent(IntakeDrug line, DateTime day) =>
    line.endOn == null || !dateOf(line.endOn!).isBefore(dateOf(day));

/// Whether [p] has something to take on its home [day]: at least one drug due by its
/// rhythm and not stopped by its tapering plan. An intake without drug never occurs.
bool occursOn(IntakeWithDrugs p, DateTime day) =>
    intakeActiveOn(p.intake, day, p.home) && p.on(day).lines.isNotEmpty;

/// Occurrences of [p] on the phone's [day], with their home day: none, one, or
/// two when the phone is in another time zone.
List<({DateTime day, DateTime at})> occurrencesOn(
  IntakeWithDrugs p,
  DateTime day,
) => [
  for (final i in p.home.zone == null ? const [0] : const [-1, 0, 1])
    if (addDays(day, i) case final d when dateOf(p.timeOn(d)) == dateOf(day))
      if (occursOn(p, d)) (day: d, at: p.timeOn(d)),
];

enum IntakeState {
  upcoming,
  toMark,
  taken,
  partial,
  notTaken,
  postponed,

  /// Time already past when the intake was created: neither due nor missed,
  /// still open to marking.
  beforeAdded,
}

class DayIntake {
  const DayIntake(
    this.intake,
    this.scheduled,
    this.state,
    this.statuses, {
    this.takenAt,
    this.details = const {},
  });
  final IntakeWithDrugs intake;
  final DateTime scheduled;
  final IntakeState state;

  /// Tells this occurrence from the others on screen.
  String get occurrence =>
      '${intake.intake.id}-${scheduled.millisecondsSinceEpoch}';

  /// Latest time a drug of this occurrence was taken.
  final DateTime? takenAt;

  /// Status per drug id, absent when not marked yet.
  final Map<int, IntakeStatus> statuses;

  /// Saved detail per drug id ("1 × 5 mg à 20:00 + 2 × 1 mg non pris"), when any.
  final Map<int, String> details;
}

/// Intakes scheduled on the phone's [day] with their state, ordered by time.
List<DayIntake> intakesOfDay(
  List<IntakeWithDrugs> intakes,
  List<HistoryEntry> history,
  DateTime day,
  DateTime now,
) {
  final found = [
    for (final (i, p) in intakes.indexed)
      for (final o in occurrencesOn(p, day))
        (i, _dayIntake(p.on(o.day), history, o.at, now)),
  ];
  found.sort((a, b) {
    final byTime = a.$2.scheduled.compareTo(b.$2.scheduled);
    return byTime != 0 ? byTime : a.$1.compareTo(b.$1);
  });
  return [for (final (_, item) in found) item];
}

/// Occurrences of [intakes] still to come at [now], but already past once their
/// times are read with [next].
List<DateTime> passedBySwitch(
  List<IntakeWithDrugs> intakes,
  HomeTime next,
  DateTime now,
) => [
  for (final p in intakes)
    for (final day in daysFrom(
      addDays(dateOf(now), -1),
      addDays(dateOf(now), 1),
    ))
      if (occursOn(p, day) && p.timeOn(day).isAfter(now))
        if (next.at(day, minutesOn(p.intake, day)) case final at
            when !at.isAfter(now))
          at,
];

/// Lines of [p] due at [scheduled]: a drug added to the intake later is not.
IntakeWithDrugs dueAt(IntakeWithDrugs p, DateTime scheduled) {
  final due = [
    for (final l in p.lines)
      if (l.line.addedAt == null || !scheduled.isBefore(l.line.addedAt!)) l,
  ];
  return due.length == p.lines.length ? p : p.withLines(due);
}

/// Time of the occurrence of [p] at [current]. Changes of time made before they
/// were recorded (schema v17): an older validated occurrence keeps its own.
DateTime _recordedTime(
  IntakeWithDrugs p,
  List<HistoryEntry> history,
  DateTime current,
  DateTime now,
) {
  final yesterday = DateTime(now.year, now.month, now.day - 1);
  if (!dateOf(current).isBefore(yesterday)) return current;
  DateTime? recorded;
  for (final h in history) {
    final at = h.scheduledAt;
    if (h.intakeId != p.intake.id || dateOf(at) != dateOf(current)) continue;
    if (at == current) return current;
    if (p.timeOn(p.dayOf(at)) == at) continue;
    if (recorded == null || at.isAfter(recorded)) recorded = at;
  }
  return recorded ?? current;
}

DayIntake _dayIntake(
  IntakeWithDrugs all,
  List<HistoryEntry> history,
  DateTime at,
  DateTime now,
) {
  final scheduled = _recordedTime(all, history, at, now);
  final due = dueAt(all, scheduled);
  final addedLater = due.lines.isEmpty && all.lines.isNotEmpty;
  final shown = addedLater ? all : due;
  // A marked drug shows the dose recorded at the time.
  final recorded = {
    for (final h in history)
      if (h.intakeId == shown.intake.id &&
          h.scheduledAt == scheduled &&
          h.status != IntakeStatus.postponed)
        h.drugId: h.dose,
  };
  final p = recorded.isEmpty
      ? shown
      : shown.withLines([
          for (final l in shown.lines)
            if (recorded[l.drug.id] case final dose? when dose != l.line.dose)
              IntakeLine(l.line.copyWith(dose: dose), l.drug, const [])
            else
              l,
        ], closed: shown.closed);
  final statuses = {
    for (final h in history)
      if (h.intakeId == p.intake.id && h.scheduledAt == scheduled)
        h.drugId: h.status,
  };
  final details = {
    for (final h in history)
      if (h.intakeId == p.intake.id &&
          h.scheduledAt == scheduled &&
          h.detail != null)
        h.drugId: h.detail!,
  };
  DateTime? takenAt;
  for (final h in history) {
    if (h.intakeId == p.intake.id &&
        h.scheduledAt == scheduled &&
        h.status == IntakeStatus.taken &&
        h.takenAt != null &&
        (takenAt == null || h.takenAt!.isAfter(takenAt))) {
      takenAt = h.takenAt;
    }
  }
  final expected = p.lines.map((l) => l.drug.id).toList();
  final marked = expected
      .map((id) => statuses[id])
      .whereType<IntakeStatus>()
      .toList();

  final IntakeState state;
  if (marked.isEmpty) {
    final created = p.intake.createdAt;
    state = now.isBefore(scheduled)
        ? IntakeState.upcoming
        : addedLater || (created != null && scheduled.isBefore(created))
        ? IntakeState.beforeAdded
        : IntakeState.toMark;
  } else if (marked.length == expected.length &&
      marked.every((s) => s == IntakeStatus.taken)) {
    state = IntakeState.taken;
  } else if (marked.length == expected.length &&
      marked.every((s) => s == IntakeStatus.notTaken)) {
    state = IntakeState.notTaken;
  } else if (marked.every((s) => s == IntakeStatus.postponed)) {
    state = IntakeState.postponed;
  } else {
    state = IntakeState.partial;
  }
  return DayIntake(
    p,
    scheduled,
    state,
    statuses,
    takenAt: takenAt,
    details: details,
  );
}
