import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neovie/data/database.dart';
import 'package:neovie/data/providers.dart';
import 'package:neovie/domain/lateness.dart';
import 'package:neovie/l10n/app_localizations.dart';
import 'package:neovie/ui/missed_dose.dart';

/// « En cas d'oubli » and the role of each level.
void main() {
  setUpAll(() => initializeDateFormatting('fr'));

  late AppDatabase db;
  setUp(
    () => db = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    ),
  );
  tearDown(() => db.close());

  test('recentLateness counts the late and very late of the last 7 days', () {
    HistoryEntry taken(DateTime scheduled, DateTime at, [int drug = 1]) =>
        HistoryEntry(
          id: 0,
          intakeId: 1,
          drugId: drug,
          scheduledAt: scheduled,
          dose: '1',
          status: IntakeStatus.taken,
          takenAt: at,
          recordedAt: at,
        );
    final now = DateTime(2026, 12, 16, 12);
    final history = [
      // Late (40 min), two drugs of the same occurrence count once.
      taken(DateTime(2026, 12, 15, 8), DateTime(2026, 12, 15, 8, 40)),
      taken(DateTime(2026, 12, 15, 8), DateTime(2026, 12, 15, 8, 40), 2),
      // Very late (3 h).
      taken(DateTime(2026, 12, 14, 8), DateTime(2026, 12, 14, 11)),
      // On time.
      taken(DateTime(2026, 12, 13, 8), DateTime(2026, 12, 13, 8, 10)),
      // Older than 7 days.
      taken(DateTime(2026, 12, 8, 8), DateTime(2026, 12, 8, 9)),
    ];
    expect(recentLateness(history, const [], now, defaultLateDelays), (
      late: 1,
      veryLate: 1,
    ));
    expect(
      recentLateness(
        history,
        const [],
        now,
        defaultLateDelays,
        exclude: (1, DateTime(2026, 12, 15, 8)),
      ),
      (late: 0, veryLate: 1),
    );
  });

  Widget host() => ProviderScope(
    overrides: [databaseProvider.overrideWithValue(db)],
    child: const MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: Locale('fr'),
      home: MissedDoseScreen(),
    ),
  );

  testWidgets('instructions first, typed then saved; delays reset to '
      'standard', (tester) async {
    await tester.pumpWidget(host());
    await tester.pumpAndSettle();
    expect(find.text('Saisir'), findsOneWidget);
    expect(find.text('À valider'), findsOneWidget);
    expect(
      tester.getTopLeft(find.byKey(const Key('teamInstructions'))).dy,
      lessThan(tester.getTopLeft(find.byKey(const Key('lateDelays'))).dy),
    );

    await tester.tap(find.byKey(const Key('instructionsEdit')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('instructionsText')),
      'Moins de 6 h : prendre la dose.',
    );
    await tester.tap(find.byKey(const Key('instructionsSave')));
    await tester.pumpAndSettle();
    expect(
      await tester.runAsync(db.missedDoseProtocol),
      'Moins de 6 h : prendre la dose.',
    );
    await tester.pumpAndSettle();
    expect(find.text('Modifier'), findsOneWidget);

    await tester.runAsync(
      () => db.setLateDelays((
        late: const Duration(minutes: 45),
        veryLate: const Duration(hours: 3),
      )),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Modifiés le'), findsOneWidget);
    await tester.tap(find.byKey(const Key('delaysEdit')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('delaysReset')));
    await tester.drag(find.byType(ListView), const Offset(0, -150));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('delaysReset')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('delaysSave')));
    await tester.drag(find.byType(ListView), const Offset(0, -150));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('delaysSave')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Validés le'), findsOneWidget);
    final delays = await tester.runAsync(() => db.watchLateDelays().first);
    expect(delays, defaultLateDelays);
  });

  testWidgets('starting delays are validated as they are', (tester) async {
    await tester.pumpWidget(host());
    await tester.pumpAndSettle();
    expect(find.text('À valider'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.byKey(const Key('delaysConfirm')),
      100,
    );
    await tester.drag(find.byType(ListView), const Offset(0, -100));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('delaysConfirm')));
    await tester.pumpAndSettle();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    expect(
      await tester.runAsync(() => db.watchLateDelaysConfirmed().first),
      isNotNull,
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('delaysConfirm')), findsNothing);
    expect(find.textContaining('Validés le'), findsOneWidget);
  });

  testWidgets('19/12: « Que font ces délais ? » explains each delay', (
    tester,
  ) async {
    await tester.pumpWidget(host());
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.byKey(const Key('delaysHelp')), 100);
    await tester.drag(find.byType(ListView), const Offset(0, -100));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('delaysHelp')));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.textContaining('30\u00a0min'), findsWidgets);
    expect(find.textContaining('Noté dans votre historique'), findsOneWidget);
    expect(find.textContaining('jamais votre traitement'), findsOneWidget);
    await tester.tap(find.text('Fermer'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
  });
}
