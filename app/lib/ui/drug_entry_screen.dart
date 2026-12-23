import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import '../data/providers.dart';
import '../data/suggestions.dart';
import '../domain/renewal.dart';
import '../l10n/app_localizations.dart';
import 'amount_field.dart';
import 'box_scan_screen.dart';
import 'clear_button.dart';
import 'confirm_discard.dart';
import 'entry_check.dart';
import 'format.dart';
import 'pharmacy_visit_ui.dart';
import 'screen_title.dart';
import 'steps.dart';
import 'unit_glyphs.dart';

/// One box of the drug: what is written on it, units per box, opening day.
class _Box {
  _Box({
    this.id,
    this.strength = '',
    this.size,
    this.openedOn,
    this.reserve,
    this.splittable,
  });
  final int? id;
  String strength;
  int? size;
  DateTime? openedOn;

  /// False for tablets the drug database lists as not scored; else the user's answer.
  bool? splittable;

  /// Kept as is: reserve boxes are managed on the drug sheet.
  final String? reserve;

  /// Custom box typed by the patient (« Autre boîte »).
  bool custom = false;

  /// Boxes of this strength at hand, counted after a scan: the others go in reserve.
  int count = 1;

  /// Further boxes of this strength scanned with another size (30 then 90).
  final otherSizes = <int>[];
  final key = GlobalKey();

  /// Just added with « Autre boîte »: appears with an animation, field focused.
  bool fresh = false;

  _Box copy() =>
      _Box(
          id: id,
          strength: strength,
          size: size,
          openedOn: openedOn,
          reserve: reserve,
          splittable: splittable,
        )
        ..custom = custom
        ..count = count
        ..otherSizes.addAll(otherSizes);

  String get sig => '$id|$strength|$size|$openedOn|$splittable|$count';
}

enum DrugEntryStep { drug, boxes, check }

/// Opens the entry, then asks the last pharmacy visit over the screen returned
/// to, once. The id of a new drug, null otherwise.
Future<int?> openDrugEntry(
  BuildContext context, {
  int? drugId,
  DrugEntryStep initialStep = DrugEntryStep.drug,
  bool scanFirst = false,
  bool rootNavigator = false,
}) async {
  final id = await Navigator.of(context, rootNavigator: rootNavigator)
      .push<int?>(
        MaterialPageRoute(
          builder: (_) => DrugEntryScreen(
            drugId: drugId,
            initialStep: initialStep,
            scanFirst: scanFirst,
          ),
        ),
      );
  if (context.mounted) await askLastVisitOnce(context);
  return id;
}

/// New drug as three questions on a line (12-saisie-retenue.html): which drug, which
/// boxes, then a summary. With [drugId], edits that drug and opens [initialStep].
class DrugEntryScreen extends ConsumerStatefulWidget {
  const DrugEntryScreen({
    super.key,
    this.drugId,
    this.initialStep = DrugEntryStep.drug,
    this.scanFirst = false,
  });
  final int? drugId;
  final DrugEntryStep initialStep;

  /// Opens the camera right away (« Scanner une boîte » of the first launch).
  final bool scanFirst;

  @override
  ConsumerState<DrugEntryScreen> createState() => _DrugEntryScreenState();
}

class _DrugEntryScreenState extends ConsumerState<DrugEntryScreen> {
  final _query = TextEditingController();
  late var _step = widget.drugId == null
      ? DrugEntryStep.drug
      : widget.initialStep;
  String? _name;
  String? _form;
  DrugSuggestion? _suggestion;
  Drug? _existing;
  final List<_Box> _boxes = [];
  final List<int> _removed = [];
  bool _loaded = false;
  bool _freeName = false;
  bool _asNeeded = false;
  final _instruction = TextEditingController();

  /// Boxes come from the camera: counted one strength per line (« Vos boîtes de … »).
  bool _scanned = false;

  /// Code outside the drug database scanned for this new product: linked to it
  /// on save.
  String? _pendingCode;

  /// Saved drug, to enable « Enregistrer » only on a real change.
  String? _savedSig;

