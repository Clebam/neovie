import 'package:drift/drift.dart' show DatabaseConnection, Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neovie/app.dart';
import 'package:neovie/data/database.dart';
import 'package:neovie/data/providers.dart';
import 'package:neovie/domain/rescue_kit.dart';
import 'package:neovie/reminders/providers.dart';
import 'package:neovie/reminders/service.dart';

void main() {
  test('rescue kit: JSON round trip and next check', () {
    final kit = RescueKit(
      place: 'Portefeuille',
      items: const [(boxId: 3, units: 1.5)],
      checkedAt: DateTime(2026, 12, 19, 15),
    );
    final back = decodeRescueKit(encodeRescueKit(kit))!;
    expect(back.place, 'Portefeuille');
    expect(back.items, [(boxId: 3, units: 1.5)]);
    expect(back.remind, isTrue);
    expect(back.nextCheck(), DateTime(2027, 1, 18, 10));
    expect(back.copyWith(remind: false).nextCheck(), null);
    expect(
      back.copyWith(usedAt: () => DateTime(2026, 12, 20)).nextCheck(),
      null,
    );
    expect(decodeRescueKit('nope'), null);
  });

  late AppDatabase db;
  late NoopReminders reminders;
  setUp(() {
    db = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    reminders = NoopReminders();
  });
  tearDown(() => db.close());

  Future<void> wait(WidgetTester tester) async {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder f) async {
    await tester.ensureVisible(f);
    await tester.pumpAndSettle();
    await tester.tap(f);
    await wait(tester);
  }

  testWidgets('19/12: set up, used then made again; no intake validated', (
    tester,
  ) async {
    await tester.runAsync(() async {
      final id = await db.saveDrug(DrugsCompanion.insert(name: 'Prograf'), [
        const DrugBoxesCompanion(drugId: Value(-1), strength: Value('5 mg')),
      ]);
      await db.saveIntake(
        IntakesCompanion.insert(label: 'Soir', minutes: 1200),
        [(drugId: id, dose: '5 mg', parts: null)],
        now: DateTime(2026, 12, 1),
      );
    });
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          remindersProvider.overrideWithValue(reminders),
          clockProvider.overrideWithValue(() => DateTime(2026, 12, 19, 21)),
        ],
        child: const NeovieApp(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('rescue-banner')), findsNothing);

    await tester.tap(find.text('Traitement'));
    await tester.pumpAndSettle();
    await tap(tester, find.byKey(const Key('rescueCard')));
    expect(find.text('Ma dose de secours'), findsWidgets);
    await tap(tester, find.byKey(const Key('rescueCreate')));
    await tester.enterText(
      find.byKey(const Key('rescuePlace')),
      'Portefeuille',
    );
    await wait(tester);
    await tap(tester, find.byKey(const Key('rescueAdd')));
    await tap(tester, find.text('Prograf').last);
    final kit = (await tester.runAsync(() => db.watchRescueKit().first))!;
    expect(kit.place, 'Portefeuille');
    expect(kit.items.single.units, 1);
    expect(kit.remind, isTrue);
    expect(reminders.rescueSyncs.last, DateTime(2027, 1, 18, 10));

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Portefeuille'), findsOneWidget);
    await tester.tap(find.text('Aujourd’hui').last);
    await tester.pumpAndSettle();
    final banner = find.byKey(const ValueKey('rescue-banner'));
    await tester.scrollUntilVisible(
      banner,
      200,
      scrollable: find
          .descendant(
            of: find.byType(ListView).first,
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(banner, findsOneWidget);
    await tap(
      tester,
      find.descendant(
        of: banner,
        matching: find.text('J’ai utilisé ma dose de secours'),
      ),
    );
    expect(find.textContaining('Pensez à valider'), findsOneWidget);
    await tap(tester, find.byKey(const Key('rescueUsedOk')));
    expect(find.text('Dose de secours à refaire'), findsOneWidget);
    expect(reminders.rescueSyncs.last, null);
    final history = await tester.runAsync(() => db.select(db.history).get());
    expect(history, isEmpty);

    await tap(tester, find.text('Dose de secours refaite'));
    expect(find.text('Dose de secours à refaire'), findsNothing);
    final made = (await tester.runAsync(() => db.watchRescueKit().first))!;
    expect(made.usedAt, null);
    expect(made.lastUsedAt, DateTime(2026, 12, 19, 21));
    expect(made.checkedAt, DateTime(2026, 12, 19, 21));
  });
}
