import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import '../data/providers.dart';
import '../domain/breakdown.dart';
import '../domain/renewal.dart';
import '../domain/rhythm.dart';
import '../l10n/app_localizations.dart';
import 'amount_field.dart';
import 'document_review_screen.dart' show momentLabel;
import 'drugs_screen.dart' show splitDrugName;
import 'entry_check.dart';
import 'format.dart';
import 'rhythm_screen.dart';

/// One intake on the screen: ticked or not, its dose and its own rhythm.
class _Choice {
  _Choice({this.checked = false, this.dose = '', this.rhythm = Rhythm.daily});
  bool checked;
  String dose;
  Rhythm rhythm;

  /// Bumped to reload the dose field with a new value.
  int version = 0;
}

/// « Quand prenez-vous … ? »: the intakes of one drug, a dose per ticked intake
/// with its units per box, and one rhythm (or one per intake). Pops true when saved.
class DrugIntakesScreen extends ConsumerStatefulWidget {
  const DrugIntakesScreen({super.key, required this.drugId});
  final int drugId;

  @override
  ConsumerState<DrugIntakesScreen> createState() => _DrugIntakesScreenState();
}

class _DrugIntakesScreenState extends ConsumerState<DrugIntakesScreen> {
  Drug? _drug;
  List<DrugBox> _boxes = const [];
  final Map<int, _Choice> _choices = {};
  Rhythm _shared = Rhythm.daily;
  bool _perIntake = false;
  bool _loaded = false;

  /// Intakes created here with « Ajouter une prise de médicaments »: dropped
  /// on the way out if no drug ended up in them.
  final _created = <int>{};

  void _dropEmptyCreated() {
    if (_created.isEmpty) return;
    final db = ref.read(databaseProvider);
    final ids = {..._created};
    Future(() async {
      for (final id in ids) {
        final p = await db.intake(id);
        if (p != null && p.lines.isEmpty) await db.deleteIntake(id);
      }
    });
  }

  @override
  void initState() {
    super.initState();
    final db = ref.read(databaseProvider);
    Future.wait([
      db.drug(widget.drugId),
      db.boxesOf(widget.drugId),
      db.activeIntakes(),
    ]).then((r) {
      if (!mounted) return;
      final intakes = r[2] as List<IntakeWithDrugs>;
      final rhythms = <Rhythm>{};
      setState(() {
        _drug = r[0] as Drug?;
        _boxes = r[1] as List<DrugBox>;
        for (final i in intakes) {
          final line = i.lines
              .where((l) => l.drug.id == widget.drugId)
              .firstOrNull
              ?.line;
          if (line == null) continue;
          final rhythm = Rhythm.of(line);
          rhythms.add(rhythm);
          _choices[i.intake.id] = _Choice(
            checked: true,
            dose: line.dose,
            rhythm: rhythm,
          );
        }
        if (rhythms.length == 1) _shared = rhythms.single;
        _perIntake = rhythms.length > 1;
        _loaded = true;
      });
    });
  }

  _Choice _choice(int intakeId) =>
      _choices.putIfAbsent(intakeId, () => _Choice(rhythm: _shared));

  void _toggle(int intakeId) => setState(() {
    final c = _choice(intakeId);
    c.checked = !c.checked;
    if (c.checked && c.dose.trim().isEmpty) {
      c.dose = suggestedDose(_boxes);
      c.version++;
    }
  });

  List<BoxPart>? _parts(String dose) => dose.trim().isEmpty || _boxes.isEmpty
      ? null
      : suggestBreakdown(dose, _boxes, form: _drug?.form);

  bool get _canSave {
    final ticked = _choices.values.where((c) => c.checked);
    return ticked.isNotEmpty && ticked.every((c) => c.dose.trim().isNotEmpty);
  }

