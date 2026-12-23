import 'dart:io';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neovie/data/database.dart';
import 'package:neovie/data/database_key.dart';
import 'package:neovie/domain/appointments.dart';
import 'package:neovie/domain/rhythm.dart';

import 'schema_v8.dart';

/// A fresh database turned into the v8 schema: no rhythm, tapering or as-needed.
Future<void> _toV8(AppDatabase db) async {
  for (final sql in toV8) {
    await db.customStatement(sql);
  }
}

/// A fresh database turned into the v6 schema: strength and box on the drug.
Future<void> _toV6(AppDatabase db) async {
  await _toV8(db);
  for (final sql in [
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

/// Drug, intake, line and one history row, in the pre-v6 columns.
const _oldData = [
  "INSERT INTO drugs (id, name, strength, active) "
      "VALUES (1, 'Prograf', '1 mg', 1), (2, 'Vitamine D', NULL, 1)",
  "INSERT INTO intakes (id, label, minutes, weekdays, active) "
      "VALUES (1, 'Matin', 480, 127, 1)",
  "INSERT INTO intake_drugs (id, intake_id, drug_id, dose) "
      "VALUES (1, 1, 1, '8 mg'), (2, 1, 2, '1 ampoule')",
  "INSERT INTO history (intake_id, drug_id, scheduled_at, dose, status, "
      "recorded_at) VALUES (1, 1, 1764576000, '8 mg', 'taken', 1764576000)",
  "INSERT INTO settings (key, value) VALUES ('reminder_level', 'alarm')",
];

void main() {
  late Directory dir;

  setUp(() async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    dir = await Directory.systemTemp.createTemp('neovie_protocol_data');
  });
  tearDown(() => dir.delete(recursive: true));

  Future<AppDatabase> upgraded(
    String name,
    int version,
    Future<void> Function(AppDatabase old) shape,
  ) async {
    final file = File('${dir.path}/$name.sqlite');
    final old = AppDatabase(NativeDatabase(file));
    await shape(old);
    await old.customStatement('DROP INDEX IF EXISTS history_scheduled_at');
    final columns = await old
        .customSelect("SELECT name FROM pragma_table_info('intakes')")
        .get();
    if (columns.any((c) => c.data['name'] == 'former_times')) {
      await old.customStatement('ALTER TABLE intakes DROP COLUMN former_times');
    }
    await old.customStatement('PRAGMA user_version = $version');
    await old.close();
    final db = AppDatabase(NativeDatabase(file));
    addTearDown(db.close);
    await db.customSelect('SELECT 1').get();
    return db;
  }

  Future<void> expectSound(AppDatabase db) async {
    expect(await db.customSelect('PRAGMA foreign_key_check').get(), isEmpty);
    final version = await db.customSelect('PRAGMA user_version').getSingle();
    expect(version.data.values.single, db.schemaVersion);
  }

  Future<void> expectOldData(AppDatabase db) async {
    final boxes = await db.boxesOf(1);
    expect((boxes.single.strength, boxes.single.reserve), ('1 mg', null));
    final lines = (await db.activeIntakes()).single.lines;
    expect(lines.first.parts.single.units, 8);
    expect(lines.last.parts, isEmpty);
    final h = await db.select(db.history).getSingle();
    expect((h.dose, h.status, h.detail), ('8 mg', IntakeStatus.taken, null));
    expect(await db.watchGlobalReminderLevel().first, ReminderLevel.alarm);
  }

  test('G1 v5 alone: boxes and breakdowns, before-intake kept', () async {
    final db = await upgraded('v5', 5, (old) async {
      await _toV6(old);
      await old.customStatement('ALTER TABLE drugs DROP COLUMN box_size');
      await old.customStatement('ALTER TABLE drugs DROP COLUMN box_opened_on');
      for (final sql in _oldData) {
        await old.customStatement(sql);
      }
      await old.customStatement(
        "INSERT INTO appointments (kind, at, reminders, before_intake, "
        "results_handled) VALUES ('bloodTest', 1764576000, '60', 1, 0)",
      );
    });
    await expectSound(db);
    await expectOldData(db);
    final a = (await db.watchAppointments().first).single;
    expect(a.kind, AppointmentKind.bloodTest);
    expect(a.beforeIntake, isTrue);
    final box = (await db.boxesOf(1)).single;
    expect((box.size, box.openedOn), (null, null));
  });

  test('G1 v7 → v8: the reserve column is added, data kept', () async {
    final db = await upgraded('v7', 7, (old) async {
      final drug = await old.addDrug(
        DrugsCompanion.insert(name: 'Prograf'),
        strength: '1 mg',
      );
      final id = await old.saveIntake(
        IntakesCompanion.insert(label: 'Matin', minutes: 480),
        [(drugId: drug, dose: '8 mg', parts: null)],
        now: DateTime(2026, 12, 1),
      );
      await old.markIntake(
        id,
        DateTime(2026, 12, 1, 8),
        IntakeStatus.taken,
        takenAt: DateTime(2026, 12, 1, 8),
      );
      await old.customStatement('ALTER TABLE drug_boxes DROP COLUMN reserve');
      await _toV8(old);
    });
    await expectSound(db);
    final box = (await db.boxesOf(1)).single;
    expect((box.strength, box.reserve), ('1 mg', null));
    expect(
      (await db.activeIntakes()).single.lines.single.parts.single.units,
      8,
    );
    expect((await db.select(db.history).getSingle()).detail, isNotNull);
    await db.addBoxes(box.id, count: 2, size: 30);
    expect((await db.boxesOf(1)).single.reserve, '30,30');
  });

  test('G1 v8 → v9: rhythms, plans and as-needed doses, data kept', () async {
    final db = await upgraded('v8', 8, (old) async {
      final drug = await old.addDrug(
        DrugsCompanion.insert(name: 'Prograf'),
        strength: '1 mg',
      );
      await old.saveIntake(
        IntakesCompanion.insert(label: 'Matin', minutes: 480),
        [(drugId: drug, dose: '8 mg', parts: null)],
        now: DateTime(2026, 12, 1),
      );
      await _toV8(old);
    });
    await expectSound(db);
    final p = (await db.activeIntakes()).single;
    expect(Rhythm.of(p.lines.single.line).isDaily, isTrue);
    expect(p.steps, isEmpty);
    expect((await db.drug(1))!.asNeeded, isFalse);
    await db.logAsNeededDose(
      drugId: 1,
      dose: '1',
      takenAt: DateTime(2026, 12, 9),
    );
    expect(await db.watchAsNeededDoses().first, hasLength(1));
  });

  test('G1 v14 → v15: dated lines, a filled database kept whole', () async {
    final db = await upgraded('v14', 14, (old) async {
      final a = await old.addDrug(
        DrugsCompanion.insert(name: 'Exemplium', form: const Value('gélule')),
        strength: '5 mg',
      );
      final one = (await old.boxesOf(a)).single;
      await old.saveDrug(DrugsCompanion(id: Value(a)), [
        DrugBoxesCompanion(id: Value(one.id), size: const Value(50)),
        DrugBoxesCompanion.insert(drugId: a, strength: const Value('1 mg')),
      ]);
      final b = await old.addDrug(
        DrugsCompanion.insert(name: 'Vitaminex'),
        strength: '500 mg',
      );
      final morning = await old.saveIntake(
        IntakesCompanion.insert(label: 'Matin', minutes: 480),
        [
          (drugId: a, dose: '8 mg', parts: null),
          (drugId: b, dose: '1,5 g', parts: null),
        ],
        now: DateTime(2026, 12, 1),
        steps: {
          a: [(startOn: DateTime(2026, 12, 20), dose: '4 mg')],
        },
      );
      await old.saveIntake(
        IntakesCompanion.insert(label: 'Soir', minutes: 1200),
        [(drugId: a, dose: '4 mg', parts: null)],
        now: DateTime(2026, 12, 1),
      );
      await old.markIntake(
        morning,
        DateTime(2026, 12, 14, 8),
        IntakeStatus.taken,
        takenAt: DateTime(2026, 12, 14, 8, 10),
      );
      await old.addAppointment(
        AppointmentsCompanion.insert(
          kind: AppointmentKind.bloodTest,
          at: DateTime(2026, 12, 22, 8),
          reminders: '60',
        ),
      );
      // v14 table: one line per drug and intake.
      final sql =
          (await old
                  .customSelect(
                    "SELECT sql FROM sqlite_master WHERE name = 'intake_drugs'",
                  )
                  .getSingle())
              .read<String>('sql');
      final v14 = sql
          .replaceFirst(', "removed_at" INTEGER NULL', '')
          .replaceFirst(RegExp(r'\)$'), ', UNIQUE ("intake_id", "drug_id"))')
          .replaceFirst('"intake_drugs"', '"intake_drugs_v14"');
      expect(v14, isNot(contains('removed_at')));
      await old.customStatement('PRAGMA foreign_keys = OFF');
      await old.customStatement(v14);
      await old.customStatement(
        'INSERT INTO intake_drugs_v14 SELECT id, intake_id, drug_id, dose, '
        'weekdays, every_days, every_months, day_parity, start_on, end_on, '
        'added_at FROM intake_drugs',
      );
      await old.customStatement('DROP TABLE intake_drugs');
      await old.customStatement(
        'ALTER TABLE intake_drugs_v14 RENAME TO intake_drugs',
      );
    });
    await expectSound(db);
    final intakes = await db.activeIntakes();
    expect(intakes.map((i) => i.intake.label), ['Matin', 'Soir']);
    final morning = intakes.first;
    expect(morning.lines.map((l) => l.line.dose), ['8 mg', '1,5 g']);
    expect(morning.lines.first.parts.map((p) => p.units), [1, 3]);
    expect(morning.steps.keys, [1]);
    expect(morning.closed, isEmpty);
    expect(await db.select(db.history).get(), hasLength(2));
    expect(await db.watchAppointments().first, hasLength(1));
    expect((await db.boxesOf(1)).first.size, 50);
    // A second line for the same drug is now possible.
    await db.setDrugIntakes(1, {
      morning.intake.id: (dose: '9 mg', rhythm: Rhythm.daily),
      intakes.last.intake.id: (dose: '4 mg', rhythm: Rhythm.daily),
    }, now: DateTime(2026, 12, 16, 9));
    final after = (await db.intake(morning.intake.id))!;
    expect(after.lines.first.line.dose, '9 mg');
    expect(after.closed.single.line.dose, '8 mg');
    expect(await db.customSelect('PRAGMA foreign_key_check').get(), isEmpty);
  });

  test('G1 v13 → v14: odd / even days, the other rhythms kept', () async {
    final db = await upgraded('v13', 13, (old) async {
      final drug = await old.addDrug(
        DrugsCompanion.insert(name: 'Exemplium'),
        strength: '1 mg',
      );
      await old.saveIntake(
        IntakesCompanion.insert(label: 'Matin', minutes: 480),
        [(drugId: drug, dose: '1 mg', parts: null)],
        now: DateTime(2026, 12, 1),
      );
      for (final sql in toV13) {
        await old.customStatement(sql);
      }
    });
    await expectSound(db);
    final line = (await db.activeIntakes()).single.lines.single.line;
    expect(Rhythm.of(line).isDaily, isTrue);
    expect(line.dayParity, isNull);
  });

  test('G1 v12 → v13: rhythms move to the lines, non-daily intakes merge', () async {
    final db = await upgraded('v12', 12, (old) async {
      for (final sql in toV12) {
        await old.customStatement(sql);
      }
      for (final sql in [
        "INSERT INTO drugs (id, name, active, cleared, as_needed) VALUES "
            "(1, 'Exemplium', 1, 0, 0), (2, 'Vitaminex', 1, 0, 0), "
            "(3, 'Antibio', 1, 0, 0)",
        "INSERT INTO intakes (id, label, minutes, weekdays, every_days, "
            "start_on, end_on, created_at, active) VALUES "
            "(1, 'Matin', 480, 127, NULL, NULL, NULL, 1764576000, 1), "
            "(2, 'Matin', 480, 127, 2, 1764576000, NULL, 1764662400, 1), "
            "(3, 'Midi', 720, 5, NULL, NULL, NULL, 1764576000, 1), "
            "(4, 'Matin', 480, 127, NULL, NULL, 1765000000, 1764576000, 1)",
        "INSERT INTO intake_drugs (id, intake_id, drug_id, dose) VALUES "
            "(1, 1, 1, '12 mg'), (2, 2, 2, '1'), (3, 3, 3, '1'), (4, 4, 1, '2 mg')",
        "INSERT INTO dose_steps (intake_id, drug_id, start_on, dose) VALUES "
            "(2, 2, 1765000000, NULL)",
        "INSERT INTO history (intake_id, drug_id, scheduled_at, dose, status, "
            "recorded_at) VALUES (2, 2, 1764662400, '1', 'taken', 1764662400)",
      ]) {
        await old.customStatement(sql);
      }
    });
    await expectSound(db);
    final intakes = await db.activeIntakes();
    expect(intakes.map((i) => i.intake.id), [1, 4, 3]);
    final morning = intakes.first;
    expect(morning.lines.map((l) => l.drug.id), [1, 2]);
    final vitaminex = morning.lines.last.line;
    expect(vitaminex.everyDays, 2);
    expect(vitaminex.startOn, isNotNull);
    expect(
      vitaminex.addedAt,
      DateTime.fromMillisecondsSinceEpoch(1764662400000),
    );
    expect(morning.steps.keys, [2]);
    // Same drug in both morning intakes: no merge, the course keeps its end.
    expect(intakes[1].lines.single.line.endOn, isNotNull);
    expect(intakes[2].lines.single.line.weekdays, 5);
    expect((await db.intake(2))!.intake.active, isFalse);
    // History follows its line, or a dose already taken would show as due.
    expect((await db.select(db.history).getSingle()).intakeId, 1);
  });

  test('G1 full chain v1 → v9 with data, no broken foreign key', () async {
    final db = await upgraded('v1', 1, (old) async {
      await _toV6(old);
      for (final t in ['measurements', 'custom_parameters', 'appointments']) {
        await old.customStatement('DROP TABLE $t');
      }
      await old.customStatement('ALTER TABLE drugs DROP COLUMN box_size');
      await old.customStatement('ALTER TABLE drugs DROP COLUMN box_opened_on');
      for (final sql in _oldData) {
        await old.customStatement(sql);
      }
    });
    await expectSound(db);
    await expectOldData(db);
    await db.addLabPanel(DateTime(2026, 12, 8), {'creatinine': 120});
    await db.addAppointment(
      AppointmentsCompanion.insert(
        kind: AppointmentKind.followUp,
        at: DateTime(2026, 12, 20, 9),
        reminders: '60',
      ),
    );
    expect(await db.watchAppointments().first, hasLength(1));
    await expectSound(db);
  });

  group('G2 database key', () {
    setUp(TestWidgetsFlutterBinding.ensureInitialized);

    test('G2 the first launch creates and stores a 256-bit key', () async {
      FlutterSecureStorage.setMockInitialValues({});
      const storage = FlutterSecureStorage();
      final key = await loadOrCreateKey(const SecureKeyStore(storage));
      expect(key, matches(RegExp(r'^[0-9a-f]{64}$')));
      expect(await storage.read(key: 'neovie_db_key'), key);
      expect(await loadOrCreateKey(const SecureKeyStore(storage)), key);
    });

    test('G2 an existing key is reused, never replaced', () async {
      FlutterSecureStorage.setMockInitialValues({'neovie_db_key': 'abc123'});
      const storage = FlutterSecureStorage();
      expect(await loadOrCreateKey(const SecureKeyStore(storage)), 'abc123');
      expect(await storage.readAll(), {'neovie_db_key': 'abc123'});
    });

    test('G2 a database without its key is never given a new key', () async {
      FlutterSecureStorage.setMockInitialValues({});
      const storage = FlutterSecureStorage();
      await expectLater(
        loadOrCreateKey(const SecureKeyStore(storage), databaseExists: true),
        throwsA(isA<MissingKeyException>()),
      );
      expect(await storage.readAll(), isEmpty);
    });

    test('G2 two installs get different keys', () async {
      FlutterSecureStorage.setMockInitialValues({});
      final first = await loadOrCreateKey(const SecureKeyStore());
      FlutterSecureStorage.setMockInitialValues({});
      expect(await loadOrCreateKey(const SecureKeyStore()), isNot(first));
    });
  });
}
