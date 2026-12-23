import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import '../data/providers.dart';
import '../domain/renewal.dart';
import '../domain/rhythm.dart';
import '../domain/setup.dart';
import '../l10n/app_localizations.dart';
import 'as_needed.dart';
import 'box_edit_screens.dart';
import 'delete_actions.dart';
import 'drug_entry_screen.dart';
import 'format.dart';
import 'pharmacy_screens.dart';
import 'renewals.dart';
import 'screen_title.dart';
import 'setup_steps.dart';
import 'theme.dart';
import 'whole_word_text.dart';

/// Drug sheet (E1 in 16-fiche-combinee.html): a summary where each line opens the
/// matching question of the entry, one timeline card per box, stock calendar,
/// intakes and other actions.
class DrugSheetScreen extends ConsumerWidget {
  const DrugSheetScreen({super.key, required this.drugId});
  final int drugId;

  Future<void> _edit(BuildContext context, DrugEntryStep step) =>
      openDrugEntry(context, drugId: drugId, initialStep: step);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final drugState = ref.watch(drugProvider(drugId));
    final drug = drugState.value;
    final boxes = [
      for (final b in ref.watch(boxesProvider).value ?? const <DrugBox>[])
        if (b.drugId == drugId) b,
    ];
    final intakes = ref.watch(intakesProvider).value ?? const [];
    final lines = [
      for (final i in intakes)
        for (final l in i.lines)
          if (l.drug.id == drugId) (intake: i.intake, line: l),
    ];
    final toRenew = {for (final r in watchBoxesToRenew(ref)) r.box.id};
    final now = ref.watch(clockProvider)();
    if (drug == null) {
      return Scaffold(
        appBar: AppBar(title: ScreenTitle(l10n.drugSheetTitle)),
        body: Center(
          child: drugState.isLoading
              ? const CircularProgressIndicator()
              : Text(l10n.drugGone),
        ),
      );
    }
    final status = StatusColors.of(context);

