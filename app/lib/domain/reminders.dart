import '../data/database.dart';
import 'day.dart';

/// Re-reminder cadence for the "repeat" and "alarm" levels.
const repeatInterval = Duration(minutes: 5);
const repeatCount = 6;
const postponeDelay = Duration(minutes: 15);

/// Default "late" delay; beyond it a marked intake asks the actual intake time.
const lateDelay = Duration(minutes: 30);

/// One reminder: [rank] 0 is the main one, 1.. are re-reminders. Weekly
/// repeating unless [at] is set (dated occurrence of a non-weekly schedule).
class WeeklyReminder {
  const WeeklyReminder({
    required this.id,
    required this.intakeId,
    required this.weekday,
    required this.minutes,
    required this.rank,
    required this.level,
    this.at,
    this.last = false,
    this.home = HomeTime.phone,
  });

  final int id;
  final int intakeId;

  /// Weekday (1 = Monday) and time of the intake occurrence it belongs to, in
  /// the [home] zone.
  final int weekday;
  final int minutes;
  final int rank;
  final ReminderLevel level;

  /// Scheduled time of the occurrence when the reminder does not repeat weekly.
  final DateTime? at;

  /// Last occurrence planned ahead while more follow: the app must be opened
  /// (or the daily background task run) to plan the next ones.
  final bool last;
  final HomeTime home;

  Duration get offset => repeatInterval * rank;
}

/// Stable notification id: room for 100 reminders per intake and weekday.
int reminderId(int intakeId, int day, int rank) =>
    intakeId * 1000 + day * 100 + rank;

/// Id of a dated reminder: [index] of the occurrence in the plan (below 10).
int datedReminderId(int intakeId, int index, int rank) =>
    intakeId * 1000 + index * 10 + rank;

/// One-off "Reporter" reminder id for an intake.
int postponeId(int intakeId) => intakeId * 1000 + 99;

/// Id of the [rank]th re-reminder of a postponed intake (1..), above the
/// weekday ids (100 to 799).
int postponeRepeatId(int intakeId, int rank) => intakeId * 1000 + 800 + rank;

bool isPostponeId(int id) => id % 1000 == 99 || id % 1000 >= 800;

/// A postponed intake rings again [postponeDelay] after [now], then repeats
/// like the first reminder.
List<({int id, int rank, DateTime at})> postponedReminders(
  int intakeId,
  ReminderLevel level,
  DateTime now,
) {
  final first = now.add(postponeDelay);
  return [
    (id: postponeId(intakeId), rank: 0, at: first),
    for (var rank = 1; rank <= _repeats(level); rank++)
      (
        id: postponeRepeatId(intakeId, rank),
        rank: rank,
        at: first.add(repeatInterval * rank),
      ),
  ];
}

/// Dated reminders cover at most this many occurrences ahead…
const datedOccurrences = 10;

/// …within this many days; each app opening and the daily background task
/// plan them again.
const datedHorizonDays = 92;

/// Re-reminders (rank 1..) are planned as one-off alarms for the occurrences
/// of the next two days only; the daily background task and each app opening
/// plan them again. Keeps a loaded treatment far below Android's 500 alarms per
/// app.
const repeatHorizon = Duration(days: 2);

/// Weekly repeating reminders fit intakes on fixed weekdays with nothing ending:
/// no other rhythm, no start in the future, no end date, no stop in a plan.
bool repeatsWeekly(IntakeWithDrugs p, DateTime now) {
  for (final l in p.lines) {
    final r = Rhythm.of(l.line);
    if (!r.byWeek || r.endOn != null) return false;
    if (r.startOn case final s? when dateOf(s).isAfter(p.home.dayOf(now))) {
      return false;
    }
  }
  return !p.steps.values.any((plan) => plan.any((s) => s.step.dose == null));
}

List<WeeklyReminder> planReminders(
  List<IntakeWithDrugs> intakes,
  ReminderLevel globalLevel, {
  DateTime? now,
}) {
  final at = now ?? DateTime.now();
  return [
    for (final p in intakes)
      if (p.lines.isNotEmpty)
        ...(repeatsWeekly(p, at)
            ? _weeklyReminders(p, globalLevel, at)
            : _datedReminders(p, globalLevel, at)),
  ];
}

