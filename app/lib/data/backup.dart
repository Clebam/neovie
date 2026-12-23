import 'dart:io';

import 'package:drift/native.dart';
import 'package:sqlite3/sqlite3.dart';

import 'database.dart';

const minBackupPasswordLength = 32;

enum BackupFailure { wrongPasswordOrFile, newerVersion }

class BackupException implements Exception {
  const BackupException(this.failure);
  final BackupFailure failure;

  @override
  String toString() => 'BackupException($failure)';
}

/// Writes all data to [target], a new database encrypted with [password].
Future<void> exportBackup(AppDatabase db, File target, String password) async {
  if (await target.exists()) await target.delete();
  await _openAndClose(target, password);
  await _copy(db, target, password, toBackup: true);
}

/// Replaces all data with the content of [source], a backup encrypted with
/// [password]. [source] is upgraded in place to the current schema: pass a copy.
Future<void> restoreBackup(AppDatabase db, File source, String password) async {
  final version = _schemaVersion(source, password);
  if (version > db.schemaVersion) {
    throw const BackupException(BackupFailure.newerVersion);
  }
  await _openAndClose(source, password);
  await _copy(db, source, password, toBackup: false);
}

int _schemaVersion(File file, String password) {
  final Database raw;
  try {
    raw = sqlite3.open(file.path, mode: OpenMode.readOnly);
  } on SqliteException {
    throw const BackupException(BackupFailure.wrongPasswordOrFile);
  }
  try {
    applyKey(raw, password);
    final version = raw.select('PRAGMA user_version').first.values.first as int;
    final hasDrugs = raw.select(
      "SELECT 1 FROM sqlite_master WHERE type = 'table' AND name = 'drugs'",
    );
    // The app schema has no trigger, view nor virtual table: one would run
    // code during the migration of an untrusted file.
    final code = raw.select(
      "SELECT 1 FROM sqlite_master WHERE type IN ('trigger', 'view') "
      "OR (type = 'table' AND rootpage = 0) "
      "OR sql LIKE 'CREATE VIRTUAL TABLE%'",
    );
    // Before integrity_check, which runs the code of virtual tables.
    if (version < 1 || hasDrugs.isEmpty || code.isNotEmpty) {
      throw const BackupException(BackupFailure.wrongPasswordOrFile);
    }
    final intact = raw.select('PRAGMA integrity_check').first.values.first;
    if (intact != 'ok') {
      throw const BackupException(BackupFailure.wrongPasswordOrFile);
    }
    return version;
  } on SqliteException {
    throw const BackupException(BackupFailure.wrongPasswordOrFile);
  } finally {
    raw.close();
  }
}

/// Opens [file] as an app database once, creating or upgrading its schema.
Future<void> _openAndClose(File file, String password) async {
  final db = AppDatabase(
    NativeDatabase(file, setup: (raw) => applyKey(raw, password)),
  );
  try {
    await db.customSelect('SELECT 1').get();
  } finally {
    await db.close();
  }
}

Future<void> _copy(
  AppDatabase db,
  File file,
  String password, {
  required bool toBackup,
}) async {
  await db.customStatement('ATTACH DATABASE ? AS backup KEY ?', [
    file.path,
    password,
  ]);
  try {
    final from = toBackup ? 'main' : 'backup';
    final to = toBackup ? 'backup' : 'main';
    await db.transaction(() async {
      for (final table in db.allTables.toList().reversed) {
        await db.customStatement('DELETE FROM $to."${table.actualTableName}"');
      }
      for (final table in db.allTables) {
        final columns = table.$columns.map((c) => '"${c.name}"').join(', ');
        final name = '"${table.actualTableName}"';
        await db.customStatement(
          'INSERT INTO $to.$name ($columns) SELECT $columns FROM $from.$name',
        );
      }
    });
  } finally {
    await db.customStatement('DETACH DATABASE backup');
  }
  if (!toBackup) db.markTablesUpdated(db.allTables);
}
