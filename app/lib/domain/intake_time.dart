import 'package:drift/drift.dart' show Value;

import '../data/database.dart';
import 'home_time.dart';
import 'rhythm.dart';

export 'home_time.dart';

/// A time an intake had before the day [until].
typedef FormerTime = ({int minutes, DateTime until});

/// Former times of an intake, oldest first ("480@2026-12-15 540@2026-12-20").
List<FormerTime> decodeFormerTimes(String? text) => [
  for (final part in (text ?? '').split(' '))
    if (part.split('@') case [final m, final d])
      if ((int.tryParse(m), DateTime.tryParse(d)) case (
        final minutes?,
        final until?,
      ))
        (minutes: minutes, until: until),
];

String? encodeFormerTimes(List<FormerTime> times) => times.isEmpty
    ? null
    : [
        for (final t in times)
          '${t.minutes}@${t.until.toIso8601String().substring(0, 10)}',
      ].join(' ');

/// Minutes since midnight of [intake] on [day]: a day before a change of time
/// keeps its own.
int minutesOn(Intake intake, DateTime day) {
  if (intake.formerTimes == null) return intake.minutes;
  final d = dateOf(day);
  for (final t in decodeFormerTimes(intake.formerTimes)) {
    if (d.isBefore(t.until)) return t.minutes;
  }
  return intake.minutes;
}

/// Instant of [intake] on the [home] day.
DateTime scheduledTime(
  Intake intake,
  DateTime day, [
  HomeTime home = HomeTime.phone,
]) => home.at(day, minutesOn(intake, day));

/// Home day of the occurrence of [intake] at [scheduled]; the day at that
/// instant when no occurrence matches (time changed since).
DateTime occurrenceDay(
  Intake intake,
  DateTime scheduled, [
  HomeTime home = HomeTime.phone,
]) {
  final day = home.dayOf(scheduled);
  for (final i in const [0, -1, 1]) {
    final d = addDays(day, i);
    if (scheduledTime(intake, d, home) == scheduled) return d;
  }
  return day;
}

/// Latest occurrence time of [intake] not after [now].
DateTime lastOccurrence(
  Intake intake,
  DateTime now, [
  HomeTime home = HomeTime.phone,
]) {
  final today = home.dayOf(now);
  var i = 1;
  var at = scheduledTime(intake, addDays(today, i), home);
  while (at.isAfter(now)) {
    at = scheduledTime(intake, addDays(today, --i), home);
  }
  return at;
}

/// When the changes of an intake saved at [now] start. When its time moves to
/// [minutes], just after its last occurrence at the old time, today at the
/// earliest: the next occurrence at the new time already follows them, even if
/// earlier than [now] today.
DateTime changesFrom(
  Intake? old,
  int minutes,
  DateTime now, [
  HomeTime home = HomeTime.phone,
]) {
  if (old == null || old.minutes == minutes) return now;
  final afterLast = lastOccurrence(
    old,
    now,
    home,
  ).add(const Duration(minutes: 1));
  final today = home.at(home.dayOf(now), 0);
  return afterLast.isBefore(today) ? today : afterLast;
}

/// Home day of the first occurrence of [old] once moved to [minutes], at [from].
DateTime movedDay(
  Intake old,
  int minutes,
  DateTime from, [
  HomeTime home = HomeTime.phone,
]) => occurrenceDay(
  old.copyWith(minutes: minutes, formerTimes: const Value(null)),
  from,
  home,
);

/// Former times of [old] once its time is [minutes] from the home day [until].
List<FormerTime> formerTimesAfter(
  Intake old,
  int minutes,
  DateTime until, [
  HomeTime home = HomeTime.phone,
]) {
  final day = dateOf(until);
  final before = decodeFormerTimes(old.formerTimes);
  final last = minutesOn(old, addDays(day, -1));
  final created = old.createdAt;
  return [
        for (final t in before)
          if (t.until.isBefore(day)) t,
        if (last != minutes) (minutes: last, until: day),
      ]
      .where((t) => created == null || t.until.isAfter(home.dayOf(created)))
      .toList();
}
