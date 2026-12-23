import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart'
    show MaxLengthEnforcement, PlatformException;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart' show ImageSource;
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

import '../data/database.dart';
import '../data/providers.dart';
import '../domain/day.dart';
import '../domain/home_time.dart';
import '../domain/lateness.dart';
import '../domain/ocr/layout.dart';
import '../domain/photo_use.dart';
import '../domain/reminders.dart' show lateDelay;
import '../l10n/app_localizations.dart';
import '../ocr/document_reader.dart';
import '../ocr/photo.dart';
import 'format.dart';
import 'intake_actions.dart' show delayLabel;
import 'large_text.dart';
import 'screen_title.dart';
import 'stripe_banner.dart';
import 'theme.dart';
import 'zone_names.dart';

const lateChoices = [15, 30, 45, 60];
const veryLateChoices = [60, 90, 120, 180, 240];

/// "Retard important" choices strictly after the "En retard" delay [late].
List<int> veryLateChoicesAfter(int late) => [
  for (final m in veryLateChoices)
    if (m > late) m,
];

/// « En cas d'oubli »: the team's instructions first, then the
/// delays, then an example and the role of each level, folded.
class MissedDoseScreen extends StatelessWidget {
  const MissedDoseScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: ScreenTitle(l10n.settingsMissedDose)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          TeamInstructionsCard(),
          SizedBox(height: 12),
          LateDelaysCard(),
          SizedBox(height: 12),
          LevelsExample(),
        ],
      ),
    );
  }
}

/// « Consignes de votre équipe »: typed or imported, shown in the alerts.
class TeamInstructionsCard extends ConsumerWidget {
  const TeamInstructionsCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final protocol = ref.watch(missedDoseProtocolProvider).value ?? '';
    return Card(
      key: const Key('teamInstructions'),
      margin: EdgeInsets.zero,
      color: scheme.surfaceContainerHigh,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.instructionsTitle, style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            if (protocol.isEmpty)
              Text(l10n.instructionsEmpty)
            else
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(protocol),
              ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.tonalIcon(
                  key: const Key('instructionsEdit'),
                  icon: const Icon(Symbols.edit_rounded),
                  label: Text(
                    protocol.isEmpty
                        ? l10n.instructionsType
                        : l10n.instructionsModify,
                  ),
                  onPressed: () => editInstructions(context, ref, protocol),
                ),
                OutlinedButton.icon(
                  key: const Key('instructionsImport'),
                  icon: const Icon(Symbols.download_rounded),
                  label: Text(l10n.instructionsImport),
                  onPressed: () => importInstructions(context, ref),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Full page to type or check the instructions before they are saved.
Future<void> editInstructions(
  BuildContext context,
  WidgetRef ref,
  String initial, {
  bool imported = false,
  bool morePages = false,
}) async {
  final text = await Navigator.of(context, rootNavigator: true).push<String>(
    MaterialPageRoute(
      builder: (_) => _InstructionsEditor(
        initial: initial,
        imported: imported,
        morePages: morePages,
      ),
    ),
  );
  if (text == null) return;
  await ref.read(databaseProvider).setMissedDoseProtocol(text.trim());
  if (context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context).protocolSaved)),
    );
  }
}

class _InstructionsEditor extends StatefulWidget {
  const _InstructionsEditor({
    required this.initial,
    required this.imported,
    required this.morePages,
  });
  final String initial;
  final bool imported;
  final bool morePages;

  @override
  State<_InstructionsEditor> createState() => _InstructionsEditorState();
}

