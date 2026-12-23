import 'dart:io';
import 'dart:ui' as ui;

import 'package:file_picker/file_picker.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../data/database.dart';
import '../data/providers.dart';
import '../domain/zip.dart';
import '../l10n/app_localizations.dart';
import 'delete_actions.dart';
import 'format.dart';
import 'screen_title.dart';

/// Commit the APK was built from (`--dart-define=GIT_COMMIT=…`).
const buildCommit = String.fromEnvironment('GIT_COMMIT', defaultValue: 'dev');

/// Development build (`--dart-define=NEOVIE_DEV=true`): « Signaler un
/// problème » is offered; never in a store build.
final devToolsProvider = Provider<bool>(
  (ref) => const bool.fromEnvironment('NEOVIE_DEV'),
);

/// Around the whole app: what the screenshot of a report shows.
final reportBoundaryKey = GlobalKey();

/// Folder of the reports; tests override it.
final reportsDirProvider = FutureProvider<Directory>((ref) async {
  final dir = Directory(
    '${(await getApplicationDocumentsDirectory()).path}/reports',
  );
  return dir.create(recursive: true);
});

/// Report files not sent yet, newest first.
final reportsProvider = FutureProvider<List<File>>((ref) async {
  final dir = await ref.watch(reportsDirProvider.future);
  return _filesOf(dir);
});

/// Reports already shared once, kept until « Supprimer les signalements
/// envoyés ».
final sentReportsProvider = FutureProvider<List<File>>((ref) async {
  final dir = await ref.watch(reportsDirProvider.future);
  return _filesOf(Directory('${dir.path}/sent'));
});

List<File> _filesOf(Directory dir) =>
    !dir.existsSync()
          ? const []
          : [
              for (final f in dir.listSync())
                if (f is File) f,
            ]
      ..sort((a, b) => b.path.compareTo(a.path));

String _two(int n) => n.toString().padLeft(2, '0');

/// One zip of [files] (texts and screenshots), written next to the reports.
Future<File> zipReports(Directory dir, List<File> files, DateTime at) async {
  final out = Directory('${dir.path}/zip');
  if (out.existsSync()) out.deleteSync(recursive: true);
  out.createSync();
  final name =
      'neovie-signalements-${at.year}-${_two(at.month)}-${_two(at.day)}-'
      '${_two(at.hour)}${_two(at.minute)}.zip';
  final bytes = zipStore({
    for (final f in files) f.uri.pathSegments.last: await f.readAsBytes(),
  }, at);
  return File('${out.path}/$name').writeAsBytes(bytes);
}

/// Moves [files] to the « sent » folder once shared.
Future<void> markReportsSent(Directory dir, List<File> files) async {
  final sent = Directory('${dir.path}/sent')..createSync();
  for (final f in files) {
    await f.rename('${sent.path}/${f.uri.pathSegments.last}');
  }
}

/// Text of a report file.
String reportText({
  required DateTime at,
  required String screen,
  required String description,
  required bool screenshot,
}) => [
  'Néovie – signalement',
  'Date : ${shortDateTime(at)}',
  'Écran : $screen',
  'Version : $buildCommit',
  'Capture : ${screenshot ? 'oui' : 'non'}',
  '',
  description.trim(),
  '',
].join('\n');

/// Counts the dialogs and sheets open on the navigators it observes: the
/// report button hides while one is open. One instance per navigator.
class PopupObserver extends NavigatorObserver {
  static final open = ValueNotifier<int>(0);
  static int _count = 0;

  void _change(Route<dynamic>? route, int delta) {
    if (route is! PopupRoute) return;
    _count = _count + delta < 0 ? 0 : _count + delta;
    // Called during the navigator's build: notify after the frame.
    SchedulerBinding.instance.addPostFrameCallback((_) => open.value = _count);
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _change(route, 1);

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _change(route, -1);

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _change(route, -1);

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    _change(oldRoute, -1);
    _change(newRoute, 1);
  }
}

/// Small button on every screen, when enabled in the settings. One report at a
/// time: taps are ignored while one is being made; hidden over a dialog.
class ReportButton extends ConsumerStatefulWidget {
  const ReportButton({super.key, required this.router});
  final GoRouter router;

  @override
  ConsumerState<ReportButton> createState() => _ReportButtonState();
}

class _ReportButtonState extends ConsumerState<ReportButton> {
  bool _busy = false;

  /// Hidden while the window is captured.
  bool _capturing = false;

