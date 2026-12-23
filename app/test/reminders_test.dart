import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:neovie/data/database.dart';
import 'package:neovie/domain/day.dart';
import 'package:neovie/domain/reminders.dart';
import 'package:neovie/reminders/service.dart';

import 'rhythm_helper.dart';

Intake _intake(
  int id,
  int minutes, {
  int weekdays = everyDay,
  ReminderLevel? level,
}) => withRhythm(
  Intake(
    id: id,
    label: 'P$id',
    minutes: minutes,
    reminderLevel: level,
    createdAt: DateTime(2026, 12, 7),
    active: true,
  ),
  Rhythm(weekdays: weekdays),
);

IntakeWithDrugs _withDrugs(Intake p, List<int> drugIds) => IntakeWithDrugs(p, [
  for (final m in drugIds)
    IntakeLine(
      lineOf(p, id: p.id * 10 + m, drugId: m, dose: '1'),
      Drug(id: m, name: 'M$m', active: true, cleared: false, asNeeded: false),
      const [],
    ),
]);

HistoryEntry _h(int intake, int drug, DateTime scheduled, IntakeStatus s) =>
    HistoryEntry(
      id: intake * 100 + drug,
      intakeId: intake,
      drugId: drug,
      scheduledAt: scheduled,
      dose: '1',
      status: s,
      recordedAt: scheduled,
    );

