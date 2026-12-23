import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neovie/data/database.dart';
import 'package:neovie/data/providers.dart';
import 'package:neovie/domain/pharmacy.dart';
import 'package:neovie/l10n/app_localizations.dart';
import 'package:neovie/reminders/providers.dart';
import 'package:neovie/reminders/service.dart';
import 'package:neovie/ui/pharmacy_screens.dart';
import 'package:neovie/ui/theme.dart';

import 'bdpm.dart';

/// « Prochain passage » and the « Pharmacie » calendar.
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

  /// Alphadine 500 mg ends 25/12, Betacil 5 mg ends 08/01 (1 box of 30, 1 a
  /// day each), last visit 27/11.
  Future<(DrugBox, DrugBox)> seed() async {
    final ids = <int>[];
    for (final (name, strength, opened) in [
      ('Alphadine', '500 mg', DateTime(2026, 11, 26)),
      ('Betacil', '5 mg', DateTime(2026, 12, 10)),
    ]) {
      final id = await db.saveDrug(DrugsCompanion.insert(name: name), [
        DrugBoxesCompanion.insert(drugId: 0, strength: Value(strength)),
      ]);
      final [b] = await db.boxesOf(id);
      await db.setBoxStock(b.id, size: 30, count: 1, openedOn: opened);
      await db.saveIntake(IntakesCompanion.insert(label: name, minutes: 480), [
        (drugId: id, dose: strength, parts: null),
      ], now: DateTime(2026, 11, 1));
      ids.add(id);
    }
    await db.setPharmacyVisit(
      PharmacyVisitSettings(lastVisit: DateTime(2026, 11, 27), asked: true),
    );
    return (
      (await db.boxesOf(ids[0])).single,
      (await db.boxesOf(ids[1])).single,
    );
  }

  Future<void> show(WidgetTester tester, Widget screen) async {
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          remindersProvider.overrideWithValue(NoopReminders()),
          drugCatalogProvider.overrideWithValue(bdpm),
          clockProvider.overrideWithValue(() => DateTime(2026, 12, 22, 9)),
        ],
        child: MaterialApp(
          theme: buildTheme(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('fr'),
          home: screen,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('P3-2: prefilled, ordered line, then the visit is noted', (
    tester,
  ) async {
    final (a, b) = (await tester.runAsync(seed))!;
    await show(tester, const NextVisitScreen());
    expect(find.text('Conseillé jusqu’au 25/12'), findsOneWidget);
    expect(
      find.text('Dernier passage le 27/11 · pensez à l’ordonnance'),
      findsOneWidget,
    );
    // One box of 30 lasts a 30-day rhythm.
    expect(find.text('1 boîte'), findsNWidgets(2));
    expect(
      find.text('stock 25/12 → 24/01', findRichText: true),
      findsOneWidget,
    );
    expect(
      find.text('stock 08/01 → 07/02', findRichText: true),
      findsOneWidget,
    );
    // Betacil: the pharmacist orders it.
    await tester.tap(
      find.descendant(
        of: find.byKey(ValueKey('visitLine${b.id}')),
        matching: find.byKey(const Key('onOrderSwitch')),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('visitDone')));
    await tester.pumpAndSettle();
    expect(find.text('Passage du 22/12 validé'), findsOneWidget);
    expect(
      find.text('Alphadine 500\u00a0mg\u00a0: 1 boîte ajoutée au stock'),
      findsOneWidget,
    );
    expect(find.text('En commande à la pharmacie'), findsOneWidget);
    expect(
      (await tester.runAsync(db.pharmacyVisit))!.lastVisit,
      DateTime(2026, 12, 22),
    );
    final orders = (await tester.runAsync(() => db.watchOrders().first))!;
    expect((orders.single.boxId, orders.single.count), (b.id, 1));
    final boxes = (await tester.runAsync(() => db.boxesOf(a.drugId)))!;
    expect(boxes.single.reserve, '30');

    // Correct the day: yesterday.
    await tester.tap(find.byKey(const Key('visitValidated')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('visitDayYesterday')));
    await tester.pumpAndSettle();
    expect(
      (await tester.runAsync(db.pharmacyVisit))!.lastVisit,
      DateTime(2026, 12, 21),
    );

    // The order picked up goes in reserve.
    await tester.tap(find.byKey(ValueKey('pickUp${orders.single.id}')));
    await tester.pumpAndSettle();
    expect(
      (await tester.runAsync(() => db.boxesOf(b.drugId)))!.single.reserve,
      '30',
    );
    expect((await tester.runAsync(() => db.watchOrders().first))!, isEmpty);
  });

  testWidgets('calendar: too early, advised, last day of stock, missing', (
    tester,
  ) async {
    await tester.runAsync(seed);
    await show(tester, const PharmacyCalendarScreen());
    expect(find.text('Décembre 2026'), findsOneWidget);
    // Last visit 27/11 + 21 days: too early until 17/12; advised 18/12 to 25/12.
    expect(
      find.bySemanticsLabel(RegExp(r'^Jeudi 17/12/2026.*trop tôt')),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel(RegExp(r'^Vendredi 18/12/2026.*conseillé')),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel(
        RegExp(r'^Vendredi 25/12/2026.*dernier jour de stock'),
      ),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel(RegExp(r'^Samedi 26/12/2026.*il manquerait')),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const ValueKey('day-2026-12-25')));
    await tester.pumpAndSettle();
    expect(
      find.text('Vendredi 25/12 · conseillé · dernier jour de stock'),
      findsOneWidget,
    );
    expect(
      find.text(
        'Alphadine 500\u00a0mg finit ce jour-là. À partir du 26/12, '
        'il manquerait au moins un médicament.',
      ),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const Key('nextMonth')));
    await tester.pumpAndSettle();
    expect(find.text('Janvier 2027'), findsOneWidget);
    await tester.tap(find.byKey(const Key('prepareVisit')));
    await tester.pumpAndSettle();
    expect(find.text('Prochain passage'), findsOneWidget);
  });

  testWidgets('calendar: one circle, on the first stock end only', (
    tester,
  ) async {
    await tester.runAsync(seed);
    await show(tester, const PharmacyCalendarScreen());
    await tester.tap(find.byKey(const Key('nextMonth')));
    await tester.pumpAndSettle();
    // Betacil ends 08/01, after Alphadine (25/12): no second circle.
    expect(
      find.bySemanticsLabel(RegExp(r'^Vendredi 08/01/2027.*dernier jour')),
      findsNothing,
    );
    await tester.tap(find.byKey(const ValueKey('day-2027-1-8')));
    await tester.pumpAndSettle();
    expect(find.text('Betacil 5\u00a0mg finit ce jour-là.'), findsOneWidget);
  });

  testWidgets('the minimum delay ends after the stock: said, never '
      '« conseillé du 31/12 au 25/12 »', (tester) async {
    await tester.runAsync(seed);
    await tester.runAsync(
      () => db.setPharmacyVisit(
        PharmacyVisitSettings(lastVisit: DateTime(2026, 12, 10), asked: true),
      ),
    );
    const text =
        'Le délai de 21 jours depuis votre dernier passage (10/12) finit le '
        '31/12, après la fin de votre stock (25/12). Voyez avec votre pharmacie.';
    await show(tester, const PharmacyCalendarScreen());
    expect(find.byKey(const Key('visitConflict')), findsOneWidget);
    expect(find.text(text), findsOneWidget);
    expect(
      find.bySemanticsLabel(RegExp(r'^\w+ \d\d/12/2026.*conseillé')),
      findsNothing,
    );

    await show(tester, const NextVisitScreen());
    final banner = find.byKey(const Key('adviceBanner'));
    expect(
      find.descendant(
        of: banner,
        matching: find.text('Pharmacie avant le 25/12'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(of: banner, matching: find.text(text)),
      findsOneWidget,
    );
  });
}
