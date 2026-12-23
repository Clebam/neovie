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
import 'package:neovie/ui/switch_format_screen.dart';

import 'bdpm.dart';

/// Deleting a strength an intake uses switches to another one.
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

  /// 500 mg (3 boxes of 30) and 1000 mg (one box of 50 opened 01/12),
  /// [dose] at 08:00 and 20:00 from the 1000 mg box.
  Future<(int, DrugBox, DrugBox)> seed(String dose) async {
    final id = await db.saveDrug(
      DrugsCompanion.insert(name: 'Alphadine', form: const Value('comprimé')),
      [
        DrugBoxesCompanion.insert(drugId: 0, strength: const Value('500 mg')),
        DrugBoxesCompanion.insert(drugId: 0, strength: const Value('1000 mg')),
      ],
    );
    final [b500, b1000] = await db.boxesOf(id);
    await db.setBoxStock(
      b500.id,
      size: 30,
      count: 3,
      openedOn: DateTime(2026, 12, 1),
    );
    await db.setBoxStock(
      b1000.id,
      size: 50,
      count: 1,
      openedOn: DateTime(2026, 12, 1),
    );
    for (final (label, minutes) in [('Matin', 480), ('Soir', 1200)]) {
      await db.saveIntake(
        IntakesCompanion.insert(label: label, minutes: minutes),
        [
          (drugId: id, dose: dose, parts: {b1000.id: 1.0}),
        ],
        now: DateTime(2026, 11, 1),
      );
    }
    final [x, y] = await db.boxesOf(id);
    return (id, x, y);
  }

  Future<void> launch(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 2000);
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

  Future<void> deleteFormat(WidgetTester tester, DrugBox box) async {
    await tester.tap(find.byKey(ValueKey('format${box.id}')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('formatDelete')));
    await tester.pumpAndSettle();
  }

  test('stock end with a switch on a later day', () {
    final today = DateTime(2026, 12, 7);
    // 60 units, 1 a day until 10/12 (3 days), 3 a day then: 3 + 19 days.
    expect(
      stockEndWithSwitch(60, today, DateTime(2026, 12, 10), 1, 3),
      DateTime(2026, 12, 28),
    );
    expect(
      stockEndWithSwitch(2, today, DateTime(2026, 12, 10), 1, 3),
      DateTime(2026, 12, 8),
    );
  });

  testWidgets('finish the 1000 mg first, then 2 × 500 mg', (tester) async {
    final (id, b500, b1000) = (await tester.runAsync(() => seed('1 g')))!;
    await launch(tester);
    await deleteFormat(tester, b1000);
    expect(find.text('Passer au 500\u00a0mg'), findsWidgets);
    expect(
      find.text(
        '08:00 · 1 × 1000\u00a0mg → 2 × 500\u00a0mg',
        findRichText: true,
      ),
      findsOneWidget,
    );
    // 50 units from 01/12, 2 a day: last day 25/12, switch on 26/12.
    expect(find.text('passage au 500\u00a0mg le 26/12'), findsOneWidget);
    await tester.tap(find.byKey(const Key('switchFormat')));
    await tester.pumpAndSettle();
    expect(
      find.text('À partir du 26/12\u00a0: 2 × 500\u00a0mg'),
      findsOneWidget,
    );
    expect(
      find.text(
        '1000\u00a0mg jusqu’au 25/12, puis 2 × 500\u00a0mg à chaque prise de médicaments',
      ),
      findsOneWidget,
    );
    final boxes = (await tester.runAsync(() => db.boxesOf(id)))!;
    expect(boxes, hasLength(2));
    final intakes = (await tester.runAsync(db.activeIntakes))!;
    for (final i in intakes) {
      final line = i.lines.single;
      expect(line.line.addedAt, DateTime(2026, 12, 26));
      expect(
        [for (final p in line.parts) (p.box.id, p.units)],
        [(b500.id, 2.0)],
      );
      expect(i.closed.single.line.removedAt, DateTime(2026, 12, 26));
    }
  });

  testWidgets('switch today: the 1000 mg leaves the stock', (tester) async {
    final (id, b500, b1000) = (await tester.runAsync(() => seed('1 g')))!;
    await launch(tester);
    await deleteFormat(tester, b1000);
    await tester.tap(find.byKey(const Key('switchToday')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('switchFormat')));
    await tester.pumpAndSettle();
    expect(find.text('Passé au 500\u00a0mg'), findsOneWidget);
    final boxes = (await tester.runAsync(() => db.boxesOf(id)))!;
    expect(boxes.single.id, b500.id);
  });

  testWidgets('no breakdown possible: the user enters the dose', (
    tester,
  ) async {
    final (_, b500, b1000) = (await tester.runAsync(() => seed('1')))!;
    await launch(tester);
    await deleteFormat(tester, b1000);
    expect(find.text('Pas de répartition possible'), findsOneWidget);
    expect(find.text('À vérifier sur votre ordonnance.'), findsOneWidget);
    expect(
      tester
          .widget<FilledButton>(find.byKey(const Key('switchFormat')))
          .onPressed,
      isNull,
    );
    await tester.tap(find.byKey(const ValueKey('manual2')));
    await tester.pumpAndSettle();
    expect(
      find.text(
        '08:00 · 1 × 1000\u00a0mg → 2 × 500\u00a0mg',
        findRichText: true,
      ),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const Key('switchToday')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('switchFormat')));
    await tester.pumpAndSettle();
    final intakes = (await tester.runAsync(db.activeIntakes))!;
    expect(intakes.first.lines.single.line.dose, '2');
    expect(b500.id, isPositive);
  });
}
