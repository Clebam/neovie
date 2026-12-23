import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:neovie/data/database.dart';
import 'package:neovie/domain/breakdown.dart';
import 'package:neovie/domain/day.dart';
import 'package:neovie/domain/reminders.dart';
import 'package:neovie/domain/renewal.dart';
import 'package:neovie/reminders/service.dart';

import 'bdpm.dart';

const _drug = Drug(
  id: 1,
  name: 'Prednisone',
  active: true,
  cleared: false,
  asNeeded: false,
);

DrugBox _box({int id = 1, int? size, DateTime? openedOn}) => DrugBox(
  id: id,
  drugId: 1,
  strength: '5 mg',
  size: size,
  openedOn: openedOn,
);

Rhythm _rhythm({
  int weekdays = everyDay,
  int? everyDays,
  int? everyMonths,
  DateTime? startOn,
  DateTime? endOn,
}) => Rhythm(
  weekdays: weekdays,
  everyDays: everyDays,
  everyMonths: everyMonths,
  startOn: startOn,
  endOn: endOn,
);

final _base = Intake(
  id: 1,
  label: 'Matin',
  minutes: 480,
  createdAt: DateTime(2026, 12, 1),
  active: true,
);

IntakeWithDrugs _with(
  Rhythm rhythm, {
  double units = 5,
  DrugBox? box,
  Map<int, List<PlannedStep>> steps = const {},
}) => IntakeWithDrugs(_base, [
  IntakeLine(
    IntakeDrug(
      id: 10,
      intakeId: 1,
      drugId: 1,
      dose: '25 mg',
      weekdays: rhythm.weekdays,
      everyDays: rhythm.everyDays,
      everyMonths: rhythm.everyMonths,
      dayParity: rhythm.parity?.code,
      startOn: rhythm.startOn,
      endOn: rhythm.endOn,
    ),
    _drug,
    [(box: box ?? _box(), units: units)],
  ),
], steps: steps);

PlannedStep _step(int id, DateTime startOn, String? dose, [double units = 0]) =>
    PlannedStep(
      DoseStep(id: id, intakeId: 1, drugId: 1, startOn: startOn, dose: dose),
      [if (dose != null) (box: _box(), units: units)],
    );

bool _active(Rhythm r, DateTime day) => r.activeOn(day);

