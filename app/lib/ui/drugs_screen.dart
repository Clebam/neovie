import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import '../data/providers.dart';
import '../domain/day.dart';
import '../domain/renewal.dart';
import '../domain/setup.dart';
import '../l10n/app_localizations.dart';
import 'add_button.dart';
import 'add_drug_sheet.dart';
import 'box_icons.dart';
import 'format.dart';
import 'pharmacy_screens.dart';
import 'renewals.dart';
import 'rescue_kit_screen.dart';
import 'screen_title.dart';
import 'setup_steps.dart';
import 'slot_icons.dart';
import 'theme.dart';
import 'unit_glyphs.dart';
import 'whole_word_text.dart';

class DrugsScreen extends ConsumerWidget {
  const DrugsScreen({super.key, this.embedded = false});

  /// Inside « Traitement »: no title bar of its own.
  final bool embedded;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: embedded ? null : AppBar(title: ScreenTitle(l10n.navDrugs)),
      floatingActionButton: AddButton(
        label: l10n.newDrug,
        onPressed: () => addDrugFlow(context),
      ),
      body: asyncView(context, ref.watch(drugsProvider), (drugs) {
        final stopped = ref.watch(stoppedDrugsProvider).value ?? const [];
        if (drugs.isEmpty && stopped.isEmpty) {
          return Center(
            child: Text(l10n.drugsEmpty, textAlign: TextAlign.center),
          );
        }
        final fixed = [
          for (final d in drugs)
            if (!d.asNeeded) d,
        ];
        final asNeeded = [
          for (final d in drugs)
            if (d.asNeeded) d,
        ];
        Widget section(String title) => Padding(
          padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
          child: Text(title, style: Theme.of(context).textTheme.titleSmall),
        );
        return ListView(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 96),
          children: [
            if (watchPharmacyVisits(ref).isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: OutlinedButton.icon(
                    key: const Key('drugsPharmacyCalendar'),
                    icon: const Icon(Symbols.calendar_month_rounded),
                    label: Text(l10n.pharmacyCalendarAction),
                    onPressed: () => openPharmacyCalendar(context),
                  ),
                ),
              ),
            if (fixed.isNotEmpty && asNeeded.isNotEmpty)
              section(l10n.fixedTimesSection),
            for (final m in fixed) _DrugCard(m),
            if (asNeeded.isNotEmpty) section(l10n.asNeededSection),
            for (final m in asNeeded) _DrugCard(m),
            section(l10n.rescueSection),
            const _RescueCard(),
            if (stopped.isNotEmpty) _StoppedGroup(stopped),
          ],
        );
      }),
    );
  }
}

