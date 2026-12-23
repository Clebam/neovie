import '../data/database.dart';

/// Change since the previous value of the same parameter.
typedef Trend = ({double delta, DateTime since});

/// [rows] newest first; null with fewer than two values.
Trend? trendOf(List<Measurement> rows) {
  if (rows.length < 2) return null;
  return (delta: rows[0].value - rows[1].value, since: rows[1].measuredAt);
}

/// Results of one blood test: lab values sharing the same date.
typedef LabPanel = ({DateTime at, List<Measurement> results});

/// [labs] of any order; newest panel first.
List<LabPanel> labPanels(Iterable<Measurement> labs) {
  final byDate = <DateTime, List<Measurement>>{};
  for (final m in labs) {
    byDate.putIfAbsent(m.measuredAt, () => []).add(m);
  }
  final keys = byDate.keys.toList()..sort((a, b) => b.compareTo(a));
  return [for (final k in keys) (at: k, results: byDate[k]!)];
}

/// Value of [rows] whose date is within 2 h of [at] (same 24 h period), if any.
Measurement? samePeriod(List<Measurement> rows, DateTime at) {
  Measurement? best;
  for (final m in rows) {
    final gap = m.measuredAt.difference(at).abs();
    if (gap > const Duration(hours: 2)) continue;
    if (best == null || gap < best.measuredAt.difference(at).abs()) best = m;
  }
  return best;
}

/// Sum of values per day for the [days] days ending on [today], oldest first.
List<({DateTime day, double? total})> dailyTotals(
  List<Measurement> rows,
  DateTime today, {
  int days = 7,
}) {
  final first = DateTime(today.year, today.month, today.day - days + 1);
  return [
    for (var i = 0; i < days; i++)
      () {
        final day = DateTime(first.year, first.month, first.day + i);
        double? total;
        for (final m in rows) {
          final d = m.measuredAt;
          if (d.year == day.year && d.month == day.month && d.day == day.day) {
            total = (total ?? 0) + m.value;
          }
        }
        return (day: day, total: total);
      }(),
  ];
}

/// End of the 24 h period to enter: same time of day as the last entry of
/// [rows] (newest first), else the current hour.
DateTime periodEnd(List<Measurement> rows, DateTime now) {
  final last = rows.firstOrNull?.measuredAt;
  final end = last == null
      ? DateTime(now.year, now.month, now.day, now.hour)
      : DateTime(now.year, now.month, now.day, last.hour, last.minute);
  return end.isAfter(now)
      ? DateTime(end.year, end.month, end.day - 1, end.hour, end.minute)
      : end;
}
