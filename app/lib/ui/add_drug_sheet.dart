import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import 'document_review_screen.dart';
import 'drug_entry_screen.dart';
import 'pharmacy_visit_ui.dart';
import 'setup_steps.dart';

enum AddDrugWay { prescription, scan, manual }

/// The three ways to add drugs, the prescription first (main way).
class AddDrugWays extends StatelessWidget {
  const AddDrugWays({super.key, required this.onPick});
  final ValueChanged<AddDrugWay> onPick;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          key: const Key('firstDrugPrescription'),
          margin: const EdgeInsets.only(bottom: 8),
          color: scheme.primaryContainer,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: scheme.primary, width: 2),
          ),
          child: ListTile(
            minVerticalPadding: 16,
            leading: Icon(
              Symbols.document_scanner_rounded,
              color: scheme.primary,
              size: 36,
            ),
            title: Text(
              l10n.flWayPrescription,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(l10n.flWayPrescriptionDetail),
            onTap: () => onPick(AddDrugWay.prescription),
          ),
        ),
        Card(
          key: const Key('firstDrugScan'),
          margin: const EdgeInsets.only(bottom: 8),
          color: scheme.surfaceContainerHigh,
          child: ListTile(
            minVerticalPadding: 12,
            leading: Icon(
              Symbols.qr_code_scanner_rounded,
              color: scheme.primary,
              size: 32,
            ),
            title: Text(
              l10n.flWayScan,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(l10n.flWayScanDetail),
            trailing: const Icon(Symbols.chevron_right_rounded),
            onTap: () => onPick(AddDrugWay.scan),
          ),
        ),
        Card(
          margin: const EdgeInsets.only(bottom: 8),
          color: scheme.surfaceContainerHigh,
          child: ListTile(
            key: const Key('firstDrugManual'),
            leading: Icon(Symbols.edit_rounded, color: scheme.primary),
            title: Text(l10n.flWayManual),
            onTap: () => onPick(AddDrugWay.manual),
          ),
        ),
      ],
    );
  }
}

/// « Nouveau médicament »: asks the way, then reads the prescription or opens
/// the drug entry (scan first or by hand), then its intakes.
Future<void> addDrugFlow(BuildContext context) async {
  final l10n = AppLocalizations.of(context);
  final way = await showModalBottomSheet<AddDrugWay>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheet) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                l10n.newDrug,
                style: Theme.of(sheet).textTheme.titleLarge,
              ),
            ),
            AddDrugWays(onPick: (w) => Navigator.of(sheet).pop(w)),
          ],
        ),
      ),
    ),
  );
  if (way == null || !context.mounted) return;
  if (way == AddDrugWay.prescription) {
    await readDocument(context, DocumentKind.prescription);
    if (context.mounted) await askLastVisitOnce(context);
    return;
  }
  final id = await openDrugEntry(
    context,
    scanFirst: way == AddDrugWay.scan,
    rootNavigator: true,
  );
  if (id != null && context.mounted) await askIntakeFor(context, id);
}
