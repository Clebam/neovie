import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neovie/data/database.dart';
import 'package:neovie/domain/day.dart';
import 'package:neovie/domain/history_days.dart';
import 'package:neovie/domain/lateness.dart';

/// A treatment change applies from the save time; earlier
/// occurrences, validated or not, keep the plan of their time.
void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
  });
  tearDown(() => db.close());

  final created = DateTime(2026, 12, 1);
  final day = DateTime(2026, 12, 14); // a Monday

  Future<int> drug(String name, [String? strength = '1 mg']) => db.addDrug(
    DrugsCompanion.insert(name: name, form: const Value('comprimé')),
    strength: strength,
  );

  Future<int> morning(List<(int, String)> lines, {Map<int, Rhythm>? rhythms}) =>
      db.saveIntake(
        IntakesCompanion.insert(label: 'Matin', minutes: 480),
        [for (final (d, dose) in lines) (drugId: d, dose: dose, parts: null)],
        now: created,
        rhythms: rhythms,
      );

  Future<void> edit(
    int id,
    List<(int, String)> lines,
    DateTime now, {
    int minutes = 480,
    Map<int, Rhythm>? rhythms,
  }) => db.saveIntake(
    IntakesCompanion(
      id: Value(id),
      label: const Value('Matin'),
      minutes: Value(minutes),
    ),
    [for (final (d, dose) in lines) (drugId: d, dose: dose, parts: null)],
    now: now,
    rhythms: rhythms,
  );

  Future<Map<String, String>> dosesOn(int id, DateTime d) async => {
    for (final l in (await db.intake(id))!.on(d).lines)
      l.drug.name: l.line.dose,
  };

  Future<DayIntake> occurrence(int id, DateTime d, DateTime now) async {
    final history = await db.historyBetween(
      DateTime(d.year, d.month, d.day),
      DateTime(d.year, d.month, d.day + 1),
    );
    return intakesOfDay([(await db.intake(id))!], history, d, now).single;
  }

  Future<int> lineCount() async =>
      (await db.select(db.intakeDrugs).get()).length;

  test('A1 edit after the occurrence: today keeps the old dose', () async {
    final a = await drug('Exemplium');
    final id = await morning([(a, '8 mg')]);
    await edit(id, [(a, '4 mg')], DateTime(2026, 12, 14, 8, 30));
    expect(await dosesOn(id, day), {'Exemplium': '8 mg'});
    expect(await dosesOn(id, DateTime(2026, 12, 15)), {'Exemplium': '4 mg'});
    expect(await dosesOn(id, DateTime(2026, 12, 10)), {'Exemplium': '8 mg'});
    await db.markIntake(id, DateTime(2026, 12, 14, 8), IntakeStatus.taken);
    final h = await db.select(db.history).getSingle();
    expect(h.dose, '8 mg');
    expect(h.detail, '8 × 1 mg');
    final current = (await db.intake(id))!;
    expect(current.lines.single.line.dose, '4 mg');
    expect(current.closed.single.line.dose, '8 mg');
  });

  test('A1 edit before the occurrence: today takes the new dose', () async {
    final a = await drug('Exemplium');
    final id = await morning([(a, '8 mg')]);
    await edit(id, [(a, '4 mg')], DateTime(2026, 12, 14, 7, 59));
    expect(await dosesOn(id, day), {'Exemplium': '4 mg'});
    expect(await dosesOn(id, DateTime(2026, 12, 13)), {'Exemplium': '8 mg'});
    final o = await occurrence(id, day, DateTime(2026, 12, 14, 8, 1));
    expect(o.state, IntakeState.toMark);
  });

  test(
    'A2 edit after validation: the validated occurrence keeps its dose',
    () async {
      final a = await drug('Exemplium');
      final id = await morning([(a, '8 mg')]);
      await db.markIntake(
        id,
        DateTime(2026, 12, 14, 8),
        IntakeStatus.taken,
        takenAt: DateTime(2026, 12, 14, 8, 5),
      );
      await edit(id, [(a, '4 mg')], DateTime(2026, 12, 14, 9));
      final o = await occurrence(id, day, DateTime(2026, 12, 14, 9));
      expect(o.state, IntakeState.taken);
      expect(o.intake.lines.single.line.dose, '8 mg');
    },
  );

  test(
    'A2 a validated occurrence shows the dose recorded in history',
    () async {
      final a = await drug('Exemplium');
      final id = await morning([(a, '8 mg')]);
      await db.markIntake(id, DateTime(2026, 12, 14, 8), IntakeStatus.taken);
      // Old data: the line was changed in place before dated lines existed.
      await db.customStatement("UPDATE intake_drugs SET dose = '5 mg'");
      final o = await occurrence(id, day, DateTime(2026, 12, 14, 9));
      expect(o.intake.lines.single.line.dose, '8 mg');
    },
  );

  test(
    'A3 a rhythm change keeps the days before it (12/12 « Partielle »)',
    () async {
      final a = await drug('Exemplium');
      final b = await drug('Bactrim', null);
      // Bactrim on Mondays, Wednesdays and Fridays.
      const mwf = Rhythm(weekdays: 1 | 4 | 16);
      final id = await morning([(a, '1 mg'), (b, '1')], rhythms: {b: mwf});
      final tuesday = DateTime(2026, 12, 15);
      await db.markIntake(id, DateTime(2026, 12, 15, 8), IntakeStatus.taken);
      // Every day from Wednesday 10:00.
      await edit(
        id,
        [(a, '1 mg'), (b, '1')],
        DateTime(2026, 12, 16, 10),
        rhythms: {b: Rhythm.daily},
      );
      final o = await occurrence(id, tuesday, DateTime(2026, 12, 16, 10));
      expect(o.state, IntakeState.taken);
      expect(o.intake.lines.map((l) => l.drug.name), ['Exemplium']);
      expect((await dosesOn(id, DateTime(2026, 12, 17))).keys, [
        'Exemplium',
        'Bactrim',
      ]);
    },
  );

  test(
    'A3 a drug added later is not due before; a removed one stays before',
    () async {
      final a = await drug('Exemplium');
      final b = await drug('Vitaminex');
      final id = await morning([(a, '1 mg'), (b, '2 mg')]);
      final c = await drug('Calcium');
      await edit(id, [(a, '1 mg'), (c, '1 mg')], DateTime(2026, 12, 14, 9));
      final today = await occurrence(id, day, DateTime(2026, 12, 14, 9));
      expect(today.intake.lines.map((l) => l.drug.name), [
        'Exemplium',
        'Vitaminex',
      ]);
      expect((await dosesOn(id, DateTime(2026, 12, 15))).keys, [
        'Exemplium',
        'Calcium',
      ]);
    },
  );

  test('A3 unchanged lines are not duplicated; an edit before any occurrence is in place', () async {
    final a = await drug('Exemplium');
    final b = await drug('Vitaminex');
    final id = await morning([(a, '1 mg'), (b, '2 mg')]);
    await edit(id, [(a, '1 mg'), (b, '2 mg')], DateTime(2026, 12, 14, 9));
    expect(await lineCount(), 2);
    await edit(id, [(a, '1 mg'), (b, '3 mg')], DateTime(2026, 12, 14, 9));
    expect(await lineCount(), 3);
    // The new line has not been used by any occurrence yet.
    await edit(id, [(a, '1 mg'), (b, '4 mg')], DateTime(2026, 12, 14, 10));
    expect(await lineCount(), 3);
    expect(await dosesOn(id, DateTime(2026, 12, 15)), {
      'Exemplium': '1 mg',
      'Vitaminex': '4 mg',
    });
    expect(await dosesOn(id, day), {'Exemplium': '1 mg', 'Vitaminex': '2 mg'});
  });

  test(
    'A3 « Modifier le médicament » and stopping a drug are dated too',
    () async {
      final a = await drug('Exemplium');
      final b = await drug('Vitaminex');
      final id = await morning([(a, '1 mg'), (b, '2 mg')]);
      await db.setDrugIntakes(b, {
        id: (dose: '3 mg', rhythm: Rhythm.daily),
      }, now: DateTime(2026, 12, 14, 9));
      expect((await dosesOn(id, day))['Vitaminex'], '2 mg');
      expect((await dosesOn(id, DateTime(2026, 12, 15)))['Vitaminex'], '3 mg');
      await db.setDrugIntakes(b, {}, now: DateTime(2026, 12, 15, 9));
      expect((await dosesOn(id, DateTime(2026, 12, 15)))['Vitaminex'], '3 mg');
      expect(await dosesOn(id, DateTime(2026, 12, 16)), {'Exemplium': '1 mg'});
      final stopped = await db.stopDrug(a);
      expect(stopped, ['Matin']);
      expect(await db.intakesUsing(a), isEmpty);
    },
  );

  test('A3 tapering steps still apply to the dated lines', () async {
    final a = await drug('Exemplium');
    final id = await db.saveIntake(
      IntakesCompanion.insert(label: 'Matin', minutes: 480),
      [(drugId: a, dose: '8 mg', parts: null)],
      now: created,
      steps: {
        a: [(startOn: DateTime(2026, 12, 10), dose: '5 mg')],
      },
    );
    await db.setDrugIntakes(a, {
      id: (dose: '9 mg', rhythm: Rhythm.daily),
    }, now: DateTime(2026, 12, 14, 9));
    expect(await dosesOn(id, day), {'Exemplium': '5 mg'});
    expect(await dosesOn(id, DateTime(2026, 12, 15)), {'Exemplium': '5 mg'});
  });

  test('A3 the intake time change keeps the occurrence and its dose', () async {
    final a = await drug('Exemplium');
    final id = await morning([(a, '8 mg')]);
    await db.markIntake(id, DateTime(2026, 12, 14, 8), IntakeStatus.taken);
    await edit(id, [(a, '4 mg')], DateTime(2026, 12, 14, 10), minutes: 540);
    final o = await occurrence(id, day, DateTime(2026, 12, 14, 10));
    expect(o.scheduled, DateTime(2026, 12, 14, 9));
    expect(o.state, IntakeState.taken);
    expect(o.intake.lines.single.line.dose, '8 mg');
    expect(await dosesOn(id, DateTime(2026, 12, 15)), {'Exemplium': '4 mg'});
  });

  test('A3 a box removed from a drug leaves the closed lines sound', () async {
    final a = await drug('Exemplium');
    final id = await morning([(a, '8 mg')]);
    await edit(id, [(a, '4 mg')], DateTime(2026, 12, 14, 9));
    final box = (await db.boxesOf(a)).single;
    await db.saveDrug(
      DrugsCompanion(id: Value(a)),
      [DrugBoxesCompanion.insert(drugId: a, strength: const Value('2 mg'))],
      removedBoxIds: [box.id],
    );
    expect(await db.customSelect('PRAGMA foreign_key_check').get(), isEmpty);
    expect((await db.intake(id))!.closed.single.parts, isEmpty);
  });

  test(
    'A4 a partial occurrence lists each drug: taken, not taken, not marked',
    () async {
      final a = await drug('Exemplium');
      final b = await drug('Vitaminex');
      final c = await drug('Calcium');
      final id = await morning([(a, '1 mg'), (b, '2 mg'), (c, '1 mg')]);
      final p = (await db.intake(id))!;
      final at = DateTime(2026, 12, 14, 8);
      await db.markDrug(p.lines[0].line, at, IntakeStatus.taken);
      await db.markDrug(p.lines[1].line, at, IntakeStatus.notTaken);
      final past = pastIntakesOf(
        [(await db.intake(id))!],
        await db.historyBetween(day, DateTime(2026, 12, 15)),
        day,
        DateTime(2026, 12, 15, 9),
        defaultLateDelays,
      ).single;
      expect(past.outcome, Outcome.partial);
      expect(
        [for (final d in past.drugs) (d.name, d.dose, d.status)],
        [
          ('Exemplium', '1 mg', IntakeStatus.taken),
          ('Vitaminex', '2 mg', IntakeStatus.notTaken),
          ('Calcium', '1 mg', null),
        ],
      );
    },
  );

  group('16/12 answers', () {
    test('changesFrom: the new time follows the last old occurrence', () {
      final now = DateTime(2026, 12, 14, 10);
      Intake at(int minutes) => Intake(
        id: 1,
        label: 'Matin',
        minutes: minutes,
        active: true,
        createdAt: created,
      );
      expect(changesFrom(null, 480, now), now);
      expect(changesFrom(at(480), 480, now), now);
      expect(changesFrom(at(1200), 480, now), DateTime(2026, 12, 14));
      expect(changesFrom(at(480), 1200, now), DateTime(2026, 12, 14, 8, 1));
    });

    test('firstOccurrenceFrom follows the rhythm', () {
      final everyOther = Rhythm(everyDays: 2, startOn: DateTime(2026, 12, 1));
      final now = DateTime(2026, 12, 14, 10);
      expect(firstOccurrenceFrom(480, now, []), DateTime(2026, 12, 15, 8));
      expect(
        firstOccurrenceFrom(480, now, [everyOther]),
        DateTime(2026, 12, 15, 8),
      );
      expect(
        firstOccurrenceFrom(480, DateTime(2026, 12, 15, 9), [everyOther]),
        DateTime(2026, 12, 17, 8),
      );
      expect(
        firstOccurrenceFrom(480, DateTime(2026, 12, 14), []),
        DateTime(2026, 12, 14, 8),
      );
    });

    test('time moved earlier with a new dose: today\'s new occurrence has '
        'the new dose', () async {
      final a = await drug('Exemplium');
      final id = await db.saveIntake(
        IntakesCompanion.insert(label: 'Soir', minutes: 1200),
        [(drugId: a, dose: '8 mg', parts: null)],
        now: created,
      );
      await edit(id, [(a, '4 mg')], DateTime(2026, 12, 14, 10), minutes: 480);
      expect((await dosesOn(id, DateTime(2026, 12, 13)))['Exemplium'], '8 mg');
      expect((await dosesOn(id, day))['Exemplium'], '4 mg');
    });

    test('time changed: every past day keeps its old time, validated or '
        'not', () async {
      final a = await drug('Exemplium');
      final id = await morning([(a, '1 mg')]);
      final now = DateTime(2026, 12, 14, 10);
      for (final d in [10, 11, 13, 14]) {
        final at = DateTime(2026, 12, d, 8);
        await db.markIntake(id, at, IntakeStatus.taken, takenAt: at);
      }
      await edit(id, [(a, '1 mg')], now, minutes: 540);

      final intakes = await db.activeIntakes();
      final history = await db.select(db.history).get();
      List<(int, Outcome)> past(int d) => [
        for (final p in pastIntakesOf(
          intakes,
          history,
          DateTime(2026, 12, d),
          now,
          defaultLateDelays,
        ))
          (p.scheduled.hour, p.outcome),
      ];
      expect(past(10), [(8, Outcome.onTime)]);
      expect(past(11), [(8, Outcome.onTime)]);
      expect(past(12), [(8, Outcome.unvalidated)]);
      expect(past(13), [(8, Outcome.onTime)]);
      expect(past(14), [(9, Outcome.onTime)]);

      final shown = intakesOfDay(
        intakes,
        history,
        DateTime(2026, 12, 10),
        now,
      ).single;
      expect(shown.scheduled, DateTime(2026, 12, 10, 8));
      expect(shown.state, IntakeState.taken);
    });

    group('deleting a started plan at 09:00,', () {
      late int a;
      late int id;
      final now = DateTime(2026, 12, 14, 9);
      final tomorrow = DateTime(2026, 12, 15);

      Future<void> plan(
        List<({DateTime startOn, String? dose})> steps, {
        String dose = '20 mg',
        Rhythm rhythm = Rhythm.daily,
        DateTime? at,
      }) => db.saveIntake(
        IntakesCompanion(
          id: Value(id),
          label: const Value('Matin'),
          minutes: const Value(480),
        ),
        [(drugId: a, dose: dose, parts: null)],
        now: at ?? now,
        rhythms: {a: rhythm},
        steps: {a: steps},
      );

      final started = [
        (startOn: DateTime(2026, 12, 5), dose: '15 mg'),
        (startOn: DateTime(2026, 12, 10), dose: '10 mg'),
        (startOn: DateTime(2026, 12, 20), dose: '5 mg'),
      ];

      setUp(() async {
        a = await drug('Exemplium', '5 mg');
        id = await morning([(a, '20 mg')]);
        await plan(started, at: created);
      });

      Future<void> expectPast() async {
        expect(await dosesOn(id, DateTime(2026, 12, 4)), {
          'Exemplium': '20 mg',
        });
        expect(await dosesOn(id, DateTime(2026, 12, 5)), {
          'Exemplium': '15 mg',
        });
        expect(await dosesOn(id, DateTime(2026, 12, 9)), {
          'Exemplium': '15 mg',
        });
        expect(await dosesOn(id, DateTime(2026, 12, 10)), {
          'Exemplium': '10 mg',
        });
      }

      test('today and the past days keep the dose of their step', () async {
        await plan(const [], dose: '10 mg');
        await expectPast();
        expect(await dosesOn(id, day), {'Exemplium': '10 mg'});
        expect(await dosesOn(id, tomorrow), {'Exemplium': '10 mg'});
        expect(await dosesOn(id, DateTime(2026, 12, 21)), {
          'Exemplium': '10 mg',
        });
        final today = (await db.intake(id))!.on(day).lines.single;
        expect(today.parts.single.units, 2);
      });

      test('another dose applies from tomorrow', () async {
        await plan(const [], dose: '25 mg');
        await expectPast();
        expect(await dosesOn(id, day), {'Exemplium': '10 mg'});
        expect(await dosesOn(id, tomorrow), {'Exemplium': '25 mg'});
      });

      test('a new plan, with the dose of today first, too', () async {
        await plan([
          (startOn: DateTime(2026, 12, 20), dose: '5 mg'),
        ], dose: '10 mg');
        await expectPast();
        expect(await dosesOn(id, day), {'Exemplium': '10 mg'});
        expect(await dosesOn(id, DateTime(2026, 12, 20)), {
          'Exemplium': '5 mg',
        });
      });

      test('a new plan started today keeps the days before it', () async {
        await plan([(startOn: day, dose: '5 mg')], dose: '10 mg');
        await expectPast();
        expect(await dosesOn(id, DateTime(2026, 12, 13)), {
          'Exemplium': '10 mg',
        });
        expect(await dosesOn(id, day), {'Exemplium': '5 mg'});
      });

      test('a first day moved later is a correction', () async {
        await plan([(startOn: DateTime(2026, 12, 20), dose: '15 mg')]);
        expect(await dosesOn(id, DateTime(2026, 12, 9)), {
          'Exemplium': '20 mg',
        });
        expect(await dosesOn(id, day), {'Exemplium': '20 mg'});
      });

      test('the days of a stop stay without the drug', () async {
        await plan([
          (startOn: DateTime(2026, 12, 5), dose: '15 mg'),
          (startOn: DateTime(2026, 12, 12), dose: null),
        ], at: created);
        await plan(const [], dose: '5 mg');
        expect(await dosesOn(id, DateTime(2026, 12, 11)), {
          'Exemplium': '15 mg',
        });
        expect(await dosesOn(id, DateTime(2026, 12, 12)), isEmpty);
        expect(await dosesOn(id, day), isEmpty);
        expect(await dosesOn(id, tomorrow), {'Exemplium': '5 mg'});
      });

      test('a line changed during the plan keeps its rhythm', () async {
        const odd = Rhythm(parity: DayParity.odd);
        await plan(started, rhythm: odd, at: DateTime(2026, 12, 7, 9));
        await plan(const [], dose: '10 mg', rhythm: odd);
        expect(await dosesOn(id, DateTime(2026, 12, 6)), {
          'Exemplium': '15 mg',
        });
        expect(await dosesOn(id, DateTime(2026, 12, 8)), isEmpty);
        expect(await dosesOn(id, DateTime(2026, 12, 9)), {
          'Exemplium': '15 mg',
        });
        expect(await dosesOn(id, DateTime(2026, 12, 11)), {
          'Exemplium': '10 mg',
        });
        expect(await dosesOn(id, tomorrow), {'Exemplium': '10 mg'});
      });

      test('the drug keeps its place in the intake', () async {
        final b = await drug('Vitaminex');
        await db.addIntakeLine(id, b, '1 mg', now: DateTime(2026, 12, 2));
        await db.saveIntake(
          IntakesCompanion(
            id: Value(id),
            label: const Value('Matin'),
            minutes: const Value(480),
          ),
          [
            (drugId: a, dose: '10 mg', parts: null),
            (drugId: b, dose: '1 mg', parts: null),
          ],
          now: now,
          steps: const {},
        );
        expect((await dosesOn(id, day)).keys, ['Exemplium', 'Vitaminex']);
        expect((await dosesOn(id, tomorrow)).keys, ['Exemplium', 'Vitaminex']);
      });
    });

    test('stopping a drug keeps its past steps, drops the future ones, and '
        'a drug added again starts without them', () async {
      final a = await drug('Exemplium');
      final b = await drug('Vitaminex');
      final today = dateOf(DateTime.now());
      DateTime inDays(int n) =>
          DateTime(today.year, today.month, today.day + n);
      final id = await db.saveIntake(
        IntakesCompanion.insert(label: 'Matin', minutes: 0),
        [
          (drugId: a, dose: '8 mg', parts: null),
          (drugId: b, dose: '1 mg', parts: null),
        ],
        now: inDays(-30),
        steps: {
          a: [
            (startOn: inDays(-10), dose: '5 mg'),
            (startOn: inDays(10), dose: '3 mg'),
          ],
        },
      );
      await db.stopDrug(a);
      expect((await dosesOn(id, inDays(-5)))['Exemplium'], '5 mg');
      final left = (await db.intake(id))!.steps[a]!;
      expect(left.map((s) => s.step.dose), ['5 mg']);
      await db.addIntakeLine(id, a, '2 mg', now: inDays(0));
      expect((await db.intake(id))!.steps[a], isNull);
    });
  });
}