class _InstructionsEditorState extends State<_InstructionsEditor> {
  late final _text = TextEditingController(text: widget.initial)
    ..addListener(() => setState(() {}));

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final length = _text.text.trim().characters.length;
    final tooLong = length > maxProtocolLength;
    return Scaffold(
      appBar: AppBar(title: ScreenTitle(l10n.instructionsTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (widget.morePages) const MorePagesNotice(),
          Text(
            widget.imported ? l10n.instructionsCheckRead : l10n.protocolDetail,
            style: theme.textTheme.bodyLarge,
          ),
          const SizedBox(height: 12),
          TextField(
            key: const Key('instructionsText'),
            controller: _text,
            autofocus: !widget.imported,
            minLines: 6,
            maxLines: null,
            maxLength: maxProtocolLength,
            maxLengthEnforcement: MaxLengthEnforcement.none,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              hintText: l10n.protocolHint,
              border: const OutlineInputBorder(),
              counterText: tooLong ? '' : null,
              errorText: tooLong
                  ? l10n.instructionsTooLong(length, maxProtocolLength)
                  : null,
              errorMaxLines: 3,
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                  ),
                  onPressed: () => Navigator.pop(context),
                  child: Text(l10n.cancel),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  key: const Key('instructionsSave'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                  ),
                  onPressed: tooLong
                      ? null
                      : () => Navigator.pop(context, _text.text),
                  child: Text(l10n.save),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

enum _Source { camera, gallery, pdf }

/// « Importer »: a photo, an image or a PDF, read on the phone, then checked
/// in the editor before saving.
Future<void> importInstructions(BuildContext context, WidgetRef ref) =>
    oneReadAtATime(() => _importInstructions(context, ref));

Future<void> _importInstructions(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context);
  final source = await showModalBottomSheet<_Source>(
    context: context,
    showDragHandle: true,
    builder: (sheet) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              l10n.instructionsImportTitle,
              style: Theme.of(sheet).textTheme.titleMedium,
            ),
          ),
          ListTile(
            leading: const Icon(Symbols.photo_camera_rounded),
            title: Text(l10n.importTakePhoto),
            subtitle: Text(l10n.importTakePhotoDetail),
            onTap: () => Navigator.pop(sheet, _Source.camera),
          ),
          ListTile(
            leading: const Icon(Symbols.image_rounded),
            title: Text(l10n.importPickImage),
            subtitle: Text(l10n.importPickImageDetail),
            onTap: () => Navigator.pop(sheet, _Source.gallery),
          ),
          ListTile(
            leading: const Icon(Symbols.picture_as_pdf_rounded),
            title: Text(l10n.importPickPdf),
            subtitle: Text(l10n.importPickPdfDetail),
            onTap: () => Navigator.pop(sheet, _Source.pdf),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
            child: Text(
              l10n.readOnPhone,
              style: Theme.of(sheet).textTheme.bodySmall,
            ),
          ),
        ],
      ),
    ),
  );
  if (source == null || !context.mounted) return;
  final picker = ref.read(photoPickerProvider);
  final db = ref.read(databaseProvider);
  await reviewInstructions(context, ref, () async {
    if (source != _Source.pdf) {
      return pickPhoto(
        picker,
        db,
        PhotoUse.instructions,
        source == _Source.camera ? ImageSource.camera : ImageSource.gallery,
      );
    }
    final picked = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['pdf'],
    );
    if (picked.isEmpty) return null;
    final copy = File(
      '${(await getTemporaryDirectory()).path}/neovie_instructions.pdf',
    );
    return copy.writeAsBytes(await picked.first.readAsBytes(), flush: true);
  }, pdf: source == _Source.pdf);
}

/// Text read in the file of [pick], to check in the editor before saving.
Future<void> reviewInstructions(
  BuildContext context,
  WidgetRef ref,
  Future<File?> Function() pick, {
  bool pdf = false,
}) async {
  final l10n = AppLocalizations.of(context);
  final reader = ref.read(documentReaderProvider);
  final purge = ref.read(documentCachePurgeProvider);
  ReadDocument? document;
  try {
    final file = await pick();
    if (file == null) return;
    document = pdf ? await reader.readPdf(file) : await reader.readImage(file);
  } on UnreadablePdf {
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.pdfUnreadable)));
    }
    return;
  } on PlatformException catch (error) {
    // Camera or file access refused: say so, instead of « nothing read ».
    debugPrint('Instructions import: ${error.code}');
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.importAccessFailed)));
    }
    return;
  } catch (error) {
    debugPrint('Instructions not read: ${error.runtimeType}');
  } finally {
    // Picked photos, PDF copy and rendered pages: nothing stays in the cache.
    await purge();
  }
  if (!context.mounted) return;
  final read = document == null ? '' : _text(document).trim();
  if (read.isEmpty) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(l10n.instructionsNothingRead)));
  }
  final current = ref.read(missedDoseProtocolProvider).value ?? '';
  await editInstructions(
    context,
    ref,
    read.isEmpty ? current : read,
    imported: read.isNotEmpty,
    morePages: read.isNotEmpty && document!.morePages,
  );
}

String _text(ReadDocument document) => rowsOf(document.lines).join('\n');

/// « Délais »: the three thresholds, « À valider » until the user validates
/// them (« Valider ces délais » or saving an edit), then the date; the pencil
/// shows − / + and « Revenir aux seuils standards ».
class LateDelaysCard extends ConsumerStatefulWidget {
  const LateDelaysCard({super.key});

