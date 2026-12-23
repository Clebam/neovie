import 'package:flutter_test/flutter_test.dart';
import 'package:neovie/data/database.dart';
import 'package:neovie/domain/appointments.dart';
import 'package:neovie/domain/pill_box.dart';
import 'package:neovie/domain/rhythm.dart';
import 'package:neovie/domain/treatment_plan.dart';

/// Only meaningful when the host runs in Europe/Paris.
final Object _needsParis =
    DateTime(2026, 3, 29, 2, 30).hour == 3 &&
        DateTime(2026, 10, 25, 12).timeZoneOffset !=
            DateTime(2026, 10, 24, 12).timeZoneOffset
    ? false
    : 'needs TZ=Europe/Paris (DST on 29/03 and 25/10/2026)';

IntakeWithDrugs _sundays() {
  const drug = Drug(
    id: 1,
    name: 'Bactrim',
    active: true,
    cleared: false,
    asNeeded: false,
  );
  return const IntakeWithDrugs(
    Intake(id: 1, label: 'Matin', minutes: 480, active: true),
    [
      IntakeLine(
        IntakeDrug(id: 1, intakeId: 1, drugId: 1, dose: '1', weekdays: 64),
        drug,
        [],
      ),
    ],
  );
}

List<int> _taken(DateTime start) {
  final days = planLanes([_sundays()], start, 14).single.days;
  return [
    for (final (i, d) in days.indexed)
      if (d != null) i,
  ];
}

void main() {
  group('daylight saving', skip: _needsParis, () {
    test('plan: a Sunday drug stays on Sundays in October and March', () {
      expect(_taken(DateTime(2026, 10, 24)), [1, 8]);
      expect(_taken(DateTime(2026, 3, 28)), [1, 8]);
    });

    test('history lists each day once, today included', () {
      final days = daysFrom(DateTime(2026, 10, 23), DateTime(2026, 11, 2));
      expect(days.map((d) => d.day), [
        23,
        24,
        25,
        26,
        27,
        28,
        29,
        30,
        31,
        1,
        2,
      ]);
      expect(daysFrom(DateTime(2027, 3, 27), DateTime(2027, 3, 29)).length, 3);
    });

    test('next appointment: a 4 week gap across the change stays 4 weeks', () {
      Appointment visit(int id, DateTime at) => Appointment(
        id: id,
        kind: AppointmentKind.bloodTest,
        at: at,
        reminders: '',
        beforeIntake: false,
        resultsHandled: false,
      );
      final last = visit(2, DateTime(2026, 4, 7, 9));
      expect(
        suggestNextDate(last, [
          visit(1, DateTime(2026, 3, 10, 9)),
          last,
        ], DateTime(2026, 4, 8)),
        DateTime(2026, 5, 5, 9),
      );
    });

    test('L2: the pill box weeks of both changes have each day once', () {
      const drug = Drug(
        id: 1,
        name: 'Exemplium',
        form: 'comprimé',
        active: true,
        cleared: false,
        asNeeded: false,
      );
      const box = DrugBox(id: 1, drugId: 1, strength: '5 mg');
      const daily = IntakeWithDrugs(
        Intake(id: 1, label: 'Matin', minutes: 150, active: true),
        [
          IntakeLine(
            IntakeDrug(
              id: 1,
              intakeId: 1,
              drugId: 1,
              dose: '5 mg',
              weekdays: 127,
            ),
            drug,
            [(box: box, units: 1)],
          ),
        ],
      );
      for (final monday in [DateTime(2026, 3, 23), DateTime(2026, 10, 19)]) {
        final week = buildPillWeek([daily], monday, PillFormat.twoSlots);
        expect(week.orderedCells, [
          for (var day = 0; day < 7; day++) (day: day, slot: PillSlot.morning),
        ]);
        expect(week.totalOf(box), 7);
        expect(
          weekToPrepare(DateTime(monday.year, monday.month, monday.day, 9), {
            monday: monday,
          }),
          DateTime(monday.year, monday.month, monday.day + 7),
        );
      }
    });
  });
}
