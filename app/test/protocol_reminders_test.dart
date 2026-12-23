import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neovie/app.dart';
import 'package:neovie/data/database.dart';
import 'package:neovie/data/providers.dart';
import 'package:neovie/data/suggestions.dart';
import 'package:neovie/domain/day.dart';
import 'package:neovie/domain/lateness.dart';
import 'package:neovie/domain/reminders.dart';
import 'package:neovie/reminders/providers.dart';
import 'package:neovie/reminders/service.dart';

/// DST checks only mean something when the host runs in Europe/Paris.
final _parisDst =
    DateTime(2026, 3, 29, 2, 30).hour == 3 &&
    DateTime(2026, 10, 25, 12).timeZoneOffset !=
        DateTime(2026, 10, 24, 12).timeZoneOffset;
final Object _needsParis = _parisDst
    ? false
    : 'needs TZ=Europe/Paris (DST on 29/03 and 25/10/2026)';

WeeklyReminder _weekly(int weekday, int minutes, {int rank = 0}) =>
    WeeklyReminder(
      id: reminderId(1, weekday, rank),
      intakeId: 1,
      weekday: weekday,
      minutes: minutes,
      rank: rank,
      level: ReminderLevel.repeat,
    );

IntakeWithDrugs _intake(int id, int minutes) => IntakeWithDrugs(
  Intake(
    id: id,
    label: 'P$id',
    minutes: minutes,
    active: true,
    createdAt: DateTime(2026, 3, 1),
  ),
  [
    IntakeLine(
      IntakeDrug(
        id: id,
        intakeId: id,
        drugId: 1,
        dose: '1',
        weekdays: everyDay,
      ),
      const Drug(
        id: 1,
        name: 'M1',
        active: true,
        cleared: false,
        asNeeded: false,
      ),
      const [],
    ),
  ],
);

HistoryEntry _taken(int intakeId, DateTime scheduled) => HistoryEntry(
  id: intakeId * 100000 + scheduled.month * 100 + scheduled.day,
  intakeId: intakeId,
  drugId: 1,
  scheduledAt: scheduled,
  dose: '1',
  status: IntakeStatus.taken,
  recordedAt: scheduled,
  takenAt: scheduled,
);

