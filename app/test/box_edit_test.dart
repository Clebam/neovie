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

import 'bdpm.dart';

/// Boxes managed from the drug sheet.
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

  Future<(int, DrugBox, DrugBox)> seed() async {
    final id = await db.saveDrug(DrugsCompanion.insert(name: 'Alphadine'), [
      DrugBoxesCompanion.insert(drugId: 0, strength: const Value('500 mg')),
      DrugBoxesCompanion.insert(drugId: 0, strength: const Value('1000 mg')),
    ]);
    final [b500, b1000] = await db.boxesOf(id);
    await db.setBoxStock(
      b500.id,
      size: 30,
      count: 3,
      openedOn: DateTime(2026, 12, 1),
    );
    await db.saveIntake(IntakesCompanion.insert(label: 'Matin', minutes: 480), [
      (drugId: id, dose: '500 mg', parts: null),
    ], now: DateTime(2026, 11, 1));
    final [x, y] = await db.boxesOf(id);
    return (id, x, y);
  }

  group('database', () {
    test('open the next box: ended or set aside', () async {
      final (_, b, _) = await seed();
      await db.openNextBox(b.id, openedOn: DateTime(2026, 12, 10, 9));
      var now = (await db.boxesOf(b.drugId)).first;
      expect(
        (now.size, now.openedOn, now.reserve),
        (30, DateTime(2026, 12, 10), '30'),
      );
      await db.openNextBox(
        b.id,
        openedOn: DateTime(2026, 12, 12),
        keepUnits: 28,
      );
      now = (await db.boxesOf(b.drugId)).first;
      expect(now.reserve, '28');
      await db.restoreBox(b);
      now = (await db.boxesOf(b.drugId)).first;
      expect((now.openedOn, now.reserve), (DateTime(2026, 12, 1), '30,30'));
    });

    test('remove boxes: reserve first, then the current box', () async {
      final (_, b, _) = await seed();
      await db.removeBoxes(b.id, 1);
      expect((await db.boxesOf(b.drugId)).first.reserve, '30');
      await db.removeBoxes(b.id, 2);
      final now = (await db.boxesOf(b.drugId)).first;
      expect((now.reserve, now.openedOn), (null, null));
    });

    test('delete an unused format, then undo', () async {
      final (id, _, b1000) = await seed();
      expect(await db.boxInUse(b1000.id), isFalse);
      final deleted = await db.deleteBoxFormat(b1000.id);
      expect(await db.boxesOf(id), hasLength(1));
      await db.restoreBoxFormat(deleted.box, deleted.parts);
      expect((await db.boxesOf(id)).last, b1000);
    });
  });

  Future<void> launch(WidgetTester tester, {double width = 800}) async {
    tester.view.physicalSize = Size(width, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          remindersProvider.overrideWithValue(NoopReminders()),
          drugCatalogProvider.overrideWithValue(bdpm),
          clockProvider.overrideWithValue(() => DateTime(2026, 12, 7, 7)),
        ],
        child: const NeovieApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(NavigationDestination, 'Traitement'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Alphadine'));
    await tester.pumpAndSettle();
  }

  testWidgets(
    'phone width, large text: « aucune boîte » keeps its words whole',
    (tester) async {
      await tester.runAsync(() async {
        final (_, _, b1000) = await seed();
        await (db.update(db.drugBoxes)..where((b) => b.id.equals(b1000.id)))
            .write(const DrugBoxesCompanion(strength: Value('160 mg/800 mg')));
        await db.setTextScaleAsked();
      });
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await launch(tester, width: 411);
      final empty = find.text('aucune boîte', skipOffstage: false);
      final sizes = [
        for (final e in empty.evaluate())
          tester.getSize(find.byWidget(e.widget, skipOffstage: false)),
      ];
      await tester.pumpWidget(const SizedBox());
      expect(sizes, hasLength(1));
      expect(sizes.single.height, lessThan(100));
    },
  );

  testWidgets('C and D: the format sheet removes a box, deletes a format', (
    tester,
  ) async {
    final (id, b500, b1000) = (await tester.runAsync(seed))!;
    await launch(tester);
    // 3 boxes of 30 from 01/12, 1 a day: 90 days → 28/02.
    expect(find.text('Mon stock · jusqu’au 28/02'), findsOneWidget);
    expect(find.text('aucune boîte'), findsOneWidget);

    await tester.tap(find.byKey(ValueKey('format${b500.id}')));
    await tester.pumpAndSettle();
    expect(
      find.text(
        '1 boîte entamée et 2 boîtes pleines · '
        'utilisé par 1 prise de médicaments',
      ),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const Key('formatRemove')));
    await tester.pumpAndSettle();
    expect(
      find.text('Stock jusqu’au 28/02 → 29/01', findRichText: true),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const Key('removeBoxes')));
    await tester.pumpAndSettle();
    expect(find.text('1 boîte retirée du stock'), findsOneWidget);
    var boxes = (await tester.runAsync(() => db.boxesOf(id)))!;
    expect(boxes.first.reserve, '30');

    // The used format leads to the switch; the unused one is deleted.
    await tester.tap(find.byKey(const Key('formatDelete')));
    await tester.pumpAndSettle();
    expect(find.text('Passer au 1000\u00a0mg'), findsWidgets);
    await tester.tap(find.widgetWithText(OutlinedButton, 'Annuler'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ValueKey('format${b1000.id}')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('formatDelete')));
    await tester.pumpAndSettle();
    expect(
      find.text('Supprimer le format 1000\u00a0mg\u00a0?'),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const Key('confirmDeleteFormat')));
    await tester.pumpAndSettle();
    expect(find.text('Format 1000\u00a0mg supprimé'), findsOneWidget);
    boxes = (await tester.runAsync(() => db.boxesOf(id)))!;
    expect(boxes, hasLength(1));
    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();
    boxes = (await tester.runAsync(() => db.boxesOf(id)))!;
    expect(boxes, hasLength(2));
  });
}
