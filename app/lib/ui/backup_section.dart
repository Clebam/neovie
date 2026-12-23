import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../data/backup.dart';
import '../data/database.dart';
import '../data/providers.dart';
import '../l10n/app_localizations.dart';

/// Settings section: export an encrypted backup, restore one.
class BackupSection extends ConsumerStatefulWidget {
  const BackupSection({super.key});

  @override
  ConsumerState<BackupSection> createState() => _BackupSectionState();
}

class _BackupSectionState extends ConsumerState<BackupSection> {
  bool _busy = false;

  void _show(String message) =>
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));

  Future<void> _run(Future<void> Function() action) async {
    setState(() => _busy = true);
    try {
      await action();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Encrypted backup, then saved through the Android file dialog or shared.
  Future<void> _export({required bool share}) async {
    final l10n = AppLocalizations.of(context);
    final password = await askBackupPassword(context, confirm: true);
    if (password == null) return;
    await _run(() async {
      try {
        final now = DateTime.now();
        String two(int n) => n.toString().padLeft(2, '0');
        // Time in the name: a second save the same day keeps the extension.
        final name =
            'neovie-${now.year}-${two(now.month)}-${two(now.day)}-${two(now.hour)}${two(now.minute)}.neovie';
        final file = File('${(await backupWorkDir()).path}/$name');
        final db = ref.read(databaseProvider);
        await exportBackup(db, file, password);
        if (share) {
          final result = await SharePlus.instance.share(
            ShareParams(
              files: [XFile(file.path, mimeType: 'application/octet-stream')],
              subject: l10n.backupShareSubject,
            ),
          );
          // Closing the share sheet saves nothing.
          if (result.status != ShareResultStatus.dismissed) {
            await db.setLastBackup(now);
          }
          // share_plus shares its own copy.
          await file.delete();
          return;
        }
        final bytes = await file.readAsBytes();
        await file.delete();
        final saved = await FilePicker.saveFile(fileName: name, bytes: bytes);
        if (saved != null) await db.setLastBackup(now);
        if (saved != null && mounted) _show(l10n.backupSaved);
      } catch (e) {
        if (mounted) _show(l10n.backupFailed(e.runtimeType.toString()));
      }
    });
  }

  Future<void> _restore() async {
    final l10n = AppLocalizations.of(context);
    final db = ref.read(databaseProvider);
    final restored = await pickAndRestoreBackup(
      context,
      confirmTitle: l10n.backupRestoreConfirmTitle,
      confirmMessage: l10n.backupRestoreConfirmMessage,
      confirmLabel: l10n.replace,
      run: _run,
      restore: (file, password) => restoreBackup(db, file, password),
    );
    if (restored && mounted) _show(l10n.backupRestored);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      children: [
        if (_busy) const LinearProgressIndicator(),
        ListTile(
          key: const Key('backupSave'),
          leading: const Icon(Symbols.save_rounded),
          title: Text(l10n.backupExport),
          subtitle: Text(l10n.backupExportDetail),
          enabled: !_busy,
          onTap: () => _export(share: false),
        ),
        ListTile(
          key: const Key('backupShare'),
          leading: const Icon(Symbols.share_rounded),
          title: Text(l10n.backupShare),
          subtitle: Text(l10n.backupShareDetail),
          enabled: !_busy,
          onTap: () => _export(share: true),
        ),
        ListTile(
          leading: const Icon(Symbols.restore_rounded),
          title: Text(l10n.backupRestore),
          subtitle: Text(l10n.backupRestoreDetail),
          enabled: !_busy,
          onTap: _restore,
        ),
      ],
    );
  }
}

/// Deletes the cache folder [name], left by a backup, a pick or a share.
Future<void> purgeCacheFolder(String name) async {
  try {
    final dir = Directory('${(await getTemporaryDirectory()).path}/$name');
    if (await dir.exists()) await dir.delete(recursive: true);
  } catch (_) {
    // Locked or no cache folder: purged again at the next start.
  }
}

/// Temporary folder for backup files, emptied on each call.
Future<Directory> backupWorkDir() async {
  final dir = Directory('${(await getTemporaryDirectory()).path}/backup');
  if (await dir.exists()) await dir.delete(recursive: true);
  return dir.create(recursive: true);
}