  @override
  Widget build(BuildContext context) {
    if (!ref.watch(devToolsProvider) ||
        ref.watch(reportButtonProvider).value != true) {
      return const SizedBox.shrink();
    }
    final l10n = AppLocalizations.of(context);
    return ValueListenableBuilder(
      valueListenable: PopupObserver.open,
      builder: (context, open, _) => open > 0 && !_busy
          ? const SizedBox.shrink()
          : Positioned(
              left: 0,
              bottom: MediaQuery.paddingOf(context).bottom + 96,
              child: Opacity(
                opacity: _capturing ? 0 : 0.7,
                child: Material(
                  color: Theme.of(context).colorScheme.tertiaryContainer,
                  borderRadius: const BorderRadius.horizontal(
                    right: Radius.circular(20),
                  ),
                  child: InkWell(
                    key: const Key('reportProblem'),
                    borderRadius: const BorderRadius.horizontal(
                      right: Radius.circular(20),
                    ),
                    // Still absorbs taps while busy (_report ignores them).
                    onTap: _report,
                    child: Semantics(
                      label: l10n.reportProblem,
                      button: true,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(6, 8, 8, 8),
                        child: _busy
                            ? const SizedBox.square(
                                dimension: 22,
                                child: Padding(
                                  padding: EdgeInsets.all(2),
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                  ),
                                ),
                              )
                            : const Icon(Symbols.bug_report_rounded, size: 22),
                      ),
                    ),
                  ),
                ),
              ),
            ),
    );
  }

  Future<void> _report() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final router = widget.router;
      final screen = router.routerDelegate.currentConfiguration.uri.toString();
      await _animationsDone();
      setState(() => _capturing = true);
      await SchedulerBinding.instance.endOfFrame;
      // Lets the frame without the button reach the screen.
      await Future<void>.delayed(const Duration(milliseconds: 80));
      final png = await pickCapture(_windowCapture, _screenshot);
      if (mounted) setState(() => _capturing = false);
      final context = router.routerDelegate.navigatorKey.currentContext;
      if (context == null || !context.mounted) return;
      await reportProblem(context, ref, screen: screen, png: png);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
}

/// Waits for the running animations (page transition, ripple) to end, at
/// most about 1.5 s: a capture taken mid-transition comes out scrambled.
Future<void> _animationsDone() async {
  final binding = SchedulerBinding.instance;
  for (var i = 0; i < 90 && binding.transientCallbackCount > 0; i++) {
    await binding.endOfFrame;
  }
}

const _settings = MethodChannel('neovie/settings');

/// What Android shows on screen (never a half-drawn frame); null when not available.
Future<List<int>?> _windowCapture() async {
  try {
    return await _settings.invokeMethod<Uint8List>('captureWindow');
  } on PlatformException {
    return null;
  } on MissingPluginException {
    return null;
  }
}

/// [window] unless it fails or comes out fully transparent, else [fallback].
Future<List<int>?> pickCapture(
  Future<List<int>?> Function() window,
  Future<List<int>?> Function() fallback,
) async {
  final png = await window();
  if (png != null && !await isBlankImage(png)) return png;
  return fallback();
}

/// True when [png] can't be decoded or every pixel is fully transparent.
Future<bool> isBlankImage(List<int> png) async {
  try {
    final codec = await ui.instantiateImageCodec(Uint8List.fromList(png));
    final image = (await codec.getNextFrame()).image;
    final data = await image.toByteData();
    image.dispose();
    if (data == null) return true;
    for (var i = 3; i < data.lengthInBytes; i += 4) {
      if (data.getUint8(i) != 0) return false;
    }
    return true;
  } catch (_) {
    return true;
  }
}

/// Fallback: the Flutter layer tree (scrambled if taken mid-animation).
Future<List<int>?> _screenshot() async {
  try {
    final boundary =
        reportBoundaryKey.currentContext?.findRenderObject()
            as RenderRepaintBoundary?;
    if (boundary == null) return null;
    final image = await boundary.toImage(pixelRatio: 1.5);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    return data?.buffer.asUint8List();
  } catch (_) {
    return null;
  }
}

/// Asks the description, then saves the report (and the screenshot).
Future<void> reportProblem(
  BuildContext context,
  WidgetRef ref, {
  required String screen,
  List<int>? png,
}) async {
  final l10n = AppLocalizations.of(context);
  final text = TextEditingController();
  var attach = png != null;
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) => AlertDialog(
        key: const Key('reportDialog'),
        icon: const Icon(Symbols.bug_report_rounded),
        title: Text(l10n.reportProblem),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                key: const Key('reportText'),
                controller: text,
                autofocus: true,
                minLines: 3,
                maxLines: 8,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  hintText: l10n.reportHint,
                  border: const OutlineInputBorder(),
                ),
              ),
              if (png != null)
                CheckboxListTile(
                  key: const Key('reportAttach'),
                  contentPadding: EdgeInsets.zero,
                  value: attach,
                  title: Text(l10n.reportAttachScreen),
                  onChanged: (v) => setState(() => attach = v ?? false),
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
            key: const Key('reportSave'),
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.save),
          ),
        ],
      ),
    ),
  );
  final description = text.text;
  // The dialog still uses the field during its closing animation.
  Future<void>.delayed(const Duration(seconds: 1), text.dispose);
  if (ok != true || description.trim().isEmpty) return;
  final at = ref.read(clockProvider)();
  final dir = await ref.read(reportsDirProvider.future);
  final name =
      'neovie-signalement-${at.year}-${_two(at.month)}-${_two(at.day)}-'
      '${_two(at.hour)}${_two(at.minute)}${_two(at.second)}';
  final withScreen = attach && png != null;
  await File('${dir.path}/$name.txt').writeAsString(
    reportText(
      at: at,
      screen: screen,
      description: description,
      screenshot: withScreen,
    ),
  );
  if (withScreen) await File('${dir.path}/$name.png').writeAsBytes(png);
  ref.invalidate(reportsProvider);
  if (context.mounted) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(l10n.reportSaved)));
  }
}

