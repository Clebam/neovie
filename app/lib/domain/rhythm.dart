import 'dart:math';

import 'package:drift/drift.dart' show Value;

import '../data/database.dart';
import 'home_time.dart';

const everyDay = 127;

/// Odd (1, 3, 5…) or even (2, 4, 6…) days of the month.
enum DayParity {
  odd(1),
  even(2);

  const DayParity(this.code);
  final int code;

  static DayParity? of(int? code) =>
      values.where((p) => p.code == code).firstOrNull;
}

DateTime dateOf(DateTime d) => DateTime(d.year, d.month, d.day);

/// Whole days from [a] to [b], ignoring the time and daylight saving changes.
int daysBetween(DateTime a, DateTime b) => DateTime.utc(
  b.year,
  b.month,
  b.day,
).difference(DateTime.utc(a.year, a.month, a.day)).inDays;

/// Midnight [n] days after [day], whatever the length of the days between.
DateTime addDays(DateTime day, int n) =>
    DateTime(day.year, day.month, day.day + n);

/// Every day from [start] to [end], both included.
List<DateTime> daysFrom(DateTime start, DateTime end) => [
  for (var i = 0; i <= daysBetween(start, end); i++) addDays(start, i),
];

int daysInMonth(int year, int month) => DateTime(year, month + 1, 0).day;

/// When a drug of an intake is due: weekdays, every N days / months from
/// [startOn], or odd / even days of the month, between [startOn] and [endOn].
class Rhythm {
  const Rhythm({
    this.weekdays = everyDay,
    this.everyDays,
    this.everyMonths,
    this.parity,
    this.startOn,
    this.endOn,
  });

  factory Rhythm.of(IntakeDrug l) => Rhythm(
    weekdays: l.weekdays,
    everyDays: l.everyDays,
    everyMonths: l.everyMonths,
    parity: DayParity.of(l.dayParity),
    startOn: l.startOn,
    endOn: l.endOn,
  );

  static const daily = Rhythm();

  /// Bit (weekday - 1) set when due that day.
  final int weekdays;
  final int? everyDays;
  final int? everyMonths;
  final DayParity? parity;
  final DateTime? startOn;
  final DateTime? endOn;

  @override
  bool operator ==(Object other) =>
      other is Rhythm &&
      other.weekdays == weekdays &&
      other.everyDays == everyDays &&
      other.everyMonths == everyMonths &&
      other.parity == parity &&
      _day(other.startOn) == _day(startOn) &&
      _day(other.endOn) == _day(endOn);

  static DateTime? _day(DateTime? d) => d == null ? null : dateOf(d);

  @override
  int get hashCode => Object.hash(
    weekdays,
    everyDays,
    everyMonths,
    parity,
    _day(startOn),
    _day(endOn),
  );

  bool get isDaily =>
      weekdays == everyDay &&
      _every == null &&
      parity == null &&
      startOn == null &&
      endOn == null;

  /// Every N days or months, only with a first day to count from.
  ({int? days, int? months})? get _every {
    if (startOn == null || parity != null) return null;
    if (everyMonths case final n? when n > 0) return (days: null, months: n);
    if (everyDays case final n? when n > 0) return (days: n, months: null);
    return null;
  }

  /// Due on fixed weekdays (every day included), not every N days or months.
  bool get byWeek => _every == null && parity == null;

  bool activeOn(DateTime day) {
    final d = dateOf(day);
    final start = startOn;
    if (start != null && d.isBefore(dateOf(start))) return false;
    final end = endOn;
    if (end != null && d.isAfter(dateOf(end))) return false;
    if (parity case final p?) return d.day.isOdd == (p == DayParity.odd);
    switch (_every) {
      case (days: _, months: final n?):
        final months = (d.year - start!.year) * 12 + d.month - start.month;
        return months % n == 0 &&
            d.day == min(start.day, daysInMonth(d.year, d.month));
      case (days: final n?, months: _):
        return daysBetween(start!, d) % n == 0;
      default:
        return weekdays & (1 << (d.weekday - 1)) != 0;
    }
  }

  /// Share of days the drug is due, for averages: 3 days a week = 3/7.
  double get share {
    // 186 odd and 179 even days in a 365-day year.
    if (parity case final p?) return (p == DayParity.odd ? 186 : 179) / 365;
    switch (_every) {
      case (days: _, months: final n?):
        return 12 / 365.25 / n;
      case (days: final n?, months: _):
        return 1 / n;
      default:
        var days = 0;
        for (var b = weekdays; b > 0; b >>= 1) {
          days += b & 1;
        }
        return days / 7;
    }
  }

  IntakeDrugsCompanion get columns => IntakeDrugsCompanion(
    weekdays: Value(weekdays),
    everyDays: Value(everyDays),
    everyMonths: Value(everyMonths),
    dayParity: Value(parity?.code),
    startOn: Value(startOn == null ? null : dateOf(startOn!)),
    endOn: Value(endOn == null ? null : dateOf(endOn!)),
  );
}

/// First occurrence at [minutes], not before [from], on a [home] day one of
/// [rhythms] is active (any day when empty).
DateTime firstOccurrenceFrom(
  int minutes,
  DateTime from,
  List<Rhythm> rhythms, [
  HomeTime home = HomeTime.phone,
]) {
  final start = home.dayOf(from);
  DateTime on(int i) => home.at(addDays(start, i), minutes);
  final first = on(0).isBefore(from) ? 1 : 0;
  for (var i = first; i < first + 400; i++) {
    final day = addDays(start, i);
    if (rhythms.isEmpty || rhythms.any((r) => r.activeOn(day))) return on(i);
  }
  return on(first);
}
