import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import '../data/providers.dart';
import '../domain/breakdown.dart';
import '../domain/rescue_kit.dart';
import '../l10n/app_localizations.dart';
import 'drugs_screen.dart' show splitDrugName;
import 'format.dart';
import 'large_text.dart';
import 'screen_title.dart';
import 'unit_glyphs.dart';
import 'whole_word_text.dart';

/// A rescue dose line resolved to its drug and box; null when the box is gone.
typedef RescueLine = ({Drug drug, DrugBox box, double units});

List<RescueLine> rescueLines(WidgetRef ref, RescueKit kit) {
  final boxes = {
    for (final b in ref.watch(boxesProvider).value ?? const <DrugBox>[])
      b.id: b,
  };
  final drugs = {
    for (final d in ref.watch(drugsProvider).value ?? const <Drug>[]) d.id: d,
  };
  return [
    for (final i in kit.items)
      if (boxes[i.boxId] case final box?)
        if (drugs[box.drugId] case final drug?)
          (drug: drug, box: box, units: i.units),
  ];
}

/// "Prograf 1 mg ×3, 0,5 mg ×1 · Cellcept 500 mg ×3", drugs by their short name.
String rescueSummary(List<RescueLine> lines) {
  final byDrug = <int, List<RescueLine>>{};
  for (final l in lines) {
    (byDrug[l.drug.id] ??= []).add(l);
  }
  return [
    for (final group in byDrug.values)
      nbspUnits(
        '${splitDrugName(drugLabel(group.first.drug)).$1} ${[for (final l in group) '${l.box.strength ?? ''} ×${formatUnits(l.units)}'.trim()].join(', ')}',
      ),
  ].join(' · ');
}

/// « J'ai utilisé ma dose de secours »: noted « à refaire »; no intake is validated.
Future<void> markRescueUsed(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context);
  final kit = ref.read(rescueKitProvider).value;
  if (kit == null) return;
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(l10n.rescueUsedAsk),
      content: Text(l10n.rescueUsedDetail),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          key: const Key('rescueUsedOk'),
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(l10n.rescueUsedConfirm),
        ),
      ],
    ),
  );
  if (ok != true) return;
  final now = ref.read(clockProvider)();
  await ref
      .read(databaseProvider)
      .saveRescueKit(kit.copyWith(usedAt: () => now, lastUsedAt: now));
}

/// « Dose de secours refaite »: counts as a check.
Future<void> markRescueMade(WidgetRef ref) async {
  final kit = ref.read(rescueKitProvider).value;
  if (kit == null) return;
  await ref
      .read(databaseProvider)
      .saveRescueKit(
        kit.copyWith(usedAt: () => null, checkedAt: ref.read(clockProvider)()),
      );
}

/// « Ma dose de secours »: where it is, what it holds, its check reminder.
class RescueKitScreen extends ConsumerWidget {
  const RescueKitScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: ScreenTitle(l10n.rescueTitle)),
      body: switch (ref.watch(rescueKitProvider)) {
        AsyncValue(:final error?) => Center(child: Text(l10n.error('$error'))),
        AsyncValue(hasValue: true, :final value) =>
          value == null ? const _Empty() : _KitView(value),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}

class _Empty extends ConsumerWidget {
  const _Empty();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(l10n.rescueIntro, style: text.bodyLarge),
        const SizedBox(height: 24),
        FilledButton.icon(
          key: const Key('rescueCreate'),
          icon: const Icon(Symbols.add_rounded),
          label: Text(l10n.rescueCreate),
          onPressed: () => ref
              .read(databaseProvider)
              .saveRescueKit(RescueKit(checkedAt: ref.read(clockProvider)())),
        ),
      ],
    );
  }
}

class _KitView extends ConsumerStatefulWidget {
  const _KitView(this.kit);
  final RescueKit kit;

  @override
  ConsumerState<_KitView> createState() => _KitViewState();
}

class _KitViewState extends ConsumerState<_KitView> {
  late final _place = TextEditingController(text: widget.kit.place);

  @override
  void dispose() {
    _place.dispose();
    super.dispose();
  }

  Future<void> _save(RescueKit kit) =>
      ref.read(databaseProvider).saveRescueKit(kit);

