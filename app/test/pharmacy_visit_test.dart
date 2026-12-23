import 'dart:io';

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
import 'package:neovie/domain/renewal.dart';
import 'package:neovie/reminders/providers.dart';
import 'package:neovie/reminders/service.dart';

import 'bdpm.dart';
import 'schema_v8.dart';

/// Last visit, minimum delay between two visits, orders.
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

  /// Drug A ends 25/12 (30 from 26/11), drug B ends 08/01 (30 from 10/12),
  /// 1 a day each.
  Future<(List<Drug>, List<DrugBox>, List<IntakeWithDrugs>)> seed() async {
    for (final (name, opened) in [
      ('Alphadine', DateTime(2026, 11, 26)),
      ('Betacil', DateTime(2026, 12, 10)),
    ]) {
      final id = await db.saveDrug(DrugsCompanion.insert(name: name), [
        DrugBoxesCompanion.insert(drugId: 0, strength: const Value('5 mg')),
      ]);
      final [b] = await db.boxesOf(id);
      await db.setBoxStock(b.id, size: 30, count: 1, openedOn: opened);
      await db.saveIntake(IntakesCompanion.insert(label: name, minutes: 480), [
        (drugId: id, dose: '5 mg', parts: null),
      ], now: DateTime(2026, 11, 1));
    }
    return (
      await db.watchDrugs().first,
      await db.select(db.drugBoxes).get(),
      await db.activeIntakes(),
    );
  }

  test('settings JSON round trip, no row means not asked yet', () {
    final s = PharmacyVisitSettings(
      lastVisit: DateTime(2026, 12, 2),
      minDelayDays: 24,
      asked: true,
    );
    expect(PharmacyVisitSettings.decode(s.encode()), s);
    expect(PharmacyVisitSettings.decode(null).asked, isFalse);
    expect(PharmacyVisitSettings.decode('{').asked, isFalse);
    expect(s.earliestNext, DateTime(2026, 12, 26));
  });

  test('the minimum delay pushes the visit and the next one', () async {
    final (drugs, boxes, intakes) = await seed();
    final today = DateTime(2026, 12, 15);
    // Without a last visit: A on 18/12 (7 days before 25/12), B with it.
    var visits = pharmacyVisits(drugs, boxes, intakes, 7, 30, today: today);
    expect(visits.first.on, DateTime(2026, 12, 18));
    expect(visits.first.items, hasLength(2));
    // Last visit 02/12, 21 days: not before 23/12.
    visits = pharmacyVisits(
      drugs,
      boxes,
      intakes,
      7,
      14,
      today: today,
      lastVisit: DateTime(2026, 12, 2),
      minDelayDays: 21,
    );
    expect(visits.first.on, DateTime(2026, 12, 23));
    // Rhythm 14 days but minimum 21: B (renewal 01/01) is taken now.
    expect(visits.first.items, hasLength(2));
    // A box on order is not renewed again.
    visits = pharmacyVisits(
      drugs,
      boxes,
      intakes,
      7,
      30,
      today: today,
      ordered: {boxes.first.id},
    );
    expect(visits.single.items.single.drug.name, 'Betacil');
  });

  test('an order picked up goes in reserve', () async {
    final (_, boxes, _) = await seed();
    final id = await db.addOrder(
      boxes.first.id,
      count: 2,
      orderedOn: DateTime(2026, 12, 15, 10),
    );
    final [order] = await db.watchOrders().first;
    expect((order.count, order.orderedOn), (2, DateTime(2026, 12, 15)));
    await db.pickUpOrder(id);
    expect(await db.watchOrders().first, isEmpty);
    expect((await db.boxesOf(boxes.first.drugId)).single.reserve, '30,30');
  });

  test('v15 → v16: new tables, last visit asked when there is stock', () async {
    final dir = Directory.systemTemp.createTempSync('neovie-v16');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/db.sqlite');
    final old = AppDatabase(NativeDatabase(file));
    final id = await old.saveDrug(DrugsCompanion.insert(name: 'Alphadine'), [
      DrugBoxesCompanion.insert(drugId: 0, strength: const Value('5 mg')),
    ]);
    final [b] = await old.boxesOf(id);
    await old.setBoxStock(
      b.id,
      size: 30,
      count: 1,
      openedOn: DateTime(2026, 12, 1),
    );
    await old.addOrder(b.id, count: 1, orderedOn: DateTime(2026, 12, 2));
    // Back to v15: the new tables did not exist.
    for (final sql in [
      ...toV16,
      'DROP TABLE pharmacy_orders',
      'DROP TABLE scanned_codes',
    ]) {
      await old.customStatement(sql);
    }
    await old.customStatement('PRAGMA user_version = 15');
    await old.close();

    final migrated = AppDatabase(NativeDatabase(file));
    addTearDown(migrated.close);
    expect(await migrated.watchOrders().first, isEmpty);
    expect((await migrated.pharmacyVisit()).asked, isFalse);
    expect((await migrated.boxesOf(id)).single.openedOn, DateTime(2026, 12, 1));
    final broken = await migrated
        .customSelect('PRAGMA foreign_key_check')
        .get();
    expect(broken, isEmpty);
  });

  testWidgets('first launch question, then the settings', (tester) async {
    await tester.runAsync(() async {
      await seed();
      await db.setOnboardingDone();
      await db.setTextScaleAsked();
    });
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          remindersProvider.overrideWithValue(NoopReminders()),
          drugCatalogProvider.overrideWithValue(bdpm),
          clockProvider.overrideWithValue(() => DateTime(2026, 12, 15, 9)),
        ],
        child: const NeovieApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('lastVisitAsk')), findsOneWidget);
    await tester.tap(find.byKey(const Key('lastVisit2to3')));
    await tester.pumpAndSettle();
    final visit = (await tester.runAsync(db.pharmacyVisit))!;
    expect((visit.asked, visit.lastVisit), (true, DateTime(2026, 11, 28)));
  });
}