    return Scaffold(
      appBar: AppBar(title: ScreenTitle(l10n.drugSheetTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          WholeWordText(drug.name, style: theme.textTheme.headlineSmall),
          Text(l10n.drugSheetHint, style: theme.textTheme.bodyMedium),
          const SizedBox(height: 12),
          _RowCard(
            key: const Key('sheetDrug'),
            overline: l10n.drugSheetDrug,
            title: drug.name,
            subtitle: drug.form,
            onTap: () => _edit(context, DrugEntryStep.drug),
          ),
          if (drug.notes case final n? when n.isNotEmpty)
            _RowCard(
              overline: l10n.notes,
              title: n,
              onTap: () => _editNotes(context, ref, drug),
            ),
          if (drug.instruction case final i? when i.isNotEmpty)
            _RowCard(
              key: const Key('sheetInstruction'),
              overline: l10n.instructionLabelShort,
              title: i,
              onTap: () => _edit(context, DrugEntryStep.check),
            ),
          if (drug.asNeeded) ...[
            _SectionTitle(l10n.asNeededSection),
            _RowCard(
              key: const Key('sheetAsNeeded'),
              overline: l10n.howTaken,
              title: l10n.takenAsNeeded,
              onTap: () => _edit(context, DrugEntryStep.check),
            ),
            AsNeededSheetBlock(drug: drug),
          ],
          _SectionTitle(l10n.drugSheetBoxes),
          if (moduleOn(ref, AppModule.boxes) && boxes.isNotEmpty)
            StockSection(drug: drug, boxes: boxes)
          else
            for (final b in boxes)
              _BoxCard(
                drug: drug,
                box: b,
                intakes: intakes,
                now: now,
                toRenew: toRenew.contains(b.id),
                onEdit: () => _edit(context, DrugEntryStep.boxes),
              ),
          if (boxes.isEmpty)
            _RowCard(
              title: l10n.entryOtherBox,
              leading: Symbols.add_rounded,
              onTap: () => _edit(context, DrugEntryStep.boxes),
            ),
          LinkedCodes(drugId: drugId),
          if (moduleOn(ref, AppModule.boxes) && boxes.isNotEmpty)
            _RowCard(
              key: const Key('pharmacyCalendarLink'),
              leading: Symbols.local_pharmacy_rounded,
              title: l10n.pharmacyCalendarTitle,
              subtitle: _visitLine(l10n, ref, drugId, now),
              onTap: () => openPharmacyCalendar(context),
            ),
          _RowCard(
            overline: l10n.navIntakes,
            title: lines.isEmpty
                ? l10n.drugSheetNoIntake
                : [
                    for (final l in lines)
                      doseWithRhythm(
                        l10n,
                        dose: doseLabel(l10n, l.line.line.dose, drug),
                        minutes: l.intake.minutes,
                        line: l.line.line,
                        today: now,
                        several: lines.length > 1,
                      ),
                  ].join(' · '),
            subtitle: l10n.drugSheetIntakesHint,
            onTap: () => context.go('/intakes'),
          ),
          _SectionTitle(l10n.otherActions),
          if (lines.isNotEmpty)
            _ActionCard(
              icon: Symbols.pill_off_rounded,
              color: status.late,
              title: l10n.stopDrug,
              detail: l10n.stopDrugDetail,
              onTap: () async {
                final route = ModalRoute.of(context);
                final navigator = Navigator.of(context);
                // « Ajouter le nouveau médicament » already left this sheet.
                if (await stopDrugFlow(context, ref, drug) &&
                    route?.isCurrent == true) {
                  navigator.pop();
                }
              },
            ),
          if (!drug.active)
            _ActionCard(
              key: const ValueKey('resumeDrug'),
              icon: Symbols.replay_rounded,
              color: theme.colorScheme.primary,
              title: l10n.resumeDrug,
              detail: l10n.resumeDrugDetail,
              onTap: () async {
                await ref.read(databaseProvider).resumeDrug(drug.id);
                if (!drug.asNeeded && context.mounted) {
                  await askIntakeFor(context, drug.id);
                }
              },
            ),
          if (drug.notes == null || drug.notes!.isEmpty)
            _ActionCard(
              icon: Symbols.edit_note_rounded,
              color: theme.colorScheme.primary,
              title: l10n.addNote,
              detail: l10n.addNoteDetail,
              onTap: () => _editNotes(context, ref, drug),
            ),
          _ActionCard(
            icon: Symbols.delete_rounded,
            color: theme.colorScheme.error,
            title: l10n.delete,
            detail: l10n.deleteDrugDetail,
            onTap: () async {
              if (await deleteDrugFlow(context, ref, drug) && context.mounted) {
                Navigator.of(context).pop();
              }
            },
          ),
        ],
      ),
    );
  }

  Future<void> _editNotes(
    BuildContext context,
    WidgetRef ref,
    Drug drug,
  ) async {
    final l10n = AppLocalizations.of(context);
    final controller = TextEditingController(text: drug.notes ?? '');
    final text = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.notes),
        content: TextField(
          controller: controller,
          maxLines: 4,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: Text(l10n.save),
          ),
        ],
      ),
    );
    controller.dispose();
    if (text == null) return;
    await ref
        .read(databaseProvider)
        .setDrugNotes(drug.id, text.isEmpty ? null : text);
  }
}

/// The next pharmacy visit that includes this drug, in the calendar's words.
String _visitLine(
  AppLocalizations l10n,
  WidgetRef ref,
  int drugId,
  DateTime now,
) {
  final today = DateTime(now.year, now.month, now.day);
  for (final v in watchPharmacyVisits(ref)) {
    if (!v.items.any((r) => r.drug.id == drugId)) continue;
    if (visitConflict(v)) return l10n.visitConflictShort;
    return v.on.isAfter(today)
        ? l10n.pharmacyPossibleCard(dayMonth(v.on))
        : l10n.pharmacyBeforeCard(dayMonth(firstEndOf(v)));
  }
  return l10n.pharmacyCalendarLinkDetail;
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(0, 16, 0, 8),
    child: Text(text, style: Theme.of(context).textTheme.titleMedium),
  );
}