  Future<void> _addIntake() async {
    final t = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 8, minute: 0),
    );
    if (t == null || !mounted) return;
    final minutes = t.hour * 60 + t.minute;
    final db = ref.read(databaseProvider);
    final intakes = ref.read(intakesProvider).value ?? const [];
    final same = intakes.where((i) => i.intake.minutes == minutes).firstOrNull;
    final id =
        same?.intake.id ??
        await db.saveIntake(
          IntakesCompanion.insert(
            label: momentLabel(AppLocalizations.of(context), minutes),
            minutes: minutes,
          ),
          const [],
          now: ref.read(clockProvider)(),
        );
    if (same == null) _created.add(id);
    if (!mounted) return;
    if (!_choice(id).checked) _toggle(id);
  }

  Future<void> _save() async {
    final drug = _drug;
    if (drug == null) return;
    final l10n = AppLocalizations.of(context);
    final catalog = ref.read(drugCatalogProvider);
    final odd = {
      for (final c in _choices.values)
        if (c.checked && implausibleDose(c.dose, drug, _boxes, catalog))
          c.dose.trim(),
    };
    if (odd.isNotEmpty) {
      final message = entryCheckMessage(
        l10n,
        drug: drugLabel(drug),
        typed: odd.join(', '),
        strengthsMg: knownStrengthsMg(drug, _boxes, catalog),
      );
      if (!await confirmEntry(context, message) || !mounted) return;
    }
    await ref.read(databaseProvider).setDrugIntakes(drug.id, {
      for (final MapEntry(key: id, value: c) in _choices.entries)
        if (c.checked)
          id: (dose: c.dose.trim(), rhythm: _perIntake ? c.rhythm : _shared),
    }, now: ref.read(clockProvider)());
    if (mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final drug = _drug;
    final intakes = [...?ref.watch(intakesProvider).value]
      ..sort((a, b) => a.intake.minutes - b.intake.minutes);
    final units = doseUnitsFor(_boxes);
    final name = drug == null ? '' : splitDrugName(drug.name).$1;
    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) _dropEmptyCreated();
      },
      child: Scaffold(
        appBar: AppBar(),
        body: !_loaded || drug == null
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                children: [
                  Text(
                    l10n.drugIntakesTitle(name),
                    style: theme.textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _boxes.isEmpty
                        ? l10n.drugIntakesHelpNoBox
                        : l10n.drugIntakesHelp,
                  ),
                  const SizedBox(height: 12),
                  if (intakes.isEmpty) Text(l10n.noIntakeYet),
                  for (final i in intakes) _intakeCard(l10n, i, units),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      key: const Key('addIntakeTime'),
                      icon: const Icon(Symbols.add_rounded),
                      label: Text(l10n.addIntakeTime),
                      onPressed: _addIntake,
                    ),
                  ),
                  if (_boxes.isNotEmpty)
                    _infoBox(
                      _boxes.length > 1
                          ? l10n.proposedDoseEach(formKey(drug.form))
                          : l10n.proposedDoseOne(formKey(drug.form)),
                    ),
                  if (units.first == boxUnit && _boxes.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        l10n.countDoseHint(formKey(drug.form)),
                        style: theme.textTheme.bodySmall,
                      ),
                    ),
                  const SizedBox(height: 8),
                  if (!_perIntake)
                    RhythmTile(
                      key: const Key('sharedRhythm'),
                      rhythm: _shared,
                      title: name,
                      onChanged: (r) => setState(() => _shared = r),
                    ),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton(
                      key: const Key('rhythmPerIntake'),
                      onPressed: () => setState(() {
                        _perIntake = !_perIntake;
                        if (_perIntake) {
                          for (final c in _choices.values) {
                            c.rhythm = _shared;
                          }
                        }
                      }),
                      child: Text(
                        _perIntake ? l10n.sameRhythm : l10n.differentRhythm,
                      ),
                    ),
                  ),
                ],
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
                          onPressed: () => Navigator.of(context).pop(false),
                          child: Text(l10n.later),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton(
                          key: const Key('saveDrugIntakes'),
                          style: _bigButton,
                          onPressed: _canSave ? _save : null,
                          child: Text(l10n.save),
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

  Widget _infoBox(String text) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.secondaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Symbols.info_rounded, color: scheme.onSecondaryContainer),
          const SizedBox(width: 8),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }

  Widget _intakeCard(
    AppLocalizations l10n,
    IntakeWithDrugs i,
    List<String> units,
  ) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final c = _choices[i.intake.id];
    final checked = c?.checked ?? false;
    final parts = checked ? _parts(c!.dose) : null;
    final amount = checked && quantityOf(c!.dose) != null;
    return Card(
      key: ValueKey('drugIntake-${i.intake.id}'),
      margin: const EdgeInsets.symmetric(vertical: 4),
      color: checked ? scheme.primaryContainer : scheme.surfaceContainerLowest,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: checked ? scheme.primary : scheme.outline,
          width: checked ? 2 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CheckboxListTile(
            value: checked,
            controlAffinity: ListTileControlAffinity.leading,
            title: Text(
              i.intake.label,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            secondary: Text(
              hhmm(i.intake.minutes),
              style: theme.textTheme.titleMedium,
            ),
            onChanged: (_) => _toggle(i.intake.id),
          ),
          if (checked)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AmountField(
                    key: ValueKey('dose-${i.intake.id}-${c!.version}'),
                    value: c.dose,
                    units: units,
                    label: l10n.dose,
                    boxUnitLabel: boxUnitLabel(l10n, _drug?.form),
                    required: true,
                    onChanged: (v) => setState(() => c.dose = v),
                  ),
                  if (parts != null && parts.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(unitsDetailLabel(l10n, _drug?.form, parts)),
                    )
                  else if (amount && _boxes.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        l10n.noBreakdownFound,
                        style: TextStyle(color: scheme.error),
                      ),
                    ),
                  if (_perIntake)
                    RhythmTile(
                      rhythm: c.rhythm,
                      title: i.intake.label,
                      onChanged: (r) => setState(() => c.rhythm = r),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
