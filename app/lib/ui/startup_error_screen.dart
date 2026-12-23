import 'dart:io';

import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import 'backup_section.dart';
import 'theme.dart';

/// Shown instead of the app when the database cannot be opened.
class StartupErrorApp extends StatelessWidget {
  const StartupErrorApp({
    super.key,
    required this.onRestore,
    required this.onReset,
  });

  /// Restores [copy] with [password]; throws BackupException when refused.
  final Future<void> Function(File copy, String password) onRestore;

  /// Erases all data and starts again with an empty database.
  final Future<void> Function() onReset;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('fr'),
      theme: buildTheme(),
      home: StartupErrorScreen(onRestore: onRestore, onReset: onReset),
    );
  }
}

class StartupErrorScreen extends StatefulWidget {
  const StartupErrorScreen({
    super.key,
    required this.onRestore,
    required this.onReset,
  });

  final Future<void> Function(File copy, String password) onRestore;
  final Future<void> Function() onReset;

  @override
  State<StartupErrorScreen> createState() => _StartupErrorScreenState();
}

class _StartupErrorScreenState extends State<StartupErrorScreen> {
  bool _busy = false;

  Future<void> _run(Future<void> Function() action) async {
    setState(() => _busy = true);
    try {
      await action();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _restore() async {
    final l10n = AppLocalizations.of(context);
    await pickAndRestoreBackup(
      context,
      confirmTitle: l10n.startupRestoreConfirmTitle,
      confirmMessage: l10n.startupRestoreConfirmMessage,
      confirmLabel: l10n.replace,
      run: _run,
      restore: widget.onRestore,
    );
  }

  Future<void> _reset() async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => const _ResetDialog(),
    );
    if (confirmed != true || !mounted) return;
    await _run(() async {
      try {
        await widget.onReset();
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(l10n.backupFailed(e.runtimeType.toString())),
            ),
          );
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            if (_busy) const LinearProgressIndicator(),
            const SizedBox(height: 24),
            Icon(
              Symbols.lock_rounded,
              size: 48,
              color: theme.colorScheme.error,
            ),
            const SizedBox(height: 16),
            Semantics(
              header: true,
              child: Text(
                l10n.startupErrorTitle,
                style: theme.textTheme.headlineSmall,
              ),
            ),
            const SizedBox(height: 16),
            Text(l10n.startupErrorMessage, style: theme.textTheme.bodyLarge),
            const SizedBox(height: 12),
            Text(l10n.startupErrorChoice, style: theme.textTheme.bodyLarge),
            const SizedBox(height: 32),
            FilledButton.icon(
              onPressed: _busy ? null : _restore,
              icon: const Icon(Symbols.restore_rounded),
              label: Text(l10n.backupRestore),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _busy ? null : _reset,
              icon: const Icon(Symbols.delete_forever_rounded),
              label: Text(l10n.startupReset),
            ),
          ],
        ),
      ),
    );
  }
}

class _ResetDialog extends StatefulWidget {
  const _ResetDialog();

  @override
  State<_ResetDialog> createState() => _ResetDialogState();
}

class _ResetDialogState extends State<_ResetDialog> {
  bool _understood = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return AlertDialog(
      title: Text(l10n.startupResetTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.startupResetMessage),
            const SizedBox(height: 12),
            CheckboxListTile(
              key: const Key('resetUnderstood'),
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              value: _understood,
              onChanged: (v) => setState(() => _understood = v ?? false),
              title: Text(l10n.startupResetCheck),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: scheme.error,
            foregroundColor: scheme.onError,
          ),
          onPressed: _understood ? () => Navigator.pop(context, true) : null,
          child: Text(l10n.startupResetConfirm),
        ),
      ],
    );
  }
}
