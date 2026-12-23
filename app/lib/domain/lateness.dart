import '../data/database.dart';
import 'day.dart';
import 'reminders.dart';

/// Late-dose tiers. Display rule only, never dose advice.
enum Lateness {
  /// Up to [LateDelays.late].
  onTime,

  /// Up to [LateDelays.veryLate]: "En retard", popup at validation.
  late,

  /// Up to half the interval: "Retard important".
  veryLate,

  /// Beyond half the interval: considered forgotten.
  missed,
}

const veryLateDelay = Duration(hours: 2);

/// Longest team instructions kept (typed or read on a document).
const maxProtocolLength = 4000;

/// Bounds of the late and very late tiers, editable in Settings.
typedef LateDelays = ({Duration late, Duration veryLate});

const defaultLateDelays = (late: lateDelay, veryLate: veryLateDelay);

/// Longest interval used for the half-interval rule (one intake a day).
const _maxInterval = Duration(hours: 24);

/// Half the shortest interval between this occurrence and the next one of any of its
/// drugs: 6 h for two intakes a day, 12 h for one.
Duration forgetAfter(
  IntakeWithDrugs intake,
  DateTime scheduled,
  List<IntakeWithDrugs> all,
) {
  var interval = _maxInterval;
  for (final line in intake.lines) {
    final next = _nextOccurrence([
      for (final other in all)
        if (other.lines.any((l) => l.drug.id == line.drug.id)) other,
    ], scheduled);
    if (next != null && next.difference(scheduled) < interval) {
      interval = next.difference(scheduled);
    }
  }
  return interval ~/ 2;
}

Lateness lateness(
  Duration delay,
  Duration forgetAfter, [
  LateDelays delays = defaultLateDelays,
]) {
  if (delay <= delays.late) return Lateness.onTime;
  if (delay > forgetAfter) return Lateness.missed;
  if (delay > delays.veryLate) return Lateness.veryLate;
  return Lateness.late;
}

/// First occurrence of any of [intakes] strictly after [after], within a week.
DateTime? _nextOccurrence(List<IntakeWithDrugs> intakes, DateTime after) {
  DateTime? best;
  for (var i = -1; i <= 7 && best == null; i++) {
    for (final p in intakes) {
      final day = addDays(p.home.dayOf(after), i);
      if (!occursOn(p, day)) continue;
      final t = p.timeOn(day);
      if (t.isAfter(after) && (best == null || t.isBefore(best))) best = t;
    }
  }
  return best;
}

bool isUnmarked(DayIntake e) => switch (e.state) {
  IntakeState.upcoming || IntakeState.toMark || IntakeState.postponed => true,
  _ => false,
};

/// Intakes shown in front on the day screen: every unmarked one whose time has come
/// until it reaches the missed tier; when there is none, the next upcoming one(s).
List<DayIntake> frontIntakes(
  List<DayIntake> entries,
  List<IntakeWithDrugs> all,
  DateTime now,
) {
  final due = [
    for (final e in entries)
      if (isUnmarked(e) &&
          !now.isBefore(e.scheduled) &&
          now.difference(e.scheduled) <=
              forgetAfter(e.intake, e.scheduled, all))
        e,
  ];
  if (due.isNotEmpty) return due;
  DateTime? next;
  for (final e in entries) {
    if (isUnmarked(e) &&
        now.isBefore(e.scheduled) &&
        (next == null || e.scheduled.isBefore(next))) {
      next = e.scheduled;
    }
  }
  return [
    for (final e in entries)
      if (isUnmarked(e) && e.scheduled == next) e,
  ];
}

/// Late and very late occurrences validated in the 7 days before [now];
/// [exclude] (intake id, scheduled time) is left out.
({int late, int veryLate}) recentLateness(
  List<HistoryEntry> history,
  List<IntakeWithDrugs> intakes,
  DateTime now,
  LateDelays delays, {
  (int, DateTime)? exclude,
}) {
  final since = now.subtract(const Duration(days: 7));
  final takenAt = <(int, DateTime), DateTime>{};
  for (final h in history) {
    final at = h.takenAt;
    if (h.status != IntakeStatus.taken || at == null) continue;
    if (h.scheduledAt.isBefore(since) || h.scheduledAt.isAfter(now)) continue;
    final key = (h.intakeId, h.scheduledAt);
    if (key == exclude) continue;
    if (takenAt[key] case final t? when !at.isAfter(t)) continue;
    takenAt[key] = at;
  }
  final byId = {for (final p in intakes) p.intake.id: p};
  var late = 0;
  var veryLate = 0;
  for (final MapEntry(key: (id, scheduled), value: at) in takenAt.entries) {
    final p = byId[id];
    final forget = p == null
        ? _maxInterval ~/ 2
        : forgetAfter(p, scheduled, intakes);
    switch (lateness(at.difference(scheduled), forget, delays)) {
      case Lateness.late:
        late++;
      case Lateness.veryLate:
        veryLate++;
      default:
    }
  }
  return (late: late, veryLate: veryLate);
}
