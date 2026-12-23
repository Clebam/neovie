import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neovie/data/database.dart';

// The daily background task runs in its own Flutter engine and opens the
// database file next to the app's connection.
void main() {
  late Directory dir;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('neovie_connections');
  });

  tearDown(() async {
    await dir.delete(recursive: true);
  });

  test(
    'a second connection waits for a write in progress instead of failing',
    () async {
      final file = File('${dir.path}/neovie.sqlite');
      final app = AppDatabase(
        DatabaseConnection(
          NativeDatabase(file, setup: (raw) => configureConnection(raw, 'k')),
          closeStreamsSynchronously: true,
        ),
      );
      final background = AppDatabase(
        DatabaseConnection(
          NativeDatabase.createInBackground(
            file,
            setup: (raw) => configureConnection(raw, 'k'),
          ),
          closeStreamsSynchronously: true,
        ),
      );
      addTearDown(() async {
        await app.close();
        await background.close();
      });
      await app.addDrug(DrugsCompanion.insert(name: 'A'));
      await background.customSelect('SELECT 1').get();

      final release = Completer<void>();
      final holding = app.transaction(() async {
        await app.addDrug(DrugsCompanion.insert(name: 'B'));
        await release.future;
      });
      await Future<void>.delayed(const Duration(milliseconds: 50));
      final waiting = background.addDrug(DrugsCompanion.insert(name: 'C'));
      await Future<void>.delayed(const Duration(milliseconds: 300));
      release.complete();
      await holding;
      await waiting;

      final names = (await app.select(app.drugs).get()).map((d) => d.name);
      expect(names, containsAll(['A', 'B', 'C']));
    },
  );

  test('the background task leaves a database to migrate to the app', () async {
    final file = File('${dir.path}/neovie.sqlite');
    final db = AppDatabase(
      DatabaseConnection(
        NativeDatabase(file, setup: (raw) => configureConnection(raw, 'k')),
        closeStreamsSynchronously: true,
      ),
    );
    await db.addDrug(DrugsCompanion.insert(name: 'A'));
    await db.close();
    const current = AppDatabase.currentSchemaVersion;

    expect(atCurrentSchema(file, 'k', current), isTrue);
    expect(atCurrentSchema(file, 'k', current + 1), isFalse);
    expect(atCurrentSchema(file, 'wrong', current), isFalse);
  });
}
