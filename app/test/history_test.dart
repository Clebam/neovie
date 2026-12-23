import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neovie/app.dart';
import 'package:neovie/data/database.dart';
import 'package:neovie/data/providers.dart';
import 'package:neovie/domain/history_days.dart';
import 'package:neovie/domain/lateness.dart';
import 'package:neovie/l10n/app_localizations_fr.dart';
import 'package:neovie/reminders/providers.dart';
import 'package:neovie/reminders/service.dart';

import 'bdpm.dart';

void main() {
  late AppDatabase db;
  final l10n = AppLocalizationsFr();
  final now = DateTime(2026, 12, 11, 9);
  late int morning, evening, para;

  setUp(() async {
    db = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    await db.setOnboardingDone();
    await db.setTextScaleAsked();
    final prograf = await db.addDrug(
      DrugsCompanion.insert(name: 'Prograf', form: const Value('gélule')),
      strength: '1 mg',
    );
    para = await db.addDrug(
      DrugsCompanion.insert(name: 'Paracétamol', asNeeded: const Value(true)),
    );
    morning = await db.saveIntake(
      IntakesCompanion.insert(label: 'Matin', minutes: 480),
      [(drugId: prograf, dose: '8 mg', parts: null)],
      now: DateTime(2026, 12, 8),
    );
    evening = await db.saveIntake(
      IntakesCompanion.insert(label: 'Soir', minutes: 1200),
      [(drugId: prograf, dose: '4 mg', parts: null)],
      now: DateTime(2026, 12, 8),
    );
    Future<void> taken(int id, DateTime at, DateTime takenAt) =>
        db.markIntake(id, at, IntakeStatus.taken, takenAt: takenAt);
    // 08/12 all on time; 09/12 evening missed; 10/12 evening 1 h 35 late.
    await taken(morning, DateTime(2026, 12, 8, 8), DateTime(2026, 12, 8, 8, 5));
    await taken(evening, DateTime(2026, 12, 8, 20), DateTime(2026, 12, 8, 20));
    await taken(morning, DateTime(2026, 12, 9, 8), DateTime(2026, 12, 9, 8));
    await db.markIntake(
      evening,
      DateTime(2026, 12, 9, 20),
      IntakeStatus.notTaken,
      note: 'dîner dehors',
    );
    await taken(morning, DateTime(2026, 12, 10, 8), DateTime(2026, 12, 10, 8));
    await taken(
      evening,
      DateTime(2026, 12, 10, 20),
      DateTime(2026, 12, 10, 21, 35),
    );
    await db.logAsNeededDose(
      drugId: para,
      dose: '1 g',
      takenAt: DateTime(2026, 12, 10, 14),
    );
  });
  tearDown(() => db.close());

  test(
    'day moods: on time, missed, late, nothing due before the start',
    () async {
      final intakes = await db.activeIntakes();
      final history = await db.historyBetween(DateTime(2000), DateTime(2100));
      DayMood mood(int d) => dayMood(
        pastIntakesOf(
          intakes,
          history,
          DateTime(2026, 12, d),
          now,
          defaultLateDelays,
        ),
      );
      expect(mood(7), DayMood.none);
      expect(mood(8), DayMood.ok);
      expect(mood(9), DayMood.missed);
      expect(mood(10), DayMood.late);
      // Today is still open: the morning not validated yet is not missed.
      expect(mood(11), DayMood.none);
      expect(historyStart(intakes, history, now), DateTime(2026, 12, 8));
    },
  );

  test('history of an intake deleted since keeps each outcome', () {
    HistoryEntry row(
      int hour,
      IntakeStatus status, {
      int drug = 1,
      int? lateBy,
    }) {
      final at = DateTime(2026, 12, 9, hour);
      return HistoryEntry(
        id: hour * 10 + drug,
        intakeId: 99,
        drugId: drug,
        scheduledAt: at,
        dose: '1 mg',
        status: status,
        takenAt: lateBy == null ? null : at.add(Duration(minutes: lateBy)),
        recordedAt: at,
      );
    }

    final past = pastIntakesOf(
      const [],
      [
        row(20, IntakeStatus.taken, lateBy: 0),
        row(20, IntakeStatus.notTaken, drug: 2),
        row(8, IntakeStatus.taken, lateBy: 5),
        row(10, IntakeStatus.taken, lateBy: 95),
        row(12, IntakeStatus.notTaken),
        row(14, IntakeStatus.postponed),
      ],
      DateTime(2026, 12, 9),
      now,
      defaultLateDelays,
    );
    expect(past.map((p) => p.scheduled.hour), [8, 10, 12, 14, 20]);
    expect(past.map((p) => p.outcome), [
      Outcome.onTime,
      Outcome.late,
      Outcome.notTaken,
      Outcome.postponed,
      Outcome.partial,
    ]);
    expect(past[1].lateMinutes, 95);
    expect(past.last.drugs.map((d) => d.status), [
      IntakeStatus.taken,
      IntakeStatus.notTaken,
    ]);
  });

  testWidgets('history: calendar, day detail, notable events', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          remindersProvider.overrideWithValue(NoopReminders()),
          drugCatalogProvider.overrideWithValue(bdpm),
          clockProvider.overrideWithValue(() => now),
        ],
        child: const NeovieApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('openHistory')));
    await tester.pumpAndSettle();
    expect(find.text('Décembre 2026'), findsOneWidget);
    final summary = find.textContaining('1 jour sur 3 sans souci');
    final list = find.byType(ListView).first;
    await tester.drag(list, const Offset(0, -400));
    await tester.pumpAndSettle();
    expect(summary, findsOneWidget);
    await tester.drag(list, const Offset(0, 400));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('historyDay9')));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView).first, const Offset(0, -600));
    await tester.pumpAndSettle();
    expect(find.textContaining('dîner dehors'), findsOneWidget);
    expect(find.textContaining('Non effectuée'), findsOneWidget);

    await tester.tap(find.text(l10n.historyEvents));
    await tester.pumpAndSettle();
    expect(find.textContaining('1\u00a0h\u00a035 de retard'), findsOneWidget);
    expect(find.textContaining('Paracétamol'), findsNothing);
    await tester.tap(find.byKey(const Key('historyShowAsNeeded')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Paracétamol'), findsOneWidget);
  });
}
