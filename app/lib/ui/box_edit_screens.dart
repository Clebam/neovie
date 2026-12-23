import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import '../data/providers.dart';
import '../domain/day.dart';
import '../domain/pharmacy.dart';
import '../domain/renewal.dart';
import '../l10n/app_localizations.dart';
import 'box_icons.dart';
import 'box_scan_screen.dart';
import 'drug_entry_screen.dart';
import 'format.dart';
import 'renewals.dart';
import 'screen_title.dart';
import 'steps.dart';
import 'switch_format_screen.dart';

/// "500 mg · boîte de 100": a format of the drug.
String formatLabel(AppLocalizations l10n, Drug drug, DrugBox box) => [
  if (box.strength case final s? when s.trim().isNotEmpty)
    nbspUnits(s.trim())
  else
    boxContentLabel(l10n, drug.form, ''),
  if (box.size != null) l10n.boxOf(box.size!),
].join(' · ');

String strengthOf(AppLocalizations l10n, Drug drug, DrugBox box) =>
    box.strength?.trim().isNotEmpty ?? false
    ? nbspUnits(box.strength!.trim())
    : boxContentLabel(l10n, drug.form, '');

/// Stock end of [box] once changed, null when unknown.
DateTime? stockEndOf(WidgetRef ref, DrugBox box) {
  final intakes = ref.read(intakesProvider).value ?? const [];
  final doses = ref.read(asNeededDosesProvider).value ?? const [];
  final now = ref.read(clockProvider)();
  return switch (estimateBoxEnd(box, intakes, doses: doses, today: now)) {
    BoxEnd(:final stockEnd) => stockEnd,
    _ => null,
  };
}

/// Usual box size: the current one, the reserve, else the drug database.
int? usualSize(WidgetRef ref, Drug drug, DrugBox box) =>
    box.size ??
    reserveOf(box).firstOrNull ??
    ref
        .read(drugCatalogProvider)
        .find(drug.name)
        ?.variant(box.strength ?? '')
        ?.boxSizes
        .firstOrNull;

/// Shows [text] with « Annuler » that writes [before] back.
void undoSnack(
  BuildContext context,
  WidgetRef ref,
  String text,
  Future<void> Function() undo,
) {
  final l10n = AppLocalizations.of(context);
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(text),
        action: SnackBarAction(label: l10n.cancel, onPressed: undo),
      ),
    );
}

/// "Stock jusqu'au ~~21/01~~ → 20/03".
class StockChange extends StatelessWidget {
  const StockChange({super.key, required this.before, required this.after});
  final DateTime? before;
  final DateTime? after;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    if (before == null && after == null) return const SizedBox.shrink();
    return Text.rich(
      key: const Key('stockChange'),
      TextSpan(
        style: theme.textTheme.titleMedium,
        children: [
          TextSpan(text: l10n.stockUntilLead),
          if (before != null && before != after) ...[
            TextSpan(
              text: dayMonth(before!),
              style: TextStyle(
                decoration: TextDecoration.lineThrough,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            if (after != null) const TextSpan(text: ' → '),
          ],
          if (after != null)
            TextSpan(
              text: dayMonth(after!),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
        ],
      ),
    );
  }
}

/// Every box of the format, one icon each: [added] in blue, [crossed] struck.
class BoxRow extends StatelessWidget {
  const BoxRow({
    super.key,
    required this.opened,
    required this.full,
    this.added = 0,
    this.crossedFromEnd = 0,
    this.openedNew = false,
    this.crossCurrent = false,
  });

  final bool opened;
  final int full;
  final int added;

  /// Last full boxes struck through (removal).
  final int crossedFromEnd;

  /// The first full box is shown opened, in blue.
  final bool openedNew;

  /// Current box struck through.
  final bool crossCurrent;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final fg = scheme.onSurface;
    final blue = scheme.primary;
    final icons = <Widget>[
      if (opened)
        BoxIcon(full: false, color: fg, size: 30, crossed: crossCurrent),
      for (var i = 0; i < full; i++)
        if (openedNew && i == 0)
          BoxIcon(full: false, color: blue, size: 30)
        else
          BoxIcon(
            full: true,
            color: fg,
            size: 30,
            crossed: i >= full - crossedFromEnd,
          ),
      for (var i = 0; i < added; i++)
        BoxIcon(full: true, color: blue, size: 30),
    ];
    return ExcludeSemantics(
      child: Wrap(spacing: 4, runSpacing: 4, children: icons),
    );
  }
}

/// Choice of the format, « + Autre » adds one.
class _FormatChips extends StatelessWidget {
  const _FormatChips({
    required this.drug,
    required this.boxes,
    required this.selected,
    required this.onSelected,
    this.onOther,
  });
  final Drug drug;
  final List<DrugBox> boxes;
  final int? selected;
  final ValueChanged<DrugBox> onSelected;
  final VoidCallback? onOther;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Wrap(
      spacing: 8,
      runSpacing: 4,
      children: [
        for (final b in boxes)
          ChoiceChip(
            key: ValueKey('format${b.id}'),
            label: Text(formatLabel(l10n, drug, b)),
            selected: b.id == selected,
            onSelected: (_) => onSelected(b),
          ),
        if (onOther != null)
          ActionChip(
            key: const Key('formatOther'),
            avatar: const Icon(Symbols.add_rounded),
            label: Text(l10n.otherFormat),
            onPressed: onOther,
          ),
      ],
    );
  }
}