/// « Dose de secours »: where it is and what it holds; opens « Ma dose de secours ».
class _RescueCard extends ConsumerWidget {
  const _RescueCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final status = StatusColors.of(context);
    final kit = ref.watch(rescueKitProvider).value;
    final lines = kit == null ? const <RescueLine>[] : rescueLines(ref, kit);
    final detail = kit == null
        ? l10n.rescueCardEmpty
        : lines.isEmpty
        ? l10n.rescueEmptyContent
        : rescueSummary(lines);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Card(
        key: const Key('rescueCard'),
        margin: EdgeInsets.zero,
        color: scheme.surfaceContainerHigh,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => context.push('/drugs/rescue'),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 8, 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(
                  width: 28,
                  height: 24,
                  child: Icon(Symbols.medical_services_rounded, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.rescueTitle,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (kit != null && kit.place.isNotEmpty)
                        Text(
                          kit.place,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      Text(detail, style: theme.textTheme.bodyMedium),
                      if (kit?.usedAt != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            l10n.rescueToMake,
                            style: TextStyle(
                              color: status.late,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const Icon(Symbols.chevron_right_rounded),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// « Prograf » and « tacrolimus » from the database name « Prograf (tacrolimus) ».
(String, String?) splitDrugName(String name) {
  final open = name.indexOf('(');
  if (open <= 0 || !name.trimRight().endsWith(')')) return (name, null);
  final molecule = name.substring(open + 1, name.lastIndexOf(')')).trim();
  return (name.substring(0, open).trim(), molecule.isEmpty ? null : molecule);
}

/// One drug (variant B of 33-liste-medicaments.html): name, molecule, boxes
/// and intakes, then a tag for a missing time or a box to renew.
class _DrugCard extends ConsumerWidget {
  const _DrugCard(this.drug);
  final Drug drug;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final status = StatusColors.of(context);
    final now = ref.watch(clockProvider)();
    final strengths = [
      for (final b in ref.watch(boxesProvider).value ?? const <DrugBox>[])
        if (b.drugId == drug.id && (b.strength?.trim().isNotEmpty ?? false))
          b.strength!.trim(),
    ];
    final allIntakes = ref.watch(intakesProvider).value ?? const [];
    final moments = <(int, String)>[
      for (final i in [
        ...allIntakes,
      ]..sort((a, b) => a.intake.minutes - b.intake.minutes))
        if (i.lines.any(
          (l) => l.drug.id == drug.id && lineCurrent(l.line, now),
        ))
          (i.intake.minutes, i.intake.label),
    ];
    final boxesOn = moduleOn(ref, AppModule.boxes);
    final doses = ref.watch(asNeededDosesProvider).value ?? const [];
    final ownBoxes = [
      for (final b in ref.watch(boxesProvider).value ?? const <DrugBox>[])
        if (b.drugId == drug.id) b,
    ];
    final noIntake = watchDrugsWithoutIntake(ref).any((d) => d.id == drug.id);
    final renew = [
      for (final r in watchBoxesToRenew(ref))
        if (r.drug.id == drug.id) r,
    ];
    final (name, molecule) = splitDrugName(drug.name);
    final stockLines = boxesOn
        ? [
            for (final b in ownBoxes)
              StockLine(
                key: ValueKey('stockLine${b.id}'),
                label: b.strength?.trim().isNotEmpty ?? false
                    ? b.strength!.trim()
                    : boxContentLabel(l10n, drug.form, ''),
                state: stockStateOf(
                  b,
                  estimateBoxEnd(b, allIntakes, doses: doses, today: now),
                  renew,
                  now,
                ),
              ),
          ]
        : const <Widget>[];
    final details = [
      if (stockLines.isNotEmpty)
        boxContentLabel(l10n, drug.form, '')
      else if (strengths.isNotEmpty || drug.form != null)
        boxContentLabel(l10n, drug.form, strengths.join(' et de ')),
    ].join(' · ');

    Widget tag(
      IconData icon,
      String text,
      Color fg,
      Color bg, {
      Key? key,
      VoidCallback? onTap,
    }) => Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Material(
        key: key,
        color: bg,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 18, color: fg),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    text,
                    style: TextStyle(color: fg, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: KeyedSubtree(
        key: ValueKey('drug${drug.id}'),
        child: Card(
          margin: EdgeInsets.zero,
          color: scheme.surfaceContainerHigh,
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => context.push('/drugs/${drug.id}'),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 14, 8, 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 28,
                    height: 24,
                    child: Center(
                      child: UnitGlyphs(
                        shape: unitShape(drug.form),
                        units: 1,
                        shade: 0.6,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        WholeWordText(
                          name,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (molecule != null)
                          Text(
                            molecule,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        if (details.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              details,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ...stockLines,
                        if (moments.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Wrap(
                              spacing: 12,
                              children: [
                                for (final (minutes, label) in moments)
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        slotIcon(minutes),
                                        size: 18,
                                        color: scheme.primary,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        label,
                                        style: theme.textTheme.bodyMedium
                                            ?.copyWith(
                                              color: scheme.onSurfaceVariant,
                                            ),
                                      ),
                                    ],
                                  ),
                              ],
                            ),
                          ),
                        if (noIntake)
                          tag(
                            Symbols.schedule_rounded,
                            l10n.noIntakeTag,
                            status.late,
                            status.lateContainer,
                            key: const ValueKey('noIntakeTag'),
                            onTap: () => askIntakeFor(context, drug.id),
                          ),
                      ],
                    ),
                  ),
                  Icon(
                    Symbols.chevron_right_rounded,
                    color: scheme.onSurfaceVariant,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// « Arrêtés », folded: stopped drugs, then « Vider la liste » after a warning.
class _StoppedGroup extends ConsumerWidget {
  const _StoppedGroup(this.drugs);
  final List<Drug> drugs;

  Future<void> _clear(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Symbols.warning_rounded),
        title: Text(l10n.clearStoppedTitle),
        content: Text(l10n.clearStoppedText),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            key: const ValueKey('confirmClearStopped'),
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.clearStoppedConfirm),
          ),
        ],
      ),
    );
    if (ok == true) await ref.read(databaseProvider).clearStoppedDrugs();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Theme(
      data: theme.copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        key: const PageStorageKey('stoppedGroup'),
        tilePadding: const EdgeInsets.symmetric(horizontal: 4),
        childrenPadding: EdgeInsets.zero,
        title: Text(
          l10n.stoppedSection(drugs.length),
          style: theme.textTheme.titleSmall,
        ),
        children: [
          for (final d in drugs)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Card(
                margin: EdgeInsets.zero,
                color: scheme.surfaceContainerLow,
                child: ListTile(
                  key: ValueKey('stopped${d.id}'),
                  leading: Icon(
                    drugIcon(d.form),
                    color: scheme.onSurfaceVariant,
                  ),
                  title: WholeWordText(splitDrugName(d.name).$1),
                  subtitle: Text(
                    [?splitDrugName(d.name).$2, l10n.stoppedTag].join(' · '),
                  ),
                  trailing: const Icon(Symbols.chevron_right_rounded),
                  onTap: () => context.push('/drugs/${d.id}'),
                ),
              ),
            ),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              key: const ValueKey('clearStopped'),
              icon: const Icon(Symbols.delete_sweep_rounded),
              label: Text(l10n.clearStopped),
              onPressed: () => _clear(context, ref),
            ),
          ),
        ],
      ),
    );
  }
}
