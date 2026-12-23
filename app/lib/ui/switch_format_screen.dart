import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import '../data/providers.dart';
import '../domain/breakdown.dart';
import '../domain/day.dart';
import '../domain/renewal.dart';
import '../l10n/app_localizations.dart';
import 'box_edit_screens.dart';
import 'format.dart';
import 'screen_title.dart';
import 'steps.dart';

/// Active lines whose breakdown takes units from [box], with their intake.
List<(Intake, IntakeLine)> linesUsing(
  List<IntakeWithDrugs> intakes,
  DrugBox box,
  DateTime now,
) => [
  for (final i in intakes)
    if (i.intake.active)
      for (final l in i.lines)
        if (lineCurrent(l.line, now) && l.parts.any((p) => p.box.id == box.id))
          (i.intake, l),
];

/// Last day of stock with [perDayNow] until [switchDay], [perDayAfter] then.
DateTime? stockEndWithSwitch(
  double left,
  DateTime today,
  DateTime switchDay,
  double perDayNow,
  double perDayAfter,
) {
  final before = daysBetween(today, switchDay).clamp(0, 1 << 20);
  if (perDayNow > 0 && left <= before * perDayNow) {
    return DateTime(
      today.year,
      today.month,
      today.day + (left / perDayNow).floor() - 1,
    );
  }
  if (perDayAfter <= 0) return null;
  final rest = left - before * perDayNow;
  return DateTime(
    today.year,
    today.month,
    today.day + before + (rest / perDayAfter).floor() - 1,
  );
}

/// E : « Supprimer ce format » on a format an intake uses. Néovie computes the
/// same dose with the other strength ([suggestBreakdown]) or the user enters
/// it; Néovie never proposes a dose of its own.
class SwitchFormatScreen extends ConsumerStatefulWidget {
  const SwitchFormatScreen({super.key, required this.drug, required this.box});
  final Drug drug;
  final DrugBox box;

  @override
  ConsumerState<SwitchFormatScreen> createState() => _SwitchFormatState();
}

class _SwitchFormatState extends ConsumerState<SwitchFormatScreen> {
  int? _targetId;
  bool _finishFirst = true;

  /// Units of the target per intake when no breakdown is possible.
  num? _manual;
  bool _other = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final drug = widget.drug;
    final from = widget.box;
    final now = ref.watch(clockProvider)();
    final today = DateTime(now.year, now.month, now.day);
    final intakes = ref.watch(intakesProvider).value ?? const [];
    final doses = ref.watch(asNeededDosesProvider).value ?? const [];
    final others = [
      for (final b in ref.watch(boxesProvider).value ?? const <DrugBox>[])
        if (b.drugId == drug.id && b.id != from.id) b,
    ];
    if (others.isEmpty) return const Scaffold();
    final target =
        others.where((b) => b.id == _targetId).firstOrNull ?? others.first;
    final fromLabel = strengthOf(l10n, drug, from);
    final toLabel = strengthOf(l10n, drug, target);
    final users = linesUsing(intakes, from, now);

    // New parts of each line: the units of [from] replaced by [target].
    final fromQty = quantityOf(from.strength);
    final newParts = <int, List<BoxPart>?>{};
    var needsManual = false;
    for (final (_, l) in users) {
      final fromUnits = l.parts
          .where((p) => p.box.id == from.id)
          .fold(0.0, (a, p) => a + p.units);
      final kept = [
        for (final p in l.parts)
          if (p.box.id != from.id) p,
      ];
      var swapped = fromQty == null || countDose(l.line.dose) != null
          ? null
          : suggestBreakdown('${fromQty.value * fromUnits} ${fromQty.family}', [
              target,
            ], form: drug.form);
      if (swapped == null) {
        needsManual = true;
        if (_manual != null) {
          swapped = [(box: target, units: _manual!.toDouble())];
        }
      }
      newParts[l.line.id] = swapped == null ? null : [...kept, ...swapped];
    }
    final ready = newParts.values.every((p) => p != null);

