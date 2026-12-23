import 'package:neovie/data/database.dart';
import 'package:neovie/domain/rhythm.dart';

/// Rhythm given to a test intake, copied to each of its drug lines.
final _rhythms = Expando<Rhythm>();

/// [intake] whose lines built with [lineOf] get [rhythm].
Intake withRhythm(Intake intake, Rhythm rhythm) {
  _rhythms[intake] = rhythm;
  return intake;
}

/// A drug line of [intake] with the rhythm set by [withRhythm] (daily otherwise).
IntakeDrug lineOf(
  Intake intake, {
  required int id,
  required int drugId,
  required String dose,
}) {
  final r = _rhythms[intake] ?? Rhythm.daily;
  return IntakeDrug(
    id: id,
    intakeId: intake.id,
    drugId: drugId,
    dose: dose,
    weekdays: r.weekdays,
    everyDays: r.everyDays,
    everyMonths: r.everyMonths,
    startOn: r.startOn,
    endOn: r.endOn,
  );
}