/// A summary line to touch.
class _RowCard extends StatelessWidget {
  const _RowCard({
    super.key,
    required this.title,
    required this.onTap,
    this.overline,
    this.subtitle,
    this.leading,
  });
  final String title;
  final String? overline;
  final String? subtitle;
  final IconData? leading;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      color: theme.colorScheme.surfaceContainerHigh,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
          child: Row(
            children: [
              if (leading != null) ...[
                Icon(leading, color: theme.colorScheme.primary),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (overline != null)
                      Text(overline!, style: theme.textTheme.labelMedium),
                    WholeWordText(title, style: theme.textTheme.titleSmall),
                    if (subtitle != null)
                      Text(subtitle!, style: theme.textTheme.bodyMedium),
                  ],
                ),
              ),
              const Icon(Symbols.chevron_right_rounded),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({
    super.key,
    required this.icon,
    required this.color,
    required this.title,
    required this.detail,
    required this.onTap,
  });
  final IconData icon;
  final Color color;
  final String title;
  final String detail;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      color: theme.colorScheme.surfaceContainerHigh,
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        leading: Icon(icon, color: color),
        title: Text(
          title,
          style: theme.textTheme.titleSmall?.copyWith(color: color),
        ),
        subtitle: Text(detail),
        onTap: onTap,
      ),
    );
  }
}

/// One box as a small timeline: opened, today, estimated end, then the reserve.
class _BoxCard extends ConsumerWidget {
  const _BoxCard({
    required this.drug,
    required this.box,
    required this.intakes,
    required this.now,
    required this.toRenew,
    required this.onEdit,
  });
  final Drug drug;
  final DrugBox box;
  final List<IntakeWithDrugs> intakes;
  final DateTime now;
  final bool toRenew;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final today = DateTime(now.year, now.month, now.day);
    final estimate = estimateBoxEnd(
      box,
      intakes,
      doses: ref.watch(asNeededDosesProvider).value ?? const [],
      today: now,
    );
    final ended =
        moduleOn(ref, AppModule.boxes) &&
        switch (estimate) {
          BoxEnd(:final stockEnd) => boxEnded(stockEnd, now),
          _ => false,
        };
    final accent = ended
        ? scheme.error
        : toRenew
        ? scheme.tertiary
        : null;
    final reserve = reserveOf(box);
    final stock = moduleOn(ref, AppModule.boxes);
    String unit(int n) => unitsWord(l10n, drug.form, n);
    final steps = <(IconData, String, String?)>[
      if (stock) ...[
        if (box.openedOn case final o?)
          (
            Symbols.check_rounded,
            l10n.boxOpenedStep(shortDate(o)),
            box.size == null ? null : '${box.size} ${unit(box.size!)}',
          ),
        if (estimate case BoxEnd(:final day, :final unitsPerDay)) ...[
          if (!ended)
            (
              Symbols.circle_rounded,
              l10n.today,
              l10n.unitsLeft(
                _left(box, unitsPerDay, today),
                unit(_left(box, unitsPerDay, today)),
              ),
            ),
          (
            Symbols.package_2_rounded,
            l10n.estimatedEndStep(shortDate(day)),
            day.isBefore(today) ? null : l10n.inDays(daysBetween(today, day)),
          ),
        ],
        if (reserve.isNotEmpty)
          (
            Symbols.add_rounded,
            l10n.reserveStep(reserve.length),
            switch (estimate) {
              BoxEnd(:final stockEnd) => l10n.untilDate(shortDate(stockEnd)),
              _ => null,
            },
          ),
      ],
    ];
    final note = !stock
        ? null
        : switch (estimate) {
            BoxNotComputable(:final dose) => l10n.boxNotComputable(dose),
            BoxLeft() || BoxCovers() => otherEstimateText(l10n, drug, estimate),
            BoxUnknown() when box.size == null || box.openedOn == null =>
              l10n.boxIncomplete,
            _ => null,
          };

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      color: ended ? scheme.errorContainer : scheme.surfaceContainerHigh,
      clipBehavior: Clip.antiAlias,
      child: Container(
        decoration: accent == null
            ? null
            : BoxDecoration(
                border: Border(left: BorderSide(color: accent, width: 5)),
              ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            InkWell(
              key: ValueKey('editBox${box.id}'),
              onTap: onEdit,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 8, 4),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            boxContentLabel(
                              l10n,
                              drug.form,
                              box.strength ?? '',
                            ),
                            style: theme.textTheme.titleMedium,
                          ),
                          Text(
                            [
                              [
                                ref
                                        .read(drugCatalogProvider)
                                        .find(drug.name)
                                        ?.name ??
                                    drug.name,
                                if (box.strength case final s?) nbspUnits(s),
                              ].join(' '),
                              if (box.size != null) l10n.boxOf(box.size!),
                            ].join(' · '),
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    if (ended)
                      _Tag(
                        Symbols.error_rounded,
                        l10n.stockOutBanner(1),
                        scheme.onErrorContainer,
                        scheme.surfaceContainerLowest,
                      )
                    else if (toRenew)
                      _Tag(
                        Symbols.package_2_rounded,
                        l10n.toRenewTag,
                        scheme.onTertiaryContainer,
                        scheme.tertiaryContainer,
                      ),
                    const Icon(Symbols.chevron_right_rounded),
                  ],
                ),
              ),
            ),
            for (final (i, (icon, title, detail)) in steps.indexed)
              _BoxStep(
                icon: icon,
                title: title,
                detail: detail,
                filled:
                    icon == Symbols.check_rounded ||
                    icon == Symbols.circle_rounded,
                isLast: i == steps.length - 1,
              ),
            if (note != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                child: Text(note, style: theme.textTheme.bodyMedium),
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  /// Units left today in the current box, never below 0.
  static int _left(DrugBox box, double perDay, DateTime today) {
    final o = box.openedOn!;
    final days = daysBetween(o, today);
    final left = (box.size! - perDay * days).round();
    return left < 0 ? 0 : left;
  }
}

