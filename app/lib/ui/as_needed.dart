import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import '../data/providers.dart';
import '../domain/breakdown.dart';
import '../domain/day.dart';
import '../domain/renewal.dart';
import '../l10n/app_localizations.dart';
import 'amount_field.dart';
import 'delete_actions.dart';
import 'format.dart';
import 'large_text.dart';
import 'steps.dart';
import 'whole_word_text.dart';

/// Total of [units] of [box]: "1 g", "500 mg", or the units ("2") without a
/// strength in mass.
String asNeededDoseText(DrugBox box, double units) {
  final mg = massInMg(box.strength);
  if (mg == null) return formatUnits(units);
  final total = mg * units;
  return total >= 1000 && (total % 100).abs() < 1e-6
      ? '${formatNumber(total / 1000)} g'
      : '${formatNumber(total)} mg';
}

/// "1 g à 14:20".
String asNeededDoseLabel(AppLocalizations l10n, Drug drug, AsNeededDose d) =>
    l10n.asNeededDoseAt(
      nbspUnits(doseLabel(l10n, d.dose, drug)),
      timeOf(d.takenAt),
    );

List<AsNeededDose> dosesOn(List<AsNeededDose> doses, int drugId, DateTime day) {
  final d = dateOf(day);
  return [
    for (final x in doses.reversed)
      if (x.drugId == drugId && dateOf(x.takenAt) == d) x,
  ];
}

/// Asks which box, how many units and when, then logs the dose. [day] is the day
/// shown: today defaults to now, another day to its noon.
Future<void> logAsNeeded(
  BuildContext context,
  WidgetRef ref,
  Drug drug,
  DateTime day,
) async {
  final saved = await showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _LogSheet(drug: drug, day: day),
  );
  if (saved != null && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          AppLocalizations.of(context).asNeededSaved(drug.name, saved),
        ),
      ),
    );
  }
}

class _LogSheet extends ConsumerStatefulWidget {
  const _LogSheet({required this.drug, required this.day});
  final Drug drug;
  final DateTime day;

  @override
  ConsumerState<_LogSheet> createState() => _LogSheetState();
}

class _LogSheetState extends ConsumerState<_LogSheet> {
  int? _boxId;
  double _units = 1;
  String _freeDose = '';
  late DateTime _at;

  @override
  void initState() {
    super.initState();
    final now = ref.read(clockProvider)();
    _at = dateOf(widget.day) == dateOf(now)
        ? DateTime(now.year, now.month, now.day, now.hour, now.minute)
        : DateTime(widget.day.year, widget.day.month, widget.day.day, 12);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final drug = widget.drug;
    final form =
        drug.form ?? ref.read(drugCatalogProvider).find(drug.name)?.form;
    final boxes = [
      for (final b in ref.watch(boxesProvider).value ?? const <DrugBox>[])
        if (b.drugId == drug.id) b,
    ];
    final box =
        boxes.where((b) => b.id == _boxId).firstOrNull ?? boxes.firstOrNull;
    final ofDay = dosesOn(
      ref.watch(asNeededDosesProvider).value ?? const <AsNeededDose>[],
      drug.id,
      _at,
    );
    final dose = box == null ? _freeDose.trim() : asNeededDoseText(box, _units);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        0,
        16,
        16 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.asNeededLogTitle(elision(drug.name), drug.name),
              style: theme.textTheme.headlineSmall,
            ),
            if (drug.instruction case final note? when note.isNotEmpty)
              Card(
                margin: const EdgeInsets.only(top: 8),
                color: theme.colorScheme.secondaryContainer,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      const Icon(Symbols.info_rounded),
                      const SizedBox(width: 8),
                      Expanded(child: Text(note)),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 8),
            Text(
              ofDay.isEmpty
                  ? l10n.asNeededNone
                  : l10n.asNeededDayList(
                      ofDay
                          .map((d) => asNeededDoseLabel(l10n, drug, d))
                          .join(', '),
                    ),
            ),
            const SizedBox(height: 12),
            if (boxes.length > 1) ...[
              Text(l10n.whichBox, style: theme.textTheme.titleMedium),
              RadioGroup<int>(
                groupValue: box!.id,
                onChanged: (v) => setState(() => _boxId = v),
                child: Column(
                  children: [
                    for (final b in boxes)
                      RadioListTile<int>(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          boxContentLabel(l10n, form, b.strength ?? ''),
                        ),
                        value: b.id,
                      ),
                  ],
                ),
              ),
            ],
            if (box != null) ...[
              Text(l10n.howMany, style: theme.textTheme.titleMedium),
              CountStepper(
                key: const Key('asNeededUnits'),
                value: _units,
                min: canHalve(form, box.splittable) ? 0.5 : 1,
                step: canHalve(form, box.splittable) ? 0.5 : 1,
                decimals: canHalve(form, box.splittable),
                unit: unitsWord(l10n, form, _units),
                onChanged: (v) => setState(() => _units = v.toDouble()),
              ),
              if (massInMg(box.strength) != null)
                Text(l10n.thatIs(nbspUnits(dose)), textAlign: TextAlign.center),
            ] else
              AmountField(
                key: const Key('asNeededDose'),
                value: '',
                units: doseUnits,
                label: l10n.dose,
                boxUnitLabel: boxUnitLabel(l10n, form),
                required: true,
                onChanged: (v) => setState(() => _freeDose = v),
              ),
            EndTile(
              key: const Key('asNeededTime'),
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Symbols.schedule_rounded),
              title: Text(l10n.asNeededTime),
              end: Text(timeOf(_at), style: theme.textTheme.titleLarge),
              onTap: () async {
                final t = await showTimePicker(
                  context: context,
                  initialTime: TimeOfDay.fromDateTime(_at),
                );
                if (t != null) {
                  setState(
                    () => _at = DateTime(
                      _at.year,
                      _at.month,
                      _at.day,
                      t.hour,
                      t.minute,
                    ),
                  );
                }
              },
            ),
            const SizedBox(height: 8),
            FilledButton(
              key: const Key('asNeededSave'),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
              ),
              onPressed: dose.isEmpty
                  ? null
                  : () async {
                      await ref
                          .read(databaseProvider)
                          .logAsNeededDose(
                            drugId: drug.id,
                            boxId: box?.id,
                            units: box == null ? null : _units,
                            dose: dose,
                            takenAt: _at,
                          );
                      if (context.mounted) {
                        Navigator.of(context).pop(timeOf(_at));
                      }
                    },
              child: Text(l10n.save),
            ),
          ],
        ),
      ),
    );
  }
}

