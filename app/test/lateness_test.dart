import 'package:flutter_test/flutter_test.dart';
import 'package:neovie/data/database.dart';
import 'package:neovie/domain/day.dart';
import 'package:neovie/domain/lateness.dart';

IntakeWithDrugs _intake(
  int id,
  int hour,
  List<int> drugIds, {
  int minute = 0,
}) => IntakeWithDrugs(
  Intake(id: id, label: 'P$id', minutes: hour * 60 + minute, active: true),
  [
    for (final d in drugIds)
      IntakeLine(
        IntakeDrug(
          id: id * 10 + d,
          intakeId: id,
          drugId: d,
          dose: '1',
          weekdays: everyDay,
        ),
        Drug(id: d, name: 'M$d', active: true, cleared: false, asNeeded: false),
        const [],
      ),
  ],
);

void main() {
  final morning = _intake(1, 8, [1, 2]);
  final noon = _intake(2, 13, [3]);
  final evening = _intake(3, 20, [1, 2]);
  final all = [morning, noon, evening];
  final day = DateTime(2026, 12, 8);

  group('forgetAfter', () {
    test('two intakes a day: 6 h', () {
      expect(
        forgetAfter(morning, DateTime(2026, 12, 8, 8), all),
        const Duration(hours: 6),
      );
      // 20:00 → 08:00 the next day.
      expect(
        forgetAfter(evening, DateTime(2026, 12, 8, 20), all),
        const Duration(hours: 6),
      );
    });

    test('one intake a day: 12 h', () {
      expect(
        forgetAfter(noon, DateTime(2026, 12, 8, 13), all),
        const Duration(hours: 12),
      );
    });

    test('the shortest interval wins with several drugs', () {
      final mixed = _intake(4, 8, [1, 3]);
      final drug1 = _intake(5, 12, [1]);
      expect(
        forgetAfter(mixed, DateTime(2026, 12, 8, 8), [mixed, drug1]),
        const Duration(hours: 2),
      );
    });
  });

  test('lateness tiers', () {
    const half = Duration(hours: 6);
    expect(lateness(const Duration(minutes: 30), half), Lateness.onTime);
    expect(lateness(const Duration(minutes: 31), half), Lateness.late);
    expect(lateness(const Duration(hours: 2), half), Lateness.late);
    expect(lateness(const Duration(hours: 3), half), Lateness.veryLate);
    expect(
      lateness(const Duration(hours: 6, minutes: 1), half),
      Lateness.missed,
    );
  });

  group('frontIntakes', () {
    List<DayIntake> entries(DateTime now) => intakesOfDay(all, [], day, now);
    List<IntakeWithDrugs> front(DateTime now) => [
      for (final e in frontIntakes(entries(now), all, now)) e.intake,
    ];

    test('before any intake time, the next intake is in front', () {
      expect(front(DateTime(2026, 12, 8, 7)), [morning]);
    });

    test('a late intake stays in front until the missed tier', () {
      // Morning: 6 h to forget (next dose of its drugs at 20:00 is 12 h later).
      expect(front(DateTime(2026, 12, 8, 12, 50)), [morning]);
      expect(front(DateTime(2026, 12, 8, 14)), [morning, noon]);
      expect(front(DateTime(2026, 12, 8, 14, 1)), [noon]);
    });

    test('the next intake joins once its own time comes', () {
      expect(front(DateTime(2026, 12, 8, 12, 59)), [morning]);
      expect(front(DateTime(2026, 12, 8, 13)), [morning, noon]);
    });

    test(
      'two intakes 30 min apart: the first stays in front while on time',
      () {
        final first = _intake(4, 7, [5], minute: 30);
        final second = _intake(5, 8, [6]);
        final both = [first, second];
        List<IntakeWithDrugs> frontAt(DateTime at) => [
          for (final e in frontIntakes(
            intakesOfDay(both, [], day, at),
            both,
            at,
          ))
            e.intake,
        ];
        expect(frontAt(DateTime(2026, 12, 8, 7, 51)), [first]);
        expect(frontAt(DateTime(2026, 12, 8, 8, 5)), [first, second]);
      },
    );

    test('nothing in front once every intake is marked or missed', () {
      final at = DateTime(2026, 12, 9, 7);
      expect(frontIntakes(intakesOfDay(all, [], day, at), all, at), isEmpty);
    });

    test('marked intakes are skipped', () {
      final now = DateTime(2026, 12, 8, 7);
      final history = [
        for (final d in [1, 2])
          HistoryEntry(
            id: d,
            intakeId: 1,
            drugId: d,
            scheduledAt: DateTime(2026, 12, 8, 8),
            dose: '1',
            status: IntakeStatus.taken,
            recordedAt: now,
            takenAt: now,
          ),
      ];
      final list = intakesOfDay(all, history, day, now);
      expect(list.first.takenAt, now);
      expect(frontIntakes(list, all, now).map((e) => e.intake), [noon]);
    });
  });
}
