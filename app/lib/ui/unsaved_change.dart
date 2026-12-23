import 'package:drift/drift.dart' show CouldNotRollBackException;
import 'package:drift/isolate.dart' show DriftRemoteException;
import 'package:material_ui/material_ui.dart';
import 'package:sqlite3/common.dart' show SqliteException;

import '../l10n/app_localizations.dart';

/// Shows a message from outside the widgets.
final messengerKey = GlobalKey<ScaffoldMessengerState>();

/// Handler of the uncaught errors: says when a change could not be saved.
/// Returns false so that Flutter still logs the error.
bool onUncaughtError(Object error, StackTrace stack) {
  final messenger = messengerKey.currentState;
  if (messenger != null && _fromDatabase(error)) {
    messenger
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(messenger.context).unsavedChange),
          duration: const Duration(seconds: 10),
          showCloseIcon: true,
        ),
      );
  }
  return false;
}

/// A full storage fails the rollback too.
bool _fromDatabase(Object error) =>
    error is SqliteException ||
    error is DriftRemoteException ||
    error is CouldNotRollBackException;