  @override
  ConsumerState<LateDelaysCard> createState() => _LateDelaysCardState();
}

class _LateDelaysCardState extends ConsumerState<LateDelaysCard> {
  /// Delays being edited, in minutes; null when not editing.
  (int, int)? _draft;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final delays = ref.watch(lateDelaysProvider).value ?? defaultLateDelays;
    final saved = (delays.late.inMinutes, delays.veryLate.inMinutes);
    final shown = _draft ?? saved;
    final standard = shown == (lateDelay.inMinutes, veryLateDelay.inMinutes);
    final confirmed = ref.watch(lateDelaysConfirmedProvider).value;
    final savedStandard =
        saved == (lateDelay.inMinutes, veryLateDelay.inMinutes);
    Future<void> save((int, int) value) =>
        ref.read(databaseProvider).setLateDelays((
          late: Duration(minutes: value.$1),
          veryLate: Duration(minutes: value.$2),
        ), at: ref.read(clockProvider)());

    Widget row(String label, Widget value) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: largeText(context)
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [Text(label), value],
            )
          : Row(
              children: [
                Expanded(child: Text(label)),
                const SizedBox(width: 8),
                Flexible(child: value),
              ],
            ),
    );
    // A stepper goes under its label when the line is too narrow.
    Widget editRow(String label, Widget stepper) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        runSpacing: 4,
        children: [Text(label), stepper],
      ),
    );
    Widget bold(String t) => Text(
      t,
      textAlign: largeText(context) ? TextAlign.start : TextAlign.end,
      style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
    );
    Widget stepper(
      String key,
      int value,
      List<int> choices,
      void Function(int) set,
    ) {
      final i = choices.indexOf(value);
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton.filledTonal(
            key: Key('${key}Minus'),
            tooltip: l10n.decrease,
            onPressed: i > 0 ? () => set(choices[i - 1]) : null,
            icon: const Icon(Symbols.remove_rounded),
          ),
          SizedBox(
            width: MediaQuery.textScalerOf(context).scale(56),
            child: Center(child: FittedBox(child: bold(delayLabel(value)))),
          ),
          IconButton.filledTonal(
            key: Key('${key}Plus'),
            tooltip: l10n.increase,
            onPressed: i >= 0 && i < choices.length - 1
                ? () => set(choices[i + 1])
                : null,
            icon: const Icon(Symbols.add_rounded),
          ),
        ],
      );
    }

    final draft = _draft;
    return Card(
      key: const Key('lateDelays'),
      margin: EdgeInsets.zero,
      color: scheme.surfaceContainerHigh,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 4, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        l10n.delaysTitle,
                        style: theme.textTheme.titleMedium,
                      ),
                      Container(
                        key: const Key('delaysBadge'),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: confirmed == null
                              ? scheme.tertiaryContainer
                              : scheme.secondaryContainer,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          confirmed == null
                              ? l10n.delaysToValidate
                              : savedStandard
                              ? l10n.delaysValidatedOn(dayMonth(confirmed))
                              : l10n.delaysChangedOn(dayMonth(confirmed)),
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: confirmed == null
                                ? scheme.onTertiaryContainer
                                : scheme.onSecondaryContainer,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (draft == null)
                  IconButton(
                    key: const Key('delaysEdit'),
                    tooltip: l10n.edit,
                    icon: const Icon(Symbols.edit_rounded),
                    onPressed: () => setState(() => _draft = saved),
                  )
                else
                  const SizedBox(height: 48),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  (draft == null ? row : editRow)(
                    l10n.lateAfter,
                    draft == null
                        ? bold(delayLabel(shown.$1))
                        : stepper('late', draft.$1, lateChoices, (m) {
                            setState(() {
                              final after = veryLateChoicesAfter(m);
                              _draft = (
                                m,
                                draft.$2 > m ? draft.$2 : after.first,
                              );
                            });
                          }),
                  ),
                  (draft == null ? row : editRow)(
                    l10n.veryLateAfter,
                    draft == null
                        ? bold(delayLabel(shown.$2))
                        : stepper(
                            'veryLate',
                            draft.$2,
                            veryLateChoicesAfter(draft.$1),
                            (m) => setState(() => _draft = (draft.$1, m)),
                          ),
                  ),
                  row(l10n.missedAfterLabel, bold(l10n.missedAfterValue)),
                  TextButton.icon(
                    key: const Key('delaysHelp'),
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      alignment: Alignment.centerLeft,
                    ),
                    onPressed: () => _explain(context, draft ?? shown),
                    icon: const Icon(Symbols.info_rounded),
                    label: Text(l10n.delaysHelp),
                  ),
                  if (draft == null && confirmed == null) ...[
                    const SizedBox(height: 8),
                    Text(
                      l10n.delaysCheckWithTeam,
                      style: theme.textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 8),
                    FilledButton.icon(
                      key: const Key('delaysConfirm'),
                      onPressed: () => save(saved),
                      icon: const Icon(Symbols.check_rounded),
                      label: Text(l10n.delaysConfirm),
                    ),
                  ],
                  if (draft != null) ...[
                    const SizedBox(height: 4),
                    TextButton(
                      key: const Key('delaysReset'),
                      onPressed: standard
                          ? null
                          : () => setState(
                              () => _draft = (
                                lateDelay.inMinutes,
                                veryLateDelay.inMinutes,
                              ),
                            ),
                      child: Text(l10n.delaysReset),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: () => setState(() => _draft = null),
                          child: Text(l10n.cancel),
                        ),
                        FilledButton(
                          key: const Key('delaysSave'),
                          onPressed: () async {
                            await save(draft);
                            if (mounted) setState(() => _draft = null);
                          },
                          child: Text(l10n.save),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// What each delay does, with the values being shown or chosen.
Future<void> _explain(BuildContext context, (int, int) delays) {
  final l10n = AppLocalizations.of(context);
  final text = Theme.of(context).textTheme;
  Widget entry(String title, String role) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: text.titleSmall),
        const SizedBox(height: 2),
        Text(role, style: text.bodyMedium),
      ],
    ),
  );
  return showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(l10n.delaysHelp),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            entry('${l10n.lateAfter} ${delayLabel(delays.$1)}', l10n.roleLate),
            entry(
              '${l10n.veryLateAfter} ${delayLabel(delays.$2)}',
              l10n.roleVeryLate,
            ),
            entry(
              '${l10n.missedAfterLabel} ${l10n.missedAfterValue}',
              l10n.roleMissed,
            ),
            Text(l10n.delaysHelpNote, style: text.bodySmall),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.close),
        ),
      ],
    ),
  );
}

