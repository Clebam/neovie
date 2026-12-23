import 'dart:io';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neovie/data/backup.dart';
import 'package:neovie/data/database.dart';
import 'package:neovie/domain/contacts.dart';
import 'package:sqlite3/sqlite3.dart';

import 'schema_v8.dart';

const _team = (
  name: 'Greffe',
  place: '',
  phone: 'day',
  afterHoursPhone: 'night',
  email: '',
  opens: defaultOpens,
  closes: defaultCloses,
  alwaysOpen: false,
);

Contact _pharmacy(int id, {bool usual = false, String phone = '01'}) => Contact(
  id: id,
  role: ContactRole.pharmacy,
  name: 'Pharmacie $id',
  phone: phone,
  usual: usual,
);

void main() {
  group('F1 opening hours', () {
    String? numberAt(DateTime at) => teamNumberAt(_team, at)?.phone;

    test('F1 reachable at any time: the one number, nights and weekends', () {
      const always = (
        name: 'Greffe',
        place: '',
        phone: 'day',
        afterHoursPhone: '',
        email: '',
        opens: defaultOpens,
        closes: defaultCloses,
        alwaysOpen: true,
      );
      expect(teamNumberAt(always, DateTime(2026, 12, 7, 3))?.phone, 'day');
      expect(teamNumberAt(always, DateTime(2026, 12, 12, 22))?.phone, 'day');
      expect(
        teamNumberAt(always, DateTime(2026, 12, 12, 22))?.afterHours,
        false,
      );
    });

    test(
      'F1 always open is saved and hides, but keeps, the after-hours number',
      () async {
        final db = AppDatabase(NativeDatabase.memory());
        addTearDown(db.close);
        await db.setTeam(
          name: 'Greffe',
          phone: '01',
          afterHoursPhone: '02',
          email: ' greffe@example.org ',
          alwaysOpen: true,
        );
        final saved = await db.team();
        expect(saved.email, 'greffe@example.org');
        expect(saved.alwaysOpen, isTrue);
        expect(saved.afterHoursPhone, '02');
        expect(afterHoursOf(saved), '');
        await db.setTeam(name: 'Greffe', phone: '01', afterHoursPhone: '02');
        expect((await db.team()).alwaysOpen, isFalse);
      },
    );

    test('F1 09:00 opens, 17:00 closes (Monday 07/12)', () {
      expect(numberAt(DateTime(2026, 12, 7, 8, 59)), 'night');
      expect(numberAt(DateTime(2026, 12, 7, 9)), 'day');
      expect(numberAt(DateTime(2026, 12, 7, 16, 59)), 'day');
      expect(numberAt(DateTime(2026, 12, 7, 17)), 'night');
    });

    test('F1 Friday 17:00 and the week-end are after hours', () {
      expect(numberAt(DateTime(2026, 12, 11, 16, 59)), 'day');
      expect(numberAt(DateTime(2026, 12, 11, 17)), 'night');
      expect(numberAt(DateTime(2026, 12, 12, 10)), 'night');
      expect(numberAt(DateTime(2026, 12, 13, 10)), 'night');
      expect(
        teamNumberAt(_team, DateTime(2026, 12, 12, 10))!.afterHours,
        isTrue,
      );
    });
  });

  group('F2 contacts JSON', () {
    test('F2 corrupted JSON gives no contact', () {
      for (final raw in [
        null,
        '',
        '{',
        '[1',
        'null',
        '"text"',
        '{"id": 1}',
        '42',
      ]) {
        expect(decodeContacts(raw), isEmpty, reason: raw);
      }
    });

    test('F2 invalid entries are skipped, valid ones kept', () {
      final list = decodeContacts(
        '[1, null, {"id": "x", "role": "pharmacy"}, '
        '{"id": 2, "role": "unknown"}, '
        '{"id": 3, "role": "nurse", "name": null, "usual": "yes"}, '
        '{"id": 4, "role": "pharmacy", "name": "P", "phone": 33}]',
      );
      expect(list.map((c) => c.id), [3, 4]);
      expect(list.first.name, '');
      expect(list.first.usual, isFalse);
      expect(list.last.phone, '33');
    });

    test('F2 corrupted contacts in the database read as empty, saving '
        'starts over', () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      await db
          .into(db.settings)
          .insertOnConflictUpdate(
            SettingsCompanion.insert(key: 'contacts', value: '[{"id":'),
          );
      expect(await db.watchContacts().first, isEmpty);
      await db.saveContact(_pharmacy(1));
      expect((await db.contacts()).map((c) => c.id), [1]);
    });
  });

  test('F3 only one usual pharmacy is kept', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await db.saveContact(_pharmacy(1, usual: true));
    await db.saveContact(_pharmacy(2, usual: true));
    await db.saveContact(
      const Contact(id: 3, role: ContactRole.nurse, name: 'IDE', phone: '02'),
    );
    var list = await db.contacts();
    expect(
      [for (final c in list) (c.id, c.usual)],
      [(1, false), (2, true), (3, false)],
    );
    expect(usualPharmacy(list)!.id, 2);

    await db.saveContact(_pharmacy(1, usual: true));
    list = await db.contacts();
    expect(
      [
        for (final c in list)
          if (c.role == ContactRole.pharmacy && c.usual) c.id,
      ],
      [1],
    );
    expect(list.map((c) => c.id), [1, 2, 3]);
    expect(usualPharmacy([_pharmacy(5, usual: true, phone: ' ')])?.id, isNull);
  });

  test('the former usual pharmacy keeps every other field', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    const first = Contact(
      id: 1,
      role: ContactRole.pharmacy,
      name: 'Pharmacie A',
      phone: '01 00 00 00 00',
      email: 'a@example.org',
      usual: true,
    );
    await db.saveContact(first);
    await db.saveContact(_pharmacy(2, usual: true));
    final former = (await db.contacts()).firstWhere((c) => c.id == 1);
    expect(former.usual, isFalse);
    expect(former.name, first.name);
    expect(former.phone, first.phone);
    expect(former.email, first.email);
  });

  group('F4 restore and schema versions', () {
    late Directory dir;
    late AppDatabase source;
    late AppDatabase target;

    AppDatabase open(String name) => AppDatabase(
      DatabaseConnection(
        NativeDatabase(
          File('${dir.path}/$name'),
          setup: (raw) => applyKey(raw, 'device-key'),
        ),
        closeStreamsSynchronously: true,
      ),
    );

    void raw(File file, String password, List<String> statements) {
      final db = sqlite3.open(file.path);
      try {
        applyKey(db, password);
        for (final s in statements) {
          db.execute(s);
        }
      } finally {
        db.close();
      }
    }

    setUp(() async {
      driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
      dir = await Directory.systemTemp.createTemp('neovie_protocol_backup');
      source = open('source.db');
      target = open('target.db');
      final drug = await source.addDrug(
        DrugsCompanion.insert(name: 'Prograf'),
        strength: '1 mg',
      );
      await source.saveIntake(
        IntakesCompanion.insert(label: 'Matin', minutes: 480),
        [(drugId: drug, dose: '3', parts: null)],
        now: DateTime(2026, 12, 1),
      );
      await target.addDrug(DrugsCompanion.insert(name: 'Ancien'));
    });

    tearDown(() async {
      await source.close();
      await target.close();
      await dir.delete(recursive: true);
    });

    test(
      'F4 a backup from a newer schema is refused, data untouched',
      () async {
        final file = File('${dir.path}/export.neovie');
        await exportBackup(source, file, 'mot de passe');
        raw(file, 'mot de passe', [
          'PRAGMA user_version = ${target.schemaVersion + 1}',
        ]);
        await expectLater(
          restoreBackup(target, file, 'mot de passe'),
          throwsA(
            isA<BackupException>().having(
              (e) => e.failure,
              'failure',
              BackupFailure.newerVersion,
            ),
          ),
        );
        expect((await target.watchDrugs().first).map((d) => d.name), [
          'Ancien',
        ]);
      },
    );

    test(
      'F4 a backup from an older schema (v7) is migrated then restored',
      () async {
        final file = File('${dir.path}/export.neovie');
        await exportBackup(source, file, 'mot de passe');
        raw(file, 'mot de passe', [
          ...toV8,
          'ALTER TABLE drug_boxes DROP COLUMN reserve',
          'PRAGMA user_version = 7',
        ]);
        await restoreBackup(target, file, 'mot de passe');
        expect((await target.watchDrugs().first).map((d) => d.name), [
          'Prograf',
        ]);
        final box = (await target.boxesOf(1)).single;
        expect((box.strength, box.reserve), ('1 mg', null));
        final intake = (await target.activeIntakes()).single;
        expect(intake.lines.single.parts.single.units, 3);
        await target.addBoxes(box.id, count: 1, size: 30);
        expect((await target.boxesOf(1)).single.reserve, '30');
      },
    );
  });
}
