import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neovie/data/database.dart';
import 'package:neovie/data/providers.dart';
import 'package:neovie/domain/rhythm.dart';
import 'package:neovie/l10n/app_localizations.dart';
import 'package:neovie/ui/format.dart';
import 'package:neovie/ui/rhythm_screen.dart';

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

  testWidgets('C1 a rhythm without any day is refused', (tester) async {
    Rhythm? picked;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          clockProvider.overrideWithValue(() => DateTime(2026, 12, 7, 7)),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('fr'),
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () async => picked = await Navigator.of(context)
                  .push<Rhythm>(
                    MaterialPageRoute(
                      builder: (_) => const RhythmScreen(initial: Rhythm.daily),
                    ),
                  ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('rhythmweekdays')));
    await tester.pumpAndSettle();
    final done = find.byKey(const Key('rhythmDone'));
    expect(find.text('Choisissez au moins un jour'), findsOneWidget);
    expect(tester.widget<FilledButton>(done).onPressed, isNull);

    await tester.tap(find.widgetWithText(FilterChip, shortWeekday(2)));
    await tester.pumpAndSettle();
    expect(find.text('Choisissez au moins un jour'), findsNothing);
    await tester.tap(done);
    await tester.pumpAndSettle();
    expect(picked, const Rhythm(weekdays: 4));
  });

  group('C2 changing the intake time moves the entries of the day', () {
    Future<(int, int)> intakeAt(int minutes, DateTime created) async {
      final drug = await db.addDrug(DrugsCompanion.insert(name: 'Envarsus'));
      final id = await db.saveIntake(
        IntakesCompanion.insert(label: 'Matin', minutes: minutes),
        [(drugId: drug, dose: '1', parts: null)],
        now: created,
      );
      return (id, drug);
    }

    Future<void> move(int id, int drug, int minutes, DateTime now) =>
        db.saveIntake(
          IntakesCompanion(
            id: Value(id),
            label: const Value('Matin'),
            minutes: Value(minutes),
          ),
          [(drugId: drug, dose: '1', parts: null)],
          now: now,
        );

    Future<List<DateTime>> scheduled() async => [
      for (final h in await (db.select(
        db.history,
      )..orderBy([(h) => OrderingTerm(expression: h.scheduledAt)])).get())
        h.scheduledAt,
    ];

    for (final (label, yesterday, today) in [
      ('spring', DateTime(2026, 3, 29), DateTime(2026, 3, 30)),
      ('autumn', DateTime(2026, 10, 25), DateTime(2026, 10, 26)),
    ]) {
      test('C2 $label DST: only today follows the new time', () async {
        final (id, drug) = await intakeAt(480, DateTime(2026, 3, 1));
        for (final day in [yesterday, today]) {
          await db.markIntake(
            id,
            DateTime(day.year, day.month, day.day, 8),
            IntakeStatus.taken,
            takenAt: DateTime(day.year, day.month, day.day, 8),
          );
        }
        await move(
          id,
          drug,
          540,
          DateTime(today.year, today.month, today.day, 9, 30),
        );
        expect(await scheduled(), [
          DateTime(yesterday.year, yesterday.month, yesterday.day, 8),
          DateTime(today.year, today.month, today.day, 9),
        ]);
      });
    }

    test(
      'C2 moving a 02:30 intake to 03:30 on the spring DST day keeps its mark',
      () async {
        final (id, drug) = await intakeAt(150, DateTime(2026, 3, 1));
        final mark = DateTime(2026, 3, 29, 2, 30);
        await db.markIntake(id, mark, IntakeStatus.taken, takenAt: mark);
        await move(id, drug, 210, DateTime(2026, 3, 29, 12));
        expect(await scheduled(), hasLength(1));
      },
    );
  });
}
