import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neovie/data/backup.dart';
import 'package:neovie/data/database.dart';
import 'package:neovie/data/database_key.dart';
import 'package:neovie/data/startup.dart';
import 'package:neovie/ui/startup_error_screen.dart';

class _BrokenKeys implements KeyStore {
  @override
  Future<String?> read() => Future.error(StateError('Keystore'));
  @override
  Future<void> write(String key) => Future.error(StateError('Keystore'));
}

class _MemoryKeys implements KeyStore {
  _MemoryKeys([this.key]);
  String? key;

  @override
  Future<String?> read() async => key;

  @override
  Future<void> write(String key) async => this.key = key;
}

AppDatabase _open(File file, String key) => AppDatabase(
  DatabaseConnection(
    NativeDatabase(file, setup: (raw) => applyKey(raw, key)),
    closeStreamsSynchronously: true,
  ),
);

void main() {
  late Directory dir;
  final opened = <AppDatabase>[];

  StartupRecovery recovery(KeyStore keys) => StartupRecovery(
    directory: dir,
    keys: keys,
    opener: (file, key) {
      final db = _open(file, key);
      opened.add(db);
      return db;
    },
  );

  Future<void> seed(String key, String drug) async {
    final db = _open(File('${dir.path}/neovie.sqlite'), key);
    await db.addDrug(DrugsCompanion.insert(name: drug));
    await db.close();
  }

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('neovie_startup');
  });

  tearDown(() async {
    for (final db in opened) {
      await db.close();
    }
    opened.clear();
    await dir.delete(recursive: true);
  });

  group('startup decision', () {
    test('a readable database opens normally', () async {
      await seed('key-a', 'Prograf');
      final result = await recovery(_MemoryKeys('key-a')).open();
      expect(result, isA<StartupReady>());
      final db = (result as StartupReady).db;
      expect((await db.watchDrugs().first).single.name, 'Prograf');
    });

    test('the first launch creates a key and an empty database', () async {
      final keys = _MemoryKeys();
      final result = await recovery(keys).open();
      expect(result, isA<StartupReady>());
      expect(keys.key, matches(RegExp(r'^[0-9a-f]{64}$')));
    });

    test('a lost key fails without deleting the data or the key', () async {
      await seed('key-a', 'Prograf');
      final file = File('${dir.path}/neovie.sqlite');
      final before = await file.readAsBytes();
      final keys = _MemoryKeys('key-b');

      final result = await recovery(keys).open();

      expect(result, isA<StartupFailed>());
      expect(await file.readAsBytes(), before);
      expect(keys.key, 'key-b');
    });

    test('a damaged file fails instead of hanging', () async {
      File('${dir.path}/neovie.sqlite').writeAsBytesSync(List.filled(4096, 7));
      final result = await recovery(_MemoryKeys('key-a')).open();
      expect(result, isA<StartupFailed>());
    });
  });

  test('an unreadable Keystore fails and leaves the database alone', () async {
    await seed('key-a', 'Prograf');
    final file = File('${dir.path}/neovie.sqlite');
    final before = await file.readAsBytes();
    final result = await recovery(_BrokenKeys()).open();
    expect(result, isA<StartupFailed>());
    expect(await file.readAsBytes(), before);
  });

  group('recovery', () {
    test('starting from scratch erases the data under a new key', () async {
      await seed('key-a', 'Prograf');
      final keys = _MemoryKeys('key-b');
      final db = await recovery(keys).reset();
      expect(keys.key, isNot('key-b'));
      expect(await db.watchDrugs().first, isEmpty);
    });

    test('a backup replaces the unreadable data under a new key', () async {
      final source = _open(File('${dir.path}/source.db'), 'old');
      await source.addDrug(DrugsCompanion.insert(name: 'Cellcept'));
      final backup = File('${dir.path}/backup.neovie');
      await exportBackup(source, backup, 'mot de passe');
      await source.close();
      await seed('key-a', 'Prograf');
      final keys = _MemoryKeys('key-b');

      final db = await recovery(keys).restore(backup, 'mot de passe');

      expect(keys.key, isNot('key-b'));
      expect((await db.watchDrugs().first).single.name, 'Cellcept');
      expect(File('${dir.path}/neovie-restore.sqlite').existsSync(), isFalse);
    });

    test(
      'a restore stopped after saving its key is finished at the next start',
      () async {
        final restored = _open(
          File('${dir.path}/neovie-restore.sqlite'),
          'key-b',
        );
        await restored.addDrug(DrugsCompanion.insert(name: 'Restored'));
        await restored.close();
        await seed('key-a', 'Unreadable');

        final result = await recovery(_MemoryKeys('key-b')).open();

        final db = (result as StartupReady).db;
        expect((await db.watchDrugs().first).single.name, 'Restored');
        expect(File('${dir.path}/neovie-restore.sqlite').existsSync(), isFalse);
      },
    );

    test('a restore stopped before saving its key is discarded', () async {
      final partial = _open(File('${dir.path}/neovie-restore.sqlite'), 'key-c');
      await partial.addDrug(DrugsCompanion.insert(name: 'Partial'));
      await partial.close();
      await seed('key-a', 'Current');

      final result = await recovery(_MemoryKeys('key-a')).open();

      final db = (result as StartupReady).db;
      expect((await db.watchDrugs().first).single.name, 'Current');
      expect(File('${dir.path}/neovie-restore.sqlite').existsSync(), isFalse);
    });

    test('a wrong backup password keeps the current data and key', () async {
      final source = _open(File('${dir.path}/source.db'), 'old');
      final backup = File('${dir.path}/backup.neovie');
      await exportBackup(source, backup, 'mot de passe');
      await source.close();
      await seed('key-a', 'Prograf');
      final file = File('${dir.path}/neovie.sqlite');
      final before = await file.readAsBytes();
      final keys = _MemoryKeys('key-b');

      await expectLater(
        recovery(keys).restore(backup, 'autre chose'),
        throwsA(isA<BackupException>()),
      );

      expect(await file.readAsBytes(), before);
      expect(keys.key, 'key-b');
    });
  });

  group('error screen', () {
    Future<List<String>> pump(WidgetTester tester) async {
      final calls = <String>[];
      await tester.pumpWidget(
        StartupErrorApp(
          onRestore: (_, _) async => calls.add('restore'),
          onReset: () async => calls.add('reset'),
        ),
      );
      await tester.pumpAndSettle();
      return calls;
    }

    testWidgets('explains the problem and offers the two ways out', (
      tester,
    ) async {
      await pump(tester);
      expect(find.text('Vos données ne peuvent pas être lues'), findsOneWidget);
      expect(find.text('Restaurer une sauvegarde'), findsOneWidget);
      expect(find.text('Repartir de zéro'), findsOneWidget);
    });

    testWidgets('starting from scratch needs an explicit confirmation', (
      tester,
    ) async {
      final calls = await pump(tester);
      await tester.tap(find.text('Repartir de zéro'));
      await tester.pumpAndSettle();
      expect(find.text('Effacer toutes les données\u202f?'), findsOneWidget);

      await tester.tap(find.text('Tout effacer'));
      await tester.pumpAndSettle();
      expect(calls, isEmpty);

      await tester.tap(find.text('Annuler'));
      await tester.pumpAndSettle();
      expect(calls, isEmpty);

      await tester.tap(find.text('Repartir de zéro'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('resetUnderstood')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tout effacer'));
      await tester.pumpAndSettle();
      expect(calls, ['reset']);
    });
  });
}
