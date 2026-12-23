import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neovie/data/database.dart';
import 'package:neovie/domain/parameters.dart';

import 'schema_v8.dart';

/// Turns a fresh database into the v6 schema: drug strength and box on the drug.
Future<void> toV6(AppDatabase db) async {
  for (final sql in [
    ...toV8,
    'DROP TABLE intake_boxes',
    'DROP TABLE drug_boxes',
    'ALTER TABLE history DROP COLUMN detail',
    'ALTER TABLE drugs ADD COLUMN strength TEXT NULL',
    'ALTER TABLE drugs ADD COLUMN box_size INTEGER NULL',
    'ALTER TABLE drugs ADD COLUMN box_opened_on INTEGER NULL',
  ]) {
    await db.customStatement(sql);
  }
}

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

  test('a lab panel saves every value at the same date', () async {
    final at = DateTime(2026, 12, 8, 7, 30);
    await db.addLabPanel(at, {
      'creatinine': 120,
      'egfr': 58,
    }, note: 'Bilan J+90');
    final creat = await db.watchMeasurements('creatinine').first;
    expect(creat.single.value, 120);
    expect(creat.single.measuredAt, at);
    expect(creat.single.note, 'Bilan J+90');
    expect((await db.watchMeasurements('egfr').first).single.value, 58);
  });

  test('history newest first', () async {
    await db.addLabPanel(DateTime(2026, 12, 1), {'creatinine': 130});
    await db.addLabPanel(DateTime(2026, 12, 8), {'creatinine': 120});
    await db.addLabPanel(DateTime(2026, 12, 5), {'creatinine': 125});
    expect(
      (await db.watchMeasurements('creatinine').first).map((m) => m.value),
      [120, 125, 130],
    );
  });

  test('a measurement can be edited and deleted', () async {
    await db.addLabPanel(DateTime(2026, 12, 8), {'weight': 70});
    final m = (await db.watchMeasurements('weight').first).single;
    await db.updateMeasurement(m.copyWith(value: 71.5));
    expect((await db.watchMeasurements('weight').first).single.value, 71.5);
    await db.deleteMeasurement(m.id);
    expect(await db.watchMeasurements('weight').first, isEmpty);
  });

  test('unit preferences and missed-dose protocol are saved', () async {
    expect(await db.watchUnitPreferences().first, isEmpty);
    await db.setUnitPreference('creatinine', 'mg/dL');
    await db.setGlobalReminderLevel(ReminderLevel.alarm);
    expect(await db.watchUnitPreferences().first, {'creatinine': 'mg/dL'});

    expect(await db.missedDoseProtocol(), '');
    await db.setMissedDoseProtocol('  Moins de 6 h : prendre la dose.  ');
    expect(await db.missedDoseProtocol(), 'Moins de 6 h : prendre la dose.');
  });

  test('older schemas get the new tables and keep their data', () async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    final dir = await Directory.systemTemp.createTemp('neovie_migration');
    addTearDown(() => dir.delete(recursive: true));
    for (final (version, drop) in [
      (1, ['measurements', 'custom_parameters', 'appointments']),
      (2, ['custom_parameters', 'appointments']),
      (3, ['appointments']),
    ]) {
      final file = File('${dir.path}/v$version.sqlite');
      final old = AppDatabase(NativeDatabase(file));
      await old.setGlobalReminderLevel(ReminderLevel.simple);
      await toV6(old);
      for (final t in drop) {
        await old.customStatement('DROP TABLE $t');
      }
      await old.customStatement('ALTER TABLE drugs DROP COLUMN box_size');
      await old.customStatement('ALTER TABLE drugs DROP COLUMN box_opened_on');
      await old.customStatement('PRAGMA user_version = $version');
      await old.close();

      final db = AppDatabase(NativeDatabase(file));
      expect(await db.watchGlobalReminderLevel().first, ReminderLevel.simple);
      await db.addLabPanel(DateTime(2026, 12, 8), {'egfr': 55});
      expect((await db.watchMeasurements('egfr').first).single.value, 55);
      await db.addCustomParameter(
        name: 'Vitamine D',
        unit: 'ng/mL',
        kind: ParameterKind.lab,
      );
      expect((await db.tracking()).keys.last, 'custom.1');
      expect(await db.watchAppointments().first, isEmpty);
      await db.close();
    }
  });

  test('v11 → v12: archived drugs start out of the « Arrêtés » list', () async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    final dir = await Directory.systemTemp.createTemp('neovie_migration');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/v11.sqlite');
    final old = AppDatabase(NativeDatabase(file));
    final kept = await old.addDrug(DrugsCompanion.insert(name: 'Prograf'));
    final archived = await old.addDrug(DrugsCompanion.insert(name: 'Bactrim'));
    await old.archiveDrug(archived);
    for (final sql in toV12) {
      await old.customStatement(sql);
    }
    await old.customStatement('ALTER TABLE drugs DROP COLUMN cleared');
    await old.customStatement('PRAGMA user_version = 11');
    await old.close();

    final db = AppDatabase(NativeDatabase(file));
    expect(await db.watchStoppedDrugs().first, isEmpty);
    expect((await db.watchDrugs().first).map((d) => d.id), [kept]);
    expect((await db.drug(archived))!.active, isFalse);
    await db.close();
  });

  test('a schema v4 database gets the before-intake column', () async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    final dir = await Directory.systemTemp.createTemp('neovie_migration');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/v4.sqlite');
    final old = AppDatabase(NativeDatabase(file));
    await toV6(old);
    await old.customStatement(
      'ALTER TABLE appointments DROP COLUMN before_intake',
    );
    await old.customStatement('ALTER TABLE drugs DROP COLUMN box_size');
    await old.customStatement('ALTER TABLE drugs DROP COLUMN box_opened_on');
    await old.customStatement(
      "INSERT INTO appointments (kind, at, reminders, results_handled) "
      "VALUES ('bloodTest', 0, '60', 0)",
    );
    await old.customStatement('PRAGMA user_version = 4');
    await old.close();

    final db = AppDatabase(NativeDatabase(file));
    addTearDown(db.close);
    final a = (await db.watchAppointments().first).single;
    expect(a.beforeIntake, isFalse);
  });

  test('v6 → v7: each drug gets one box, doses become breakdowns', () async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    final dir = await Directory.systemTemp.createTemp('neovie_migration');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/v6.sqlite');
    final old = AppDatabase(NativeDatabase(file));
    await toV6(old);
    for (final sql in [
      "INSERT INTO drugs (id, name, strength, box_size, box_opened_on, active) "
          "VALUES (1, 'Prograf', '1 mg', 60, 1764547200, 1)",
      "INSERT INTO drugs (id, name, strength, active) "
          "VALUES (2, 'Vitamine D', NULL, 1)",
      "INSERT INTO intakes (id, label, minutes, weekdays, active) "
          "VALUES (1, 'Matin', 480, 127, 1)",
      "INSERT INTO intake_drugs (id, intake_id, drug_id, dose) "
          "VALUES (1, 1, 1, '8 mg'), (2, 1, 2, 'selon bilan')",
      "INSERT INTO history (intake_id, drug_id, scheduled_at, dose, status, "
          "recorded_at) VALUES (1, 1, 1764576000, '8 mg', 'taken', 1764576000)",
    ]) {
      await old.customStatement(sql);
    }
    await old.customStatement('PRAGMA user_version = 6');
    await old.close();

    final db = AppDatabase(NativeDatabase(file));
    addTearDown(db.close);
    final boxes = await db.boxesOf(1);
    expect(boxes.single.strength, '1 mg');
    expect(boxes.single.size, 60);
    expect(boxes.single.openedOn, isNotNull);
    expect((await db.boxesOf(2)).single.strength, isNull);
    final lines = (await db.activeIntakes()).single.lines;
    expect(lines.first.parts.single.units, 8);
    expect(lines.last.parts, isEmpty);
    final past = await db.select(db.history).get();
    expect((past.single.dose, past.single.detail), ('8 mg', null));
    final drug = await db.drug(1);
    expect(drug!.name, 'Prograf');
  });

  test('tracked list: organs, edits, free entries', () async {
    var t = await db.tracking();
    expect(t.organs, Organ.initial);
    expect(t.keys, defaultTrackedKeys(Organ.initial));
    expect(t.tracked, hasLength(6));

    await db.addTracked('tacrolimus');
    await db.removeTracked('weight');
    await db.removeTracked('creatinine');
    t = await db.tracking();
    expect(t.tracked.map((p) => p.key), contains('creatinine'));
    expect(t.keys, contains('tacrolimus'));
    expect(t.keys, isNot(contains('weight')));
    expect(t.addable.map((p) => p.key), contains('weight'));

    final key = await db.addCustomParameter(
      name: ' Vitamine D ',
      unit: 'ng/mL',
      kind: ParameterKind.lab,
    );
    t = await db.tracking();
    expect(t.keys.last, key);
    expect(t.byKey(key)!.label, 'Vitamine D');

    await db.setOrgans({Organ.liver});
    t = await db.tracking();
    expect(t.organs, {Organ.liver});
    expect(t.critical, ['alt', 'ast', 'bilirubin']);
    expect(t.keys, contains('tacrolimus'));
    expect(t.keys, contains(key));
    expect(t.tracked.map((p) => p.key), isNot(contains('egfr')));
  });

  test('a profile from before the organs keeps its template list', () async {
    Future<void> template(String name) => db
        .into(db.settings)
        .insertOnConflictUpdate(
          SettingsCompanion.insert(key: 'tracking_template', value: name),
        );
    await template('kidneyAdvanced');
    var t = await db.tracking();
    expect(t.organs, {Organ.kidney});
    expect(t.keys, containsAll(['tacrolimus', 'urineOutput', 'weight']));

    await template('custom');
    await db
        .into(db.settings)
        .insertOnConflictUpdate(
          SettingsCompanion.insert(
            key: 'tracked_parameters',
            value: 'weight,custom.9',
          ),
        );
    t = await db.tracking();
    expect(t.keys, ['weight', 'custom.9']);

    await db.addTracked('crp');
    t = await db.tracking();
    expect(t.keys, ['weight', 'custom.9', 'crp']);
    final legacy = await (db.select(
      db.settings,
    )..where((r) => r.key.equals('tracking_template'))).get();
    expect(legacy, isEmpty);
  });

  test('a lab panel stores second values', () async {
    await db.addLabPanel(
      DateTime(2026, 12, 8),
      {'custom.1': 3},
      second: {'custom.1': 4},
    );
    final m = (await db.watchMeasurements('custom.1').first).single;
    expect((m.value, m.value2), (3, 4));
  });
}
