import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import '../data/providers.dart';
import '../domain/ocr/lab_reading.dart' show normalizeText;
import '../l10n/app_localizations.dart';
import 'box_scan_screen.dart';
import 'format.dart';
import 'screen_title.dart';
import 'steps.dart';

/// A box created from a prescription, with the proposed stock.
class PrescribedBox {
  PrescribedBox({
    required this.boxId,
    required this.drug,
    required this.strength,
    required this.form,
    required this.size,
    required this.count,
  });
  final int boxId;
  final String drug;
  final String strength;
  final String? form;

  /// Units per box: read on the prescription, the drug database or a scan.
  int? size;

  /// Boxes at hand, proposed from the prescription, corrected by the user.
  int count;

  /// Boxes at hand without their content: their stock cannot be followed.
  bool get incomplete => count > 0 && size == null;
}

/// Boxes for [days] of treatment: units a day × days ÷ units per box, rounded
/// up; one box when the use is not known (taken when needed).
int proposedBoxes({
  required double? unitsPerDay,
  required double share,
  required int? size,
  required int days,
}) {
  if (unitsPerDay == null || size == null || size <= 0) return 1;
  final n = (unitsPerDay * share * days / size).ceil();
  return n < 1 ? 1 : n;
}

/// Boxes of [drugIds] as saved, to correct them again.
Future<List<PrescribedBox>> prescribedBoxesOf(
  AppDatabase db,
  List<int> drugIds,
) async => [
  for (final id in drugIds)
    if (await db.drug(id) case final drug?)
      for (final b in await db.boxesOf(id))
        PrescribedBox(
          boxId: b.id,
          drug: drug.name,
          strength: b.strength ?? '',
          form: drug.form,
          size: b.size,
          count: b.openedOn == null
              ? 0
              : 1 +
                    (b.reserve ?? '')
                        .split(',')
                        .where((s) => s.trim().isNotEmpty)
                        .length,
        ),
];

/// « Vos boîtes »: after a prescription is saved, the boxes at hand, proposed
/// from the prescription and confirmed by the user, who may scan a box.
class PrescriptionBoxesScreen extends ConsumerStatefulWidget {
  const PrescriptionBoxesScreen({
    super.key,
    required this.boxes,
    required this.days,
  });
  final List<PrescribedBox> boxes;

  /// Days of treatment, null when the patient does not know them.
  final int? days;

  @override
  ConsumerState<PrescriptionBoxesScreen> createState() =>
      _PrescriptionBoxesScreenState();
}

class _PrescriptionBoxesScreenState
    extends ConsumerState<PrescriptionBoxesScreen> {
  Future<void> _scan(PrescribedBox b) async {
    final l10n = AppLocalizations.of(context);
    final scan = await scanBox(context, ref);
    if (scan == null || !mounted) return;
    final same =
        normalizeText(scan.box.drug.name) == normalizeText(b.drug) ||
        normalizeText(scan.box.drug.inn) == normalizeText(b.drug);
    if (!same || scan.box.variant.strength != b.strength) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            l10n.scanOtherDrug(
              '${scan.box.drug.name} ${scan.box.variant.strength}',
            ),
          ),
        ),
      );
      return;
    }
    if (scan.box.units case final units?) setState(() => b.size = units);
  }

  /// « Unités par boîte à compléter »: true to save the other boxes only.
  Future<bool> _confirmIncomplete(List<PrescribedBox> boxes) async {
    final l10n = AppLocalizations.of(context);
    final save = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.boxSizeMissingTitle),
        content: Text(
          l10n.boxSizeMissingText(
            joinAnd(l10n, [
              for (final b in boxes)
                '${b.drug} ${nbspUnits(b.strength)}'.trim(),
            ]),
          ),
        ),
        actions: [
          TextButton(
            key: const Key('boxSizeSkip'),
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.boxSizeMissingSkip),
          ),
          FilledButton(
            key: const Key('boxSizeFill'),
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.boxSizeMissingFill),
          ),
        ],
      ),
    );
    return save ?? false;
  }

  Future<void> _save() async {
    final incomplete = [
      for (final b in widget.boxes)
        if (b.incomplete) b,
    ];
    if (incomplete.isNotEmpty && !await _confirmIncomplete(incomplete)) return;
    if (!mounted) return;
    final db = ref.read(databaseProvider);
    final today = ref.read(clockProvider)();
    await db.transaction(() async {
      for (final b in widget.boxes) {
        final size = b.size;
        if (size == null || b.count < 1) continue;
        await db.setBoxStock(
          b.boxId,
          size: size,
          count: b.count,
          openedOn: today,
        );
      }
    });
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: ScreenTitle(l10n.prescriptionBoxesTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(switch (widget.days) {
            final days? => l10n.prescriptionBoxesHelp(days),
            null => l10n.prescriptionBoxesCountHelp,
          }),
          const SizedBox(height: 12),
          for (final b in widget.boxes)
            Card(
              key: ValueKey('prescribedBox${b.boxId}'),
              margin: const EdgeInsets.only(bottom: 12),
              color: theme.colorScheme.surfaceContainerHigh,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      '${b.drug} ${nbspUnits(b.strength)}',
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(l10n.boxSize),
                    CountStepper(
                      key: ValueKey('prescribedSize${b.boxId}'),
                      value: b.size,
                      unit: unitsWord(l10n, b.form, b.size ?? 2),
                      onChanged: (v) => setState(() => b.size = v.round()),
                    ),
                    if (b.incomplete)
                      Text(
                        l10n.boxSizeMissing,
                        key: ValueKey('boxSizeMissing${b.boxId}'),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.error,
                        ),
                      ),
                    const SizedBox(height: 8),
                    Text(l10n.scanCountTitle),
                    CountStepper(
                      key: ValueKey('prescribedCount${b.boxId}'),
                      value: b.count,
                      min: 0,
                      unit: l10n.boxesWord(b.count),
                      onChanged: (v) => setState(() => b.count = v.round()),
                    ),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        key: ValueKey('prescribedScan${b.boxId}'),
                        icon: const Icon(Symbols.qr_code_scanner_rounded),
                        label: Text(l10n.scanBox),
                        onPressed: () => _scan(b),
                      ),
                    ),
                  ],
                ),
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
                  key: const Key('prescribedBoxesLater'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(l10n.later),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FilledButton(
                  key: const Key('prescribedBoxesSave'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                  ),
                  onPressed: _save,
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
