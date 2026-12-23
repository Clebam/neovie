import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import '../data/providers.dart';
import '../domain/breakdown.dart';
import '../domain/day.dart';
import '../domain/renewal.dart';
import '../l10n/app_localizations.dart';
import 'amount_field.dart';
import 'clear_button.dart';
import 'confirm_discard.dart';
import 'day/drug_line_view.dart';
import 'delete_actions.dart';
import 'drug_entry_screen.dart';
import 'entry_check.dart';
import 'format.dart';
import 'large_text.dart';
import 'rhythm_screen.dart';
import 'screen_title.dart';
import 'steps.dart';
import 'taper_screen.dart';
import 'treatment_overview.dart' show changeColors;
import 'whole_word_text.dart';

/// One drug of the intake: units per box id, or a typed dose when it has no box.
class _Line {
  _Line(this.drugId, {this.dose = '', Map<int, double>? units})
    : units = units ?? {};
  final int drugId;
  String dose;
  final Map<int, double> units;
  Rhythm rhythm = Rhythm.daily;

  /// Already saved in this intake: its last day may be in the past.
  bool saved = false;

  /// Tapering plan, empty when the dose does not change.
  List<TaperStep> steps = [];

  /// Dose typed above the box counters, null once a counter is touched.
  String? typed;

  /// Bumped when the dose changes outside its field, to reload it.
  int generation = 0;

  /// The dose comes from the deleted plan and has not been edited since.
  bool fromPlan = false;

  _Line copy() => _Line(drugId, dose: dose, units: {...units})
    ..rhythm = rhythm
    ..saved = saved
    ..steps = [...steps]
    ..typed = typed
    ..generation = generation
    ..fromPlan = fromPlan;
}

/// State of the screen before a block was opened from the « fiche »: restored
/// by « Annuler ».
typedef _Snapshot = ({
  int minutes,
  String label,
  ReminderLevel? level,
  List<_Line> lines,
  Set<int> fresh,
});

/// Intake as one question per screen (14-prises-retenue.html): time, which
/// drugs, one screen per drug, then the « fiche » (« Tout est juste ? »). An
/// existing intake opens on the fiche: one pencil per block opens the same page
/// as in creation, with « Annuler » / « Valider ».
class IntakeEditScreen extends ConsumerStatefulWidget {
  const IntakeEditScreen({super.key, this.intakeId, this.drugId});
  final int? intakeId;

  /// Drug just added: ticked from the start, or added to [intakeId] and opened
  /// on its dose.
  final int? drugId;

  @override
  ConsumerState<IntakeEditScreen> createState() => _IntakeEditScreenState();
}

class _IntakeEditScreenState extends ConsumerState<IntakeEditScreen> {
  final _label = TextEditingController();
  int _minutes = 8 * 60;
  ReminderLevel? _level;
  final List<_Line> _lines = [];
  bool _loaded = false;
  int _page = 0;

  /// Set once the summary was reached: « Continuer » then goes back to it.
  bool _reviewing = false;

  /// Drugs ticked since the summary: their dose and rhythm are asked before it.
  final Set<int> _fresh = {};

  /// A block opened from the fiche: « Annuler » restores this state.
  _Snapshot? _block;

  /// Saved state of an existing intake, to show and save only real changes.
  String? _savedHeader;
  Intake? _savedIntake;
  Map<int, ({String sig, String dose, List<TaperStep> steps})> _savedLines =
      const {};

  /// The intake was deleted meanwhile.
  bool _gone = false;

  bool get _editing => widget.intakeId != null;

  @override
  void initState() {
    super.initState();
    final id = widget.intakeId;
    final drugId = widget.drugId;
    if (id == null) {
      if (drugId != null) _lines.add(_Line(drugId));
      _loaded = true;
      return;
    }
    final db = ref.read(databaseProvider);
    db.intake(id).then((p) async {
      if (p == null) {
        if (mounted) setState(() => _gone = true);
        return;
      }
      // A line without breakdown (boxes added since) gets the suggested one.
      final boxes = {
        for (final l in p.lines)
          if (l.parts.isEmpty) l.drug.id: await db.boxesOf(l.drug.id),
      };
      if (!mounted) return;
      setState(() {
        _label.text = p.intake.label;
        _minutes = p.intake.minutes;
        _level = p.intake.reminderLevel;
        final saved =
            <int, ({String sig, String dose, List<TaperStep> steps})>{};
        for (final l in p.lines) {
          final line =
              _Line(
                  l.drug.id,
                  dose: l.line.dose,
                  units: {for (final part in l.parts) part.box.id: part.units},
                )
                ..rhythm = Rhythm.of(l.line)
                ..saved = true;
          line.steps = [
            for (final st in p.steps[l.drug.id] ?? const <PlannedStep>[])
              (startOn: st.step.startOn, dose: st.step.dose),
          ];
          // As saved, before a missing breakdown is suggested.
          saved[l.drug.id] = (
            sig: _sig(line),
            dose: _dose(line),
            steps: line.steps,
          );
          if (boxes[l.drug.id] case final b? when b.isNotEmpty) {
            for (final part
                in suggestBreakdown(l.line.dose, b, form: l.drug.form) ??
                    const <BoxPart>[]) {
              line.units[part.box.id] = part.units;
            }
          }
          _lines.add(line);
        }
        _loaded = true;
        _reviewing = true;
        _page = _lastPage;
        _savedHeader = _headerSig;
        _savedIntake = p.intake;
        _savedLines = saved;
        if (drugId != null && !_lines.any((l) => l.drugId == drugId)) {
          // Opened on the new drug's page, as a block of the fiche.
          _block = (
            minutes: _minutes,
            label: _label.text,
            level: _level,
            lines: [for (final l in _lines) l.copy()],
            fresh: {..._fresh},
          );
          _lines.add(_Line(drugId));
          _page = _lines.length + 1;
        }
      });
    });
  }

