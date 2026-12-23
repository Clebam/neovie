import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neovie/data/database.dart';
import 'package:neovie/domain/parameters.dart';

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

  Future<int> drug(String name) =>
      db.addDrug(DrugsCompanion.insert(name: name));

  test('a drug added to an existing intake keeps its added time', () async {
    final tacro = await drug('Tacrolimus');
    final mmf = await drug('Mycophénolate');
    final id = await db.saveIntake(
      IntakesCompanion.insert(label: 'Matin', minutes: 8 * 60),
      [(drugId: tacro, dose: '2 mg', parts: null)],
      now: DateTime(2026, 12, 1),
    );
    final added = DateTime(2026, 12, 7, 18);
    await db.saveIntake(
      IntakesCompanion(id: Value(id), label: const Value('Matin')),
      [
        (drugId: tacro, dose: '2 mg', parts: null),
        (drugId: mmf, dose: '500 mg', parts: null),
      ],
      now: added,
    );
    await db.saveIntake(
      IntakesCompanion(id: Value(id), label: const Value('Matin')),
      [
        (drugId: tacro, dose: '3 mg', parts: null),
        (drugId: mmf, dose: '500 mg', parts: null),
      ],
      now: DateTime(2026, 12, 9),
    );
    final p = (await db.intake(id))!;
    expect(
      {for (final l in p.lines) l.drug.id: l.line.addedAt},
      {tacro: DateTime(2026, 12, 9), mmf: added},
    );
    // The changed dose applies from its save; the old line stays for before.
    expect(
      [
        for (final l in p.closed)
          (l.line.dose, l.line.addedAt, l.line.removedAt),
      ],
      [('2 mg', null, DateTime(2026, 12, 9))],
    );
  });

  test('an intake groups several drugs, ordered by time', () async {
    final tacro = await drug('Tacrolimus');
    final mmf = await drug('Mycophénolate');
    await db.saveIntake(
      IntakesCompanion.insert(label: 'Soir', minutes: 20 * 60),
      [(drugId: tacro, dose: '2 mg', parts: null)],
      now: DateTime(2026, 12, 1),
    );
    await db.saveIntake(
      IntakesCompanion.insert(label: 'Matin', minutes: 8 * 60),
      [
        (drugId: tacro, dose: '2 mg', parts: null),
        (drugId: mmf, dose: '500 mg', parts: null),
      ],
      now: DateTime(2026, 12, 1),
    );

    final intakes = await db.watchIntakes().first;
    expect(intakes.map((p) => p.intake.label), ['Matin', 'Soir']);
    expect(
      intakes.first.lines.map((l) => l.drug.name),
      containsAll(['Tacrolimus', 'Mycophénolate']),
    );
    expect(intakes.first.lines.first.line.weekdays, 127);
    expect(intakes.first.intake.reminderLevel, isNull);
  });

  test('editing an intake replaces its drug lines', () async {
    final a = await drug('A');
    final b = await drug('B');
    final id = await db.saveIntake(
      IntakesCompanion.insert(label: 'Midi', minutes: 720),
      [(drugId: a, dose: '1', parts: null)],
      now: DateTime(2026, 12, 1),
    );
    await db.saveIntake(
      IntakesCompanion(
        id: Value(id),
        label: const Value('Midi'),
        minutes: const Value(735),
      ),
      [(drugId: b, dose: '2', parts: null)],
      now: DateTime(2026, 12, 1),
    );

    final intakes = await db.watchIntakes().first;
    expect(intakes, hasLength(1));
    expect(intakes.single.intake.minutes, 735);
    expect(intakes.single.lines.single.drug.name, 'B');
  });

  test(
    '"Pris" marks every drug, then one drug can be changed to not taken',
    () async {
      final a = await drug('A');
      final b = await drug('B');
      final id = await db.saveIntake(
        IntakesCompanion.insert(label: 'Matin', minutes: 480),
        [
          (drugId: a, dose: '1', parts: null),
          (drugId: b, dose: '2', parts: null),
        ],
        now: DateTime(2026, 12, 1),
      );
      final scheduled = DateTime(2026, 12, 7, 8);

      await db.markIntake(id, scheduled, IntakeStatus.taken);
      final lineB = (await db.select(db.intakeDrugs).get()).firstWhere(
        (l) => l.drugId == b,
      );
      await db.markDrug(lineB, scheduled, IntakeStatus.notTaken);

      final day = await db.watchDayHistory(scheduled).first;
      expect(day, hasLength(2));
      expect(day.firstWhere((h) => h.drugId == a).status, IntakeStatus.taken);
      expect(
        day.firstWhere((h) => h.drugId == b).status,
        IntakeStatus.notTaken,
      );
    },
  );

  test(
    'a drug used in history cannot be hard-deleted, only archived',
    () async {
      final a = await drug('A');
      final id = await db.saveIntake(
        IntakesCompanion.insert(label: 'Matin', minutes: 480),
        [(drugId: a, dose: '1', parts: null)],
        now: DateTime(2026, 12, 1),
      );
      await db.markIntake(id, DateTime(2026, 12, 7, 8), IntakeStatus.taken);

      await expectLater(
        (db.delete(db.drugs)..where((m) => m.id.equals(a))).go(),
        throwsA(isA<SqliteException>()),
      );
      await db.archiveDrug(a);
      expect(await db.watchDrugs().first, isEmpty);
    },
  );

  test('changing an intake time moves the entries of today only', () async {
    final a = await drug('A');
    final id = await db.saveIntake(
      IntakesCompanion.insert(label: 'Matin', minutes: 8 * 60),
      [(drugId: a, dose: '1', parts: null)],
      now: DateTime(2026, 12, 1),
    );
    for (final day in [5, 6, 7]) {
      await db.markIntake(id, DateTime(2026, 12, day, 8), IntakeStatus.taken);
    }
    await db.saveIntake(
      IntakesCompanion(
        id: Value(id),
        label: const Value('Matin'),
        minutes: const Value(8 * 60 + 30),
      ),
      [(drugId: a, dose: '1', parts: null)],
      now: DateTime(2026, 12, 7, 10),
    );

    final times = (await db.historyBetween(
      DateTime(2026, 12, 5),
      DateTime(2026, 12, 8),
    )).map((h) => h.scheduledAt).toList()..sort();
    expect(times, [
      DateTime(2026, 12, 5, 8),
      DateTime(2026, 12, 6, 8),
      DateTime(2026, 12, 7, 8, 30),
    ]);
  });

  test('the database file is encrypted on disk', () async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    final dir = await Directory.systemTemp.createTemp('neovie_test');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/enc.sqlite');

    final enc = AppDatabase(
      NativeDatabase(file, setup: (raw) => applyKey(raw, 'k3y')),
    );
    await enc.addDrug(DrugsCompanion.insert(name: 'Tacrolimus'));
    await enc.close();

    final bytes = await file.readAsBytes();
    expect(String.fromCharCodes(bytes.take(15)), isNot('SQLite format 3'));
    expect(String.fromCharCodes(bytes).contains('Tacrolimus'), isFalse);

    final wrongKey = AppDatabase(
      NativeDatabase(file, setup: (raw) => applyKey(raw, 'wrong')),
    );
    await expectLater(wrongKey.watchDrugs().first, throwsA(anything));
    await wrongKey.close();

    final reopened = AppDatabase(
      NativeDatabase(file, setup: (raw) => applyKey(raw, 'k3y')),
    );
    expect((await reopened.watchDrugs().first).single.name, 'Tacrolimus');
    await reopened.close();
  });

  test(
    'a drug is deleted when nothing points to it, archived otherwise',
    () async {
      final unused = await drug('Inutilisé');
      expect(await db.removeDrug(unused), DrugRemoval.deleted);
      expect(await db.drug(unused), isNull);

      final used = await drug('Tacrolimus');
      final intake = await db.saveIntake(
        IntakesCompanion.insert(label: 'Matin', minutes: 480),
        [(drugId: used, dose: '2 mg', parts: null)],
        now: DateTime(2026, 12, 1),
      );
      await db.deleteIntake(intake);
      expect(await db.removeDrug(used), DrugRemoval.archived);
      expect((await db.drug(used))!.active, isFalse);
    },
  );

  test('stopping a drug removes it from intakes, keeps history', () async {
    final old = await drug('Prograf');
    final other = await drug('CellCept');
    final matin = await db.saveIntake(
      IntakesCompanion.insert(label: 'Matin', minutes: 480),
      [
        (drugId: old, dose: '8 mg', parts: null),
        (drugId: other, dose: '1,5 g', parts: null),
      ],
      now: DateTime(2026, 12, 1),
    );
    await db.saveIntake(IntakesCompanion.insert(label: 'Soir', minutes: 1200), [
      (drugId: old, dose: '4 mg', parts: null),
    ], now: DateTime(2026, 12, 1));
    await db.markIntake(matin, DateTime(2026, 12, 7, 8), IntakeStatus.taken);

    expect(await db.stopDrug(old), ['Soir']);

    final [left] = await db.activeIntakes();
    expect(left.intake.label, 'Matin');
    expect(left.lines.map((l) => l.drug.id), [other]);
    final past = await db.select(db.history).get();
    expect(past.map((h) => h.drugId), containsAll([old, other]));
    expect((await db.drug(old))!.active, isFalse);
  });

  test('the stopped list: stopped drugs only, cleared for good', () async {
    final stopped = await drug('Prograf');
    final deleted = await drug('Bactrim');
    final intake = await db.saveIntake(
      IntakesCompanion.insert(label: 'Matin', minutes: 480),
      [(drugId: deleted, dose: '1', parts: null)],
      now: DateTime(2026, 12, 1),
    );
    await db.deleteIntake(intake);
    await db.stopDrug(stopped);
    expect(await db.removeDrug(deleted), DrugRemoval.archived);
    expect((await db.watchStoppedDrugs().first).map((d) => d.id), [stopped]);

    await db.clearStoppedDrugs();
    expect(await db.watchStoppedDrugs().first, isEmpty);
    expect((await db.drug(stopped))!.active, isFalse);

    await db.resumeDrug(stopped);
    final back = (await db.drug(stopped))!;
    expect((back.active, back.cleared), (true, false));
    expect((await db.watchDrugs().first).map((d) => d.id), [stopped]);
  });

  test('a free entry is deleted only without values', () async {
    final key = await db.addCustomParameter(
      name: 'Vitamine D',
      unit: 'ng/mL',
      kind: ParameterKind.lab,
    );
    final id = int.parse(key.substring(7));
    await db
        .into(db.measurements)
        .insert(
          MeasurementsCompanion.insert(
            parameter: key,
            value: 30,
            measuredAt: DateTime(2026, 12, 1),
            recordedAt: DateTime(2026, 12, 1),
          ),
        );
    expect(await db.deleteCustomParameter(id), isFalse);
    await db.delete(db.measurements).go();
    expect(await db.deleteCustomParameter(id), isTrue);
    expect((await db.tracking()).keys, isNot(contains(key)));
  });

  group('boxes and breakdowns', () {
    Future<(int, DrugBox, DrugBox)> prograf() async {
      final id = await db.saveDrug(DrugsCompanion.insert(name: 'Prograf'), [
        const DrugBoxesCompanion(drugId: Value(-1), strength: Value('5 mg')),
        const DrugBoxesCompanion(drugId: Value(-1), strength: Value('1 mg')),
      ]);
      final [five, one] = await db.boxesOf(id);
      return (id, five, one);
    }

    test(
      'an intake line keeps its breakdown, history keeps it as text',
      () async {
        final (id, five, one) = await prograf();
        final intake = await db.saveIntake(
          IntakesCompanion.insert(label: 'Matin', minutes: 480),
          [(drugId: id, dose: '8 mg', parts: null)],
          now: DateTime(2026, 12, 1),
        );
        final line = (await db.activeIntakes()).single.lines.single;
        expect(line.parts.map((p) => (p.box.id, p.units)), [
          (five.id, 1),
          (one.id, 3),
        ]);
        await db.markIntake(
          intake,
          DateTime(2026, 12, 7, 8),
          IntakeStatus.taken,
        );
        final past = (await db.select(db.history).get()).single;
        expect(past.detail, '1 × 5 mg + 3 × 1 mg');
        expect(await db.boxInUse(one.id), isTrue);
      },
    );

    test('saving a drug updates, adds and removes boxes', () async {
      final (id, five, one) = await prograf();
      await db.saveDrug(
        DrugsCompanion(id: Value(id), name: const Value('Prograf')),
        [
          DrugBoxesCompanion(
            id: Value(five.id),
            drugId: const Value(-1),
            strength: const Value('5 mg'),
            size: const Value(50),
          ),
          const DrugBoxesCompanion(
            drugId: Value(-1),
            strength: Value('0,5 mg'),
          ),
        ],
        removedBoxIds: [one.id],
      );
      final boxes = await db.boxesOf(id);
      expect(boxes.map((b) => (b.strength, b.size)), [
        ('5 mg', 50),
        ('0,5 mg', null),
      ]);
    });

    test('a corrected box strength recomputes the breakdown', () async {
      final id = await db.saveDrug(DrugsCompanion.insert(name: 'Prednisone'), [
        const DrugBoxesCompanion(drugId: Value(-1), strength: Value('1 mg')),
      ]);
      final box = (await db.boxesOf(id)).single;
      await db.saveIntake(
        IntakesCompanion.insert(label: 'Matin', minutes: 480),
        [(drugId: id, dose: '15 mg', parts: null)],
        now: DateTime(2026, 12, 1),
      );
      expect(
        (await db.activeIntakes()).single.lines.single.parts.map(
          (p) => (p.box.id, p.units),
        ),
        [(box.id, 15)],
      );
      await db.saveDrug(
        DrugsCompanion(id: Value(id), name: const Value('Prednisone')),
        [
          DrugBoxesCompanion(
            id: Value(box.id),
            drugId: const Value(-1),
            strength: const Value('5 mg'),
          ),
        ],
        now: DateTime(2026, 12, 7, 12),
      );
      final line = (await db.activeIntakes()).single.lines.single;
      expect(line.line.dose, '15 mg');
      expect(line.parts.map((p) => (p.box.id, p.units)), [(box.id, 3)]);
    });
  });
}
