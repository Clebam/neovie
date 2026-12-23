part of 'database.dart';

enum DrugRemoval { deleted, archived }

/// A drug of an intake with its prescribed dose and the units taken from each box.
class IntakeLine {
  const IntakeLine(this.line, this.drug, this.parts);
  final IntakeDrug line;
  final Drug drug;
  final List<BoxPart> parts;
}

/// A step of a tapering plan with its units per box.
class PlannedStep {
  const PlannedStep(this.step, this.parts);
  final DoseStep step;
  final List<BoxPart> parts;
}

class IntakeWithDrugs {
  const IntakeWithDrugs(
    this.intake,
    this.lines, {
    this.steps = const {},
    this.closed = const [],
    this.home = HomeTime.phone,
  });
  final Intake intake;

  /// Time zones the times of [intake] follow; its days are days of that zone.
  final HomeTime home;

  /// Same intake with other lines.
  IntakeWithDrugs withLines(
    List<IntakeLine> lines, {
    List<IntakeLine> closed = const [],
  }) =>
      IntakeWithDrugs(intake, lines, steps: steps, closed: closed, home: home);

  DateTime timeOn(DateTime day) => scheduledTime(intake, day, home);
  DateTime dayOf(DateTime scheduled) => occurrenceDay(intake, scheduled, home);

  /// Current prescribed lines; a tapering plan may change them on a given day, see [on].
  final List<IntakeLine> lines;

  /// Lines replaced or removed since: earlier occurrences still use them.
  final List<IntakeLine> closed;

  /// The current lines only, without the closed ones.
  IntakeWithDrugs get current => closed.isEmpty ? this : withLines(lines);

  /// Per drug, the line that applies to the occurrence at [at]. A drug whose
  /// lines all start later keeps its first one (not due yet, see `dueAt`);
  /// a drug removed before [at] is left out.
  List<IntakeLine> linesAt(DateTime at) {
    if (closed.isEmpty) return lines;
    final byDrug = <int, List<IntakeLine>>{};
    for (final l in [...closed, ...lines]) {
      (byDrug[l.drug.id] ??= []).add(l);
    }
    bool started(IntakeLine l) =>
        l.line.addedAt == null || !at.isBefore(l.line.addedAt!);
    bool ended(IntakeLine l) =>
        l.line.removedAt != null && !at.isBefore(l.line.removedAt!);
    final result = <(int, IntakeLine)>[];
    for (final all in byDrug.values) {
      all.sort((a, b) => a.line.id.compareTo(b.line.id));
      final first = all.first.line.id;
      final inForce = all.where((l) => started(l) && !ended(l)).lastOrNull;
      if (inForce != null) {
        result.add((first, inForce));
      } else if (all.every((l) => !started(l))) {
        result.add((first, all.first));
      }
    }
    result.sort((a, b) => a.$1.compareTo(b.$1));
    return [for (final (_, l) in result) l];
  }

  /// Tapering plan per drug id, by start date.
  final Map<int, List<PlannedStep>> steps;

  /// Step of [drugId]'s plan in force on [day], null before the plan or without one.
  PlannedStep? stepOn(int drugId, DateTime day) {
    final d = DateTime(day.year, day.month, day.day);
    PlannedStep? current;
    for (final s in steps[drugId] ?? const <PlannedStep>[]) {
      if (s.step.startOn.isAfter(d)) break;
      current = s;
    }
    return current;
  }

  /// Every line with the dose of its tapering plan on [day], due that day or not.
  IntakeWithDrugs withStepsOn(DateTime day) => steps.isEmpty
      ? this
      : withLines([
          for (final l in lines)
            if (stepOn(l.drug.id, day) case final s?) ...[
              if (s.step.dose case final dose?)
                IntakeLine(l.line.copyWith(dose: dose), l.drug, s.parts),
            ] else
              l,
        ], closed: closed);

  /// The lines as taken on [day] (any time of that day): the lines in force at
  /// the intake's time, only the drugs due that day by their rhythm; a step's
  /// dose replaces the prescribed one, a stop step removes the drug.
  IntakeWithDrugs on(DateTime day) {
    final inForce = linesAt(timeOn(day));
    final due = [
      for (final l in inForce)
        if (Rhythm.of(l.line).activeOn(day)) l,
    ];
    if (steps.isEmpty && closed.isEmpty && due.length == lines.length) {
      return this;
    }
    return withLines([
      for (final l in due)
        if (stepOn(l.drug.id, day) case final s?) ...[
          if (s.step.dose case final dose?)
            IntakeLine(l.line.copyWith(dose: dose), l.drug, s.parts),
        ] else
          l,
    ]);
  }

  /// The lines as taken at the occurrence at [scheduled].
  IntakeWithDrugs atInstant(DateTime scheduled) => on(dayOf(scheduled));
}