  @override
  void dispose() {
    _label.dispose();
    super.dispose();
  }

  int get _lastPage => _lines.length + 2;

  List<DrugBox> _boxesOf(int drugId) => [
    for (final b in ref.read(boxesProvider).value ?? const <DrugBox>[])
      if (b.drugId == drugId) b,
  ];

  Drug? _drug(int id) => (ref.read(drugsProvider).value ?? const <Drug>[])
      .where((d) => d.id == id)
      .firstOrNull;

  List<BoxPart> _parts(_Line l) => [
    for (final b in _boxesOf(l.drugId))
      if ((l.units[b.id] ?? 0) > 0) (box: b, units: l.units[b.id]!),
  ];

  /// Dose of a line: total of its boxes ("8 mg", "1,5 g", "2"), the saved text when
  /// it means the same, or the typed dose for a drug without box.
  String _dose(_Line l) {
    final boxes = _boxesOf(l.drugId);
    if (boxes.isEmpty) return l.dose.trim();
    final parts = _parts(l);
    if (parts.isEmpty) return l.dose.trim();
    if (breakdownMismatch(l.dose, parts) == null && l.dose.trim().isNotEmpty) {
      return l.dose.trim();
    }
    var mg = 0.0;
    for (final p in parts) {
      final s = massInMg(p.box.strength);
      if (s == null) {
        return formatNumber(parts.fold(0.0, (a, p) => a + p.units));
      }
      mg += s * p.units;
    }
    return mg >= 1000 && (mg % 100).abs() < 1e-6
        ? '${formatNumber(mg / 1000)} g'
        : '${formatNumber(mg)} mg';
  }

  /// Step of a tapering plan in force on [day], null before the plan.
  TaperStep? _stepOn(List<TaperStep> steps, DateTime day) =>
      steps.where((s) => !s.startOn.isAfter(dateOf(day))).lastOrNull;

  /// Dose in force on [day]: the prescribed one, or the plan's step.
  String _doseTextOn(
    DateTime day,
    Drug drug,
    String prescribed,
    List<TaperStep> steps,
  ) {
    final l10n = AppLocalizations.of(context);
    return switch (_stepOn(steps, day)) {
      (:final startOn, dose: null) => l10n.taperStopOn(shortDate(startOn)),
      (startOn: _, :final dose?) => doseLabel(l10n, dose, drug),
      null => doseLabel(l10n, prescribed, drug),
    };
  }

  /// « 1 gélule de 5 mg + 2 gélules de 1 mg ».
  String _breakdownText(_Line l, String? form) =>
      unitsDetailLabel(AppLocalizations.of(context), form, _parts(l));

  /// [_breakdownText] of the dose in force on [day], empty on a stop.
  String _breakdownOn(DateTime day, Drug drug, _Line l) => switch (_stepOn(
    l.steps,
    day,
  )) {
    null => _breakdownText(l, drug.form),
    (startOn: _, dose: null) => '',
    (startOn: _, :final dose?) => unitsDetailLabel(
      AppLocalizations.of(context),
      drug.form,
      suggestBreakdown(dose, _boxesOf(drug.id), form: drug.form) ?? const [],
    ),
  };

  /// « Dose aujourd’hui » when a step gives the dose of [today], else « Dose ».
  String _doseTitle(DateTime today, _Line l) {
    final l10n = AppLocalizations.of(context);
    return _stepOn(l.steps, today)?.dose != null && l.rhythm.activeOn(today)
        ? l10n.doseToday
        : l10n.dose;
  }

  /// Sets the dose typed as [v], with the units per box that make it.
  void _setDose(_Line line, String v, List<DrugBox> boxes, String? form) {
    line.fromPlan = false;
    if (boxes.isEmpty) {
      line.dose = v;
      return;
    }
    line.typed = v;
    final parts = v.trim().isEmpty
        ? null
        : suggestBreakdown(v, boxes, form: form);
    line.units.clear();
    line.dose = '';
    if (parts == null) return;
    for (final p in parts) {
      line.units[p.box.id] = p.units;
    }
    line.dose = v.trim().replaceAll('.', ',');
  }