    // Stock of [from]: finish it first or take it out today.
    final fromEstimate = estimateBoxEnd(
      from,
      intakes,
      doses: doses,
      today: now,
    );
    final hasStock = from.openedOn != null || reserveOf(from).isNotEmpty;
    final switchDay = hasStock && _finishFirst
        ? switch (fromEstimate) {
            BoxEnd(:final stockEnd) when !stockEnd.isBefore(today) => DateTime(
              stockEnd.year,
              stockEnd.month,
              stockEnd.day + 1,
            ),
            _ => today,
          }
        : today;

    // Effect on the stock end of [target].
    DateTime? before;
    DateTime? after;
    final targetEstimate = estimateBoxEnd(
      target,
      intakes,
      doses: doses,
      today: now,
    );
    if (targetEstimate case BoxEnd(:final stockEnd, :final unitsPerDay)) {
      before = stockEnd;
      final added = users.fold(0.0, (a, u) {
        final parts = newParts[u.$2.line.id];
        final units = parts == null
            ? 0.0
            : parts
                  .where((p) => p.box.id == target.id)
                  .fold(0.0, (x, p) => x + p.units);
        return a + units;
      });
      final left =
          (target.size ?? 0) -
          unitsPerDay * daysBetween(target.openedOn!, today) +
          reserveOf(target).fold(0, (a, b) => a + b);
      after = stockEndWithSwitch(
        left,
        today,
        switchDay,
        unitsPerDay,
        unitsPerDay + added,
      );
    }

