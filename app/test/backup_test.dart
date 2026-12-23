import 'dart:io';

import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neovie/data/backup.dart';
import 'package:neovie/data/database.dart';
import 'package:neovie/l10n/app_localizations.dart';
import 'package:neovie/ui/backup_section.dart';
import 'package:sqlite3/sqlite3.dart' hide Database;

void main() {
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

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('neovie_backup');
    source = open('source.db');
    target = open('target.db');
    final prograf = await source.addDrug(
      DrugsCompanion.insert(name: 'Prograf'),
    );
    await source.saveIntake(
      IntakesCompanion.insert(label: 'Matin', minutes: 8 * 60),
      [(drugId: prograf, dose: '8 mg', parts: null)],
      now: DateTime(2026, 12, 1),
    );
    await source.setTeam(name: 'Greffe', phone: '0102030405');
    await source.setGlobalReminderLevel(ReminderLevel.alarm);
    await target.addDrug(DrugsCompanion.insert(name: 'Ancien'));
  });

  tearDown(() async {
    await source.close();
    await target.close();
    await dir.delete(recursive: true);
  });

  test('a backup restores all data, replacing the existing data', () async {
    final file = File('${dir.path}/export.neovie');
    await exportBackup(source, file, 'mot de passe');

    expect(
      String.fromCharCodes(await file.readAsBytes()).contains('Prograf'),
      isFalse,
    );

    await restoreBackup(target, file, 'mot de passe');

    final drugs = await target.watchDrugs().first;
    expect(drugs.map((d) => d.name), ['Prograf']);
    final intakes = await target.watchIntakes().first;
    expect(intakes.single.intake.label, 'Matin');
    expect(intakes.single.lines.single.line.dose, '8 mg');
    final team = await target.watchTeam().first;
    expect((team.name, team.phone), ('Greffe', '0102030405'));
    expect(await target.watchGlobalReminderLevel().first, ReminderLevel.alarm);
  });

  test('a wrong password leaves the data untouched', () async {
    final file = File('${dir.path}/export.neovie');
    await exportBackup(source, file, 'mot de passe');

    await expectLater(
      restoreBackup(target, file, 'autre chose'),
      throwsA(
        isA<BackupException>().having(
          (e) => e.failure,
          'failure',
          BackupFailure.wrongPasswordOrFile,
        ),
      ),
    );
    final drugs = await target.watchDrugs().first;
    expect(drugs.map((d) => d.name), ['Ancien']);
  });

  test('a file that is not a backup is refused', () async {
    final file = File('${dir.path}/photo.jpg')..writeAsBytesSync([1, 2, 3]);
    await expectLater(
      restoreBackup(target, file, 'mot de passe'),
      throwsA(isA<BackupException>()),
    );
  });

  test('an empty file, a valid SQLite database, is refused', () async {
    final file = File('${dir.path}/empty.neovie')..createSync();
    await expectLater(
      restoreBackup(target, file, 'mot de passe'),
      throwsA(isA<BackupException>()),
    );
    final drugs = await target.watchDrugs().first;
    expect(drugs.map((d) => d.name), ['Ancien']);
  });

  test('a backup carrying a trigger is refused before any migration', () async {
    final file = File('${dir.path}/piege.neovie');
    await exportBackup(source, file, 'mot de passe');
    final raw = sqlite3.open(file.path);
    applyKey(raw, 'mot de passe');
    raw.execute(
      'CREATE TRIGGER t AFTER INSERT ON drugs BEGIN DELETE FROM drugs; END',
    );
    raw.close();
    await expectLater(
      restoreBackup(target, file, 'mot de passe'),
      throwsA(isA<BackupException>()),
    );
    expect(await target.select(target.drugs).get(), isNotEmpty);
  });

  test(
    'a backup carrying a virtual table is refused before any migration',
    () async {
      final file = File('${dir.path}/piege.neovie');
      await exportBackup(source, file, 'mot de passe');
      final raw = sqlite3.open(file.path);
      applyKey(raw, 'mot de passe');
      raw.execute('CREATE VIRTUAL TABLE notes USING fts5(body)');
      raw.close();
      await expectLater(
        restoreBackup(target, file, 'mot de passe'),
        throwsA(isA<BackupException>()),
      );
      expect(await target.select(target.drugs).get(), isNotEmpty);
    },
  );

  passwordDialogTests();
}

void passwordDialogTests() {
  Future<void> open(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => askBackupPassword(context, confirm: true),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  testWidgets('export password: 32 characters minimum, typed twice', (
    tester,
  ) async {
    await open(tester);
    await tester.enterText(find.byKey(const Key('backupPassword')), 'court');
    await tester.tap(find.text('Valider'));
    await tester.pumpAndSettle();
    expect(find.text('Au moins 32 caractères'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('backupPassword')),
      'un mot de passe vraiment assez long',
    );
    await tester.enterText(
      find.byKey(const Key('backupPasswordRepeat')),
      'un mot de passe vraiment assez lonG',
    );
    await tester.tap(find.text('Valider'));
    await tester.pumpAndSettle();
    expect(find.text('Les deux mots de passe sont différents'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('backupPasswordRepeat')),
      'un mot de passe vraiment assez long',
    );
    await tester.tap(find.text('Valider'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('backupPassword')), findsNothing);
  });
}
