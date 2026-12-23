import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:sqlite3/common.dart';
import 'package:sqlite3/sqlite3.dart' show OpenMode, sqlite3;

import '../domain/appointments.dart';
import '../domain/breakdown.dart';
import '../domain/care_places.dart';
import '../domain/contacts.dart';
import '../domain/emergency.dart';
import '../domain/intake_time.dart';
import '../domain/lateness.dart';
import '../domain/parameters.dart';
import '../domain/pharmacy.dart';
import '../domain/photo_use.dart';
import '../domain/pill_box.dart';
import '../domain/pill_contents.dart';
import '../domain/reminders.dart';
import '../domain/renewal.dart';
import '../domain/rescue_kit.dart';
import '../domain/rhythm.dart';
import '../domain/setup.dart';
import 'tables.dart';

export 'tables.dart';

part 'boxes_store.dart';
part 'database.g.dart';
part 'drugs_store.dart';
part 'intake_with_drugs.dart';
part 'intakes_store.dart';
part 'marks_store.dart';
part 'migrations.dart';
part 'pharmacy_store.dart';
part 'pill_box_store.dart';
part 'settings_store.dart';
part 'tracking_store.dart';

@DriftDatabase(
  tables: [
    Drugs,
    DrugBoxes,
    Intakes,
    IntakeDrugs,
    IntakeBoxes,
    History,
    Settings,
    Measurements,
    CustomParameters,
    Appointments,
    DoseSteps,
    PharmacyOrders,
    ScannedCodes,
    AsNeededDoses,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  /// Opens the on-device database [file], encrypted with [key] (SQLite3MultipleCiphers).
  factory AppDatabase.encrypted(File file, String key) => AppDatabase(
    driftDatabase(
      name: 'neovie',
      native: DriftNativeOptions(
        databasePath: () async => file.path,
        setup: (db) => configureConnection(db, key),
      ),
    ),
  );

  @override
  int get schemaVersion => currentSchemaVersion;

  static const currentSchemaVersion = 18;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, from, to) async {
      // alterTable re-creates tables: foreign keys must be off outside the transaction.
      await customStatement('PRAGMA foreign_keys = OFF');
      await transaction(() => _upgrade(m, from));
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
      // « Ma zone » was removed: its limits are not kept.
      await customStatement("DELETE FROM settings WHERE key LIKE 'zone.%'");
    },
  );

  Future<bool> _exists<T extends HasResultSet, R>(
    ResultSetImplementation<T, R> table,
    Expression<bool> where,
  ) async =>
      await (selectOnly(table)
            ..addColumns([const Constant(1)])
            ..where(where)
            ..limit(1))
          .getSingleOrNull() !=
      null;
}

/// Whether [file] already has the [schemaVersion] of this app version.
bool atCurrentSchema(File file, String key, int schemaVersion) {
  final raw = sqlite3.open(file.path, mode: OpenMode.readOnly);
  try {
    configureConnection(raw, key);
    return raw.select('PRAGMA user_version').first.values.first ==
        schemaVersion;
  } on SqliteException {
    return false;
  } finally {
    raw.close();
  }
}

/// Opens an app connection: the key, then a wait of up to 10 s when another
/// connection (the daily background task, another engine) holds the file.
/// A Dart wait, as SQLite's native one is cut short by signals in tests.
void configureConnection(CommonDatabase db, String key) {
  applyKey(db, key);
  db.busyHandler = (count) {
    sleep(const Duration(milliseconds: 50));
    return count < 200;
  };
}

/// Sets the encryption key; refuses to run on plain SQLite so data is never stored in clear.
void applyKey(CommonDatabase db, String key) {
  if (db.select('PRAGMA cipher').isEmpty) {
    throw StateError(
      'SQLite3MultipleCiphers is not bundled: refusing to open the database.',
    );
  }
  final escaped = key.replaceAll("'", "''");
  db.execute("PRAGMA key = '$escaped'");
}
