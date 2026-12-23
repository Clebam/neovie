import 'dart:async';
import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

import 'app.dart';
import 'data/database.dart';
import 'data/database_key.dart';
import 'data/providers.dart';
import 'data/startup.dart';
import 'data/suggestions.dart';
import 'ocr/document_reader.dart';
import 'reminders/background.dart';
import 'reminders/providers.dart';
import 'reminders/service.dart';
import 'ui/backup_section.dart';
import 'ui/startup_error_screen.dart';
import 'ui/unsaved_change.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  PlatformDispatcher.instance.onError = onUncaughtError;
  unawaited(purgeCacheFolder('backup'));
  // Only at start: the receiving app may still read it after the share sheet.
  unawaited(purgeCacheFolder('share_plus'));
  final recovery = StartupRecovery(
    directory: await getApplicationSupportDirectory(),
    keys: const SecureKeyStore(),
  );
  switch (await recovery.open()) {
    case StartupReady(:final db):
      await _runApp(db);
    case StartupFailed():
      unawaited(purgeDocumentCache());
      runApp(
        StartupErrorApp(
          onRestore: (copy, password) async =>
              _runApp(await recovery.restore(copy, password)),
          onReset: () async => _runApp(await recovery.reset()),
        ),
      );
  }
}

Future<void> _runApp(AppDatabase db) async {
  // Photos left behind by a crash or a kill, except the one of askLostPhoto.
  if (await db.pendingPhoto() == null) unawaited(purgeDocumentCache());
  final catalog = DrugCatalog.fromJson(
    await rootBundle.loadString('assets/drugs.json'),
  );
  final reminders = AndroidReminders();
  await reminders.init();
  await registerDailyReplan();
  final onboarding = await db.onboardingNeeded();
  runApp(
    ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
        drugCatalogProvider.overrideWithValue(catalog),
        remindersProvider.overrideWithValue(reminders),
      ],
      child: NeovieApp(onboarding: onboarding),
    ),
  );
}