/// Asks before removing a logged dose.
Future<void> deleteAsNeeded(
  BuildContext context,
  WidgetRef ref,
  Drug drug,
  AsNeededDose dose,
) async {
  final l10n = AppLocalizations.of(context);
  if (await confirmDelete(
    context,
    l10n.asNeededDeleteTitle,
    asNeededDoseLabel(l10n, drug, dose),
  )) {
    await ref.read(databaseProvider).deleteAsNeededDose(dose.id);
  }
}

/// « Si besoin » on the day screen: each as-needed drug, the doses of [day] and
/// « J'en ai pris ».
class AsNeededSection extends ConsumerWidget {
  const AsNeededSection({super.key, required this.drugs, required this.day});
  final List<Drug> drugs;
  final DateTime day;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final doses =
        ref.watch(asNeededDosesProvider).value ?? const <AsNeededDose>[];
    return Card(
      key: const Key('asNeededSection'),
      margin: const EdgeInsets.only(top: 12),
      color: theme.colorScheme.surfaceContainerHigh,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Same header as « Sans heure fixe » in Traitement.
            Row(
              children: [
                Icon(
                  Symbols.front_hand_rounded,
                  size: 20,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 8),
                Text(
                  l10n.asNeededSection,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            for (final (i, drug) in drugs.indexed) ...[
              if (i > 0)
                const Divider(height: 1)
              else
                const SizedBox(height: 4),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: NameAndAction(
                  name: InkWell(
                    onTap: () => context.push('/drugs/${drug.id}'),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        WholeWordText(
                          drug.name,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (dosesOn(doses, drug.id, day) case final ofDay
                            when ofDay.isNotEmpty)
                          Wrap(
                            spacing: 6,
                            children: [
                              for (final d in ofDay)
                                InputChip(
                                  label: Text(asNeededDoseLabel(l10n, drug, d)),
                                  onDeleted: () =>
                                      deleteAsNeeded(context, ref, drug, d),
                                  deleteButtonTooltipMessage: l10n.delete,
                                ),
                            ],
                          )
                        else
                          Text(
                            l10n.asNeededNone,
                            style: theme.textTheme.bodySmall,
                          ),
                      ],
                    ),
                  ),
                  action: OutlinedButton(
                    key: ValueKey('asNeededTake${drug.id}'),
                    onPressed: () => logAsNeeded(context, ref, drug, day),
                    child: Text(l10n.asNeededTaken),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Drug sheet block: the instruction, « J'en ai pris » and the latest doses.
class AsNeededSheetBlock extends ConsumerWidget {
  const AsNeededSheetBlock({super.key, required this.drug});
  final Drug drug;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final doses = [
      for (final d
          in ref.watch(asNeededDosesProvider).value ?? const <AsNeededDose>[])
        if (d.drugId == drug.id) d,
    ].take(10).toList();
    final today = dateOf(ref.watch(clockProvider)());
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FilledButton.tonalIcon(
          key: const Key('sheetAsNeededTake'),
          icon: const Icon(Symbols.add_rounded),
          label: Text(l10n.asNeededTaken),
          onPressed: () => logAsNeeded(context, ref, drug, today),
        ),
        const SizedBox(height: 8),
        Text(l10n.asNeededRecent, style: theme.textTheme.titleSmall),
        if (doses.isEmpty)
          Text(l10n.asNeededRecentNone, style: theme.textTheme.bodySmall),
        for (final d in doses)
          ListTile(
            contentPadding: EdgeInsets.zero,
            dense: true,
            title: Text(nbspUnits(doseLabel(l10n, d.dose, drug))),
            subtitle: Text(
              l10n.asNeededDayDate(longDate(d.takenAt), timeOf(d.takenAt)),
            ),
            trailing: IconButton(
              tooltip: l10n.delete,
              icon: const Icon(Symbols.delete_rounded),
              onPressed: () => deleteAsNeeded(context, ref, drug, d),
            ),
          ),
      ],
    );
  }
}

/// Text of an estimate that is not a box end (as-needed only, course covered).
String? otherEstimateText(
  AppLocalizations l10n,
  Drug drug,
  BoxEstimate estimate,
) => switch (estimate) {
  BoxLeft(:final units) => l10n.unitsLeft(
    units,
    unitsWord(l10n, drug.form, units),
  ),
  BoxCovers(:final lastDay) => l10n.stockCovers(shortDate(lastDay)),
  _ => null,
};