/// Bottom « Annuler » / main action.
class _Actions extends StatelessWidget {
  const _Actions({required this.label, required this.onPressed, this.keyName});
  final String label;
  final VoidCallback? onPressed;
  final String? keyName;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SafeArea(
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
                key: keyName == null ? null : Key(keyName!),
                onPressed: onPressed,
                child: Text(label),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Widget _label(BuildContext context, String text) => Padding(
  padding: const EdgeInsets.only(top: 20, bottom: 8),
  child: Text(text, style: Theme.of(context).textTheme.titleSmall),
);

List<DrugBox> _boxesOf(WidgetRef ref, int drugId) => [
  for (final b in ref.watch(boxesProvider).value ?? const <DrugBox>[])
    if (b.drugId == drugId) b,
];

/// A : « J'ai récupéré des boîtes ». They always go in reserve, after the
/// others: the current box is never replaced.
class ReceiveBoxesScreen extends ConsumerStatefulWidget {
  const ReceiveBoxesScreen({
    super.key,
    required this.drug,
    this.boxId,
    this.scannedSize,
  });
  final Drug drug;
  final int? boxId;

  /// Units of a scanned box.
  final int? scannedSize;

  @override
  ConsumerState<ReceiveBoxesScreen> createState() => _ReceiveBoxesState();
}

class _ReceiveBoxesState extends ConsumerState<ReceiveBoxesScreen> {
  int? _boxId;
  int _count = 1;
  int? _size;
  bool _recordVisit = true;

  @override
  void initState() {
    super.initState();
    _boxId = widget.boxId;
    _size = widget.scannedSize;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final drug = widget.drug;
    final boxes = _boxesOf(ref, drug.id);
    final box =
        boxes.where((b) => b.id == _boxId).firstOrNull ?? boxes.firstOrNull;
    final size = _size ?? (box == null ? null : usualSize(ref, drug, box));
    final reserve = box == null ? const <int>[] : reserveOf(box);
    final after = box == null || size == null
        ? null
        : stockEndOf(
            ref,
            box.copyWith(
              reserve: Value(
                reserveText([
                  ...reserve,
                  for (var i = 0; i < _count; i++) size,
                ]),
              ),
            ),
          );
    return Scaffold(
      appBar: AppBar(title: ScreenTitle(l10n.receiveBoxesTile)),
      bottomNavigationBar: _Actions(
        label: l10n.addToStock,
        keyName: 'addToStock',
        onPressed: box == null || size == null ? null : () => _save(box, size),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        children: [
          _label(context, l10n.strengthLabel),
          _FormatChips(
            drug: drug,
            boxes: boxes,
            selected: box?.id,
            onSelected: (b) => setState(() {
              _boxId = b.id;
              _size = null;
            }),
            onOther: () => openDrugEntry(
              context,
              drugId: drug.id,
              initialStep: DrugEntryStep.boxes,
            ),
          ),
          if (box != null && usualSize(ref, drug, box) == null) ...[
            _label(context, l10n.boxSize),
            CountStepper(
              key: const Key('receiveSize'),
              value: _size,
              unit: unitsWord(l10n, drug.form, _size ?? 2),
              onChanged: (v) => setState(() => _size = v.round()),
            ),
          ],
          _label(context, l10n.howManyBoxes),
          CountStepper(
            key: const Key('receiveCount'),
            value: _count,
            unit: l10n.boxesWord(_count),
            onChanged: (v) => setState(() => _count = v.round()),
          ),
          if (box != null) ...[
            _label(context, l10n.yourStockOf(strengthOf(l10n, drug, box))),
            BoxRow(
              opened: box.size != null && box.openedOn != null,
              full: reserve.length,
              added: _count,
            ),
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Row(
                children: [
                  BoxIcon(
                    full: true,
                    color: Theme.of(context).colorScheme.primary,
                    size: 18,
                  ),
                  const SizedBox(width: 6),
                  Expanded(child: Text(l10n.newInReserve)),
                ],
              ),
            ),
            const SizedBox(height: 12),
            StockChange(before: stockEndOf(ref, box), after: after),
          ],
          const SizedBox(height: 8),
          SwitchListTile(
            key: const Key('recordVisit'),
            contentPadding: EdgeInsets.zero,
            value: _recordVisit,
            onChanged: (v) => setState(() => _recordVisit = v),
            title: Text(l10n.recordVisitSwitch),
            subtitle: Text(
              l10n.recordVisitHint(
                ref.watch(pharmacyVisitProvider).value?.minDelayDays ??
                    defaultMinVisitDelayDays,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _save(DrugBox box, int size) async {
    final l10n = AppLocalizations.of(context);
    final db = ref.read(databaseProvider);
    final now = ref.read(clockProvider)();
    final visitBefore = await db.pharmacyVisit();
    await db.transaction(() async {
      await db.addBoxes(box.id, count: _count, size: size);
      if (_recordVisit) {
        await db.setPharmacyVisit(
          visitBefore.copyWith(
            lastVisit: DateTime(now.year, now.month, now.day),
          ),
        );
      }
    });
    if (!mounted) return;
    final messenger = Navigator.of(context);
    final recorded = _recordVisit;
    undoSnack(
      context,
      ref,
      l10n.boxesAddedSnack(_count),
      () => db.transaction(() async {
        await db.restoreBox(box);
        if (recorded) await db.setPharmacyVisit(visitBefore);
      }),
    );
    messenger.pop();
  }
}

/// B : « J'ouvre une boîte ». The current box ends or is set aside, the
/// first one of the reserve is opened.
class OpenBoxScreen extends ConsumerStatefulWidget {
  const OpenBoxScreen({super.key, required this.drug, this.boxId});
  final Drug drug;
  final int? boxId;

  @override
  ConsumerState<OpenBoxScreen> createState() => _OpenBoxState();
}

class _OpenBoxState extends ConsumerState<OpenBoxScreen> {
  int? _boxId;
  bool _setAside = false;
  DateTime? _openedOn;

  @override
  void initState() {
    super.initState();
    _boxId = widget.boxId;
  }

  /// Units left today in the current box.
  int _left(DrugBox box) {
    final intakes = ref.read(intakesProvider).value ?? const [];
    final now = ref.read(clockProvider)();
    final size = box.size;
    final opened = box.openedOn;
    if (size == null || opened == null) return 0;
    return switch (estimateBoxEnd(box, intakes, today: now)) {
      BoxEnd(:final unitsPerDay) =>
        (size - unitsPerDay * daysBetween(opened, now)).floor().clamp(0, size),
      _ => 0,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final drug = widget.drug;
    final now = ref.watch(clockProvider)();
    final today = DateTime(now.year, now.month, now.day);
    final openedOn = _openedOn ?? today;
    final boxes = _boxesOf(ref, drug.id);
    final box =
        boxes.where((b) => b.id == _boxId).firstOrNull ??
        boxes.where((b) => reserveOf(b).isNotEmpty).firstOrNull ??
        boxes.firstOrNull;
    final reserve = box == null ? const <int>[] : reserveOf(box);
    final hasCurrent = box?.size != null && box?.openedOn != null;
    final keep = _setAside && box != null ? _left(box) : 0;
    final after = box == null || reserve.isEmpty
        ? null
        : stockEndOf(
            ref,
            box.copyWith(
              size: Value(reserve.first),
              openedOn: Value(openedOn),
              reserve: Value(
                reserveText([...reserve.skip(1), if (keep > 0) keep]),
              ),
            ),
          );
    return Scaffold(
      appBar: AppBar(title: ScreenTitle(l10n.openBoxTile)),
      bottomNavigationBar: _Actions(
        label: l10n.openAction,
        keyName: 'openBox',
        onPressed: box == null || reserve.isEmpty
            ? null
            : () => _save(box, openedOn, keep),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        children: [
          if (boxes.length > 1) ...[
            _label(context, l10n.strengthLabel),
            _FormatChips(
              drug: drug,
              boxes: boxes,
              selected: box?.id,
              onSelected: (b) => setState(() => _boxId = b.id),
            ),
          ],
          if (box != null && reserve.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 20),
              child: Text(l10n.noReserveToOpen),
            )
          else if (box != null) ...[
            if (hasCurrent) ...[
              _label(context, l10n.currentBoxOpened(dayMonth(box.openedOn!))),
              RadioGroup<bool>(
                groupValue: _setAside,
                onChanged: (v) => setState(() => _setAside = v ?? false),
                child: Column(
                  children: [
                    RadioListTile<bool>(
                      key: const Key('currentEnded'),
                      contentPadding: EdgeInsets.zero,
                      value: false,
                      title: Text(l10n.currentEnded),
                    ),
                    RadioListTile<bool>(
                      key: const Key('currentSetAside'),
                      contentPadding: EdgeInsets.zero,
                      value: true,
                      title: Text(l10n.currentSetAside),
                      subtitle: Text(l10n.currentSetAsideHint),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 12),
            BoxRow(
              opened: hasCurrent,
              full: reserve.length,
              openedNew: true,
              crossCurrent: hasCurrent && !_setAside,
            ),
            const SizedBox(height: 8),
            Text(
              hasCurrent && !_setAside
                  ? l10n.openExplainEnded(dayMonth(openedOn))
                  : l10n.openExplainAside(dayMonth(openedOn)),
            ),
            ListTile(
              key: const Key('openedOnPick'),
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Symbols.event_rounded),
              title: Text(l10n.openedOnLabel(fullDate(openedOn))),
              trailing: const Icon(Symbols.edit_rounded),
              onTap: () async {
                final d = await showDatePicker(
                  context: context,
                  initialDate: openedOn,
                  firstDate: DateTime(today.year - 1),
                  lastDate: today,
                );
                if (d != null) setState(() => _openedOn = d);
              },
            ),
            StockChange(before: stockEndOf(ref, box), after: after),
          ],
        ],
      ),
    );
  }

  Future<void> _save(DrugBox box, DateTime openedOn, int keep) async {
    final l10n = AppLocalizations.of(context);
    final db = ref.read(databaseProvider);
    await db.openNextBox(box.id, openedOn: openedOn, keepUnits: keep);
    if (!mounted) return;
    final navigator = Navigator.of(context);
    undoSnack(
      context,
      ref,
      l10n.boxOpenedSnack(dayMonth(openedOn)),
      () => db.restoreBox(box),
    );
    navigator.pop();
  }
}

/// D : « Retirer une boîte du stock » (lost, expired, given).
class RemoveBoxesScreen extends ConsumerStatefulWidget {
  const RemoveBoxesScreen({super.key, required this.drug, required this.boxId});
  final Drug drug;
  final int boxId;

  @override
  ConsumerState<RemoveBoxesScreen> createState() => _RemoveBoxesState();
}

class _RemoveBoxesState extends ConsumerState<RemoveBoxesScreen> {
  int _count = 1;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final drug = widget.drug;
    final box = _boxesOf(
      ref,
      drug.id,
    ).where((b) => b.id == widget.boxId).firstOrNull;
    if (box == null) return const Scaffold();
    final reserve = reserveOf(box);
    final hasCurrent = box.size != null && box.openedOn != null;
    final max = reserve.length + (hasCurrent ? 1 : 0);
    final count = _count.clamp(0, max);
    final fromReserve = count < reserve.length ? count : reserve.length;
    final after = stockEndOf(
      ref,
      box.copyWith(
        reserve: Value(
          reserveText(reserve.sublist(0, reserve.length - fromReserve)),
        ),
        openedOn: count > fromReserve ? const Value(null) : Value(box.openedOn),
      ),
    );
    return Scaffold(
      appBar: AppBar(
        title: ScreenTitle('${drug.name} ${strengthOf(l10n, drug, box)}'),
      ),
      bottomNavigationBar: _Actions(
        label: l10n.removeAction,
        keyName: 'removeBoxes',
        onPressed: count == 0 ? null : () => _save(box, count),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        children: [
          _label(context, l10n.removeBoxesTitle),
          Text(l10n.removeBoxesHint),
          const SizedBox(height: 16),
          BoxRow(
            opened: hasCurrent,
            full: reserve.length,
            crossedFromEnd: fromReserve,
            crossCurrent: count > fromReserve,
          ),
          _label(context, l10n.boxesRemovedLabel),
          CountStepper(
            key: const Key('removeCount'),
            value: count,
            unit: l10n.boxesWord(count),
            onChanged: (v) => setState(() => _count = v.round().clamp(1, max)),
          ),
          const SizedBox(height: 12),
          StockChange(before: stockEndOf(ref, box), after: after),
        ],
      ),
    );
  }

  Future<void> _save(DrugBox box, int count) async {
    final l10n = AppLocalizations.of(context);
    final db = ref.read(databaseProvider);
    await db.removeBoxes(box.id, count);
    if (!mounted) return;
    final navigator = Navigator.of(context);
    undoSnack(
      context,
      ref,
      l10n.boxesRemovedSnack(count),
      () => db.restoreBox(box),
    );
    navigator.pop();
  }
}

/// C : one format with every action on it.
class BoxFormatScreen extends ConsumerWidget {
  const BoxFormatScreen({super.key, required this.drug, required this.boxId});
  final Drug drug;
  final int boxId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final box = _boxesOf(ref, drug.id).where((b) => b.id == boxId).firstOrNull;
    if (box == null) return const Scaffold();
    final reserve = reserveOf(box);
    final opened = box.size != null && box.openedOn != null;
    final intakes = ref.watch(intakesProvider).value ?? const [];
    final now = ref.watch(clockProvider)();
    final users = [
      for (final i in intakes)
        if (i.intake.active &&
            i.lines.any(
              (l) =>
                  lineCurrent(l.line, now) &&
                  l.parts.any((p) => p.box.id == box.id),
            ))
          i,
    ];
    final stock = [
      if (opened) l10n.openedBoxCount,
      if (reserve.isNotEmpty) l10n.fullBoxCount(reserve.length),
    ].join(l10n.andWord);
    void push(Widget screen) =>
        Navigator.of(context)
            .push(MaterialPageRoute<void>(builder: (_) => screen));
    Widget action(
      String key,
      Widget leading,
      String text,
      VoidCallback onTap,
    ) => ListTile(
      key: Key(key),
      leading: leading,
      title: Text(text),
      onTap: onTap,
    );
    return Scaffold(
      appBar: AppBar(
        title: ScreenTitle('${drug.name} ${strengthOf(l10n, drug, box)}'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        children: [
          Text(
            [
              boxContentLabel(l10n, drug.form, box.strength ?? ''),
              if (box.size != null) l10n.boxOf(box.size!),
            ].join(' · '),
            style: theme.textTheme.titleMedium,
          ),
          Text(
            [
              stock.isEmpty ? l10n.noBoxInStock : stock,
              l10n.usedByIntakes(users.length),
            ].join(' · '),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          action(
            'formatReceive',
            const BoxIcon(full: true, size: 22),
            l10n.receiveBoxesTile,
            () => push(ReceiveBoxesScreen(drug: drug, boxId: box.id)),
          ),
          if (reserve.isNotEmpty)
            action(
              'formatOpen',
              const BoxIcon(full: false, size: 22),
              l10n.openBoxTile,
              () => push(OpenBoxScreen(drug: drug, boxId: box.id)),
            ),
          if (opened || reserve.isNotEmpty)
            action(
              'formatRemove',
              const Icon(Symbols.remove_rounded),
              l10n.removeBoxesTitle,
              () => push(RemoveBoxesScreen(drug: drug, boxId: box.id)),
            ),
          action(
            'scanBox${box.id}',
            const Icon(Symbols.qr_code_scanner_rounded),
            l10n.scanBoxShort,
            () => scanIntoFormat(context, ref, drug, box),
          ),
          action(
            'formatEdit',
            const Icon(Symbols.edit_rounded),
            l10n.editFormat,
            () => openDrugEntry(
              context,
              drugId: drug.id,
              initialStep: DrugEntryStep.boxes,
            ),
          ),
          action(
            'formatDelete',
            const Icon(Symbols.delete_rounded),
            l10n.deleteFormat,
            () => deleteFormat(context, ref, drug, box),
          ),
        ],
      ),
    );
  }
}

/// « Supprimer ce format »: confirmation, or the switch to another strength
/// when an intake uses it.
Future<void> deleteFormat(
  BuildContext context,
  WidgetRef ref,
  Drug drug,
  DrugBox box,
) async {
  final l10n = AppLocalizations.of(context);
  final db = ref.read(databaseProvider);
  if (await db.boxInUse(box.id)) {
    if (!context.mounted) return;
    final others = (ref.read(boxesProvider).value ?? const <DrugBox>[]).where(
      (b) => b.drugId == drug.id && b.id != box.id,
    );
    if (others.isNotEmpty) {
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => SwitchFormatScreen(drug: drug, box: box),
        ),
      );
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(l10n.boxInUse),
          action: SnackBarAction(
            label: l10n.addOtherStrength,
            onPressed: () => openDrugEntry(
              context,
              drugId: drug.id,
              initialStep: DrugEntryStep.boxes,
            ),
          ),
        ),
      );
    return;
  }
  if (!context.mounted) return;
  final strength = strengthOf(l10n, drug, box);
  final empty = box.openedOn == null && reserveOf(box).isEmpty;
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      icon: const Icon(Symbols.delete_rounded),
      title: Text(l10n.deleteFormatTitle(strength)),
      content: Text(
        empty ? l10n.deleteFormatEmpty : l10n.deleteFormatWithStock,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          key: const Key('confirmDeleteFormat'),
          onPressed: () => Navigator.pop(context, true),
          child: Text(l10n.delete),
        ),
      ],
    ),
  );
  if (ok != true || !context.mounted) return;
  final navigator = Navigator.of(context);
  final deleted = await db.deleteBoxFormat(box.id);
  if (!context.mounted) return;
  undoSnack(
    context,
    ref,
    l10n.formatDeletedSnack(strength),
    () => db.restoreBoxFormat(deleted.box, deleted.parts),
  );
  if (navigator.canPop()) navigator.pop();
}

/// Boxes on the drug sheet: two large tiles, then « Mon stock » with a
/// C2 line per format; a line opens the format.
class StockSection extends ConsumerWidget {
  const StockSection({super.key, required this.drug, required this.boxes});
  final Drug drug;
  final List<DrugBox> boxes;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final intakes = ref.watch(intakesProvider).value ?? const [];
    final doses = ref.watch(asNeededDosesProvider).value ?? const [];
    final now = ref.watch(clockProvider)();
    final renew = watchBoxesToRenew(ref);
    final states = {
      for (final b in boxes)
        b.id: stockStateOf(
          b,
          estimateBoxEnd(b, intakes, doses: doses, today: now),
          renew,
          now,
        ),
    };
    final ends = [for (final s in states.values) ?s.end]..sort();
    void push(Widget screen) =>
        Navigator.of(context)
            .push(MaterialPageRoute<void>(builder: (_) => screen));
    Widget tile(
      String key,
      bool full,
      String title,
      String hint,
      VoidCallback onTap,
    ) => Expanded(
      child: Card(
        key: Key(key),
        margin: EdgeInsets.zero,
        color: scheme.primaryContainer,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BoxIcon(full: full, color: scheme.onPrimaryContainer, size: 30),
                const SizedBox(height: 6),
                Text(
                  title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: scheme.onPrimaryContainer,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  hint,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onPrimaryContainer,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              tile(
                'receiveBoxes',
                true,
                l10n.receiveBoxesTile,
                l10n.receiveBoxesHint,
                () => push(ReceiveBoxesScreen(drug: drug)),
              ),
              const SizedBox(width: 8),
              tile(
                'openBoxTile',
                false,
                l10n.openBoxTile,
                l10n.openBoxHint,
                () => push(OpenBoxScreen(drug: drug)),
              ),
            ],
          ),
        ),
        for (final text in pendingSwitches(l10n, drug, intakes, now))
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Row(
              children: [
                Icon(Symbols.event_upcoming_rounded, color: scheme.primary),
                const SizedBox(width: 8),
                Expanded(child: Text(text, key: const Key('pendingSwitch'))),
              ],
            ),
          ),
        Card(
          margin: const EdgeInsets.only(top: 8, bottom: 8),
          color: scheme.surfaceContainerHigh,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 4, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  ends.isEmpty
                      ? l10n.myStock
                      : l10n.myStockUntil(dayMonth(ends.first)),
                  key: const Key('myStock'),
                  style: theme.textTheme.titleSmall,
                ),
                for (final b in boxes)
                  InkWell(
                    key: ValueKey('format${b.id}'),
                    onTap: () => push(BoxFormatScreen(drug: drug, boxId: b.id)),
                    child: _emptyOr(
                      context,
                      b,
                      states[b.id]!,
                      StockLine(
                        label: strengthOf(l10n, drug, b),
                        state: states[b.id]!,
                        trailing: Icon(
                          Symbols.chevron_right_rounded,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// « 1000 mg   aucune boîte › » for a format without stock.
  Widget _emptyOr(
    BuildContext context,
    DrugBox b,
    StockState state,
    Widget line,
  ) {
    if (state.opened || state.full > 0) return line;
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        children: [
          Expanded(
            child: Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              children: [
                ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: 52),
                  child: Text(
                    strengthOf(l10n, drug, b),
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
                Text(
                  l10n.noBoxInStock,
                  style: TextStyle(color: scheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
          Icon(Symbols.chevron_right_rounded, color: scheme.onSurfaceVariant),
        ],
      ),
    );
  }
}

/// Scans a box bought: it must be this drug and strength, else the user
/// decides; then « J'ai récupéré des boîtes » with its size.
Future<void> scanIntoFormat(
  BuildContext context,
  WidgetRef ref,
  Drug drug,
  DrugBox box,
) async {
  final any = await scanAnyBox(context, ref);
  if (any == null || !context.mounted) return;
  // A code linked to a product of the list: no size in it.
  if (any is LinkedCode) {
    if (any.drugId != drug.id) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).linkedOtherProduct),
        ),
      );
      return;
    }
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ReceiveBoxesScreen(drug: drug, boxId: box.id),
      ),
    );
    return;
  }
  if (any is! BoxScan) return;
  final scan = any;
  final known = ref.read(drugCatalogProvider).find(drug.name);
  final sameDrug =
      known != null &&
      (known == scan.box.drug || known.inn == scan.box.drug.inn);
  if (!sameDrug || scan.box.variant.strength != (box.strength ?? '')) {
    final l10n = AppLocalizations.of(context);
    final keep = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        key: const Key('scanMismatch'),
        title: Text(l10n.scanMismatchTitle),
        content: Text(
          l10n.scanMismatchText(
            '${scan.box.drug.name} ${scan.box.variant.strength}'.trim(),
            boxLabel(drug, box),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.scanMismatchKeep),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
        ],
      ),
    );
    if (keep != true || !context.mounted) return;
  }
  await Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => ReceiveBoxesScreen(
        drug: drug,
        boxId: box.id,
        scannedSize: scan.box.units,
      ),
    ),
  );
}
