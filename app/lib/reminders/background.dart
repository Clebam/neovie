import 'dart:ui';

import 'package:flutter/widgets.dart';
import 'package:path_provider/path_provider.dart';
import 'package:workmanager/workmanager.dart';

import '../data/database.dart';
import '../data/database_key.dart';
import '../data/startup.dart';
import '../l10n/app_localizations.dart';
import '../ui/reminders_root.dart';
import 'service.dart';

const _replanTask = 'replan-reminders';

/// Registers the daily task that plans the dated reminders again when the app
/// is not opened (Android may delay it).
/// A failure only loses this safety net: the app still plans when opened.
Future<void> registerDailyReplan() async {
  try {
    await Workmanager().initialize(backgroundDispatcher);
    await Workmanager().registerPeriodicTask(
      _replanTask,
      _replanTask,
      frequency: const Duration(hours: 24),
      existingWorkPolicy: ExistingPeriodicWorkPolicy.update,
    );
  } catch (error) {
    debugPrint('Daily replan not registered: ${error.runtimeType}');
  }
}

@pragma('vm:entry-point')
void backgroundDispatcher() {
  Workmanager().executeTask((task, _) async {
    WidgetsFlutterBinding.ensureInitialized();
    DartPluginRegistrant.ensureInitialized();
    final directory = await getApplicationSupportDirectory();
    final file = StartupRecovery.databaseFileIn(directory);
    final key = await const SecureKeyStore().read();
    // Never create nor migrate the database here: the app does it when opened.
    if (key == null ||
        !file.existsSync() ||
        !atCurrentSchema(file, key, AppDatabase.currentSchemaVersion)) {
      return true;
    }
    final db = AppDatabase.encrypted(file, key);
    try {
      final reminders = AndroidReminders();
      await reminders.init();
      await replanIntakeReminders(
        db,
        reminders,
        reminderTexts(lookupAppLocalizations(const Locale('fr'))),
        DateTime.now(),
      );
    } finally {
      await db.close();
    }
    return true;
  });
}

/// Plans the intake reminders from the database, as the app does when opened.
Future<void> replanIntakeReminders(
  AppDatabase db,
  Reminders reminders,
  ReminderTexts texts,
  DateTime now,
) async {
  final start = DateTime(now.year, now.month, now.day - 1);
  await reminders.sync(
    intakes: await db.watchIntakes().first,
    history: await db.historyBetween(
      start,
      DateTime(start.year, start.month, start.day + 9),
    ),
    globalLevel: await db.watchGlobalReminderLevel().first,
    texts: texts,
    alarmSound: await db.watchAlarmSound().first,
  );
}
