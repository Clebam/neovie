import '../data/database.dart';
import 'day.dart';
import 'renewal.dart';

/// One drug of one intake over a range of days (verifier-c.html).
class PlanLane {
  PlanLane(this.intake, this.drug, this.days, {DateTime? start})
    : firstDay = start ?? DateTime(2000);

  /// Day of index 0.
  final DateTime firstDay;
  final Intake intake;
  final Drug drug;

  /// Line in force each day, null when nothing to take that day.
  final List<IntakeLine?> days;

  /// Not every day by its rhythm (one day out of two…).
  bool get rhythmic => !Rhythm.of(_any.line).isDaily;

  IntakeLine get _any => days.firstWhere((d) => d != null)!;

  /// The line in force on the first day it is taken.
  IntakeLine get first => _any;

  /// Runs of identical doses: (first day index, length, line or null).
  List<({int from, int length, IntakeLine? line})> get runs {
    final out = <({int from, int length, IntakeLine? line})>[];
    for (var i = 0; i < days.length; i++) {
      final d = days[i];
      final last = out.lastOrNull;
      if (last != null && last.line?.line.dose == d?.line.dose) {
        out[out.length - 1] = (
          from: last.from,
          length: last.length + 1,
          line: last.line,
        );
      } else {
        out.add((from: i, length: 1, line: d));
      }
    }
    return out;
  }

  /// Distinct doses taken over the range, in order of appearance.
  List<String> get doses => {
    for (final d in days)
      if (d != null) d.line.dose,
  }.toList();

  /// Dose changes over time (tapering plan), not just days off.
  bool get changes => doses.length > 1;
}

/// Lanes of [intakes] from [start] for [count] days, ordered by intake time
/// then by drug order in the intake. A drug never taken in the range is left out.
List<PlanLane> planLanes(
  List<IntakeWithDrugs> intakes,
  DateTime start,
  int count,
) {
  final day0 = DateTime(start.year, start.month, start.day);
  final days = [for (var i = 0; i < count; i++) addDays(day0, i)];
  final sorted = [...intakes]
    ..sort((a, b) => a.intake.minutes.compareTo(b.intake.minutes));
  return [
    for (final p in sorted)
      for (final l in p.lines)
        if (PlanLane(p.intake, l.drug, start: day0, [
              for (final d in days)
                occursOn(p, d)
                    ? p
                          .on(d)
                          .lines
                          .where((x) => x.drug.id == l.drug.id)
                          .firstOrNull
                    : null,
            ])
            case final lane when lane.days.any((d) => d != null))
          lane,
  ];
}

/// Relative height of [dose] among [doses] for the staircase: the largest
/// is 1, the others in proportion (or by rank when not comparable).
double doseLevel(String dose, List<String> doses) {
  final values = [for (final d in doses) quantityOf(d)?.value];
  if (values.any((v) => v == null)) {
    final rank = doses.indexOf(dose);
    return 1 - rank / doses.length;
  }
  final max = values.whereType<double>().reduce((a, b) => a > b ? a : b);
  return (quantityOf(dose)!.value / max).clamp(0.15, 1);
}