void main() {
  group('planifier', () {
    test('simple = one reminder per active day, repeat/alarm = main + 6 re-reminders', () {
      final simple = _withDrugs(
        _intake(1, 480, weekdays: 1 | 4, level: ReminderLevel.simple),
        [1],
      );
      final repeat = _withDrugs(_intake(2, 1200), [1]);
      final monday9am = DateTime(2026, 12, 7, 9);
      final plan = planReminders(
        [simple, repeat],
        ReminderLevel.repeat,
        now: monday9am,
      );
      expect(plan.where((r) => r.intakeId == 1), hasLength(2));
      // 7 weekly main reminders; re-reminders only for Monday and Tuesday 20:00.
      final second = plan.where((r) => r.intakeId == 2).toList();
      expect(second.where((r) => r.rank == 0 && r.at == null), hasLength(7));
      final again = second.where((r) => r.rank > 0).toList();
      expect(again, hasLength(2 * 6));
      expect(again.map((r) => r.at).toSet(), {
        DateTime(2026, 12, 7, 20),
        DateTime(2026, 12, 8, 20),
      });
      expect(plan.map((r) => r.id).toSet(), hasLength(plan.length));
      expect(
        plan
            .where((r) => r.intakeId == 2)
            .map((r) => r.offset.inMinutes)
            .toSet(),
        {0, 5, 10, 15, 20, 25, 30},
      );
    });

    test('intakes without drug and the global level are handled', () {
      final empty = _withDrugs(_intake(1, 480), []);
      final p = _withDrugs(_intake(2, 480), [1]);
      final plan = planReminders([empty, p], ReminderLevel.alarm);
      expect(
        plan.every((r) => r.intakeId == 2 && r.level == ReminderLevel.alarm),
        isTrue,
      );
    });
  });

  test('next occurrence skips a passed reminder and handles re-reminders after midnight', () {
    final monday9am = DateTime(2026, 12, 7, 9);
    final morning = planReminders([
      _withDrugs(_intake(1, 480, weekdays: 1), [1]),
    ], ReminderLevel.simple).single;
    expect(nextOccurrence(morning, monday9am), DateTime(2026, 12, 14, 8));

    // Monday 23:55 + 10 min fires Tuesday 00:05: planned at Tuesday 00:01
    // as a one-off for Monday's occurrence.
    final afterMidnight = planReminders(
      [
        _withDrugs(_intake(2, 1435, weekdays: 1), [1]),
      ],
      ReminderLevel.repeat,
      now: DateTime(2026, 12, 8, 0, 1),
    ).where((r) => r.rank > 0).toList();
    expect(afterMidnight.map((r) => r.rank), [2, 3, 4, 5, 6]);
    expect(afterMidnight.map((r) => r.at).toSet(), {
      DateTime(2026, 12, 7, 23, 55),
    });
  });

  test('no re-reminder for a time already past when the intake was added', () {
    final p = _withDrugs(
      _intake(1, 480).copyWith(createdAt: Value(DateTime(2026, 12, 7, 8, 7))),
      [1],
    );
    final plan = planReminders(
      [p],
      ReminderLevel.repeat,
      now: DateTime(2026, 12, 7, 8, 7),
    );
    expect(plan.where((r) => r.rank > 0).map((r) => r.at).toSet(), {
      DateTime(2026, 12, 8, 8),
      DateTime(2026, 12, 9, 8),
    });
  });

  test('settings open only when Android did not show its dialog', () {
    // First refusal: the rationale flag turns true.
    expect(
      openSettingsAfterRefusal(askedBefore: false, before: false, after: true),
      isFalse,
    );
    // Second refusal (dialog shown, now refused for good).
    expect(
      openSettingsAfterRefusal(askedBefore: true, before: true, after: false),
      isFalse,
    );
    // Refused for good earlier: no dialog any more.
    expect(
      openSettingsAfterRefusal(askedBefore: true, before: false, after: false),
      isTrue,
    );
    // First dialog closed without an answer.
    expect(
      openSettingsAfterRefusal(askedBefore: false, before: false, after: false),
      isFalse,
    );
  });

  test('a loaded treatment stays far below 500 alarms', () {
    final now = DateTime(2026, 12, 7, 9);
    final intakes = [
      for (final (i, minutes) in [420, 480, 720, 960, 1200, 1320].indexed)
        _withDrugs(_intake(i + 1, minutes, level: ReminderLevel.alarm), [1, 2]),
      for (final id in [7, 8])
        _withDrugs(
          withRhythm(
            _intake(id, 600),
            Rhythm(everyDays: 2, startOn: DateTime(2026, 12, 7)),
          ),
          [3],
        ),
    ];
    final plan = planReminders(intakes, ReminderLevel.alarm, now: now);
    expect(plan.length, lessThan(200));
    expect(plan.map((r) => r.id).toSet(), hasLength(plan.length));
    for (final r in plan.where((r) => r.rank > 0)) {
      expect(r.at!.isBefore(now.add(repeatHorizon)), isTrue);
    }
  });

  test('an occurrence is handled once every drug is marked, or postponed', () {
    final p = _withDrugs(_intake(1, 480), [1, 2]);
    final scheduled = DateTime(2026, 12, 7, 8);
    expect(occurrenceHandled(p, scheduled, []), isFalse);
    expect(
      occurrenceHandled(p, scheduled, [
        _h(1, 1, scheduled, IntakeStatus.taken),
      ]),
      isFalse,
    );
    expect(
      occurrenceHandled(p, scheduled, [
        _h(1, 1, scheduled, IntakeStatus.taken),
        _h(1, 2, scheduled, IntakeStatus.notTaken),
      ]),
      isTrue,
    );
    expect(
      occurrenceHandled(p, scheduled, [
        _h(1, 1, scheduled, IntakeStatus.postponed),
      ]),
      isTrue,
    );
  });

  test('a postponed reminder is cancelled once its occurrence is settled', () {
    final p = _withDrugs(_intake(1, 1200), [1, 2]);
    final scheduled = DateTime(2026, 12, 11, 20);
    final payload = datedPayload(1, scheduled);
    final intakes = {1: p};
    final postponed = [
      _h(1, 1, scheduled, IntakeStatus.postponed),
      _h(1, 2, scheduled, IntakeStatus.postponed),
    ];
    expect(cancelPostponedReminder(payload, intakes, postponed), isFalse);
    expect(
      cancelPostponedReminder(payload, intakes, [
        _h(1, 1, scheduled, IntakeStatus.taken),
        _h(1, 2, scheduled, IntakeStatus.postponed),
      ]),
      isFalse,
    );
    expect(
      cancelPostponedReminder(payload, intakes, [
        _h(1, 1, scheduled, IntakeStatus.taken),
        _h(1, 2, scheduled, IntakeStatus.notTaken),
      ]),
      isTrue,
    );
    expect(cancelPostponedReminder(payload, {}, postponed), isTrue);
    expect(cancelPostponedReminder(null, intakes, postponed), isTrue);
  });

  test('a postponed reminder repeats like the first one', () {
    final now = DateTime(2026, 12, 22, 8, 2);
    expect(postponedReminders(4, ReminderLevel.simple, now), [
      (id: 4099, rank: 0, at: DateTime(2026, 12, 22, 8, 17)),
    ]);
    final plan = postponedReminders(4, ReminderLevel.alarm, now);
    expect(plan.map((r) => r.at.difference(now).inMinutes), [
      15,
      20,
      25,
      30,
      35,
      40,
      45,
    ]);
    expect(plan.map((r) => r.id).toSet(), hasLength(7));
    expect(plan.every((r) => isPostponeId(r.id)), isTrue);
    final others = {
      for (var day = 1; day <= 7; day++)
        for (var rank = 0; rank <= repeatCount; rank++)
          reminderId(4, day, rank),
      for (var i = 0; i < datedOccurrences; i++)
        for (var rank = 0; rank <= repeatCount; rank++)
          datedReminderId(4, i, rank),
    };
    expect(others.any(isPostponeId), isFalse);
  });

  group('aRegulariser', () {
    final morning = _withDrugs(_intake(1, 480), [1]);
    final evening = _withDrugs(_intake(2, 1200), [1]);
    final morningScheduled = DateTime(2026, 12, 7, 8);

    test('nothing to settle before the next intake time', () {
      expect(
        toSettle([morning, evening], [], DateTime(2026, 12, 7, 19, 59)),
        isEmpty,
      );
    });

    test('an unmarked intake must be settled once the next one is due', () {
      final entries = toSettle(
        [morning, evening],
        [],
        DateTime(2026, 12, 7, 20, 1),
      );
      expect(entries.map((o) => o.scheduled), contains(morningScheduled));
      expect(
        entries.map((o) => o.scheduled),
        isNot(contains(DateTime(2026, 12, 7, 20))),
      );
    });

    test('a postponed intake still needs settling, a marked one does not', () {
      final t = DateTime(2026, 12, 7, 20, 1);
      expect(
        toSettle(
          [morning, evening],
          [_h(1, 1, morningScheduled, IntakeStatus.postponed)],
          t,
        ).map((o) => o.scheduled),
        contains(morningScheduled),
      );
      expect(
        toSettle(
          [morning, evening],
          [_h(1, 1, morningScheduled, IntakeStatus.taken)],
          t,
        ).map((o) => o.scheduled),
        isNot(contains(morningScheduled)),
      );
    });

    test('a single daily intake is settled at its next day occurrence', () {
      final alone = _withDrugs(_intake(1, 480), [1]);
      expect(toSettle([alone], [], DateTime(2026, 12, 8, 7, 59)), isEmpty);
      expect(
        toSettle([alone], [], DateTime(2026, 12, 8, 8, 0)).single.scheduled,
        morningScheduled,
      );
    });
  });

  test('late beyond the late delay setting', () {
    final scheduled = DateTime(2026, 12, 7, 8);
    expect(isLate(scheduled, DateTime(2026, 12, 7, 8, 30), lateDelay), isFalse);
    expect(isLate(scheduled, DateTime(2026, 12, 7, 8, 31), lateDelay), isTrue);
    const fifteen = Duration(minutes: 15);
    expect(isLate(scheduled, DateTime(2026, 12, 7, 8, 15), fifteen), isFalse);
    expect(isLate(scheduled, DateTime(2026, 12, 7, 8, 16), fifteen), isTrue);
  });

  test('latest occurrence of an intake', () {
    final p = _intake(1, 480, weekdays: 1 | 4); // Monday and Wednesday
    expect(
      latestOccurrence(_withDrugs(p, [1]), DateTime(2026, 12, 9, 8, 1)),
      DateTime(2026, 12, 9, 8),
    );
    expect(
      latestOccurrence(_withDrugs(p, [1]), DateTime(2026, 12, 9, 7, 59)),
      DateTime(2026, 12, 7, 8),
    );
  });

  test('validating more than 10 minutes early is flagged', () {
    final at = DateTime(2026, 12, 8, 20);
    expect(isEarly(at, DateTime(2026, 12, 8, 19, 49)), isTrue);
    expect(isEarly(at, DateTime(2026, 12, 8, 19, 50)), isFalse);
    expect(isEarly(at, DateTime(2026, 12, 8, 20, 5)), isFalse);
  });
}
