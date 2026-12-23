import 'package:drift/drift.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neovie/data/database.dart';

import 'drift/generated/schema.dart';

// Schemas exported with `dart run drift_dev schema dump` from the commits of
// the installed APKs (v15: APK 11, v16: APK 13 and 14) into drift_schemas/neovie/.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late SchemaVerifier verifier;

  setUpAll(() => verifier = SchemaVerifier(GeneratedHelper()));

  for (final from in [14, 15, 16, 17]) {
    test('the migration from v$from builds the current schema', () async {
      final db = AppDatabase(await verifier.startAt(from));
      addTearDown(db.close);
      await verifier.migrateAndValidate(db, AppDatabase.currentSchemaVersion);
    });
  }

  test('the current schema matches its last export', () async {
    final db = AppDatabase(
      await verifier.startAt(AppDatabase.currentSchemaVersion),
    );
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, AppDatabase.currentSchemaVersion);
  });

  test('v16 to v17 keeps the intakes and their history', () async {
    final schema = await verifier.schemaAt(16);
    schema.rawDatabase.execute('''
      INSERT INTO drugs (id, name) VALUES (1, 'Exemplium');
      INSERT INTO intakes (id, label, minutes, created_at)
        VALUES (1, 'Matin', 480, 1764576000);
      INSERT INTO history (intake_id, drug_id, scheduled_at, dose, status,
          recorded_at)
        VALUES (1, 1, 1765699200, '1', 'taken', 1765699200);
    ''');
    final db = AppDatabase(schema.newConnection());
    addTearDown(db.close);

    final intake = (await db.select(db.intakes).get()).single;
    expect((intake.minutes, intake.formerTimes), (480, null));
    expect((await db.select(db.history).get()).single.intakeId, 1);
  });

  test('v17 to v18 keeps the calendar days', () async {
    // Midnights in Paris: the same days on a phone now in Montreal.
    int midnight(String day) =>
        DateTime.parse(day).millisecondsSinceEpoch ~/ 1000;
    final schema = await verifier.schemaAt(17);
    schema.rawDatabase.execute('''
      INSERT INTO drugs (id, name) VALUES (1, 'Exemplium');
      INSERT INTO drug_boxes (id, drug_id, size, opened_on)
        VALUES (1, 1, 30, ${midnight('2026-07-14T00:00+02:00')}), (2, 1, 60, NULL);
      INSERT INTO intakes (id, label, minutes, created_at)
        VALUES (1, 'Matin', 480, 1764576000);
      INSERT INTO intake_drugs (intake_id, drug_id, dose, every_days, start_on,
          end_on)
        VALUES (1, 1, '1', 2, ${midnight('2026-12-20T00:00+01:00')}, ${midnight('2026-03-29T00:00+01:00')});
      INSERT INTO dose_steps (intake_id, drug_id, start_on, dose)
        VALUES (1, 1, ${midnight('2026-10-25T00:00+02:00')}, '2');
      INSERT INTO pharmacy_orders (drug_id, box_id, count, ordered_on)
        VALUES (1, 1, 1, ${midnight('2026-12-01T00:00+01:00')});
    ''');
    final db = AppDatabase(schema.newConnection());
    addTearDown(db.close);

    final boxes = await db.select(db.drugBoxes).get();
    expect(boxes.map((b) => b.openedOn), [DateTime(2026, 7, 14), null]);
    final line = (await db.select(db.intakeDrugs).get()).single;
    expect(line.startOn, DateTime(2026, 12, 20));
    expect(line.endOn, DateTime(2026, 3, 29));
    final step = (await db.select(db.doseSteps).get()).single;
    expect(step.startOn, DateTime(2026, 10, 25));
    final order = (await db.select(db.pharmacyOrders).get()).single;
    expect(order.orderedOn, DateTime(2026, 12, 1));
    final stored = await db
        .customSelect('SELECT start_on AS d FROM intake_drugs')
        .getSingle();
    expect(
      stored.read<int>('d'),
      DateTime.utc(2026, 12, 20).millisecondsSinceEpoch ~/ 1000,
    );
  });
}