void main() {
  group('D1 notification payloads', () {
    final monday = DateTime(2026, 12, 7, 8, 5);

    test('D1 a weekly payload gives the latest occurrence not in the '
        'future', () {
      final tap = decodeNotification('p|3|1|480', actionTaken, monday);
      expect(tap, isA<ReminderResponse>());
      final r = tap! as ReminderResponse;
      expect(
        (r.intakeId, r.scheduled, r.action),
        (3, DateTime(2026, 12, 7, 8), actionTaken),
      );
      final early =
          decodeNotification('p|3|1|480', null, DateTime(2026, 12, 7, 7, 59))!
              as ReminderResponse;
      expect(early.scheduled, DateTime(2026, 11, 30, 8));
    });

    test('D1 renewal payloads open a drug, others are ignored', () {
      expect((decodeNotification('r|5', null, monday)! as DrugTap).drugId, 5);
      expect((decodeNotification('r|0', null, monday)! as DrugTap).drugId, 0);
      for (final bad in [
        null,
        '',
        'r|x',
        'r|',
        'a|x',
        'p|1|2',
        'p|1|2|3|4|5',
        'p|a|1|480',
        'p|1|x|480',
        'p|1|1|',
        'x|1|1|480',
      ]) {
        expect(decodeNotification(bad, actionTaken, monday), isNull);
      }
    });

    test('D1 a re-reminder just after midnight is yesterday\'s occurrence', () {
      final r =
          decodeNotification(
                'p|1|7|1435',
                actionPostpone,
                DateTime(2026, 12, 7, 0, 5),
              )!
              as ReminderResponse;
      expect(r.scheduled, DateTime(2026, 12, 6, 23, 55));
    });

    test(
      'D1 a reminder postponed past midnight decodes to its own occurrence',
      () {
        // Sunday 06/12 23:50, postponed at 23:55: fires on Monday 00:10.
        final scheduled = DateTime(2026, 12, 6, 23, 50);
        final fireAt = DateTime(2026, 12, 6, 23, 55).add(postponeDelay);
        const payload = 'p|1|7|1430';
        final r =
            decodeNotification(payload, actionTaken, fireAt)!
                as ReminderResponse;
        expect(r.scheduled, scheduled);
      },
    );
  });

  group('D3 nextOccurrence from Sunday to Monday', () {
    test('D3 Sunday evening gives Monday morning', () {
      expect(
        nextOccurrence(_weekly(1, 480), DateTime(2026, 12, 6, 22)),
        DateTime(2026, 12, 7, 8),
      );
    });

    test('D3 a Sunday re-reminder after midnight stays on Sunday', () {
      final r = _weekly(7, 23 * 60 + 55, rank: 2);
      expect(
        nextOccurrence(r, DateTime(2026, 12, 7, 0, 2)),
        DateTime(2026, 12, 6, 23, 55),
      );
      expect(
        nextOccurrence(r, DateTime(2026, 12, 7, 0, 5)),
        DateTime(2026, 12, 13, 23, 55),
      );
    });

    test('D3 a passed Sunday reminder is next Sunday', () {
      expect(
        nextOccurrence(_weekly(7, 480), DateTime(2026, 12, 7, 9)),
        DateTime(2026, 12, 13, 8),
      );
    });
  });

  group('D4 DST dates', () {
    test('D4 nextOccurrence across the spring change', () {
      expect(
        nextOccurrence(_weekly(1, 480), DateTime(2026, 3, 28, 10)),
        DateTime(2026, 3, 30, 8),
      );
      expect(
        nextOccurrence(_weekly(7, 150), DateTime(2026, 3, 28, 10)),
        DateTime(2026, 3, 29, 3, 30),
      );
    }, skip: _needsParis);

    test('D4 nextOccurrence the week before the autumn change', () {
      expect(
        nextOccurrence(_weekly(6, 480), DateTime(2026, 10, 24, 10)),
        DateTime(2026, 10, 31, 8),
      );
      expect(
        nextOccurrence(_weekly(1, 480), DateTime(2026, 10, 19, 10)),
        DateTime(2026, 10, 26, 8),
      );
    });

    test(
      'D4 nextOccurrence keeps a Sunday re-reminder after the spring change',
      () {
        expect(
          nextOccurrence(
            _weekly(7, 23 * 60 + 55, rank: 2),
            DateTime(2026, 3, 30, 0, 2),
          ),
          DateTime(2026, 3, 29, 23, 55),
        );
      },
    );

    test('D4 toSettle lists an autumn DST day occurrence once', () {
      final intakes = [_intake(1, 480), _intake(2, 1200)];
      final due = toSettle(intakes, [
        _taken(1, DateTime(2026, 10, 24, 8)),
        _taken(2, DateTime(2026, 10, 24, 20)),
      ], DateTime(2026, 10, 25, 20, 5));
      expect(due.map((o) => o.scheduled), [DateTime(2026, 10, 25, 8)]);
    });

    test('D4 toSettle finds yesterday after the spring change', () {
      final intakes = [_intake(1, 480), _intake(2, 1200)];
      final due = toSettle(intakes, [
        for (final d in [28, 29]) _taken(1, DateTime(2026, 3, d, 8)),
        _taken(2, DateTime(2026, 3, 28, 20)),
      ], DateTime(2026, 3, 30, 8, 5));
      expect(due.map((o) => o.scheduled), [DateTime(2026, 3, 29, 20)]);
    });

    test('D4 forgetAfter is half the real time to the next intake', () {
      final intakes = [_intake(1, 480), _intake(2, 1200)];
      expect(
        forgetAfter(intakes[1], DateTime(2026, 3, 28, 20), intakes),
        const Duration(hours: 5, minutes: 30),
      );
      expect(
        forgetAfter(intakes[1], DateTime(2026, 10, 24, 20), intakes),
        const Duration(hours: 6, minutes: 30),
      );
      expect(
        forgetAfter(intakes[0], DateTime(2026, 3, 29, 8), intakes),
        const Duration(hours: 6),
      );
    }, skip: _needsParis);
  });

  group('D5 displayed reminders (ANO-08)', () {
    final intake = _intake(1, 480);
    final scheduled = DateTime(2026, 12, 7, 8);
    final now = DateTime(2026, 12, 7, 8, 20);
    HistoryEntry mark(IntakeStatus status) => HistoryEntry(
      id: 1,
      intakeId: 1,
      drugId: 1,
      scheduledAt: scheduled,
      dose: '1',
      status: status,
      recordedAt: scheduled,
    );

    test('D5 a postponed occurrence keeps its displayed reminder', () {
      final history = [mark(IntakeStatus.postponed)];
      expect(occurrenceHandled(intake, scheduled, history), isTrue);
      expect(cancelDisplayedReminder(intake, history, now), isFalse);
    });

    test('D5 an unmarked occurrence keeps its displayed reminder', () {
      expect(cancelDisplayedReminder(intake, const [], now), isFalse);
    });

    test('D5 a taken or not taken occurrence cancels it', () {
      for (final s in [IntakeStatus.taken, IntakeStatus.notTaken]) {
        expect(cancelDisplayedReminder(intake, [mark(s)], now), isTrue);
      }
    });

    test('D5 a deleted intake cancels it', () {
      expect(cancelDisplayedReminder(null, const [], now), isTrue);
    });

    test('D5 a postponed reminder ringing after midnight is kept', () {
      final late = _intake(1, 23 * 60 + 50);
      final history = [
        HistoryEntry(
          id: 1,
          intakeId: 1,
          drugId: 1,
          scheduledAt: DateTime(2026, 12, 6, 23, 50),
          dose: '1',
          status: IntakeStatus.postponed,
          recordedAt: DateTime(2026, 12, 6, 23, 55),
        ),
      ];
      expect(
        cancelDisplayedReminder(late, history, DateTime(2026, 12, 7, 0, 10)),
        isFalse,
      );
    });
  });

  group('D2 notification actions', () {
    late AppDatabase db;
    late NoopReminders reminders;

    setUp(() {
      reminders = NoopReminders();
      db = AppDatabase(
        DatabaseConnection(
          NativeDatabase.memory(),
          closeStreamsSynchronously: true,
        ),
      );
    });
    tearDown(() => db.close());

    Future<int> twoIntakes() async {
      final m = await db.addDrug(DrugsCompanion.insert(name: 'Envarsus'));
      final morning = await db.saveIntake(
        IntakesCompanion.insert(label: 'Matin', minutes: 480),
        [(drugId: m, dose: '3', parts: null)],
        now: DateTime(2026, 12, 1),
      );
      await db.saveIntake(
        IntakesCompanion.insert(label: 'Soir', minutes: 1200),
        [(drugId: m, dose: '2', parts: null)],
        now: DateTime(2026, 12, 1),
      );
      return morning;
    }

    Future<void> launch(WidgetTester tester, DateTime now) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
            remindersProvider.overrideWithValue(reminders),
            drugCatalogProvider.overrideWithValue(DrugCatalog.empty),
            clockProvider.overrideWithValue(() => now),
          ],
          child: const NeovieApp(),
        ),
      );
      await tester.pumpAndSettle();
    }

    Future<void> tap(WidgetTester tester, NotificationTap r) async {
      reminders.simulate(r);
      await tester.pump();
      await tester.pumpAndSettle();
    }

    Future<List<HistoryEntry>> history(WidgetTester tester) async =>
        (await tester.runAsync(() => db.select(db.history).get()))!;

    testWidgets('D2 "Pris" from the notification marks the occurrence taken', (
      tester,
    ) async {
      final id = await twoIntakes();
      await launch(tester, DateTime(2026, 12, 7, 8, 5));
      await tap(
        tester,
        ReminderResponse(id, DateTime(2026, 12, 7, 8), actionTaken),
      );
      final h = (await history(tester)).single;
      expect(h.status, IntakeStatus.taken);
      expect(h.takenAt, DateTime(2026, 12, 7, 8, 5));
      expect(
        find.textContaining('prise de médicaments à 08:05 enregistrée'),
        findsOneWidget,
      );
    });

    testWidgets('D2 "Reporter" marks it postponed and confirms', (
      tester,
    ) async {
      final id = await twoIntakes();
      await launch(tester, DateTime(2026, 12, 7, 8, 5));
      await tap(
        tester,
        ReminderResponse(id, DateTime(2026, 12, 7, 8), actionPostpone),
      );
      final h = (await history(tester)).single;
      expect(h.status, IntakeStatus.postponed);
      expect(h.takenAt, isNull);
      expect(
        find.textContaining('rappel reporté de 15\u00a0min'),
        findsOneWidget,
      );
    });

    testWidgets('D2 "Reporter" then "Pris" ends taken', (tester) async {
      final id = await twoIntakes();
      final scheduled = DateTime(2026, 12, 7, 8);
      await launch(tester, DateTime(2026, 12, 7, 8, 5));
      await tap(tester, ReminderResponse(id, scheduled, actionPostpone));
      await tap(tester, ReminderResponse(id, scheduled, actionTaken));
      final h = (await history(tester)).single;
      expect(h.status, IntakeStatus.taken);
    });

    testWidgets('D2 a tap on a passed reminder offers to settle it', (
      tester,
    ) async {
      final id = await twoIntakes();
      await launch(tester, DateTime(2026, 12, 7, 20, 5));
      await tap(tester, ReminderResponse(id, DateTime(2026, 12, 7, 8), null));
      expect(find.text('Prise de médicaments oubliée'), findsOneWidget);
      expect(await history(tester), isEmpty);
    });
  });
}