class _Tag extends StatelessWidget {
  const _Tag(this.icon, this.text, this.foreground, this.background);
  final IconData icon;
  final String text;
  final Color foreground;
  final Color background;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(8),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: foreground),
        const SizedBox(width: 4),
        Text(
          text,
          style: Theme.of(context).textTheme.labelMedium
              ?.copyWith(color: foreground),
        ),
      ],
    ),
  );
}

class _BoxStep extends StatelessWidget {
  const _BoxStep({
    required this.icon,
    required this.title,
    required this.detail,
    required this.filled,
    required this.isLast,
  });
  final IconData icon;
  final String title;
  final String? detail;
  final bool filled;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Stack(
      children: [
        if (!isLast)
          Positioned(
            left: 30,
            top: 34,
            bottom: 0,
            child: Container(width: 2, color: scheme.outlineVariant),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: filled ? scheme.primary : scheme.surface,
                  border: filled
                      ? null
                      : Border.all(color: scheme.outline, width: 2),
                ),
                child: Icon(
                  icon,
                  size: icon == Symbols.circle_rounded ? 10 : 18,
                  fill: icon == Symbols.circle_rounded ? 1 : null,
                  color: filled ? scheme.onPrimary : scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 4, bottom: 8),
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: title,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        if (detail != null) TextSpan(text: ' · $detail'),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// « Codes-barres associés »: codes of this product read outside the drug
/// database, each one deletable.
class LinkedCodes extends ConsumerWidget {
  const LinkedCodes({super.key, required this.drugId});
  final int drugId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final codes = ref.watch(linkedCodesProvider(drugId)).value ?? const [];
    if (codes.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Card(
      key: const Key('linkedCodes'),
      margin: const EdgeInsets.only(bottom: 8),
      color: theme.colorScheme.surfaceContainerHigh,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.linkedCodesTitle, style: theme.textTheme.labelLarge),
            for (final c in codes)
              Row(
                children: [
                  Icon(
                    Symbols.barcode_rounded,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Text(l10n.linkedCodeLine(c.code))),
                  IconButton(
                    key: ValueKey('deleteCode${c.code}'),
                    tooltip: l10n.deleteLinkedCode,
                    icon: const Icon(Symbols.delete_rounded),
                    onPressed: () =>
                        ref.read(databaseProvider).deleteCode(c.code),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