Iterable<WeeklyReminder> _weeklyReminders(
  IntakeWithDrugs p,
  ReminderLevel globalLevel,
  DateTime now,
) sync* {
  final weekdays = p.lines.fold(0, (days, l) => days | l.line.weekdays);
  for (var day = 1; day <= 7; day++) {
    if (weekdays & (1 << (day - 1)) == 0) continue;
    yield WeeklyReminder(
      id: reminderId(p.intake.id, day, 0),
      intakeId: p.intake.id,
      weekday: day,
      minutes: p.intake.minutes,
      rank: 0,
      level: _level(p, globalLevel),
      home: p.home,
    );
  }
  final ranks = _ranks(p, globalLevel);
  if (ranks == 0) return;
  final today = p.home.dayOf(now);
  // From yesterday: a late-evening intake still re-reminds after midnight.
  for (var i = -1; i <= repeatHorizon.inDays; i++) {
    final day = addDays(today, i);
    if (!occursOn(p, day)) continue;
    final scheduled = p.timeOn(day);
    if (!scheduled.isBefore(now.add(repeatHorizon)) ||
        _beforeCreation(p, scheduled)) {
      continue;
    }
    for (var rank = 1; rank <= ranks; rank++) {
      if (!scheduled.add(repeatInterval * rank).isAfter(now)) continue;
      yield WeeklyReminder(
        id: reminderId(p.intake.id, day.weekday, rank),
        intakeId: p.intake.id,
        weekday: day.weekday,
        minutes: minutesOn(p.intake, day),
        rank: rank,
        level: _level(p, globalLevel),
        at: scheduled,
        home: p.home,
      );
    }
  }
}

Iterable<WeeklyReminder> _datedReminders(
  IntakeWithDrugs p,
  ReminderLevel globalLevel,
  DateTime now,
) sync* {
  final occurrences = upcomingOccurrences(p, now);
  final more =
      occurrences.isNotEmpty && occursAfter(p, p.dayOf(occurrences.last));
  for (final (index, scheduled) in occurrences.indexed) {
    final day = p.dayOf(scheduled);
    for (var rank = 0; rank <= _ranks(p, globalLevel); rank++) {
      if (!scheduled.add(repeatInterval * rank).isAfter(now)) continue;
      if (rank > 0 && !scheduled.isBefore(now.add(repeatHorizon))) break;
      yield WeeklyReminder(
        id: datedReminderId(p.intake.id, index, rank),
        intakeId: p.intake.id,
        weekday: day.weekday,
        minutes: minutesOn(p.intake, day),
        rank: rank,
        level: _level(p, globalLevel),
        at: scheduled,
        last: more && index == occurrences.length - 1,
        home: p.home,
      );
    }
  }
}

bool _beforeCreation(IntakeWithDrugs p, DateTime scheduled) {
  final created = p.intake.createdAt;
  return created != null && scheduled.isBefore(created);
}

int _ranks(IntakeWithDrugs p, ReminderLevel global) =>
    _repeats(_level(p, global));

int _repeats(ReminderLevel level) =>
    level == ReminderLevel.simple ? 0 : repeatCount;

/// Next occurrences of [p] whose last re-reminder is still ahead of [now].
List<DateTime> upcomingOccurrences(IntakeWithDrugs p, DateTime now) {
  final result = <DateTime>[];
  final today = p.home.dayOf(now);
  for (var i = -1; i <= datedHorizonDays; i++) {
    final day = addDays(today, i);
    if (!occursOn(p, day)) continue;
    final scheduled = p.timeOn(day);
    if (!scheduled.add(repeatInterval * repeatCount).isAfter(now) ||
        _beforeCreation(p, scheduled)) {
      continue;
    }
    result.add(scheduled);
    if (result.length == datedOccurrences) break;
  }
  return result;
}

/// Whether [p] occurs again within a year after the home [day].
bool occursAfter(IntakeWithDrugs p, DateTime day) {
  for (var i = 1; i <= 366; i++) {
    if (occursOn(p, addDays(day, i))) return true;
  }
  return false;
}

ReminderLevel _level(IntakeWithDrugs p, ReminderLevel global) =>
    p.intake.reminderLevel ?? global;

/// Next occurrence (intake time) of [r] whose reminder time is after [now].
DateTime nextOccurrence(WeeklyReminder r, DateTime now, [HomeTime? home]) {
  home ??= r.home;
  final today = home.dayOf(now);
  for (var i = -1; i <= 8; i++) {
    final day = addDays(today, i);
    if (day.weekday != r.weekday) continue;
    final scheduled = home.at(day, r.minutes);
    if (scheduled.add(r.offset).isAfter(now)) return scheduled;
  }
  throw StateError('no occurrence within a week');
}

/// Occurrence of [r] to plan at [now], and whether Android can repeat it every
/// week from there: it counts from now, in the current home zone only.
({DateTime at, bool repeats}) plannedOccurrence(
  WeeklyReminder r,
  DateTime now, {
  required bool Function(DateTime scheduled) handled,
}) {
  final next = nextOccurrence(r, now);
  if (handled(next)) {
    return (at: nextOccurrence(r, next.add(r.offset)), repeats: false);
  }
  return (at: next, repeats: next == nextOccurrence(r, now, r.home.current));
}

/// True when the occurrence needs no more reminders (every drug marked, or postponed).
bool occurrenceHandled(
  IntakeWithDrugs intake,
  DateTime scheduled,
  List<HistoryEntry> history,
) {
  final marked = {
    for (final h in history)
      if (h.intakeId == intake.intake.id && h.scheduledAt == scheduled)
        h.drugId: h.status,
  };
  if (marked.isEmpty) return false;
  if (marked.values.contains(IntakeStatus.postponed)) return true;
  return dueAt(
    intake.atInstant(scheduled),
    scheduled,
  ).lines.every((l) => marked.containsKey(l.drug.id));
}