  String get _headerSig => '$_minutes|${_label.text.trim()}|$_level';

  String _sig(_Line l) {
    final r = l.rhythm;
    DateTime? day(DateTime? d) => d == null ? null : dateOf(d);
    return [
      _dose(l),
      '${r.weekdays}/${r.everyDays}/${r.everyMonths}/${r.parity}/'
          '${day(r.startOn)}/${day(r.endOn)}',
      ([
        for (final e in l.units.entries)
          if (e.value > 0) '${e.key}:${e.value}',
      ]..sort()).join(','),
      [for (final st in l.steps) '${dateOf(st.startOn)}:${st.dose}'].join(','),
    ].join('|');
  }

  bool _lineChanged(_Line l) =>
      _editing && _savedLines[l.drugId]?.sig != _sig(l);

  bool get _headerChanged => _editing && _savedHeader != _headerSig;

  /// Something differs from the saved intake (always true for a new one).
  bool get _dirty =>
      !_editing ||
      _headerChanged ||
      _lines.length != _savedLines.length ||
      _lines.any(_lineChanged);

  /// Opens a block of the fiche on its creation page.
  void _openBlock(int page) => setState(() {
    _block = (
      minutes: _minutes,
      label: _label.text,
      level: _level,
      lines: [for (final l in _lines) l.copy()],
      fresh: {..._fresh},
    );
    _page = page;
  });

  void _cancelBlock() => setState(() {
    final b = _block!;
    _minutes = b.minutes;
    _label.text = b.label;
    _level = b.level;
    _lines
      ..clear()
      ..addAll(b.lines);
    _fresh
      ..clear()
      ..addAll(b.fresh);
    _block = null;
    _page = _lastPage;
  });

  void _validateBlock() {
    _next();
    if (_page == _lastPage) setState(() => _block = null);
  }

  /// Back button or gesture: closes an open block, leaves the fiche after a
  /// confirmation when something changed, else goes back one question.
  Future<void> _leave() async {
    if (_block != null) return _cancelBlock();
    if (_editing) {
      if (_dirty && !await confirmDiscard(context)) return;
      if (mounted) Navigator.of(context).pop();
      return;
    }
    _back();
  }

  bool get _canContinue {
    if (_page == 0) {
      return _label.text.trim().isNotEmpty;
    }
    if (_page == 1) return _lines.isNotEmpty;
    if (_page < _lastPage) return _dose(_lines[_page - 2]).isNotEmpty;
    return true;
  }

  void _next() => setState(() {
    if (_page >= 2 && _page < _lastPage) {
      _fresh.remove(_lines[_page - 2].drugId);
    }
    final fresh = _lines.indexWhere((l) => _fresh.contains(l.drugId));
    _page = !_reviewing
        ? _page + 1
        : fresh >= 0
        ? fresh + 2
        : _lastPage;
  });

  void _back() {
    if (_page == 0) {
      Navigator.of(context).pop();
      return;
    }
    setState(() => _page--);
  }

