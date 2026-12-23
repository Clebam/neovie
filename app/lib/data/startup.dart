import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';

import 'backup.dart';
import 'database.dart';
import 'database_key.dart';

/// Opens the database [file] with [key]; the app uses a background isolate.
typedef DatabaseOpener = AppDatabase Function(File file, String key);

sealed class StartupResult {
  const StartupResult();
}

final class StartupReady extends StartupResult {
  const StartupReady(this.db);
  final AppDatabase db;
}

/// The database exists but cannot be read (key lost, file damaged, failed migration).
final class StartupFailed extends StartupResult {
  const StartupFailed(this.error);
  final Object error;
}

/// Opens the app database at startup and recovers when it cannot be read.
///
/// Nothing is deleted by [open]; [reset] and [restore] replace the unreadable
/// database and must only run after the user's confirmation.
class StartupRecovery {
  StartupRecovery({
    required this.directory,
    required this.keys,
    this.opener = AppDatabase.encrypted,
  });

  final Directory directory;
  final KeyStore keys;
  final DatabaseOpener opener;

  File get databaseFile => databaseFileIn(directory);

  static File databaseFileIn(Directory directory) =>
      File('${directory.path}/neovie.sqlite');
  File get _restoreFile => File('${directory.path}/neovie-restore.sqlite');

  Future<StartupResult> open() async {
    AppDatabase? db;
    try {
      await _finishInterruptedRestore();
      final key = await loadOrCreateKey(
        keys,
        databaseExists: await databaseFile.exists(),
      );
      db = opener(databaseFile, key);
      await db.customSelect('SELECT 1').get();
      return StartupReady(db);
    } catch (error, stack) {
      debugPrint('Database cannot be opened: ${error.runtimeType}\n$stack');
      await _closeQuietly(db);
      return StartupFailed(error);
    }
  }

  /// Erases the database and starts an empty one with a new key.
  Future<AppDatabase> reset() async {
    await _deleteDatabase(databaseFile);
    await _deleteDatabase(_restoreFile);
    final key = newDatabaseKey();
    await keys.write(key);
    return _openChecked(key);
  }

  /// Replaces the database with [backup] (a copy: it is upgraded in place)
  /// under a new key. Throws [BackupException] and keeps the current database
  /// when the password or the file is wrong.
  Future<AppDatabase> restore(File backup, String password) async {
    await _deleteDatabase(_restoreFile);
    final key = newDatabaseKey();
    final fresh = AppDatabase(
      NativeDatabase(_restoreFile, setup: (raw) => applyKey(raw, key)),
    );
    try {
      await restoreBackup(fresh, backup, password);
    } catch (_) {
      await fresh.close();
      await _deleteDatabase(_restoreFile);
      rethrow;
    }
    await fresh.close();
    // The key first: the database it replaces is already unreadable.
    await keys.write(key);
    await _swapInRestoreFile();
    return _openChecked(key);
  }

  /// A restore stopped after its key was saved left a complete file: it
  /// replaces the database. Any other leftover is deleted.
  Future<void> _finishInterruptedRestore() async {
    if (!await _restoreFile.exists()) return;
    final key = await keys.read();
    if (key != null &&
        atCurrentSchema(_restoreFile, key, AppDatabase.currentSchemaVersion)) {
      await _swapInRestoreFile();
    } else {
      await _deleteDatabase(_restoreFile);
    }
  }

  /// Replaces the database file in one rename, never leaving none.
  Future<void> _swapInRestoreFile() async {
    for (final suffix in ['-wal', '-shm', '-journal']) {
      final part = File('${databaseFile.path}$suffix');
      if (await part.exists()) await part.delete();
    }
    await _restoreFile.rename(databaseFile.path);
  }

  Future<AppDatabase> _openChecked(String key) async {
    final db = opener(databaseFile, key);
    try {
      await db.customSelect('SELECT 1').get();
      return db;
    } catch (_) {
      await _closeQuietly(db);
      rethrow;
    }
  }

  static Future<void> _closeQuietly(AppDatabase? db) async {
    try {
      await db?.close();
    } on Exception catch (error) {
      debugPrint('Closing the database failed: ${error.runtimeType}');
    }
  }

  static Future<void> _deleteDatabase(File file) async {
    for (final suffix in ['', '-wal', '-shm', '-journal']) {
      final part = File('${file.path}$suffix');
      if (await part.exists()) await part.delete();
    }
  }
}