/// Picks a backup file, asks for confirmation, then asks the password until
/// [restore] accepts it. [restore] gets a copy of the file. True once restored.
Future<bool> pickAndRestoreBackup(
  BuildContext context, {
  required String confirmTitle,
  required String confirmMessage,
  required String confirmLabel,
  required Future<void> Function(Future<void> Function() action) run,
  required Future<void> Function(File copy, String password) restore,
}) async {
  final l10n = AppLocalizations.of(context);
  void show(String message) =>
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
  final picked = await FilePicker.pickFiles();
  if (picked.isEmpty) return false;
  final Uint8List bytes;
  try {
    // A real backup is well under 1 MB; refuse anything absurd before reading it.
    if ((await picked.first.length() ?? 0) > 50 * 1024 * 1024) {
      if (context.mounted) show(l10n.backupTooLarge);
      return false;
    }
    bytes = await picked.first.readAsBytes();
  } finally {
    await purgeCacheFolder('file_picker');
  }
  if (!context.mounted) return false;
  final replace = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(confirmTitle),
      content: Text(confirmMessage),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  if (replace != true || !context.mounted) return false;
  String? error;
  while (true) {
    if (!context.mounted) return false;
    final password = await askBackupPassword(
      context,
      confirm: false,
      error: error,
    );
    if (password == null) return false;
    var retry = false;
    var restored = false;
    await run(() async {
      try {
        final file = File('${(await backupWorkDir()).path}/restore.neovie');
        await file.writeAsBytes(bytes);
        try {
          await restore(file, password);
          restored = true;
        } finally {
          await file.delete().catchError((_) => file);
        }
      } on BackupException catch (e) {
        if (e.failure == BackupFailure.wrongPasswordOrFile) {
          error = l10n.backupWrongPassword;
          retry = true;
        } else if (context.mounted) {
          show(l10n.backupNewerVersion);
        }
      } catch (e) {
        if (context.mounted) show(l10n.backupFailed(e.runtimeType.toString()));
      }
    });
    if (!retry) return restored;
  }
}

/// Asks for the backup password, twice when [confirm]; null if cancelled.
Future<String?> askBackupPassword(
  BuildContext context, {
  required bool confirm,
  String? error,
}) => showDialog<String>(
  context: context,
  builder: (_) => _PasswordDialog(confirm: confirm, error: error),
);

class _PasswordDialog extends StatefulWidget {
  const _PasswordDialog({required this.confirm, this.error});

  final bool confirm;
  final String? error;

  @override
  State<_PasswordDialog> createState() => _PasswordDialogState();
}

class _PasswordDialogState extends State<_PasswordDialog> {
  final _password = TextEditingController();
  final _repeat = TextEditingController();
  String? _error;

  @override
  void initState() {
    super.initState();
    _error = widget.error;
  }

  @override
  void dispose() {
    _password.dispose();
    _repeat.dispose();
    super.dispose();
  }

  void _submit() {
    final l10n = AppLocalizations.of(context);
    final password = _password.text;
    if (widget.confirm && password.length < minBackupPasswordLength) {
      setState(
        () => _error = l10n.backupPasswordTooShort(minBackupPasswordLength),
      );
    } else if (widget.confirm && password != _repeat.text) {
      setState(() => _error = l10n.backupPasswordMismatch);
    } else if (password.isNotEmpty) {
      Navigator.pop(context, password);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.backupPasswordTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (widget.confirm) Text(l10n.backupPasswordExportDetail),
            TextField(
              key: const Key('backupPassword'),
              controller: _password,
              obscureText: true,
              autofocus: true,
              decoration: InputDecoration(labelText: l10n.backupPassword),
              onSubmitted: widget.confirm ? null : (_) => _submit(),
            ),
            if (widget.confirm)
              TextField(
                key: const Key('backupPasswordRepeat'),
                controller: _repeat,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: l10n.backupPasswordConfirm,
                ),
                onSubmitted: (_) => _submit(),
              ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(onPressed: _submit, child: Text(l10n.confirm)),
      ],
    );
  }
}
