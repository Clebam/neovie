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
import 'format.dart';
import 'large_text.dart';
import 'screen_title.dart';
import 'steps.dart';

/// A step of a tapering plan as stored: from [startOn], [dose] (null = stop).
typedef TaperStep = ({DateTime startOn, String? dose});

class _Palier {
  _Palier(this.dose, this.days);
  String dose;
  int days;
}

/// Tapering plan of one drug in an intake: a first day, steps of a dose for a
/// number of days, then the last dose kept or the drug stopped. Pops the steps
/// (empty = no plan), or null when left without saving.
class TaperScreen extends ConsumerStatefulWidget {
  const TaperScreen({
    super.key,
    required this.drug,
    required this.boxes,
    required this.prescribedDose,
    required this.steps,
    required this.today,
  });
  final Drug drug;
  final List<DrugBox> boxes;
  final String prescribedDose;
  final List<TaperStep> steps;
  final DateTime today;

  @override
  ConsumerState<TaperScreen> createState() => _TaperScreenState();
}

class _TaperScreenState extends ConsumerState<TaperScreen> {
  late DateTime _start;

  /// Per tablet box: can it be cut in half? Not scored in the drug database:
  /// no (not asked); scored: yes, to confirm; unknown: to answer.
  final Map<int, bool?> _split = {};

  /// Boxes the question is shown for, with what the database says.
  final Map<int, bool?> _asked = {};
  final List<_Palier> _paliers = [];
  bool _stop = false;

  /// Bumped to reload the dose fields after a palier is removed.
  int _generation = 0;

  static const _defaultDays = 7;

  /// Form saved with the drug, else the drug database one.
  late final String? _form;

  @override
  void initState() {
    super.initState();
    final variants = ref.read(drugCatalogProvider).find(widget.drug.name);
    _form = widget.drug.form ?? variants?.form;
    for (final b in widget.boxes) {
      if (!askSplittable(_form, b)) continue;
      final scored = variants?.variant(b.strength ?? '')?.scored;
      if (scored == false) {
        _split[b.id] = false;
      } else {
        _split[b.id] = scored;
        _asked[b.id] = scored;
      }
    }
    final steps = widget.steps;
    final today = dateOf(widget.today);
    _start = steps.isEmpty
        ? DateTime(today.year, today.month, today.day + 1)
        : steps.first.startOn;
    for (final (i, s) in steps.indexed) {
      final dose = s.dose;
      if (dose == null) {
        _stop = true;
        break;
      }
      final next = i + 1 < steps.length ? steps[i + 1].startOn : null;
      _paliers.add(
        _Palier(
          dose,
          next == null ? _defaultDays : daysBetween(s.startOn, next),
        ),
      );
    }
    if (_paliers.isEmpty) {
      _paliers.add(_Palier(widget.prescribedDose, _defaultDays));
    }
  }

  DateTime _plus(DateTime d, int days) =>
      DateTime(d.year, d.month, d.day + days);

  /// First day of palier [i].
  DateTime _from(int i) {
    var d = _start;
    for (var k = 0; k < i; k++) {
      d = _plus(d, _paliers[k].days);
    }
    return d;
  }

  bool get _valid =>
      _paliers.every((p) => p.dose.trim().isNotEmpty) &&
      _asked.keys.every((id) => _split[id] != null);

  /// Boxes with the answers given on this screen.
  List<DrugBox> get _boxes => [
    for (final b in widget.boxes)
      _split.containsKey(b.id)
          ? b.copyWith(splittable: Value(_split[b.id]))
          : b,
  ];