  Future<bool> _confirm(List<({String title, String message})> issues) async {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          issues.length == 1
              ? issues.single.title
              : l10n.checkBeforeSaving(issues.length),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (issues.length == 1)
                Text(issues.single.message)
              else
                for (final i in issues) ...[
                  Text(i.title, style: text.titleSmall),
                  Text(i.message),
                  const SizedBox(height: 12),
                ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.fixEntry),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.saveAnyway),
          ),
        ],
      ),
    );
    return ok == true && mounted;
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final catalog = ref.read(drugCatalogProvider);
    final today = ref.read(clockProvider)();
    final issues = <({String title, String message})>[];
    for (final l in _lines) {
      final drug = _drug(l.drugId);
      if (drug == null || _stepOn(l.steps, today) != null) continue;
      final dose = _dose(l);
      if (_boxesOf(drug.id).isNotEmpty && _parts(l).isEmpty) {
        issues.add((
          title: l10n.breakdownMissingTitle,
          message: l10n.breakdownMissing(drugLabel(drug)),
        ));
      }
      if (implausibleDose(dose, drug, _boxesOf(drug.id), catalog)) {
        issues.add((
          title: l10n.entryCheckTitle,
          message: entryCheckMessage(
            l10n,
            drug: drugLabel(drug),
            typed: dose,
            strengthsMg: knownStrengthsMg(drug, _boxesOf(drug.id), catalog),
          ),
        ));
      }
    }
    if (issues.isNotEmpty && !await _confirm(issues)) return;
    await ref.read(databaseProvider).saveIntake(
      IntakesCompanion(
        id: widget.intakeId == null
            ? const Value.absent()
            : Value(widget.intakeId!),
        label: Value(_label.text.trim()),
        minutes: Value(_minutes),
        reminderLevel: Value(_level),
      ),
      now: ref.read(clockProvider)(),
      rhythms: {for (final l in _lines) l.drugId: l.rhythm},
      steps: {for (final l in _lines) l.drugId: l.steps},
      [
        for (final l in _lines)
          (
            drugId: l.drugId,
            dose: _dose(l),
            parts: {for (final p in _parts(l)) p.box.id: p.units},
          ),
      ],
    );
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    if (await deleteIntakeFlow(context, ref, widget.intakeId!) && mounted) {
      Navigator.of(context).pop();
    }
  }

  String _pageName(AppLocalizations l10n) {
    if (_page == 0) return l10n.intakeQTime;
    if (_page == 1) return l10n.intakeQDrugs;
    if (_page == _lastPage) return l10n.entryStepCheck;
    return _drug(_lines[_page - 2].drugId)?.name ?? '';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    ref.watch(drugsProvider);
    ref.watch(boxesProvider);
    final title = _label.text.trim().isEmpty
        ? (widget.intakeId == null ? l10n.newIntake : l10n.editIntake)
        : l10n.intakeTitle(_label.text.trim());
    // A block opened from the fiche, or the fiche of an existing intake: no
    // question counter.
    final counter =
        _loaded && _block == null && !(_editing && _page == _lastPage);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _leave();
      },
      child: Scaffold(
        appBar: AppBar(
          leading: _editing && _page == _lastPage && _block == null
              ? IconButton(
                  tooltip: l10n.close,
                  icon: const Icon(Symbols.close_rounded),
                  onPressed: _leave,
                )
              : null,
          title: ScreenTitle(
            title,
            subtitle: counter
                ? l10n.questionOf(_page + 1, _lastPage + 1, _pageName(l10n))
                : null,
          ),
          bottom: !counter
              ? null
              : PreferredSize(
                  preferredSize: const Size.fromHeight(6),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Semantics(
                      label: l10n.questionOf(
                        _page + 1,
                        _lastPage + 1,
                        _pageName(l10n),
                      ),
                      excludeSemantics: true,
                      child: LinearProgressIndicator(
                        value: (_page + 1) / (_lastPage + 1),
                        borderRadius: BorderRadius.circular(3),
                        minHeight: 6,
                      ),
                    ),
                  ),
                ),
        ),
        body: !_loaded
            ? Center(
                child: _gone
                    ? Text(l10n.intakeGone)
                    : const CircularProgressIndicator(),
              )
            : ListView(
                padding: const EdgeInsets.all(16),
                children: switch (_page) {
                  0 => _timePage(l10n),
                  1 => _drugsPage(l10n),
                  final p when p == _lastPage => _summaryPage(l10n),
                  final p => _linePage(l10n, _lines[p - 2]),
                },
              ),
        bottomNavigationBar: !_loaded
            ? null
            : SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          style: _bigButton,
                          onPressed: _block != null || _editing
                              ? _leave
                              : _back,
                          child: WholeWordText(
                            _block != null || _editing
                                ? l10n.cancel
                                : l10n.entryBack,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton(
                          key: const Key('intakeMainButton'),
                          style: _bigButton,
                          onPressed: !_canContinue
                              ? null
                              : _block != null
                              ? _validateBlock
                              : _page == _lastPage
                              ? (_dirty ? _save : null)
                              : _next,
                          child: WholeWordText(
                            _block != null
                                ? l10n.validate
                                : _page == _lastPage
                                ? l10n.save
                                : l10n.entryContinue,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }

  static final _bigButton = ButtonStyle(
    minimumSize: WidgetStateProperty.all(const Size.fromHeight(52)),
  );

  Widget _question(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Text(text, style: Theme.of(context).textTheme.headlineSmall),
  );

  Widget _card(List<Widget> children, {bool front = false}) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: front
          ? scheme.surfaceContainerLowest
          : scheme.surfaceContainerHigh,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: front
            ? BorderSide(color: scheme.primary, width: 2)
            : BorderSide.none,
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children,
        ),
      ),
    );
  }

  List<Widget> _timePage(AppLocalizations l10n) {
    final theme = Theme.of(context);
    final h = _minutes ~/ 60;
    final around = [
      for (final m in [(h - 1) * 60, h * 60, (h + 1) * 60])
        if (m >= 0 && m < 24 * 60) m,
    ];
    return [
      _question(l10n.intakeWhatTime),
      _card(front: true, [
        Text(l10n.time, textAlign: TextAlign.center),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton.filledTonal(
              iconSize: 28,
              tooltip: l10n.minus15,
              onPressed: () =>
                  setState(() => _minutes = (_minutes - 15) % (24 * 60)),
              icon: const Icon(Symbols.remove_rounded),
            ),
            TextButton(
              key: const Key('intakeTime'),
              onPressed: () async {
                final t = await showTimePicker(
                  context: context,
                  initialTime: TimeOfDay(hour: h, minute: _minutes % 60),
                );
                if (t != null) {
                  setState(() => _minutes = t.hour * 60 + t.minute);
                }
              },
              child: Text(
                hhmm(_minutes),
                style: theme.textTheme.displaySmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            IconButton.filledTonal(
              iconSize: 28,
              tooltip: l10n.plus15,
              onPressed: () =>
                  setState(() => _minutes = (_minutes + 15) % (24 * 60)),
              icon: const Icon(Symbols.add_rounded),
            ),
          ],
        ),
        Text(
          l10n.byQuarter,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall,
        ),
        const SizedBox(height: 8),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          children: [
            for (final m in around)
              ChoiceChip(
                label: Text(hhmm(m)),
                selected: _minutes == m,
                onSelected: (_) => setState(() => _minutes = m),
              ),
          ],
        ),
      ]),
      _card([
        TextField(
          controller: _label,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            suffixIcon: ClearButton(
              controller: _label,
              onCleared: () => setState(() {}),
            ),
            labelText: largeText(context)
                ? l10n.intakeLabelShort
                : l10n.intakeLabel,
            hintText: l10n.intakeLabelHint,
            hintMaxLines: 2,
          ),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            for (final name in [
              l10n.labelMorning,
              l10n.labelNoon,
              l10n.labelEvening,
              l10n.labelBedtime,
            ])
              ActionChip(
                label: Text(name),
                onPressed: () => setState(() => _label.text = name),
              ),
          ],
        ),
      ]),
      _card([
        DropdownButtonFormField<ReminderLevel?>(
          initialValue: _level,
          isExpanded: true,
          decoration: InputDecoration(labelText: l10n.reminderLevel),
          items: [
            DropdownMenuItem(
              value: null,
              child: Text(
                l10n.globalLevel(
                  levelLabel(
                    l10n,
                    ref.watch(globalReminderLevelProvider).value ??
                        defaultReminderLevel,
                  ),
                ),
              ),
            ),
            for (final n in ReminderLevel.values)
              DropdownMenuItem(value: n, child: Text(levelLabel(l10n, n))),
          ],
          onChanged: (n) => setState(() => _level = n),
        ),
      ]),
    ];
  }

  List<Widget> _drugsPage(AppLocalizations l10n) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final drugs = ref.watch(drugsProvider).value ?? const <Drug>[];
    final intakes = ref.watch(intakesProvider).value ?? const [];
    return [
      _question(l10n.intakeWhichDrugs(hhmm(_minutes))),
      Text(l10n.intakeWhichDrugsHelp, style: theme.textTheme.bodyMedium),
      const SizedBox(height: 8),
      if (drugs.isEmpty) Text(l10n.noDrugForIntake),
      for (final d in drugs)
        Builder(
          builder: (context) {
            final checked = _lines.any((l) => l.drugId == d.id);
            final elsewhere = [
              for (final i in intakes)
                if (i.intake.id != widget.intakeId &&
                    i.lines.any((l) => l.drug.id == d.id))
                  hhmm(i.intake.minutes),
            ];
            final boxes = _boxesOf(d.id);
            return Card(
              margin: const EdgeInsets.symmetric(vertical: 4),
              color: checked
                  ? scheme.primaryContainer
                  : scheme.surfaceContainerLowest,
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
                title: WholeWordText(
                  d.name,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  [
                    if (boxes.isNotEmpty)
                      [
                        for (final b in boxes)
                          boxContentLabel(l10n, d.form, b.strength ?? ''),
                      ].join(l10n.listAnd),
                    if (elsewhere.isNotEmpty) l10n.alsoAt(elsewhere.join(', ')),
                  ].join(' · '),
                ),
                onChanged: (_) => setState(() => _toggle(d)),
              ),
            );
          },
        ),
      Align(
        alignment: Alignment.centerLeft,
        child: TextButton.icon(
          icon: const Icon(Symbols.add_rounded),
          label: Text(l10n.drugNotInList),
          onPressed: () async {
            final id = await openDrugEntry(context);
            if (id == null || !mounted) return;
            final drug = await ref.read(databaseProvider).drug(id);
            if (drug == null || !mounted) return;
            setState(() {
              if (!_lines.any((l) => l.drugId == drug.id)) _toggle(drug);
              _page = _lines.indexWhere((l) => l.drugId == drug.id) + 2;
            });
          },
        ),
      ),
      Text(l10n.drugNotInListHint, style: theme.textTheme.bodySmall),
    ];
  }

  /// Checks or unchecks [d], with the suggested units of its boxes (in setState).
  void _toggle(Drug d) {
    final existing = _lines.where((l) => l.drugId == d.id).firstOrNull;
    if (existing != null) {
      _lines.remove(existing);
      _fresh.remove(d.id);
      return;
    }
    _lines.add(_Line(d.id));
    if (_reviewing) _fresh.add(d.id);
  }

  List<Widget> _linePage(AppLocalizations l10n, _Line line) {
    final theme = Theme.of(context);
    final drug = _drug(line.drugId);
    if (drug == null) return const [];
    final catalog = ref.read(drugCatalogProvider);
    final (:form, :boxes) = withCatalog(drug, _boxesOf(drug.id), catalog);
    final dose = _dose(line);
    final brand = catalog.find(drug.name)?.name;
    final today = ref.read(clockProvider)();
    final question = _question(
      l10n.intakeHowMuch(
        elision(brand ?? drug.name),
        brand ?? drug.name,
        hhmm(_minutes),
      ),
    );
    final rhythm = RhythmTile(
      rhythm: line.rhythm,
      title: drug.name,
      isNew: !line.saved,
      onChanged: (r) => setState(() => line.rhythm = r),
    );
    if (_stepOn(line.steps, today) != null) {
      final breakdown = _breakdownOn(today, drug, line);
      return [
        question,
        const SizedBox(height: 12),
        _card(front: true, [
          WholeWordText(drug.name, style: theme.textTheme.titleLarge),
          _field(
            _doseTitle(today, line),
            Text(
              _doseTextOn(today, drug, dose, line.steps),
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          if (breakdown.isNotEmpty) Text(l10n.thatIs(breakdown)),
          _field(
            l10n.ficheSteps,
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final t in taperLines(l10n, drug, line.steps)) Text(t),
              ],
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.tonalIcon(
            key: const Key('taperOpen'),
            icon: const Icon(Symbols.trending_down_rounded),
            label: Text(l10n.taperEdit),
            onPressed: () => _openTaper(line, drug, dose),
          ),
        ]),
        _card([rhythm]),
      ];
    }
    final typed = line.typed?.trim() ?? '';
    final fits = typed.isEmpty || line.units.values.any((u) => u > 0);
    final unconfirmedHalf =
        halfOfUnconfirmed(_parts(line), form) &&
        _parts(line).any(
          (p) =>
              p.units != p.units.roundToDouble() &&
              catalog.find(drug.name)?.variant(p.box.strength ?? '')?.scored !=
                  true,
        );
    final breakdown = _breakdownText(line, form);
    final toTake = Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            dose.isEmpty ? l10n.nothingToTake : l10n.toTake(nbspUnits(dose)),
            style: theme.textTheme.titleMedium,
          ),
          if (line.steps.firstOrNull case final first? when dose.isNotEmpty)
            Text(l10n.taperUntil(shortDate(_dayBefore(first.startOn)))),
          if (breakdown.isNotEmpty)
            Text(l10n.thatIs(breakdown), textAlign: TextAlign.center),
          if (unconfirmedHalf)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                l10n.halfNotConfirmed,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall,
              ),
            ),
        ],
      ),
    );
    final fromPlan = Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Text(l10n.doseFromPlan),
    );
    return [
      question,
      Text(l10n.asOnPrescription, style: theme.textTheme.bodyMedium),
      const SizedBox(height: 12),
      _card(front: true, [
        WholeWordText(drug.name, style: theme.textTheme.titleLarge),
        const SizedBox(height: 8),
        if (boxes.isEmpty) ...[
          AmountField(
            key: ValueKey('dose${line.drugId}-${line.generation}'),
            value: line.dose,
            units: doseUnits,
            label: l10n.dose,
            boxUnitLabel: boxUnitLabel(l10n, drug.form),
            required: true,
            onChanged: (v) => setState(() => _setDose(line, v, boxes, form)),
          ),
          if (line.fromPlan) fromPlan,
          if (line.steps.isNotEmpty && dose.isNotEmpty) ...[
            const SizedBox(height: 8),
            toTake,
          ],
        ] else ...[
          AmountField(
            key: ValueKey('typedDose${line.drugId}-${line.generation}'),
            value: line.typed ?? dose,
            units: doseUnitsFor(boxes),
            label: l10n.dose,
            boxUnitLabel: boxUnitLabel(l10n, form),
            onChanged: (v) => setState(() => _setDose(line, v, boxes, form)),
          ),
          if (line.fromPlan) fromPlan,
          if (!fits)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                l10n.typedDoseNoFit,
                style: TextStyle(color: theme.colorScheme.error),
              ),
            ),
          const SizedBox(height: 12),
          Text(
            l10n.howManyPerBox(
              elision(unitsWord(l10n, form, 2)),
              unitsWord(l10n, form, 2),
            ),
          ),
          for (final b in boxes)
            Card(
              margin: const EdgeInsets.only(top: 8),
              color: theme.colorScheme.surfaceContainerHigh,
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Column(
                  children: [
                    Text(
                      boxContentLabel(l10n, form, b.strength ?? ''),
                      style: theme.textTheme.titleSmall,
                    ),
                    CountStepper(
                      key: ValueKey('units${b.id}'),
                      value: line.units[b.id] ?? 0,
                      min: 0,
                      step: canHalve(form, b.splittable) ? 0.5 : 1,
                      decimals: canHalve(form, b.splittable),
                      unit: unitsWord(l10n, form, line.units[b.id] ?? 0),
                      onChanged: (v) => setState(() {
                        line.units[b.id] = v.toDouble();
                        line.dose = '';
                        line.typed = null;
                        line.fromPlan = false;
                        line.generation++;
                      }),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 8),
          toTake,
        ],
      ]),
      _card([
        rhythm,
        const Divider(),
        ListTile(
          key: const Key('taperOpen'),
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Symbols.trending_down_rounded),
          title: Text(l10n.taperEntry),
          subtitle: Text(
            line.steps.isEmpty
                ? l10n.taperEntryHelp
                : taperLines(l10n, drug, line.steps).join('\n'),
          ),
          trailing: const Icon(Symbols.chevron_right_rounded),
          onTap: dose.isEmpty ? null : () => _openTaper(line, drug, dose),
        ),
      ]),
    ];
  }

  Future<void> _openTaper(_Line line, Drug drug, String dose) async {
    final steps = await Navigator.of(context).push<List<TaperStep>>(
      MaterialPageRoute(
        builder: (_) => TaperScreen(
          drug: drug,
          boxes: _boxesOf(drug.id),
          prescribedDose: dose,
          steps: line.steps,
          today: ref.read(clockProvider)(),
        ),
      ),
    );
    if (steps == null || !mounted) return;
    final former = _stepOn(
      _savedLines[drug.id]?.steps ?? const [],
      ref.read(clockProvider)(),
    );
    setState(() {
      line.steps = steps;
      if (steps.isNotEmpty || former == null) return;
      final (:form, :boxes) = withCatalog(
        drug,
        _boxesOf(drug.id),
        ref.read(drugCatalogProvider),
      );
      _setDose(line, former.dose ?? '', boxes, form);
      line.fromPlan = former.dose != null;
      line.generation++;
    });
  }

  DateTime _dayBefore(DateTime d) => DateTime(d.year, d.month, d.day - 1);

  /// « demain 08:00 »: the first occurrence the changes apply to, on a day
  /// a changed drug is due (as dated by `saveIntake`).
  String _appliesFrom(AppLocalizations l10n) {
    final now = ref.read(clockProvider)();
    final home = ref.read(homeTimeProvider).value ?? HomeTime.phone;
    final changed = _lines.where(_lineChanged);
    final t = firstOccurrenceFrom(
      _minutes,
      changesFrom(_savedIntake, _minutes, now, home),
      [for (final l in changed.isEmpty ? _lines : changed) l.rhythm],
      home,
    );
    final time = hhmm(_minutes);
    final day = home.dayOf(t);
    final days = daysBetween(home.dayOf(now), day);
    return switch (days) {
      0 => l10n.whenToday(time),
      1 => l10n.whenTomorrow(time),
      _ => '${l10n.onDate(dayMonth(day))} $time',
    };
  }

  Widget _badge(String text) {
    final change = changeColors(context);
    return Container(
      margin: const EdgeInsets.only(left: 8),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: change.background,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelMedium
            ?.copyWith(color: change.foreground),
      ),
    );
  }

  /// One block of the fiche: tinted card, title row with its pencil.
  Widget _ficheBlock(
    List<Widget> children, {
    required Key key,
    required VoidCallback onEdit,
    required bool changed,
  }) {
    final scheme = Theme.of(context).colorScheme;
    final change = changeColors(context);
    return Card(
      key: key,
      margin: const EdgeInsets.only(bottom: 12),
      color: changed ? change.background : scheme.surfaceContainerHigh,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: onEdit,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 4, 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: children,
                  ),
                ),
              ),
              IconButton(
                tooltip: AppLocalizations.of(context).edit,
                icon: const Icon(Symbols.edit_rounded),
                onPressed: onEdit,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _field(String label, Widget value) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          value,
        ],
      ),
    );
  }

  List<Widget> _summaryPage(AppLocalizations l10n) {
    final theme = Theme.of(context);
    final today = ref.read(clockProvider)();
    final level = levelLabel(
      l10n,
      _level ??
          ref.watch(globalReminderLevelProvider).value ??
          defaultReminderLevel,
    );
    return [
      if (!_editing) _question(l10n.entryCheck),
      _ficheBlock(
        key: const Key('ficheHeader'),
        onEdit: () => _openBlock(0),
        changed: _headerChanged,
        [
          Row(
            children: [
              Flexible(
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: hhmm(_minutes),
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      TextSpan(
                        text: '  ${_label.text.trim()}',
                        style: theme.textTheme.titleMedium,
                      ),
                    ],
                  ),
                ),
              ),
              if (_headerChanged) _badge(l10n.ficheModified),
            ],
          ),
          Text(
            _level == null ? l10n.globalLevel(level) : level,
            style: theme.textTheme.bodyMedium,
          ),
        ],
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(4, 4, 4, 8),
        child: Text(
          l10n.ficheDrugCount(_lines.length),
          style: theme.textTheme.titleSmall,
        ),
      ),
      for (final (i, l) in _lines.indexed)
        if (_drug(l.drugId) case final drug?)
          Builder(
            builder: (context) {
              final saved = _savedLines[l.drugId];
              final isNew = _editing && saved == null;
              final changed = isNew || _lineChanged(l);
              final dose = _doseTextOn(today, drug, _dose(l), l.steps);
              final savedDose = saved == null
                  ? dose
                  : _doseTextOn(today, drug, saved.dose, saved.steps);
              final oldDose = savedDose == dose ? null : savedDose;
              final breakdown = _breakdownOn(today, drug, l);
              return _ficheBlock(
                key: ValueKey('summaryLine${drug.id}'),
                onEdit: () => _openBlock(i + 2),
                changed: changed,
                [
                  Row(
                    children: [
                      Flexible(
                        child: WholeWordText(
                          drug.name,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      if (changed)
                        _badge(isNew ? l10n.ficheNew : l10n.ficheModified),
                    ],
                  ),
                  _field(
                    _doseTitle(today, l),
                    Text.rich(
                      TextSpan(
                        style: theme.textTheme.bodyLarge,
                        children: [
                          if (oldDose != null)
                            TextSpan(
                              text: '$oldDose  ',
                              style: const TextStyle(
                                decoration: TextDecoration.lineThrough,
                              ),
                            ),
                          TextSpan(
                            text: dose,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (breakdown.isNotEmpty) Text(breakdown),
                  _field(
                    l10n.rhythmTitle,
                    Text(
                      l.rhythm.isDaily
                          ? l10n.ficheEveryDay
                          : rhythmSummary(l10n, l.rhythm, today: today),
                    ),
                  ),
                  _field(
                    l10n.ficheSteps,
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (l.steps.isEmpty) Text(l10n.ficheNoSteps),
                        for (final t in taperLines(l10n, drug, l.steps))
                          Text(t),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
      Align(
        alignment: Alignment.centerLeft,
        child: TextButton.icon(
          icon: const Icon(Symbols.add_rounded),
          label: Text(l10n.addIntakeDrug),
          onPressed: () => _openBlock(1),
        ),
      ),
      if (_editing) ...[
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            key: const Key('ficheDelete'),
            style: TextButton.styleFrom(
              foregroundColor: theme.colorScheme.error,
            ),
            icon: const Icon(Symbols.delete_rounded),
            label: Text(l10n.ficheDeleteIntake),
            onPressed: _delete,
          ),
        ),
        if (_dirty)
          Card(
            margin: const EdgeInsets.only(top: 8),
            color: theme.colorScheme.secondaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Icon(
                    Symbols.event_upcoming_rounded,
                    color: theme.colorScheme.onSecondaryContainer,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      l10n.ficheAppliesFrom(_appliesFrom(l10n)),
                      style: TextStyle(
                        color: theme.colorScheme.onSecondaryContainer,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ] else
        Text(l10n.touchToFix, style: theme.textTheme.bodyMedium),
    ];
  }
}

/// « Ma journée type »: intakes on the time line, each drug with its box detail.
class IntakeTimelineCard extends ConsumerWidget {
  const IntakeTimelineCard({super.key, required this.intake, this.onTap});
  final IntakeWithDrugs intake;

  /// Null for a preview: no chevron, nothing to open.
  final VoidCallback? onTap;

  /// « Plan dégressif · palier 2 sur 3 » for a drug with a plan.
  String? _taperState(AppLocalizations l10n, int drugId, DateTime today) {
    final plan = intake.steps[drugId];
    if (plan == null || plan.isEmpty) return null;
    final doses = [
      for (final s in plan)
        if (s.step.dose != null) s,
    ];
    final current = intake.stepOn(drugId, today);
    final drug = intake.lines.firstWhere((l) => l.drug.id == drugId).drug;
    final lines = taperLines(l10n, drug, [
      for (final s in plan) (startOn: s.step.startOn, dose: s.step.dose),
    ]);
    if (current == null) return '${l10n.taperBadge} · ${lines.first}';
    final index = plan.indexOf(current);
    if (current.step.dose == null) return lines[index];
    return [
      l10n.taperBadge,
      l10n.taperCurrent(doses.indexOf(current) + 1, doses.length),
      if (index + 1 < lines.length) lines[index + 1],
    ].join(' · ');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final today = ref.watch(clockProvider)();
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      color: theme.colorScheme.surfaceContainerHigh,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 4, 6),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      intake.intake.label,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    // Same drug lines as « Aujourd'hui » (DrugLineView).
                    for (final (i, l)
                        in (intake.current.on(today).lines.isEmpty
                                ? intake.lines
                                : intake.current.on(today).lines)
                            .indexed) ...[
                      if (i > 0) const Divider(height: 1),
                      DrugLineView(l),
                      if (_taperState(l10n, l.drug.id, today) case final t?)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Text(t, style: theme.textTheme.labelMedium),
                        ),
                    ],
                  ],
                ),
              ),
              if (onTap != null) const Icon(Symbols.chevron_right_rounded),
            ],
          ),
        ),
      ),
    );
  }
}