void main() {
  group('rhythms', () {
    test('every 2 days from the start day', () {
      final i = _rhythm(everyDays: 2, startOn: DateTime(2026, 12, 10));
      expect(_active(i, DateTime(2026, 12, 9)), isFalse);
      expect(_active(i, DateTime(2026, 12, 10)), isTrue);
      expect(_active(i, DateTime(2026, 12, 11)), isFalse);
      expect(_active(i, DateTime(2026, 12, 12)), isTrue);
      // Across the spring daylight saving change.
      expect(_active(i, DateTime(2027, 3, 28)), isTrue);
      expect(_active(i, DateTime(2027, 3, 29)), isFalse);
    });

    test('every month on the start day, the last day in shorter months', () {
      final i = _rhythm(everyMonths: 1, startOn: DateTime(2026, 12, 31));
      expect(_active(i, DateTime(2027, 1, 31)), isTrue);
      expect(_active(i, DateTime(2027, 2, 28)), isTrue);
      expect(_active(i, DateTime(2027, 2, 27)), isFalse);
      final quarterly = _rhythm(
        everyMonths: 3,
        startOn: DateTime(2026, 12, 15),
      );
      expect(_active(quarterly, DateTime(2027, 1, 15)), isFalse);
      expect(_active(quarterly, DateTime(2027, 3, 15)), isTrue);
    });

    test('a course stops after its last day', () {
      final i = _rhythm(endOn: DateTime(2026, 12, 16));
      expect(_active(i, DateTime(2026, 12, 16, 23)), isTrue);
      expect(_active(i, DateTime(2026, 12, 17)), isFalse);
    });

    test('odd and even days of the month, across the month end', () {
      const odd = Rhythm(parity: DayParity.odd);
      const even = Rhythm(parity: DayParity.even);
      expect(odd.byWeek, isFalse);
      expect(odd.isDaily, isFalse);
      for (final (day, isOdd) in [
        (DateTime(2026, 12, 30), false),
        (DateTime(2026, 12, 31), true),
        (DateTime(2027, 1, 1), true),
        (DateTime(2027, 1, 2), false),
      ]) {
        expect(_active(odd, day), isOdd, reason: '$day');
        expect(_active(even, day), !isOdd, reason: '$day');
      }
      expect(odd.share, 186 / 365);
      expect(even.share, 179 / 365);
    });

    test('share of days for averages', () {
      expect(_rhythm(weekdays: 1 | 4).share, 2 / 7);
      expect(_rhythm(everyDays: 2, startOn: DateTime(2026)).share, 0.5);
      expect(
        _rhythm(everyMonths: 1, startOn: DateTime(2026)).share,
        closeTo(1 / 30.4, 0.001),
      );
    });
  });

  test('a breakdown where the largest box alone is enough', () {
    final parts = suggestBreakdown('20 mg', [
      _box(),
      const DrugBox(id: 2, drugId: 1, strength: '1 mg'),
    ]);
    expect(parts?.map((p) => (p.box.id, p.units)), [(1, 4)]);
  });

  test('halves only when the tablets can be cut', () {
    final boxes = [_box(), const DrugBox(id: 2, drugId: 1, strength: '1 mg')];
    expect(
      suggestBreakdown('12,5 mg', boxes, form: 'comprimé')?.single.units,
      2.5,
    );
    final whole = [
      for (final b in boxes) b.copyWith(splittable: const Value(false)),
    ];
    expect(suggestBreakdown('12,5 mg', whole, form: 'comprimé'), isNull);
    expect(
      suggestBreakdown('12 mg', whole, form: 'comprimé')?.map((p) => p.units),
      [2, 2],
    );
    // Only the 1 mg tablets can be halved: 12,5 mg = 2 × 5 mg + 2,5 × 1 mg.
    final mixed = [whole[0], boxes[1]];
    expect(
      suggestBreakdown('12,5 mg', mixed, form: 'comprimé')?.map((p) => p.units),
      [2, 2.5],
    );
  });

  test('scored tablets from the drug database', () {
    final cortancyl = bdpm.find('Cortancyl')!;
    expect(cortancyl.variant('1 mg')?.scored, isFalse);
    expect(cortancyl.variant('5 mg')?.scored, isTrue);
    expect(bdpm.find('Prograf')!.variants.first.scored, isNull);
  });

  test('an intake ended more than a month ago', () {
    final i = _rhythm(endOn: DateTime(2026, 11, 9));
    expect(endedLongAgo(_with(i), DateTime(2026, 12, 9, 23)), isFalse);
    expect(endedLongAgo(_with(i), DateTime(2026, 12, 10)), isTrue);
    expect(endedLongAgo(_with(_rhythm()), DateTime(2030)), isFalse);
  });

  group('tapering plan', () {
    final plan = _with(
      _rhythm(),
      steps: {
        1: [
          _step(1, DateTime(2026, 12, 10), '15 mg', 3),
          _step(2, DateTime(2026, 12, 17), '10 mg', 2),
          _step(3, DateTime(2026, 12, 24), null),
        ],
      },
    );

    test('the prescribed dose before the plan, then each step', () {
      expect(plan.on(DateTime(2026, 12, 9)).lines.single.line.dose, '25 mg');
      final first = plan.on(DateTime(2026, 12, 10, 8)).lines.single;
      expect((first.line.dose, first.parts.single.units), ('15 mg', 3));
      expect(plan.on(DateTime(2026, 12, 23)).lines.single.line.dose, '10 mg');
    });

    test('a stop step removes the drug, the intake no longer occurs', () {
      expect(plan.on(DateTime(2026, 12, 24)).lines, isEmpty);
      expect(occursOn(plan, DateTime(2026, 12, 23)), isTrue);
      expect(occursOn(plan, DateTime(2026, 12, 24)), isFalse);
      expect(
        intakesOfDay(
          [plan],
          [],
          DateTime(2026, 12, 24),
          DateTime(2026, 12, 24),
        ),
        isEmpty,
      );
    });

    test('the day list shows the dose in force', () {
      final day = DateTime(2026, 12, 18);
      final item = intakesOfDay([plan], [], day, day).single;
      expect(item.intake.lines.single.line.dose, '10 mg');
    });
  });

  group('reminders', () {
    final now = DateTime(2026, 12, 10, 9);

    test('fixed weekdays keep weekly repeating reminders', () {
      final p = _with(_rhythm());
      expect(repeatsWeekly(p, now), isTrue);
      expect(
        planReminders(
          [p],
          ReminderLevel.simple,
          now: now,
        ).every((r) => r.at == null),
        isTrue,
      );
    });

    test('every 2 days: dated reminders for the next occurrences', () {
      final p = _with(_rhythm(everyDays: 2, startOn: DateTime(2026, 12, 10)));
      final plan = planReminders([p], ReminderLevel.simple, now: now);
      expect(plan.map((r) => r.at), [
        for (var i = 1; i <= datedOccurrences; i++)
          DateTime(2026, 12, 10 + 2 * i, 8),
      ]);
      expect(plan.map((r) => r.id).toSet(), hasLength(plan.length));
      // More follow the last planned one: it asks to open the app.
      expect(plan.map((r) => r.last), [
        for (var i = 1; i <= datedOccurrences; i++) i == datedOccurrences,
      ]);
    });

    test('odd days: dated reminders, two in a row at the month end', () {
      final p = _with(const Rhythm(parity: DayParity.odd));
      expect(repeatsWeekly(p, DateTime(2026, 12, 28, 9)), isFalse);
      final plan = planReminders(
        [p],
        ReminderLevel.simple,
        now: DateTime(2026, 12, 28, 9),
      );
      expect(plan.map((r) => r.at).take(3), [
        DateTime(2026, 12, 29, 8),
        DateTime(2026, 12, 31, 8),
        DateTime(2027, 1, 1, 8),
      ]);
    });

    test('every month: three occurrences planned ahead', () {
      final p = _with(_rhythm(everyMonths: 1, startOn: DateTime(2026, 12, 10)));
      final plan = planReminders([p], ReminderLevel.simple, now: now);
      expect(plan.map((r) => (r.at, r.last)), [
        (DateTime(2027, 1, 10, 8), false),
        (DateTime(2027, 2, 10, 8), false),
        (DateTime(2027, 3, 10, 8), true),
      ]);
    });

    test('a course only reminds until its last day', () {
      final p = _with(_rhythm(endOn: DateTime(2026, 12, 12)));
      final plan = planReminders([p], ReminderLevel.repeat, now: now);
      expect(plan.map((r) => r.at).toSet(), {
        DateTime(2026, 12, 11, 8),
        DateTime(2026, 12, 12, 8),
      });
      expect(plan, hasLength(2 * 7));
      expect(plan.any((r) => r.last), isFalse);
    });

    test('an occurrence in progress keeps its re-reminders still ahead', () {
      final p = _with(_rhythm(everyDays: 1, startOn: DateTime(2026, 12, 1)));
      final plan = planReminders(
        [p],
        ReminderLevel.repeat,
        now: DateTime(2026, 12, 10, 8, 12),
      );
      final today = plan.where((r) => r.at == DateTime(2026, 12, 10, 8));
      expect(today.map((r) => r.offset.inMinutes), [15, 20, 25, 30]);
    });

    test('a dated payload gives back the exact occurrence', () {
      final at = DateTime(2026, 12, 12, 8);
      final r = decodeNotification(
        datedPayload(4, at),
        'taken',
        now,
      ) as ReminderResponse;
      expect((r.intakeId, r.scheduled, r.action), (4, at, 'taken'));
    });
  });

  group('stock', () {
    final opened = DateTime(2026, 12, 1);

    test('every 2 days takes half as many units', () {
      final box = _box(size: 40, openedOn: opened);
      final end = estimateBoxEnd(box, [
        _with(_rhythm(everyDays: 2, startOn: opened), units: 2, box: box),
      ], today: opened) as BoxEnd;
      expect(end.unitsPerDay, 1);
      expect(end.day, DateTime(2027, 1, 9));
    });

    test('a course that ends before the stock: nothing to renew', () {
      final box = _box(size: 30, openedOn: opened);
      final intakes = [
        _with(_rhythm(endOn: DateTime(2026, 12, 7)), units: 1, box: box),
      ];
      final e = estimateBoxEnd(box, intakes, today: DateTime(2026, 12, 3));
      expect(e, isA<BoxCovers>().having((c) => c.unitsLeft, 'left', 28));
      expect(
        pharmacyVisits(
          [_drug],
          [box],
          intakes,
          7,
          30,
          today: DateTime(2026, 12, 3),
        ),
        isEmpty,
      );
    });

    test('the dose in force today counts, not the prescribed one', () {
      final box = _box(size: 60, openedOn: opened);
      final p = _with(
        _rhythm(),
        box: box,
        steps: {
          1: [_step(1, DateTime(2026, 12, 5), '10 mg', 2)],
        },
      );
      final end =
          estimateBoxEnd(box, [p], today: DateTime(2026, 12, 6)) as BoxEnd;
      expect(end.unitsPerDay, 2);
    });

    AsNeededDose dose(int id, DateTime at, double units) => AsNeededDose(
      id: id,
      drugId: 1,
      boxId: 1,
      units: units,
      dose: '${units.round()}',
      takenAt: at,
      recordedAt: at,
    );

    test('as-needed doses come off the box', () {
      final box = _box(size: 16, openedOn: opened);
      final doses = [
        dose(1, DateTime(2026, 11, 30), 2), // before the box was opened
        dose(2, DateTime(2026, 12, 2, 14), 2),
        dose(3, DateTime(2026, 12, 3, 9), 1),
      ];
      expect(
        estimateBoxEnd(box, const [], doses: doses),
        isA<BoxLeft>().having((b) => b.units, 'units', 13),
      );
      final daily = [_with(_rhythm(), units: 1, box: box)];
      final end =
          estimateBoxEnd(box, daily, doses: doses, today: opened) as BoxEnd;
      expect(end.day, DateTime(2026, 12, 13));
    });
  });
}