    String detail(List<BoxPart> parts) => nbspUnits(detailLabel(parts));
    return Scaffold(
      appBar: AppBar(title: ScreenTitle(l10n.switchTitle(toLabel))),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(l10n.cancel),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  key: const Key('switchFormat'),
                  onPressed: !ready
                      ? null
                      : () => _save(
                          users,
                          newParts.map((k, v) => MapEntry(k, v!)),
                          switchDay,
                          deleteNow: switchDay == today,
                          fromLabel: fromLabel,
                          toLabel: toLabel,
                        ),
                  child: Text(l10n.switchTitle(toLabel)),
                ),
              ),
            ],
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        children: [
          if (others.length > 1)
            Wrap(
              spacing: 8,
              children: [
                for (final b in others)
                  ChoiceChip(
                    label: Text(strengthOf(l10n, drug, b)),
                    selected: b.id == target.id,
                    onSelected: (_) => setState(() {
                      _targetId = b.id;
                      _manual = null;
                      _other = false;
                    }),
                  ),
              ],
            ),
          Text(
            l10n.switchUsedBy(
              users.map((u) => hhmm(u.$1.minutes)).toSet().join(l10n.andWord),
              fromLabel,
            ),
          ),
          if (needsManual) ...[
            const SizedBox(height: 16),
            Text(
              l10n.switchNoBreakdownTitle,
              style: theme.textTheme.titleMedium,
            ),
            Text(l10n.switchNoBreakdownText(users.first.$2.line.dose, toLabel)),
            const SizedBox(height: 8),
            Text(l10n.switchPickDose(toLabel)),
            Wrap(
              spacing: 8,
              children: [
                for (final n in [1, 2])
                  ChoiceChip(
                    key: ValueKey('manual$n'),
                    label: Text('$n × $toLabel'),
                    selected: !_other && _manual == n,
                    onSelected: (_) => setState(() {
                      _manual = n;
                      _other = false;
                    }),
                  ),
                ChoiceChip(
                  key: const Key('manualOther'),
                  label: Text(l10n.otherFormat),
                  selected: _other,
                  onSelected: (_) => setState(() => _other = true),
                ),
              ],
            ),
            if (_other)
              CountStepper(
                value: _manual,
                unit: toLabel,
                step: canHalve(drug.form, target.splittable) ? 0.5 : 1,
                min: canHalve(drug.form, target.splittable) ? 0.5 : 1,
                decimals: true,
                onChanged: (v) => setState(() => _manual = v),
              ),
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                l10n.checkPrescription,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
          if (ready) ...[
            const SizedBox(height: 16),
            Text(l10n.switchBecomes(toLabel)),
            for (final (intake, l) in users)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text.rich(
                  key: ValueKey('switchLine${l.line.id}'),
                  TextSpan(
                    children: [
                      TextSpan(text: '${hhmm(intake.minutes)} · '),
                      TextSpan(
                        text: detail(l.parts),
                        style: TextStyle(
                          decoration: TextDecoration.lineThrough,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const TextSpan(text: ' → '),
                      TextSpan(
                        text: detail(newParts[l.line.id]!),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ),
          ],
          if (hasStock) ...[
            const SizedBox(height: 16),
            Text(l10n.switchStockLeft(fromLabel)),
            RadioGroup<bool>(
              groupValue: _finishFirst,
              onChanged: (v) => setState(() => _finishFirst = v ?? true),
              child: Column(
                children: [
                  RadioListTile<bool>(
                    key: const Key('finishFirst'),
                    contentPadding: EdgeInsets.zero,
                    value: true,
                    title: Text(l10n.finishFirst),
                    subtitle: Text(
                      l10n.finishFirstHint(toLabel, dayMonth(switchDay)),
                    ),
                  ),
                  RadioListTile<bool>(
                    key: const Key('switchToday'),
                    contentPadding: EdgeInsets.zero,
                    value: false,
                    title: Text(l10n.switchToday(toLabel)),
                    subtitle: Text(l10n.switchTodayHint(fromLabel)),
                  ),
                ],
              ),
            ),
          ],
          if (before != null && after != null) ...[
            const SizedBox(height: 8),
            Text(l10n.stockOfLabel(toLabel)),
            StockChange(before: before, after: after),
          ],
        ],
      ),
    );
  }

  Future<void> _save(
    List<(Intake, IntakeLine)> users,
    Map<int, List<BoxPart>> parts,
    DateTime switchDay, {
    required bool deleteNow,
    required String fromLabel,
    required String toLabel,
  }) async {
    final l10n = AppLocalizations.of(context);
    final now = ref.read(clockProvider)();
    await ref
        .read(databaseProvider)
        .switchFormat(
          widget.box.id,
          {
            for (final (_, l) in users)
              if (parts[l.line.id] case final value?)
                l.line.id: (
                  dose: countDose(l.line.dose) == null
                      ? l.line.dose
                      : formatUnits(value.fold(0.0, (a, p) => a + p.units)),
                  parts: {for (final p in value) p.box.id: p.units},
                ),
          },
          at: deleteNow ? now : switchDay,
          deleteFormat: deleteNow,
        );
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            deleteNow
                ? l10n.switchedToday(toLabel)
                : l10n.switchedFrom(
                    dayMonth(switchDay),
                    nbspUnits(detailLabel(parts.values.first)),
                  ),
          ),
        ),
      );
    // Back to the drug sheet: the format sheet may be gone.
    navigator.pop();
    if (navigator.canPop()) navigator.pop();
  }
}

/// « 1000 mg jusqu'au 04/01, puis 2 × 500 mg à chaque prise de médicaments »:
/// dated switches still to come for [drug].
List<String> pendingSwitches(
  AppLocalizations l10n,
  Drug drug,
  List<IntakeWithDrugs> intakes,
  DateTime now,
) {
  final out = <String>{};
  for (final i in intakes) {
    for (final c in i.closed) {
      final until = c.line.removedAt;
      if (c.drug.id != drug.id || until == null || !until.isAfter(now)) {
        continue;
      }
      final next = i.lines
          .where((l) => l.drug.id == drug.id && l.line.addedAt == until)
          .firstOrNull;
      if (next == null) continue;
      final gone = [
        for (final p in c.parts)
          if (!next.parts.any((n) => n.box.id == p.box.id)) p.box,
      ];
      if (gone.isEmpty) continue;
      final last = DateTime(until.year, until.month, until.day - 1);
      out.add(
        l10n.pendingSwitch(
          gone.map((b) => strengthOf(l10n, drug, b)).join(', '),
          dayMonth(last),
          nbspUnits(detailLabel(next.parts)),
        ),
      );
    }
  }
  return out.toList();
}