/// Settings « Signaler un problème »: the button switch, the new reports
/// sent all at once in one zip through Android's share sheet, then kept as
/// « envoyés » until deleted.
class ReportsScreen extends ConsumerWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final files = ref.watch(reportsProvider).value ?? const <File>[];
    final sent = ref.watch(sentReportsProvider).value ?? const <File>[];
    int count(List<File> l) => l.where((f) => f.path.endsWith('.txt')).length;

    Future<void> share(List<File> list, {bool resend = false}) async {
      final dir = await ref.read(reportsDirProvider.future);
      final zip = await zipReports(dir, list, ref.read(clockProvider)());
      final result = await SharePlus.instance.share(
        ShareParams(
          files: [XFile(zip.path, mimeType: 'application/zip')],
          subject: l10n.reportsShareSubject,
        ),
      );
      if (resend || result.status != ShareResultStatus.success) return;
      await markReportsSent(dir, list);
      ref
        ..invalidate(reportsProvider)
        ..invalidate(sentReportsProvider);
    }

    // Android's « Enregistrer sous » dialog: no share sheet, so it works
    // when the share targets don't offer Files.
    Future<void> save() async {
      final dir = await ref.read(reportsDirProvider.future);
      final zip = await zipReports(dir, [
        ...files,
        ...sent,
      ], ref.read(clockProvider)());
      final saved = await FilePicker.saveFile(
        fileName: zip.uri.pathSegments.last,
        bytes: await zip.readAsBytes(),
      );
      if (saved == null) return;
      await markReportsSent(dir, files);
      ref
        ..invalidate(reportsProvider)
        ..invalidate(sentReportsProvider);
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.reportsSaved)));
      }
    }

    Future<void> delete(List<File> list, String title) async {
      if (!await confirmDelete(context, title)) return;
      for (final f in list) {
        await f.delete();
      }
      // The last zip holds the same screenshots.
      final zip = Directory(
        '${(await ref.read(reportsDirProvider.future)).path}/zip',
      );
      if (zip.existsSync()) zip.deleteSync(recursive: true);
      ref
        ..invalidate(reportsProvider)
        ..invalidate(sentReportsProvider);
    }

    return Scaffold(
      appBar: AppBar(title: ScreenTitle(l10n.reportProblem)),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          ListTile(subtitle: Text(l10n.reportsHelp)),
          SwitchListTile(
            key: const Key('reportButtonSwitch'),
            title: Text(l10n.reportButtonSetting),
            subtitle: Text(l10n.reportButtonSettingDetail),
            value: ref.watch(reportButtonProvider).value ?? true,
            onChanged: (v) => ref.read(databaseProvider).setReportButton(v),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Symbols.description_rounded),
            title: Text(l10n.reportsCount(count(files))),
            subtitle: sent.isEmpty
                ? null
                : Text(l10n.reportsSentCount(count(sent))),
          ),
          ListTile(
            key: const Key('reportsShare'),
            enabled: files.isNotEmpty,
            leading: const Icon(Symbols.share_rounded),
            title: Text(l10n.reportsShare),
            subtitle: Text(l10n.reportsShareDetail),
            onTap: () => share(files),
          ),
          ListTile(
            key: const Key('reportsSave'),
            enabled: files.isNotEmpty || sent.isNotEmpty,
            leading: const Icon(Symbols.download_rounded),
            title: Text(l10n.reportsSave),
            subtitle: Text(l10n.reportsSaveDetail),
            onTap: save,
          ),
          if (sent.isNotEmpty)
            ListTile(
              key: const Key('reportsResend'),
              leading: const Icon(Symbols.forward_to_inbox_rounded),
              title: Text(l10n.reportsResend),
              subtitle: Text(l10n.reportsShareDetail),
              onTap: () => share(sent, resend: true),
            ),
          if (sent.isNotEmpty)
            ListTile(
              key: const Key('reportsDeleteSent'),
              leading: const Icon(Symbols.delete_sweep_rounded),
              title: Text(l10n.reportsDeleteSent),
              onTap: () => delete(sent, l10n.reportsDeleteSent),
            ),
          ListTile(
            key: const Key('reportsDelete'),
            enabled: files.isNotEmpty || sent.isNotEmpty,
            leading: const Icon(Symbols.delete_rounded),
            title: Text(l10n.reportsDelete),
            onTap: () => delete([...files, ...sent], l10n.reportsDelete),
          ),
        ],
      ),
    );
  }
}