  Future<void> _add(List<RescueLine> lines) async {
    final l10n = AppLocalizations.of(context);
    final drugs = ref.read(drugsProvider).value ?? const <Drug>[];
    final boxes = ref.read(boxesProvider).value ?? const <DrugBox>[];
    final taken = {for (final l in lines) l.box.id};
    final choices = [
      for (final d in drugs)
        for (final b in boxes)
          if (b.drugId == d.id && !taken.contains(b.id)) (drug: d, box: b),
    ];
    final picked = await showModalBottomSheet<DrugBox>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: choices.isEmpty
            ? Padding(
                padding: const EdgeInsets.all(24),
                child: Text(l10n.rescueNoDrug),
              )
            : ListView(
                shrinkWrap: true,
                children: [
                  for (final c in choices)
                    ListTile(
                      key: ValueKey('rescuePick${c.box.id}'),
                      leading: UnitGlyphs(
                        shape: unitShape(c.drug.form),
                        units: 1,
                        shade: 0.6,
                      ),
                      title: WholeWordText(drugLabel(c.drug)),
                      subtitle: c.box.strength == null
                          ? null
                          : Text(nbspUnits(c.box.strength!)),
                      onTap: () => Navigator.of(context).pop(c.box),
                    ),
                ],
              ),
      ),
    );
    if (picked == null) return;
    await _save(
      widget.kit.copyWith(
        items: [...widget.kit.items, (boxId: picked.id, units: 1)],
      ),
    );
  }

  Future<void> _setUnits(int boxId, double units) => _save(
    widget.kit.copyWith(
      items: [
        for (final i in widget.kit.items)
          if (i.boxId != boxId)
            i
          else if (units > 0)
            (boxId: boxId, units: units),
      ],
    ),
  );

  Future<void> _delete() async {
    final l10n = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.rescueDeleteAsk),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            key: const Key('rescueDeleteOk'),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (ok == true) await ref.read(databaseProvider).deleteRescueKit();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final kit = widget.kit;
    final lines = rescueLines(ref, kit);
    final next = kit.nextCheck();

    Widget section(String title) => Padding(
      padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
      child: Text(title, style: theme.textTheme.titleSmall),
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 32),
      children: [
        if (kit.usedAt case final used?)
          Card(
            key: const Key('rescueToMake'),
            margin: const EdgeInsets.only(bottom: 8),
            color: scheme.tertiaryContainer,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.rescueToMake,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: scheme.onTertiaryContainer,
                    ),
                  ),
                  Text(
                    l10n.rescueUsedOn(dayMonth(used), timeOf(used)),
                    style: TextStyle(color: scheme.onTertiaryContainer),
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      key: const Key('rescueMade'),
                      onPressed: () => markRescueMade(ref),
                      child: Text(l10n.rescueMade),
                    ),
                  ),
                ],
              ),
            ),
          ),
        section(l10n.rescuePlace),
        TextField(
          key: const Key('rescuePlace'),
          controller: _place,
          maxLength: 40,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            hintText: l10n.rescuePlaceHint,
            border: const OutlineInputBorder(),
            counterText: '',
          ),
          onChanged: (v) => _save(kit.copyWith(place: v.trim())),
        ),
        section(l10n.rescueContent),
        for (final l in lines)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Card(
              key: ValueKey('rescueLine${l.box.id}'),
              margin: EdgeInsets.zero,
              color: scheme.surfaceContainerHigh,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 8, 4, 8),
                child: Row(
                  children: [
                    SizedBox(
                      width: 28,
                      child: Center(
                        child: UnitGlyphs(
                          shape: unitShape(l.drug.form),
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
                            drugLabel(l.drug),
                            style: theme.textTheme.titleSmall,
                          ),
                          if (l.box.strength case final s?) Text(nbspUnits(s)),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: l10n.rescueLess,
                      icon: const Icon(Symbols.remove_rounded),
                      onPressed: () => _setUnits(
                        l.box.id,
                        l.units - _step(l.drug, l.box, l.units, down: true),
                      ),
                    ),
                    Text(
                      formatUnits(l.units),
                      key: ValueKey('rescueUnits${l.box.id}'),
                      style: theme.textTheme.titleMedium,
                    ),
                    IconButton(
                      tooltip: l10n.rescueMore,
                      icon: const Icon(Symbols.add_rounded),
                      onPressed: () => _setUnits(
                        l.box.id,
                        l.units + _step(l.drug, l.box, l.units),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            key: const Key('rescueAdd'),
            icon: const Icon(Symbols.add_rounded),
            label: Text(l10n.rescueAdd),
            onPressed: () => _add(lines),
          ),
        ),
        section(l10n.rescueCheck),
        Card(
          margin: EdgeInsets.zero,
          color: scheme.surfaceContainerHigh,
          child: Column(
            children: [
              SwitchListTile(
                key: const Key('rescueRemind'),
                title: Text(l10n.rescueRemind),
                subtitle: Text(
                  next == null
                      ? l10n.rescueRemindDetail
                      : l10n.rescueRemindNext(dayMonth(next)),
                ),
                value: kit.remind,
                onChanged: (v) => _save(kit.copyWith(remind: v)),
              ),
              EndTile(
                title: Text(l10n.rescueCheckedOn(dayMonth(kit.checkedAt))),
                subtitle: kit.lastUsedAt == null
                    ? null
                    : Text(l10n.rescueLastUse(dayMonth(kit.lastUsedAt!))),
                end: TextButton(
                  key: const Key('rescueChecked'),
                  onPressed: () =>
                      _save(kit.copyWith(checkedAt: ref.read(clockProvider)())),
                  child: Text(l10n.rescueCheckedToday),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (kit.usedAt == null && lines.isNotEmpty)
          OutlinedButton.icon(
            key: const Key('rescueUse'),
            icon: const Icon(Symbols.medical_services_rounded),
            label: Text(l10n.rescueUse),
            onPressed: () => markRescueUsed(context, ref),
          ),
        const SizedBox(height: 8),
        TextButton(
          key: const Key('rescueDelete'),
          style: TextButton.styleFrom(foregroundColor: scheme.error),
          onPressed: _delete,
          child: Text(l10n.rescueDelete),
        ),
      ],
    );
  }

  /// Half tablets when the box allows it, else whole units.
  double _step(Drug drug, DrugBox box, double units, {bool down = false}) {
    if (!canHalve(drug.form, box.splittable)) return 1;
    return (down ? units <= 1 : units < 1) ? 0.5 : 1;
  }
}