  List<TaperStep> get _result => [
    for (final (i, p) in _paliers.indexed)
      (startOn: _from(i), dose: p.dose.trim()),
    if (_stop) (startOn: _from(_paliers.length), dose: null),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final drug = widget.drug;
    return Scaffold(
      appBar: AppBar(title: ScreenTitle(l10n.taperTitle, subtitle: drug.name)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            [
              l10n.taperIntro,
              if (_start.isAfter(dateOf(widget.today)))
                l10n.taperBefore(
                  nbspUnits(doseLabel(l10n, widget.prescribedDose, drug)),
                ),
            ].join(' '),
            style: theme.textTheme.bodyLarge,
          ),
          const SizedBox(height: 12),
          for (final b in widget.boxes)
            if (_asked.containsKey(b.id))
              Card(
                key: ValueKey('taperSplit${b.id}'),
                color: _split[b.id] == null
                    ? scheme.secondaryContainer
                    : scheme.surfaceContainerHigh,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        l10n.splitQuestion(
                          elision(drug.name),
                          nbspUnits('${drug.name} ${b.strength ?? ''}'.trim()),
                        ),
                        style: theme.textTheme.titleMedium,
                      ),
                      Text(
                        _asked[b.id] == true
                            ? l10n.splitScored
                            : l10n.splitHelp,
                        style: theme.textTheme.bodySmall,
                      ),
                      RadioGroup<bool>(
                        groupValue: _split[b.id],
                        onChanged: (v) => setState(() => _split[b.id] = v),
                        child: Row(
                          children: [
                            Expanded(
                              child: RadioListTile<bool>(
                                key: ValueKey('splitYes${b.id}'),
                                contentPadding: EdgeInsets.zero,
                                title: Text(l10n.yes),
                                value: true,
                              ),
                            ),
                            Expanded(
                              child: RadioListTile<bool>(
                                key: ValueKey('splitNo${b.id}'),
                                contentPadding: EdgeInsets.zero,
                                title: Text(l10n.no),
                                value: false,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          Card(
            color: scheme.surfaceContainerHigh,
            child: EndTile(
              key: const Key('taperStart'),
              leading: const Icon(Symbols.event_rounded),
              title: Text(l10n.taperFirstDay),
              subtitle: Text(longDate(_start)),
              end: Text(l10n.chooseDate),
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _start,
                  firstDate: DateTime(widget.today.year - 1),
                  lastDate: DateTime(widget.today.year + 5),
                );
                if (picked != null) setState(() => _start = picked);
              },
            ),
          ),
          for (final (i, p) in _paliers.indexed) _palierCard(l10n, i, p),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              key: const Key('taperAdd'),
              icon: const Icon(Symbols.add_rounded),
              label: Text(l10n.taperAddStep),
              onPressed: () => setState(
                () => _paliers.add(
                  _Palier(_paliers.last.dose, _paliers.last.days),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(l10n.taperAfter, style: theme.textTheme.titleMedium),
          RadioGroup<bool>(
            groupValue: _stop,
            onChanged: (v) => setState(() => _stop = v ?? false),
            child: Column(
              children: [
                RadioListTile<bool>(
                  key: const Key('taperKeep'),
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.taperKeep),
                  value: false,
                ),
                RadioListTile<bool>(
                  key: const Key('taperStop'),
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.taperStop),
                  subtitle: Text(
                    l10n.taperStopOn(shortDate(_from(_paliers.length))),
                  ),
                  value: true,
                ),
              ],
            ),
          ),
          if (!_valid)
            Text(l10n.taperDoseMissing, style: TextStyle(color: scheme.error)),
          if (widget.steps.isNotEmpty)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                key: const Key('taperDelete'),
                style: TextButton.styleFrom(foregroundColor: scheme.error),
                icon: const Icon(Symbols.delete_rounded),
                label: Text(l10n.taperDelete),
                onPressed: () => Navigator.of(context).pop(<TaperStep>[]),
              ),
            ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: FilledButton(
            key: const Key('taperDone'),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
            ),
            onPressed: _valid ? _done : null,
            child: Text(l10n.taperDone),
          ),
        ),
      ),
    );
  }

  Future<void> _done() async {
    final db = ref.read(databaseProvider);
    for (final MapEntry(key: id, value: answer) in _split.entries) {
      if (answer != null) await db.setSplittable(id, answer);
    }
    if (mounted) Navigator.of(context).pop(_result);
  }

  Widget _palierCard(AppLocalizations l10n, int i, _Palier p) {
    final theme = Theme.of(context);
    final from = _from(i);
    final last = i == _paliers.length - 1;
    final open = last && !_stop;
    final parts = p.dose.trim().isEmpty
        ? null
        : suggestBreakdown(p.dose, _boxes, form: _form);
    return Card(
      key: ValueKey('palier$i'),
      margin: const EdgeInsets.only(top: 12),
      color: theme.colorScheme.surfaceContainerLowest,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: theme.colorScheme.outline),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    p.dose.trim().isEmpty
                        ? l10n.taperStep(i + 1)
                        : l10n.taperStepWithDose(
                            i + 1,
                            nbspUnits(p.dose.trim()),
                          ),
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                if (_paliers.length > 1)
                  IconButton(
                    tooltip: l10n.taperRemoveStep,
                    icon: const Icon(Symbols.close_rounded),
                    onPressed: () => setState(() {
                      _paliers.removeAt(i);
                      _generation++;
                    }),
                  ),
              ],
            ),
            if (open)
              Text(
                l10n.taperFromOn(shortDate(from)),
                style: theme.textTheme.titleMedium?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.bold,
                ),
              )
            else ...[
              Text(l10n.taperSince(shortDate(from))),
              const SizedBox(height: 4),
              // The end date as printed on prescriptions (« jusqu'au 10/12 »):
              // picking it sets the days, the next steps keep theirs.
              Align(
                alignment: Alignment.centerLeft,
                child: OutlinedButton.icon(
                  key: ValueKey('taperEnd$i'),
                  icon: const Icon(Symbols.edit_calendar_rounded),
                  label: Text(
                    l10n.taperUntil(shortDate(_plus(from, p.days - 1))),
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: _plus(from, p.days - 1),
                      firstDate: from,
                      lastDate: _plus(from, 3650),
                    );
                    if (picked != null) {
                      setState(() => p.days = daysBetween(from, picked) + 1);
                    }
                  },
                ),
              ),
            ],
            const SizedBox(height: 8),
            AmountField(
              key: ValueKey('taperDose$i-$_generation'),
              value: p.dose,
              units: doseUnits,
              label: l10n.dose,
              boxUnitLabel: boxUnitLabel(l10n, _form),
              required: true,
              onChanged: (v) => setState(() => p.dose = v),
            ),
            if (parts != null && parts.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(l10n.thatIs(unitsDetailLabel(l10n, _form, parts))),
              ),
            if (!open) ...[
              const SizedBox(height: 8),
              Text(l10n.taperDuring),
              CountStepper(
                key: ValueKey('taperDays$i'),
                value: p.days,
                unit: l10n.daysWord(p.days),
                onChanged: (v) => setState(() => p.days = v.round()),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// "dès le 10/12 : 15 mg", one line per step.
List<String> taperLines(AppLocalizations l10n, Drug drug, List<TaperStep> s) =>
    [
      for (final step in s)
        if (step.dose case final dose?)
          l10n.taperStepLine(
            shortDate(step.startOn),
            nbspUnits(doseLabel(l10n, dose, drug)),
          )
        else
          l10n.taperStopLine(shortDate(step.startOn)),
    ];