/// True when every drug of the occurrence is taken or not taken: a displayed
/// reminder can then be removed. A postponed occurrence keeps ringing.
bool occurrenceSettled(
  IntakeWithDrugs intake,
  DateTime scheduled,
  List<HistoryEntry> history,
) {
  final marked = {
    for (final h in history)
      if (h.intakeId == intake.intake.id && h.scheduledAt == scheduled)
        h.drugId: h.status,
  };
  return dueAt(intake.atInstant(scheduled), scheduled).lines.every((l) {
    final s = marked[l.drug.id];
    return s != null && s != IntakeStatus.postponed;
  });
}

/// Whether a displayed reminder of [intake] must be cancelled at [now].
bool cancelDisplayedReminder(
  IntakeWithDrugs? intake,
  List<HistoryEntry> history,
  DateTime now,
) {
  if (intake == null) return true;
  final scheduled = latestOccurrence(intake, now);
  return scheduled == null || occurrenceSettled(intake, scheduled, history);
}

/// Whether a pending postponed reminder (dated [payload]) must be cancelled:
/// its intake is gone or its occurrence is settled.
bool cancelPostponedReminder(
  String? payload,
  Map<int, IntakeWithDrugs> intakesById,
  List<HistoryEntry> history,
) {
  final parts = payload?.split('|');
  if (parts case ['d', final id, final ms]) {
    final intake = intakesById[int.tryParse(id)];
    final millis = int.tryParse(ms);
    if (intake == null || millis == null) return true;
    return occurrenceSettled(
      intake,
      DateTime.fromMillisecondsSinceEpoch(millis),
      history,
    );
  }
  return true;
}

/// Unresolved occurrences whose next intake time has come (they must be settled first).
List<DayIntake> toSettle(
  List<IntakeWithDrugs> intakes,
  List<HistoryEntry> history,
  DateTime now,
) {
  final today = DateTime(now.year, now.month, now.day);
  final occurrences = <DayIntake>[
    for (var i = -1; i <= 1; i++)
      ...intakesOfDay(
        intakes,
        history,
        DateTime(today.year, today.month, today.day + i),
        now,
      ),
  ]..sort((a, b) => a.scheduled.compareTo(b.scheduled));

  final result = <DayIntake>[];
  bool beforeCreation(DayIntake o) {
    final created = o.intake.intake.createdAt;
    return created != null && o.scheduled.isBefore(created);
  }

  for (var i = 0; i < occurrences.length - 1; i++) {
    final o = occurrences[i];
    final next = occurrences
        .skip(i + 1)
        .firstWhere((s) => s.scheduled.isAfter(o.scheduled), orElse: () => o);
    if (identical(next, o) ||
        now.isBefore(next.scheduled) ||
        beforeCreation(o)) {
      continue;
    }
    final unresolved = o.intake.lines.any((l) {
      final s = o.statuses[l.drug.id];
      return s == null || s == IntakeStatus.postponed;
    });
    if (unresolved) result.add(o);
  }
  return result;
}

/// Latest scheduled time of [intake] not after [now], within the last week.
DateTime? latestOccurrence(IntakeWithDrugs intake, DateTime now) {
  final today = intake.home.dayOf(now);
  for (var i = 1; i >= -7; i--) {
    final day = addDays(today, i);
    final scheduled = intake.timeOn(day);
    if (occursOn(intake, day) && !scheduled.isAfter(now)) {
      return scheduled;
    }
  }
  return null;
}

/// True when [now] is more than [delay] (the user's "late" setting) after [scheduled].
bool isLate(DateTime scheduled, DateTime now, Duration delay) =>
    now.isAfter(scheduled.add(delay));

/// Validating earlier than this before the scheduled time asks for confirmation.
const earlyDelay = Duration(minutes: 10);

bool isEarly(DateTime scheduled, DateTime now) =>
    scheduled.difference(now) > earlyDelay;

/// Longest an « Alarme insistante » rings before its notification is removed;
/// the next re-reminder rings again.
const alarmLoop = Duration(minutes: 1);

/// Sound of the « Alarme insistante » level, for Néovie only. Android fixes a
/// channel's sound once created: each change gets a new channel id.
class AlarmSound {
  const AlarmSound({this.uri, this.title, this.version = 0});

  /// Picked sound; null for the phone's default alarm sound.
  final String? uri;
  final String? title;
  final int version;

  static const systemDefault = AlarmSound();
  static const defaultUri = 'content://settings/system/alarm_alert';
  static const channelPrefix = 'alarms_v';

  String get channelId => '$channelPrefix${version + 1}';
  String get soundUri => uri ?? defaultUri;
}