/// Folded: an example intake on a time line and the message of each level.
class LevelsExample extends ConsumerWidget {
  const LevelsExample({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final status = StatusColors.of(context);
    final delays = ref.watch(lateDelaysProvider).value ?? defaultLateDelays;
    final intakes = ref.watch(intakesProvider).value ?? const [];
    final now = ref.read(clockProvider)();
    final today = DateTime(now.year, now.month, now.day);
    final example = intakes.firstOrNull;
    final home = example?.home ?? HomeTime.phone;
    final scheduled = example == null
        ? DateTime(today.year, today.month, today.day, 8)
        : example.timeOn(today);
    final forget = example == null
        ? const Duration(hours: 6)
        : forgetAfter(example, scheduled, intakes);
    final steps = [
      (
        at: scheduled,
        color: scheme.primary,
        filled: true,
        title: l10n.tierPlanned,
        text: null as String?,
      ),
      (
        at: scheduled.add(delays.late),
        color: status.late,
        filled: false,
        title: l10n.lateState,
        text: l10n.roleLate,
      ),
      (
        at: scheduled.add(delays.veryLate),
        color: status.late,
        filled: false,
        title: l10n.veryLateAlertTitle,
        text: l10n.roleVeryLate,
      ),
      (
        at: scheduled.add(forget),
        color: scheme.error,
        filled: false,
        title: l10n.tierMissed,
        text: l10n.roleMissed,
      ),
    ];
    return Card(
      margin: EdgeInsets.zero,
      color: scheme.surfaceContainerHigh,
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        key: const Key('levelsExample'),
        shape: const Border(),
        collapsedShape: const Border(),
        title: Text(l10n.levelsExampleTitle),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.exampleIntake(zonedTime(l10n, scheduled, home)),
            style: theme.textTheme.titleSmall,
          ),
          const SizedBox(height: 12),
          for (final s in steps)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: MediaQuery.textScalerOf(context).scale(48),
                    child: Text(
                      timeOf(s.at),
                      maxLines: 1,
                      softWrap: false,
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Icon(
                    s.filled
                        ? Symbols.radio_button_checked_rounded
                        : Symbols.radio_button_unchecked_rounded,
                    color: s.color,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.title,
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: s.filled ? null : s.color,
                          ),
                        ),
                        if (s.text case final t?) Text(t),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
