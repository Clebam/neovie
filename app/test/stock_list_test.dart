import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neovie/app.dart';
import 'package:neovie/data/database.dart';
import 'package:neovie/data/providers.dart';
import 'package:neovie/reminders/providers.dart';
import 'package:neovie/reminders/service.dart';
import 'package:neovie/ui/box_icons.dart';

import 'bdpm.dart';

/// One stock line per strength in « Médicaments ».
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

  /// Fictional treatment: Drug A 1 strength 4 boxes, Drug B 2 strengths
  /// (one to renew), Drug C 9 boxes.
  Future<void> seed() async {
    await db.setTextScaleAsked();
    final a = await db.saveDrug(DrugsCompanion.insert(name: 'Alphadine'), [
      DrugBoxesCompanion.insert(drugId: 0, strength: const Value('250 mg')),
    ]);
    final b = await db.saveDrug(DrugsCompanion.insert(name: 'Betacil'), [
      DrugBoxesCompanion.insert(drugId: 0, strength: const Value('2 mg')),
      DrugBoxesCompanion.insert(drugId: 0, strength: const Value('0,5 mg')),
    ]);
    final c = await db.saveDrug(DrugsCompanion.insert(name: 'Gammazol'), [
      DrugBoxesCompanion.insert(drugId: 0, strength: const Value('10 mg')),
    ]);
    final opened = DateTime(2026, 12, 1);
    final [ba] = await db.boxesOf(a);
    await db.setBoxStock(ba.id, size: 30, count: 4, openedOn: opened);
    final [b2, b05] = await db.boxesOf(b);
    await db.setBoxStock(b2.id, size: 30, count: 1, openedOn: opened);
    await db.setBoxStock(b05.id, size: 60, count: 3, openedOn: opened);
    final [bc] = await db.boxesOf(c);
    await db.setBoxStock(bc.id, size: 20, count: 9, openedOn: opened);
    await db.saveIntake(IntakesCompanion.insert(label: 'Matin', minutes: 480), [
      (drugId: a, dose: '250 mg', parts: null),
      (drugId: b, dose: '2,5 mg', parts: null),
      (drugId: c, dose: '10 mg', parts: null),
    ], now: DateTime(2026, 11, 1));
  }

  Future<void> launch(
    WidgetTester tester, {
    double scale = 1,
    double width = 800,
  }) async {
    tester.view.physicalSize = Size(width, 2400);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          remindersProvider.overrideWithValue(NoopReminders()),
          drugCatalogProvider.overrideWithValue(bdpm),
          clockProvider.overrideWithValue(() => DateTime(2026, 12, 24, 7)),
        ],
        child: const NeovieApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(NavigationDestination, 'Traitement'));
    await tester.pumpAndSettle();
  }

  for (final scale in [1.3, 2.0]) {
    testWidgets('phone width, text scale $scale: dates stay inside the cards', (
      tester,
    ) async {
      await tester.runAsync(seed);
      await launch(tester, scale: scale, width: 411);
      final dates = find.descendant(
        of: find.byType(StockLine),
        matching: find.textContaining('/'),
      );
      final outside = [
        for (final e in dates.evaluate())
          if (tester.getRect(find.byWidget(e.widget)).right > 395) e.widget,
      ];
      final count = dates.evaluate().length;
      await tester.pumpWidget(const SizedBox());
      expect(count, greaterThan(2));
      expect(outside, isEmpty);
    });
  }

  for (final scale in [1.0, 1.5]) {
    testWidgets('one line per strength, text scale $scale', (tester) async {
      await tester.runAsync(seed);
      await launch(tester, scale: scale);
      // 4 boxes of 30, 1 a day from 01/12: 120 days → 30/03.
      expect(
        find.bySemanticsLabel(
          '250 mg, 1 boîte entamée et 3 boîtes pleines, stock jusqu’au 30 mars',
        ),
        findsOneWidget,
      );
      expect(find.text('jusqu’au 30/03'), findsOneWidget);
      expect(find.text('×3'), findsOneWidget);
      // 2 mg: one box, no reserve, ends 30/12: to renew at the next visit.
      expect(
        find.bySemanticsLabel(
          RegExp('^2 mg, 1 boîte entamée, à renouveler au prochain passage'),
        ),
        findsOneWidget,
      );
      // 9 boxes of 20 from 01/12: the first ended 20/12, 1 opened + 7 full.
      expect(find.text('×7'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('the line keeps its width from 1 to 9 boxes', (tester) async {
    Future<double> width(bool opened, int full) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Center(
            child: BoxCountIcons(opened: opened, full: full),
          ),
        ),
      );
      return tester.getSize(find.byType(BoxCountIcons)).width;
    }

    final two = await width(true, 2);
    expect(await width(true, 8), two);
    expect(await width(true, 0), lessThan(two));
    expect(await width(false, 1), lessThan(two));
  });
}
