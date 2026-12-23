import 'package:flutter_test/flutter_test.dart';
import 'package:neovie/data/database.dart';
import 'package:neovie/domain/treatment_plan.dart';

IntakeLine _line(Drug drug, String dose) => IntakeLine(
  IntakeDrug(id: 1, intakeId: 1, drugId: drug.id, dose: dose, weekdays: 127),
  drug,
  const [],
);

void main() {
  const intake = Intake(id: 1, label: 'Matin', minutes: 480, active: true);
  const drug = Drug(
    id: 1,
    name: 'Prednisone',
    active: true,
    cleared: false,
    asNeeded: false,
  );

  test('runs group identical doses and keep days off', () {
    final lane = PlanLane(intake, drug, [
      _line(drug, '25 mg'),
      _line(drug, '25 mg'),
      _line(drug, '15 mg'),
      null,
      _line(drug, '15 mg'),
    ]);
    expect(
      lane.runs.map((r) => (r.from, r.length, r.line?.line.dose)).toList(),
      [(0, 2, '25 mg'), (2, 1, '15 mg'), (3, 1, null), (4, 1, '15 mg')],
    );
    expect(lane.doses, ['25 mg', '15 mg']);
    expect(lane.changes, isTrue);
  });

  test('dose levels are proportional to the largest dose', () {
    expect(doseLevel('25 mg', ['25 mg', '10 mg']), 1);
    expect(doseLevel('10 mg', ['25 mg', '10 mg']), 0.4);
  });
}
