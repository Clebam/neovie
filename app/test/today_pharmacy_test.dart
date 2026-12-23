import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neovie/app.dart';
import 'package:neovie/data/database.dart';
import 'package:neovie/data/providers.dart';
import 'package:neovie/domain/pharmacy.dart';
import 'package:neovie/reminders/providers.dart';
import 'package:neovie/reminders/service.dart';

import 'bdpm.dart';

/// The pharmacy card of « Aujourd'hui », before and during the
/// advised days, and an order to pick up.
void main() {
  late AppDatabase db;

  setUpAll(() => initializeDateFormatting('fr'));
  setUp(() {
    db = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
  });
  tearDown(() => db.close());

  /// Alphadine 5 mg: one box of 30 from 26/11, 1 a day: last day 25/12,
  /// advised from 18/12 (7 days before).
  Future<DrugBox> seed() async {
    final id = await db.saveDrug(DrugsCompanion.insert(name: 'Alphadine'), [
      DrugBoxesCompanion.insert(drugId: 0, strength: const Value('5 mg')),
    ]);
    final [b] = await db.boxesOf(id);
    await db.setBoxStock(
      b.id,
      size: 30,
      count: 1,
      openedOn: DateTime(2026, 11, 26),
    );
    await db.saveIntake(IntakesCompanion.insert(label: 'Matin', minutes: 480), [
      (drugId: id, dose: '5 mg', parts: null),
    ], now: DateTime(2026, 11, 1));
    return (await db.boxesOf(id)).single;
  }

  Future<void> launch(WidgetTester tester, DateTime now) async {
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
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
  }

  testWidgets('nothing a long time before, blue shortly before', (
    tester,
  ) async {
    await tester.runAsync(seed);
    await launch(tester, DateTime(2026, 12, 5, 9));
    expect(find.byKey(const ValueKey('pharmacyPossibleCard')), findsNothing);
    expect(find.byKey(const ValueKey('pharmacyBeforeCard')), findsNothing);
  });

  testWidgets('blue « possible dès le » before the advised days', (
    tester,
  ) async {
    await tester.runAsync(seed);
    await launch(tester, DateTime(2026, 12, 14, 9));
    expect(find.text('Pharmacie possible dès le 18/12'), findsOneWidget);
  });

  testWidgets('orange « avant le », unfolded, then « Prochain passage »', (
    tester,
  ) async {
    await tester.runAsync(seed);
    await launch(tester, DateTime(2026, 12, 20, 9));
    final card = find.byKey(const ValueKey('pharmacyBeforeCard'));
    expect(
      find.descendant(
        of: card,
        matching: find.text('Pharmacie avant le 25/12'),
      ),
      findsOneWidget,
    );
    await tester.tap(card);
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: card, matching: find.text('Alphadine 5\u00a0mg')),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const Key('prepareVisitToday')));
    await tester.pumpAndSettle();
    expect(find.text('Prochain passage'), findsOneWidget);
  });

  testWidgets('an order: blue, orange near the end, picked up', (tester) async {
    final box = (await tester.runAsync(seed))!;
    final id = (await tester.runAsync(
      () => db.addOrder(box.id, count: 1, orderedOn: DateTime(2026, 12, 10)),
    ))!;
    await launch(tester, DateTime(2026, 12, 20, 9));
    final card = find.byKey(ValueKey('orderToday$id'));
    expect(
      find.descendant(
        of: card,
        matching: find.text('Commande à récupérer\u00a0: Alphadine 5\u00a0mg'),
      ),
      findsOneWidget,
    );
    // Ordered: not proposed again for the visit.
    expect(find.byKey(const ValueKey('pharmacyBeforeCard')), findsNothing);
    await tester.tap(find.byKey(ValueKey('pickUpToday$id')));
    await tester.pumpAndSettle();
    expect(find.byKey(ValueKey('orderToday$id')), findsNothing);
    expect(
      (await tester.runAsync(() => db.boxesOf(box.drugId)))!.single.reserve,
      '30',
    );
  });

  testWidgets('delay past the stock end: orange now, with the reason; '
      '« Voir le calendrier »; button on the drugs list', (tester) async {
    await tester.runAsync(seed);
    await tester.runAsync(
      () => db.setPharmacyVisit(
        PharmacyVisitSettings(lastVisit: DateTime(2026, 12, 10), asked: true),
      ),
    );
    // Visit possible from 31/12 only, more than 7 days away: still shown.
    await launch(tester, DateTime(2026, 12, 14, 9));
    final card = find.byKey(const ValueKey('pharmacyBeforeCard'));
    expect(
      find.descendant(
        of: card,
        matching: find.text('Pharmacie avant le 25/12'),
      ),
      findsOneWidget,
    );
    expect(find.byKey(const Key('visitConflictToday')), findsOneWidget);
    await tester.tap(card);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('seeCalendarToday')));
    await tester.pumpAndSettle();
    expect(find.text('Décembre 2026'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(NavigationDestination, 'Traitement'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('drugsPharmacyCalendar')));
    await tester.pumpAndSettle();
    expect(find.text('Décembre 2026'), findsOneWidget);
  });
}
