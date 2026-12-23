import '../data/database.dart';
import 'day.dart';
import 'lateness.dart';

/// How an occurrence went, from best to worst.
enum Outcome { onTime, late, postponed, partial, notTaken, unvalidated }

/// Colour of a day in the history calendar (historique.html).
enum DayMood { none, ok, late, missed }

DayMood moodOf(Outcome o) => switch (o) {
  Outcome.onTime => DayMood.ok,
  Outcome.late || Outcome.postponed || Outcome.partial => DayMood.late,
  Outcome.notTaken || Outcome.unvalidated => DayMood.missed,
};

/// A drug of a partial occurrence: [status] null when not marked.
typedef PastDrug = ({
  int drugId,
  String? name,
  String dose,
  IntakeStatus? status,
});

/// One past intake occurrence with its outcome.
class PastIntake {
  const PastIntake({
    required this.label,
    required this.scheduled,
    required this.outcome,
    this.takenAt,
    this.note,
    this.drugs = const [],
  });
  final String label;
  final DateTime scheduled;
  final Outcome outcome;
  final DateTime? takenAt;
  final String? note;

  /// Per drug detail of a partial occurrence, empty otherwise.
  final List<PastDrug> drugs;

  /// Minutes after the scheduled time, for a late intake.
  int get lateMinutes => takenAt?.difference(scheduled).inMinutes ?? 0;
}

DateTime _date(DateTime d) => DateTime(d.year, d.month, d.day);

/// Past occurrences of [day] (none after [now]), ordered by time. History rows
/// that match no current occurrence (time changed since) are kept as they are.
List<PastIntake> pastIntakesOf(
  List<IntakeWithDrugs> intakes,
  List<HistoryEntry> history,
  DateTime day,
  DateTime now,
  LateDelays delays,
) {
  final ofDay = [
    for (final h in history)
      if (_date(h.scheduledAt) == _date(day)) h,
  ];
  final result = <PastIntake>[];
  final seen = <(int, DateTime)>{};
  for (final e in intakesOfDay(intakes, ofDay, day, now)) {
    seen.add((e.intake.intake.id, e.scheduled));
    final note = ofDay
        .where(
          (h) =>
              h.intakeId == e.intake.intake.id &&
              h.scheduledAt == e.scheduled &&
              (h.note?.isNotEmpty ?? false),
        )
        .map((h) => h.note!)
        .firstOrNull;
    final outcome = switch (e.state) {
      IntakeState.upcoming || IntakeState.beforeAdded => null,
      // Today is still open: an unmarked intake is not missed yet.
      IntakeState.toMark when _date(day) == _date(now) => null,
      IntakeState.toMark => Outcome.unvalidated,
      IntakeState.notTaken => Outcome.notTaken,
      IntakeState.partial => Outcome.partial,
      IntakeState.postponed => Outcome.postponed,
      IntakeState.taken
          when e.takenAt != null &&
              e.takenAt!.difference(e.scheduled) > delays.late =>
        Outcome.late,
      IntakeState.taken => Outcome.onTime,
    };
    if (outcome == null) continue;
    result.add(
      PastIntake(
        label: e.intake.intake.label,
        scheduled: e.scheduled,
        outcome: outcome,
        takenAt: e.takenAt,
        note: note,
        drugs: outcome == Outcome.partial
            ? [
                for (final l in e.intake.lines)
                  (
                    drugId: l.drug.id,
                    name: l.drug.name,
                    dose: l.line.dose,
                    status: e.statuses[l.drug.id],
                  ),
              ]
            : const [],
      ),
    );
  }
  final labels = {for (final p in intakes) p.intake.id: p.intake.label};
  final orphans = <(int, DateTime), List<HistoryEntry>>{};
  for (final h in ofDay) {
    final key = (h.intakeId, h.scheduledAt);
    if (!seen.contains(key)) (orphans[key] ??= []).add(h);
  }
  for (final MapEntry(key: (id, at), value: rows) in orphans.entries) {
    final statuses = rows.map((r) => r.status).toSet();
    final takenAt = rows
        .map((r) => r.takenAt)
        .whereType<DateTime>()
        .fold<DateTime?>(null, (a, b) => a == null || b.isAfter(a) ? b : a);
    final Outcome outcome;
    if (statuses.length == 1 && statuses.single == IntakeStatus.taken) {
      outcome = takenAt != null && takenAt.difference(at) > delays.late
          ? Outcome.late
          : Outcome.onTime;
    } else if (statuses.length == 1 &&
        statuses.single == IntakeStatus.notTaken) {
      outcome = Outcome.notTaken;
    } else if (statuses.length == 1 &&
        statuses.single == IntakeStatus.postponed) {
      outcome = Outcome.postponed;
    } else {
      outcome = Outcome.partial;
    }
    result.add(
      PastIntake(
        label: labels[id] ?? '',
        scheduled: at,
        outcome: outcome,
        takenAt: takenAt,
        note: rows.map((r) => r.note).whereType<String>().firstOrNull,
        drugs: outcome == Outcome.partial
            ? [
                for (final r in rows)
                  (
                    drugId: r.drugId,
                    name: null,
                    dose: r.dose,
                    status: r.status,
                  ),
              ]
            : const [],
      ),
    );
  }
  result.sort((a, b) => a.scheduled.compareTo(b.scheduled));
  return result;
}

/// Worst outcome of the day; [DayMood.none] when nothing was due.
DayMood dayMood(List<PastIntake> past) => past.isEmpty
    ? DayMood.none
    : past
          .map((p) => moodOf(p.outcome))
          .reduce((a, b) => a.index >= b.index ? a : b);

/// First day with something to follow: the oldest intake creation or
/// history row, at most [maxDays] before [now].
DateTime historyStart(
  List<IntakeWithDrugs> intakes,
  List<HistoryEntry> history,
  DateTime now, {
  int maxDays = 730,
}) {
  var start = _date(now);
  for (final p in intakes) {
    final c = p.intake.createdAt;
    if (c != null && c.isBefore(start)) start = _date(c);
  }
  for (final h in history) {
    if (h.scheduledAt.isBefore(start)) start = _date(h.scheduledAt);
  }
  final floor = DateTime(now.year, now.month, now.day - maxDays);
  return start.isBefore(floor) ? floor : start;
}