  /// Step opened from the summary of a saved drug: « Annuler » restores this.
  ({
    String? name,
    String? form,
    DrugSuggestion? suggestion,
    bool asNeeded,
    String instruction,
    List<_Box> boxes,
    List<int> removed,
    bool freeName,
  })?
  _block;

  String get _sig => [
    _name,
    _form,
    _asNeeded,
    _instruction.text.trim(),
    for (final b in _boxes) b.sig,
  ].join('§');

  bool get _dirty => _existing == null || _sig != _savedSig;

  /// A new drug with something to lose when leaving.
  bool get _started =>
      _name != null ||
      _query.text.trim().isNotEmpty ||
      _boxes.isNotEmpty ||
      _instruction.text.trim().isNotEmpty ||
      _pendingCode != null;

  bool get _unsaved => _existing == null ? _started : _dirty;

  void _openBlock(DrugEntryStep s) => setState(() {
    _block = (
      name: _name,
      form: _form,
      suggestion: _suggestion,
      asNeeded: _asNeeded,
      instruction: _instruction.text,
      boxes: [for (final b in _boxes) b.copy()],
      removed: [..._removed],
      freeName: _freeName,
    );
    _step = s;
  });

  void _cancelBlock() => setState(() {
    final b = _block!;
    _name = b.name;
    _form = b.form;
    _suggestion = b.suggestion;
    _asNeeded = b.asNeeded;
    _instruction.text = b.instruction;
    _query.text = b.name ?? '';
    _freeName = b.freeName;
    _boxes
      ..clear()
      ..addAll(b.boxes);
    _removed
      ..clear()
      ..addAll(b.removed);
    _block = null;
    _step = DrugEntryStep.check;
  });

  Future<void> _leave() async {
    if (_block != null) return _cancelBlock();
    if (_unsaved && !await confirmDiscard(context)) return;
    if (mounted) Navigator.of(context).pop();
  }

  @override
  void initState() {
    super.initState();
    final id = widget.drugId;
    if (id == null) {
      _loaded = true;
      if (widget.scanFirst) {
        WidgetsBinding.instance.addPostFrameCallback((_) => _scan());
      }
      return;
    }
    final db = ref.read(databaseProvider);
    Future.wait([db.drug(id), db.boxesOf(id)]).then((r) {
      final d = r[0] as Drug?;
      if (!mounted || d == null) return;
      setState(() {
        _existing = d;
        _name = d.name;
        _form = d.form;
        _asNeeded = d.asNeeded;
        _instruction.text = d.instruction ?? '';
        _suggestion = ref.read(drugCatalogProvider).find(d.name);
        _freeName = _suggestion == null;
        _query.text = d.name;
        for (final b in r[1] as List<DrugBox>) {
          _boxes.add(
            _Box(
              id: b.id,
              strength: b.strength ?? '',
              size: b.size,
              openedOn: b.openedOn,
              reserve: b.reserve,
              splittable: b.splittable,
            )..custom = _suggestion?.variant(b.strength ?? '') == null,
          );
        }
        _savedSig = _sig;
        _loaded = true;
      });
    });
  }

  @override
  void dispose() {
    _query.dispose();
    _instruction.dispose();
    super.dispose();
  }

  DateTime get _today {
    final now = ref.read(clockProvider)();
    return DateTime(now.year, now.month, now.day);
  }

  void _pickSuggestion(DrugSuggestion s) => setState(() {
    final changed = _suggestion != s;
    _suggestion = s;
    _name = s.label;
    _form = s.form;
    _freeName = false;
    _scanned = false;
    if (changed && _existing == null) {
      _boxes.clear();
      if (s.strengths.length == 1) _toggle(s.strengths.single);
    }
    _step = DrugEntryStep.boxes;
  });

