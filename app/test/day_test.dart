import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:neovie/data/database.dart';
import 'package:neovie/domain/day.dart';

import 'rhythm_helper.dart';

Intake _intake({int id = 1, int minutes = 480, int weekdays = everyDay}) =>
    withRhythm(
      Intake(id: id, label: 'Matin', minutes: minutes, active: true),
      Rhythm(weekdays: weekdays),
    );

Drug _drug(int id) =>
    Drug(id: id, name: 'M$id', active: true, cleared: false, asNeeded: false);

IntakeWithDrugs _withDrugs(Intake p, List<int> drugIds) => IntakeWithDrugs(p, [
  for (final m in drugIds)
    IntakeLine(lineOf(p, id: m, drugId: m, dose: '1'), _drug(m), const []),
]);

HistoryEntry _h(int drug, DateTime scheduled, IntakeStatus s) => HistoryEntry(
  id: drug,
  intakeId: 1,
  drugId: drug,
  scheduledAt: scheduled,
  dose: '1',
  status: s,
  recordedAt: scheduled,
);

void main() {
  final monday = DateTime(2026, 12, 7);
  final scheduled = DateTime(2026, 12, 7, 8);

  test('weekday mask filters intakes (bit 0 = Monday)', () {
    final mondayOnly = _withDrugs(_intake(weekdays: 1), [1]);
    expect(intakesOfDay([mondayOnly], [], monday, monday), hasLength(1));
    expect(
      intakesOfDay(
        [mondayOnly],
        [],
        monday.add(const Duration(days: 1)),
        monday,
      ),
      isEmpty,
    );
  });

  test(
    'ANO-32 a time already past when the intake was added is not missed',
    () {
      final evening = DateTime(2026, 12, 7, 23, 40);
      final p = [
        for (final (id, minutes) in [(1, 480), (2, 1200)])
          _withDrugs(
            _intake(
              id: id,
              minutes: minutes,
            ).copyWith(createdAt: Value(evening)),
            [id],
          ),
      ];
      final today = intakesOfDay(p, [], monday, evening);
      expect(today.map((e) => e.state), everyElement(IntakeState.beforeAdded));
      final nextMorning = DateTime(2026, 12, 8, 9);
      expect(
        intakesOfDay(p, [], nextMorning, nextMorning).first.state,
        IntakeState.toMark,
      );
    },
  );

  test('a drug added to an intake later is not due at earlier times', () {
    final base = _withDrugs(_intake(), [1, 2]);
    final p = IntakeWithDrugs(base.intake, [
      base.lines[0],
      IntakeLine(
        base.lines[1].line.copyWith(addedAt: Value(DateTime(2026, 12, 7, 18))),
        base.lines[1].drug,
        const [],
      ),
    ]);
    final evening = DateTime(2026, 12, 7, 18, 5);
    final today = intakesOfDay(
      [p],
      [_h(1, scheduled, IntakeStatus.taken)],
      monday,
      evening,
    ).single;
    expect(today.state, IntakeState.taken);
    expect(today.intake.lines.map((l) => l.drug.id), [1]);
    final tomorrow = intakesOfDay(
      [p],
      [],
      DateTime(2026, 12, 8),
      DateTime(2026, 12, 8, 9),
    ).single;
    expect(tomorrow.intake.lines, hasLength(2));
  });

  test('unmarked intake is "à venir" before its time, "à marquer" after', () {
    final p = [
      _withDrugs(_intake(), [1]),
    ];
    expect(
      intakesOfDay(p, [], monday, DateTime(2026, 12, 7, 7)).single.state,
      IntakeState.upcoming,
    );
    expect(
      intakesOfDay(p, [], monday, DateTime(2026, 12, 7, 9)).single.state,
      IntakeState.toMark,
    );
  });

  test('state follows the per-drug statuses', () {
    final p = [
      _withDrugs(_intake(), [1, 2]),
    ];
    IntakeState state(List<HistoryEntry> h) =>
        intakesOfDay(p, h, monday, scheduled).single.state;

    expect(
      state([
        _h(1, scheduled, IntakeStatus.taken),
        _h(2, scheduled, IntakeStatus.taken),
      ]),
      IntakeState.taken,
    );
    expect(state([_h(1, scheduled, IntakeStatus.taken)]), IntakeState.partial);
    expect(
      state([
        _h(1, scheduled, IntakeStatus.taken),
        _h(2, scheduled, IntakeStatus.notTaken),
      ]),
      IntakeState.partial,
    );
    expect(
      state([
        _h(1, scheduled, IntakeStatus.notTaken),
        _h(2, scheduled, IntakeStatus.notTaken),
      ]),
      IntakeState.notTaken,
    );
    expect(
      state([
        _h(1, scheduled, IntakeStatus.postponed),
        _h(2, scheduled, IntakeStatus.postponed),
      ]),
      IntakeState.postponed,
    );
  });

  test('history of another occurrence is ignored', () {
    final p = [
      _withDrugs(_intake(), [1]),
    ];
    final yesterday = DateTime(2026, 12, 6, 8);
    expect(
      intakesOfDay(
        p,
        [_h(1, yesterday, IntakeStatus.taken)],
        monday,
        scheduled,
      ).single.state,
      IntakeState.toMark,
    );
  });
}