  /// Fills the drug and its box from a scanned box, after the user confirmed it.
  Future<void> _scan() async {
    final scan = await scanAnyBox(context, ref);
    if (scan == null || !mounted) return;
    switch (scan) {
      case final BoxScan s:
        _applyScan(s.box);
      case final UnknownCode u:
        setState(() => _pendingCode = u.unknownCode);
      case LinkedCode _:
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context).linkedOtherProduct),
          ),
        );
    }
  }

  /// « Scanner un autre dosage »: another box of the same drug joins the list
  /// (one more box when that strength is already there).
  Future<void> _scanAnother() async {
    final scan = await scanBox(context, ref);
    if (scan == null || !mounted) return;
    final s = scan.box.drug;
    final v = scan.box.variant;
    if (s.name != _suggestion?.name) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).scanOtherDrug(s.name)),
        ),
      );
      return;
    }
    setState(() {
      final same = _boxes.where((b) => b.strength == v.strength).firstOrNull;
      if (same != null) {
        final size =
            scan.box.units ??
            (v.boxSizes.length == 1 ? v.boxSizes.single : null);
        if (size != null && same.size != null && size != same.size) {
          same.otherSizes.add(size);
        } else {
          same.count++;
        }
        return;
      }
      _boxes.add(
        _Box(
          strength: v.strength,
          size:
              scan.box.units ??
              (v.boxSizes.length == 1 ? v.boxSizes.single : null),
          openedOn: _today,
          splittable: v.scored == false ? false : null,
        )..custom = v.strength.isEmpty,
      );
    });
  }

  void _applyScan(ScannedBox scanned) => setState(() {
    final s = scanned.drug;
    final v = scanned.variant;
    _suggestion = s;
    _name = s.label;
    _query.text = s.name;
    _form = v.form;
    _freeName = false;
    _scanned = true;
    _boxes.clear();
    _boxes.add(
      _Box(
        strength: v.strength,
        size:
            scanned.units ??
            (v.boxSizes.length == 1 ? v.boxSizes.single : null),
        openedOn: _today,
        splittable: v.scored == false ? false : null,
      )..custom = v.strength.isEmpty,
    );
    _step = DrugEntryStep.boxes;
  });

  void _useFreeName(String name) => setState(() {
    _suggestion = null;
    _name = name.trim();
    _freeName = true;
    _scanned = false;
    if (_existing == null) {
      _boxes.removeWhere((b) => !b.custom);
    }
  });

  /// Selects or unselects the usual box of [strength] (call inside setState).
  void _toggle(String strength) {
    final box = _boxes.where((b) => b.strength == strength).firstOrNull;
    if (box != null) {
      _remove(box);
      return;
    }
    final variant = _suggestion?.variant(strength);
    final sizes = variant?.boxSizes ?? const [];
    _boxes.add(
      _Box(
        strength: strength,
        size: sizes.length == 1 ? sizes.single : null,
        openedOn: _today,
        splittable: variant?.scored == false ? false : null,
      ),
    );
    if (_suggestion?.formFor(strength) case final f?) _form = f;
  }

  Future<void> _removeChecked(_Box box) async {
    if (box.id != null &&
        await ref.read(databaseProvider).boxInUse(box.id!) &&
        mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).boxInUse)),
      );
      return;
    }
    setState(() => _remove(box));
  }

  void _remove(_Box box) {
    _boxes.remove(box);
    if (box.id != null) _removed.add(box.id!);
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final name = _name!;
    final draft = Drug(
      id: _existing?.id ?? -1,
      name: name,
      active: true,
      cleared: false,
      asNeeded: _asNeeded,
    );
    final intakes = ref.read(intakesProvider).value ?? const [];
    final catalog = ref.read(drugCatalogProvider);
    for (final b in _boxes) {
      final strength = b.strength.trim();
      if (strength.isNotEmpty &&
          implausibleStrength(strength, draft, intakes, catalog) &&
          !await confirmEntry(
            context,
            entryCheckMessage(
              l10n,
              drug: name,
              typed: l10n.entryCheckBox(strength),
              strengthsMg: [
                ...catalog.usualStrengthsMg(name),
                for (final o in _boxes)
                  if (o != b) ?massInMg(o.strength),
              ],
            ),
          )) {
        return;
      }
      if (!mounted) return;
    }
    final db = ref.read(databaseProvider);
    final now = ref.read(clockProvider)();
    final id = await db.transaction(() async {
      final id = await db.saveDrug(
        DrugsCompanion(
          id: _existing == null ? const Value.absent() : Value(_existing!.id),
          name: Value(name),
          form: Value(_form),
          asNeeded: Value(_asNeeded),
          instruction: Value(
            _instruction.text.trim().isEmpty ? null : _instruction.text.trim(),
          ),
        ),
        [
          for (final b in _boxes)
            DrugBoxesCompanion(
              id: b.id == null ? const Value.absent() : Value(b.id!),
              drugId: const Value(-1),
              strength: Value(
                b.strength.trim().isEmpty ? null : b.strength.trim(),
              ),
              size: Value(b.size),
              openedOn: Value(b.openedOn),
              reserve: b.id != null
                  ? Value(b.reserve)
                  : (b.count > 1 || b.otherSizes.isNotEmpty) && b.size != null
                  ? Value(
                      [
                        ...List.filled(b.count - 1, b.size),
                        ...b.otherSizes,
                      ].join(','),
                    )
                  : const Value.absent(),
              splittable: Value(b.splittable),
            ),
        ],
        removedBoxIds: _removed,
      );
      if (_pendingCode case final code? when _existing == null) {
        final boxes = await (db.select(
          db.drugBoxes,
        )..where((b) => b.drugId.equals(id))).get();
        await db.linkCode(
          code,
          drugId: id,
          boxId: boxes.length == 1 ? boxes.single.id : null,
          now: now,
        );
      }
      return id;
    });
    if (mounted) Navigator.of(context).pop(_existing == null ? id : null);
  }

  bool get _canContinue => switch (_step) {
    DrugEntryStep.drug => _name != null && _name!.isNotEmpty,
    DrugEntryStep.boxes => _boxes.isNotEmpty,
    DrugEntryStep.check => true,
  };

  void _continue() => setState(() {
    _step = DrugEntryStep.values[_step.index + 1];
  });

  Future<DateTime?> _pickDay(DateTime initial) {
    final today = _today;
    return showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(today.year - 1),
      lastDate: DateTime(today.year + 1, 12, 31),
    );
  }

  FlowStepState _state(DrugEntryStep s) => s == _step
      ? FlowStepState.current
      : s.index < _step.index || (_existing != null && _canReach(s))
      ? FlowStepState.done
      : FlowStepState.todo;

  bool _canReach(DrugEntryStep s) => switch (s) {
    DrugEntryStep.drug => true,
    DrugEntryStep.boxes => _name != null,
    DrugEntryStep.check => _boxes.isNotEmpty,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final name = _name ?? '';
    Widget row(
      DrugEntryStep s,
      Widget current,
      String doneTitle,
      String? done,
      String todo,
    ) {
      final state = _state(s);
      return StepRow(
        number: s.index + 1,
        state: state,
        isLast: s == DrugEntryStep.check,
        child: switch (state) {
          FlowStepState.current => current,
          FlowStepState.done => StepSummaryCard(
            title: doneTitle,
            subtitle: done,
            editLabel: l10n.entryModify,
            onEdit: () => _existing != null && _step == DrugEntryStep.check
                ? _openBlock(s)
                : setState(() => _step = s),
          ),
          FlowStepState.todo => StepSummaryCard(title: todo),
        },
      );
    }

    return PopScope(
      canPop: _existing == null && !_started,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _leave();
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            tooltip: l10n.close,
            icon: const Icon(Symbols.close_rounded),
            onPressed: _leave,
          ),
          title: ScreenTitle(_existing == null ? l10n.newDrug : l10n.editDrug),
        ),
        body: !_loaded
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
                children: [
                  row(
                    DrugEntryStep.drug,
                    _drugStep(l10n),
                    name,
                    _form,
                    l10n.entryWhichDrug,
                  ),
                  row(
                    DrugEntryStep.boxes,
                    _boxesStep(l10n),
                    [
                      for (final b in _boxes)
                        boxContentLabel(l10n, _form, b.strength),
                    ].join(l10n.listAnd),
                    _boxes.isEmpty
                        ? null
                        : {
                            for (final b in _boxes)
                              if (b.size != null)
                                l10n.boxOfUnits(
                                  b.size!,
                                  unitsWord(l10n, _form, b.size!),
                                ),
                          }.join(', '),
                    l10n.entryStepBoxes,
                  ),
                  row(
                    DrugEntryStep.check,
                    _checkStep(l10n),
                    l10n.entryStepCheck,
                    null,
                    l10n.entryStepCheck,
                  ),
                ],
              ),
        bottomNavigationBar: !_loaded
            ? null
            : SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                  child: _block != null
                      // A step opened from the summary of a saved drug.
                      ? Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                style: _bigButton,
                                onPressed: _cancelBlock,
                                child: Text(l10n.cancel),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: FilledButton(
                                key: const Key('drugBlockValidate'),
                                style: _bigButton,
                                onPressed: _canContinue
                                    ? () => setState(() {
                                        _block = null;
                                        _step = DrugEntryStep.check;
                                      })
                                    : null,
                                child: Text(l10n.validate),
                              ),
                            ),
                          ],
                        )
                      : _step == DrugEntryStep.check
                      ? Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                style: _bigButton,
                                onPressed: _existing != null
                                    ? _leave
                                    : () => setState(
                                        () => _step = DrugEntryStep.boxes,
                                      ),
                                child: Text(
                                  _existing != null
                                      ? l10n.cancel
                                      : l10n.entryBack,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: FilledButton(
                                style: _bigButton,
                                onPressed: _dirty ? _save : null,
                                child: Text(l10n.save),
                              ),
                            ),
                          ],
                        )
                      : FilledButton(
                          style: _bigButton,
                          onPressed: _canContinue ? _continue : null,
                          child: Text(l10n.entryContinue),
                        ),
                ),
              ),
      ),
    );
  }

  static final _bigButton = ButtonStyle(
    minimumSize: WidgetStateProperty.all(const Size.fromHeight(52)),
  );

  Widget _drugStep(AppLocalizations l10n) {
    final theme = Theme.of(context);
    final query = _query.text.trim();
    final results = query.isEmpty
        ? const <DrugSuggestion>[]
        : ref.read(drugCatalogProvider).search(query);
    return CurrentStepCard(
      title: l10n.entryWhichDrug,
      children: [
        TextField(
          key: const Key('drugSearch'),
          controller: _query,
          autofocus: _existing == null,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            suffixIcon: ClearButton(
              controller: _query,
              onCleared: () => setState(() {}),
            ),
            prefixIcon: const Icon(Symbols.search_rounded),
            border: const OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(28)),
            ),
          ),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 4),
        Text(l10n.entrySearchHint, style: theme.textTheme.bodySmall),
        if (_existing == null)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              key: const Key('scanBox'),
              icon: const Icon(Symbols.qr_code_scanner_rounded),
              label: Text(l10n.scanBox),
              onPressed: _scan,
            ),
          ),
        if (_pendingCode case final code? when _existing == null)
          Row(
            key: const Key('pendingCode'),
            children: [
              const Icon(Symbols.link_rounded, size: 18),
              const SizedBox(width: 6),
              Expanded(child: Text(l10n.codeWillLink(code))),
              IconButton(
                tooltip: l10n.cancel,
                icon: const Icon(Symbols.close_rounded),
                onPressed: () => setState(() => _pendingCode = null),
              ),
            ],
          ),
        const SizedBox(height: 8),
        for (final s in results)
          Card(
            margin: const EdgeInsets.symmetric(vertical: 4),
            color: _suggestion == s
                ? theme.colorScheme.primaryContainer
                : theme.colorScheme.surfaceContainerHigh,
            child: ListTile(
              leading: Icon(drugIcon(s.form)),
              title: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: s.name,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    if (s.label != s.name) TextSpan(text: ' (${s.inn})'),
                  ],
                ),
              ),
              subtitle: Text(
                [
                  ?s.form,
                  if (s.strengths.isNotEmpty) s.strengths.join(', '),
                ].join(' · '),
              ),
              trailing: const Icon(Symbols.chevron_right_rounded),
              onTap: () => _pickSuggestion(s),
            ),
          ),
        if (query.isNotEmpty)
          Card(
            margin: const EdgeInsets.symmetric(vertical: 4),
            color: _freeName && _name == query
                ? theme.colorScheme.primaryContainer
                : null,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: theme.colorScheme.outlineVariant),
            ),
            child: ListTile(
              leading: const Icon(Symbols.edit_rounded),
              title: Text(l10n.entryUseFree(query)),
              subtitle: Text(l10n.entryUseFreeHint),
              onTap: () => _useFreeName(query),
            ),
          ),
        if (_freeName && _name != null) ...[
          const SizedBox(height: 12),
          Text(l10n.entryWhichForm, style: theme.textTheme.titleSmall),
          const SizedBox(height: 4),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final f in drugForms)
                ChoiceChip(
                  label: Text(f),
                  selected: _form == f,
                  onSelected: (on) => setState(() => _form = on ? f : null),
                ),
            ],
          ),
        ],
      ],
    );
  }

  /// After a scan: how many boxes of each scanned strength, and another strength.
  Widget _scannedBoxesStep(AppLocalizations l10n) {
    final theme = Theme.of(context);
    final name = _suggestion?.name ?? _name ?? '';
    final single = _boxes.length == 1;
    return CurrentStepCard(
      title: single
          ? l10n.scanCountTitle
          : l10n.scanBoxesTitle(elision(name), name),
      children: [
        if (!single)
          Text(l10n.scanBoxesHelp, style: theme.textTheme.bodyMedium),
        for (final b in _boxes) ...[
          const SizedBox(height: 8),
          Card(
            key: ValueKey('scanned-${b.strength}'),
            margin: EdgeInsets.zero,
            color: theme.colorScheme.surfaceContainerHigh,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    [
                      '$name ${nbspUnits(b.strength)}'.trim(),
                      if (b.size case final size?)
                        l10n.boxOfUnits(size, unitsWord(l10n, _form, size)),
                    ].join(', '),
                    style: theme.textTheme.titleSmall,
                  ),
                  CountStepper(
                    key: ValueKey('boxCount-${b.strength}'),
                    value: b.count,
                    min: 1,
                    unit: l10n.boxesWord(b.count),
                    onChanged: (v) => setState(() => b.count = v.round()),
                  ),
                  if (b.size case final size?)
                    Text(
                      l10n.stockSummary(
                        l10n.boxesCount(b.count),
                        elision(name),
                        '$name ${nbspUnits(b.strength)}'.trim(),
                        size,
                        unitsWord(l10n, _form, size),
                        b.count * size,
                        unitsWord(l10n, _form, b.count * size),
                      ),
                      textAlign: TextAlign.center,
                    )
                  else
                    _boxDetail(l10n, b),
                  for (final other in b.otherSizes)
                    Text(
                      '+ 1 ${l10n.boxOfUnits(other, unitsWord(l10n, _form, other))}',
                      textAlign: TextAlign.center,
                    ),
                  if (!single)
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton.icon(
                        icon: const Icon(Symbols.delete_rounded),
                        label: Text(l10n.delete),
                        onPressed: () => setState(() => _boxes.remove(b)),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
        const SizedBox(height: 8),
        OutlinedButton.icon(
          key: const Key('scanAnother'),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(52),
          ),
          icon: const Icon(Symbols.qr_code_scanner_rounded),
          label: Text(l10n.scanAnother),
          onPressed: _scanAnother,
        ),
        if (!single) ...[
          const SizedBox(height: 8),
          Text(
            l10n.proposedDoseNext(formKey(_form)),
            style: theme.textTheme.bodySmall,
          ),
        ],
      ],
    );
  }

  Widget _boxesStep(AppLocalizations l10n) {
    if (_scanned && _existing == null) return _scannedBoxesStep(l10n);
    final theme = Theme.of(context);
    final usual = _suggestion?.strengths ?? const <String>[];
    final shown = [
      ...usual,
      for (final b in _boxes)
        if (!usual.contains(b.strength) && !b.custom) b.strength,
    ];
    return CurrentStepCard(
      title: l10n.entryWhichBoxes(
        elision(_suggestion?.name ?? _name ?? ''),
        _suggestion?.name ?? _name ?? '',
      ),
      children: [
        Text(l10n.entryBoxesHelp, style: theme.textTheme.bodyMedium),
        const SizedBox(height: 8),
        for (final strength in shown)
          _CheckBoxCard(
            title: boxContentLabel(
              l10n,
              _suggestion?.formFor(strength) ?? _form,
              strength,
            ),
            subtitle: '${_suggestion?.name ?? _name} $strength',
            checked: _boxes.any((b) => b.strength == strength),
            onTap: () {
              final box = _boxes.where((b) => b.strength == strength);
              if (box.isEmpty) {
                setState(() => _toggle(strength));
              } else {
                _removeChecked(box.first);
              }
            },
          ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            icon: const Icon(Symbols.add_rounded),
            label: Text(l10n.entryOtherBox),
            onPressed: () {
              final box = _Box(openedOn: _today)
                ..custom = true
                ..fresh = true;
              setState(() => _boxes.add(box));
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (box.key.currentContext case final c? when c.mounted) {
                  Scrollable.ensureVisible(
                    c,
                    duration: const Duration(milliseconds: 300),
                    alignment: 0.1,
                  );
                }
              });
            },
          ),
        ),
        for (final b in _boxes) ...[
          const SizedBox(height: 8),
          if (b.fresh)
            // Same entrance as the « Validée » stamp.
            TweenAnimationBuilder<double>(
              key: ValueKey('fresh${b.key}'),
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 300),
              builder: (_, t, child) => Transform.scale(
                scale: 0.8 + 0.2 * t,
                child: Opacity(opacity: t, child: child),
              ),
              child: _boxDetail(l10n, b),
            )
          else
            _boxDetail(l10n, b),
        ],
      ],
    );
  }

  Widget _boxDetail(AppLocalizations l10n, _Box b) {
    final theme = Theme.of(context);
    final form = _suggestion?.formFor(b.strength) ?? _form;
    final sizes = _suggestion?.variant(b.strength)?.boxSizes ?? const [];
    return Card(
      key: b.key,
      margin: EdgeInsets.zero,
      color: theme.colorScheme.surfaceContainerHigh,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    boxContentLabel(l10n, form, b.strength),
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                if (b.custom)
                  IconButton(
                    tooltip: l10n.removeBox,
                    icon: const Icon(Symbols.delete_rounded),
                    onPressed: () => _removeChecked(b),
                  ),
              ],
            ),
            if (b.custom)
              AmountField(
                key: ValueKey('strength${b.key}'),
                value: b.strength,
                units: strengthUnits,
                label: l10n.entryWrittenOnBox,
                hint: l10n.entryWrittenOnBoxHint,
                autofocus: b.fresh,
                onChanged: (v) => setState(() => b.strength = v),
              ),
            const SizedBox(height: 8),
            Text(
              l10n.entryHowMany(
                elision(unitsWord(l10n, form, 2)),
                unitsWord(l10n, form, 2),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            CountStepper(
              key: ValueKey('size${b.key}'),
              value: b.size,
              unit: unitsWord(l10n, form, b.size ?? 2),
              onChanged: (v) => setState(() => b.size = v.round()),
            ),
            if (sizes.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final n in sizes)
                    ChoiceChip(
                      label: Text('$n'),
                      selected: b.size == n,
                      onSelected: (_) => setState(() => b.size = n),
                    ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                l10n.entryUsualSizes,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall,
              ),
            ],
            const SizedBox(height: 12),
            Text(l10n.boxOpenedOn, style: theme.textTheme.titleSmall),
            const SizedBox(height: 4),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                alignment: Alignment.centerLeft,
                minimumSize: const Size.fromHeight(48),
              ),
              icon: const Icon(Symbols.calendar_today_rounded, size: 18),
              label: Text(switch (b.openedOn) {
                null => l10n.boxOpenedOnUnset,
                final d when d == _today => l10n.todayDate(longDate(d)),
                final d => longDate(d),
              }),
              onPressed: () async {
                final d = await _pickDay(b.openedOn ?? _today);
                if (d != null) setState(() => b.openedOn = d);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _checkStep(AppLocalizations l10n) {
    final theme = Theme.of(context);
    final intakes = ref.watch(intakesProvider).value ?? const [];
    final existing = _existing;
    return CurrentStepCard(
      title: l10n.entryCheck,
      children: [
        Card(
          margin: const EdgeInsets.only(bottom: 8),
          color: theme.colorScheme.surfaceContainerHigh,
          child: ListTile(
            leading: Icon(drugIcon(_form)),
            title: Text(
              _name ?? '',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: _form == null ? null : Text(_form!),
            onTap: () => setState(() => _step = DrugEntryStep.drug),
          ),
        ),
        for (final b in _boxes)
          Card(
            margin: const EdgeInsets.only(bottom: 8),
            color: theme.colorScheme.surfaceContainerHigh,
            child: ListTile(
              leading: const Icon(Symbols.package_2_rounded),
              title: Text(
                boxContentLabel(
                  l10n,
                  _suggestion?.formFor(b.strength) ?? _form,
                  b.strength,
                ),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(
                [
                  if (b.strength.isNotEmpty)
                    '${_suggestion?.name ?? _name} ${nbspUnits(b.strength)}',
                  if (b.size != null) l10n.boxOf(b.size!),
                  if (b.openedOn != null) l10n.openedOn(shortDate(b.openedOn!)),
                  if (existing != null && b.id != null)
                    if (estimateBoxEnd(
                          DrugBox(
                            id: b.id!,
                            drugId: existing.id,
                            strength: b.strength,
                            size: b.size,
                            openedOn: b.openedOn,
                            reserve: b.reserve,
                          ),
                          intakes,
                          doses:
                              ref.watch(asNeededDosesProvider).value ??
                              const [],
                          today: _today,
                        )
                        case BoxEnd(:final stockEnd))
                      l10n.estimatedEnd(shortDate(stockEnd)),
                ].join(' · '),
              ),
              onTap: () => setState(() => _step = DrugEntryStep.boxes),
            ),
          ),
        const SizedBox(height: 4),
        Card(
          margin: const EdgeInsets.only(bottom: 8),
          color: theme.colorScheme.surfaceContainerHigh,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l10n.howTaken, style: theme.textTheme.titleMedium),
                RadioGroup<bool>(
                  groupValue: _asNeeded,
                  onChanged: (v) => setState(() => _asNeeded = v ?? false),
                  child: Column(
                    children: [
                      RadioListTile<bool>(
                        key: const Key('takenScheduled'),
                        contentPadding: EdgeInsets.zero,
                        title: Text(l10n.takenScheduled),
                        subtitle: Text(l10n.takenScheduledDetail),
                        value: false,
                      ),
                      RadioListTile<bool>(
                        key: const Key('takenAsNeeded'),
                        contentPadding: EdgeInsets.zero,
                        title: Text(l10n.takenAsNeeded),
                        subtitle: Text(l10n.takenAsNeededDetail),
                        value: true,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        Card(
          margin: const EdgeInsets.only(bottom: 8),
          color: theme.colorScheme.surfaceContainerHigh,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.instructionQuestion,
                  style: theme.textTheme.titleMedium,
                ),
                Text(l10n.instructionInfo, style: theme.textTheme.bodySmall),
                TextField(
                  key: const Key('instruction'),
                  controller: _instruction,
                  maxLength: 200,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    suffixIcon: ClearButton(controller: _instruction),
                    labelText: l10n.instructionLabel,
                    hintText: _asNeeded
                        ? l10n.asNeededNoteHint
                        : l10n.instructionHint,
                  ),
                ),
              ],
            ),
          ),
        ),
        if (!_asNeeded)
          Text(l10n.entryIntakesLater, style: theme.textTheme.bodyMedium),
        const SizedBox(height: 8),
        Text(l10n.suggestionsWarning, style: theme.textTheme.bodySmall),
      ],
    );
  }
}

/// Large checkable card for one usual box.
class _CheckBoxCard extends StatelessWidget {
  const _CheckBoxCard({
    required this.title,
    required this.subtitle,
    required this.checked,
    required this.onTap,
  });
  final String title;
  final String subtitle;
  final bool checked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      color: checked ? scheme.primaryContainer : scheme.surfaceContainerLowest,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: checked ? scheme.primary : scheme.outline,
          width: checked ? 2 : 1,
        ),
      ),
      child: CheckboxListTile(
        value: checked,
        controlAffinity: ListTileControlAffinity.leading,
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle),
        onChanged: (_) => onTap(),
      ),
    );
  }
}
