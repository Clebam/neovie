import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import '../data/providers.dart';
import '../domain/parameters.dart';
import '../domain/tracking_summary.dart';
import '../l10n/app_localizations.dart';
import 'format.dart';
import 'screen_title.dart';
import 'tracking_screen.dart';
import 'tracking_widgets.dart';

/// Fluid intake or urine output: one total over the last 24 h, same period for both.
class DailyTotalScreen extends ConsumerStatefulWidget {
  const DailyTotalScreen({super.key, required this.parameterKey});
  final String parameterKey;

  @override
  ConsumerState<DailyTotalScreen> createState() => _DailyTotalScreenState();
}

class _DailyTotalScreenState extends ConsumerState<DailyTotalScreen> {
  final _value = TextEditingController();
  DateTime? _end;

  bool get _drinks => widget.parameterKey == 'fluidIntake';

  @override
  void dispose() {
    _value.dispose();
    super.dispose();
  }

  List<Measurement> _rows(String key) => [
    for (final m
        in ref.watch(allMeasurementsProvider).value ?? const <Measurement>[])
      if (m.parameter == key) m,
  ];

  Future<void> _save(Parameter p, MeasureUnit unit, DateTime end) async {
    final db = ref.read(databaseProvider);
    final value = unit.toCanonical(parseDecimal(_value.text)!);
    if (!await confirmUnusualValues(context, [
      (parameter: p, unit: unit, canonical: value),
    ])) {
      return;
    }
    if (samePeriod(_rows(p.key), end) case final m?) {
      await db.updateMeasurement(m.copyWith(value: value, measuredAt: end));
    } else {
      await db.addMeasurement(
        MeasurementsCompanion.insert(
          parameter: p.key,
          value: value,
          value2: const Value(null),
          measuredAt: end,
          recordedAt: DateTime.now(),
        ),
      );
    }
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _editGoal(MeasureUnit unit, double? goal) async {
    final l10n = AppLocalizations.of(context);
    final typed = await showNumberFieldsDialog(
      context,
      title: l10n.teamGoalTitle,
      help: l10n.teamGoalHelp,
      fields: [
        (
          key: const Key('goal'),
          label: '',
          suffix: unit.symbol,
          initial: goal == null
              ? ''
              : formatDecimal(unit.fromCanonical(goal), unit.decimals),
        ),
      ],
    );
    if (typed == null) return;
    final v = parseDecimal(typed.single);
    // Only an emptied field removes the goal.
    if (typed.single.trim().isNotEmpty && (v == null || v <= 0)) return;
    await ref
        .read(databaseProvider)
        .setFluidGoal(v == null ? null : unit.toCanonical(v));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final tracking = ref.watch(trackingProvider).value;
    final p =
        tracking?.byKey(widget.parameterKey) ??
        catalogParameter(widget.parameterKey)!;
    final units = ref.watch(unitPreferencesProvider).value ?? const {};
    final unit = p.unit(units[p.key]);
    final now = ref.read(clockProvider)();
    final rows = _rows(p.key);
    final drinks = _rows('fluidIntake');
    final end = _end ?? periodEnd(rows.isEmpty ? _rows(_otherKey) : rows, now);
    final start = end.subtract(const Duration(days: 1));
    final goal = ref.watch(fluidGoalProvider).value;
    String when(DateTime d) =>
        '${DateFormat('EEEE', 'fr').format(d)} ${timeOf(d)}';
    String amount(double canonical) =>
        '${formatDecimal(unit.fromCanonical(canonical), unit.decimals)}\u00a0${unit.symbol}';
    final chips = unit.symbol == 'L'
        ? [1.5, 2.0, 2.5]
        : [1500.0, 2000.0, 2500.0];
    final sameDrink = samePeriod(drinks, end);

    return Scaffold(
      appBar: AppBar(title: ScreenTitle(shortParameterLabel(l10n, p))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            _drinks ? l10n.drinksLast24h : l10n.urineLast24h,
            style: theme.textTheme.headlineSmall,
          ),
          const SizedBox(height: 4),
          InkWell(
            onTap: () async {
              final d = await pickDateTime(context, end);
              if (d != null) setState(() => _end = d);
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: (_drinks
                          ? l10n.drunkBetween
                          : l10n.collectedBetween)(when(start), when(end)),
                    ),
                    const WidgetSpan(
                      child: Padding(
                        padding: EdgeInsets.only(left: 6),
                        child: Icon(Symbols.edit_rounded, size: 16),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            margin: EdgeInsets.zero,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: theme.colorScheme.primary, width: 2),
            ),
            color: theme.colorScheme.surfaceContainerLowest,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  SizedBox(
                    width: 160,
                    child: TextField(
                      key: const Key('dailyValue'),
                      controller: _value,
                      autofocus: true,
                      textAlign: TextAlign.center,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      style: theme.textTheme.displaySmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(unit.symbol == 'L' ? l10n.litres : unit.symbol),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final v in chips)
                        ActionChip(
                          label: Text(formatDecimal(v, -1)),
                          onPressed: () => setState(
                            () => _value.text = formatDecimal(v, -1),
                          ),
                        ),
                    ],
                  ),
                  if (_drinks) ...[
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: () => _editGoal(unit, goal),
                      child: Text(
                        goal == null
                            ? l10n.addTeamGoal
                            : l10n.teamGoal(amount(goal)),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          if (!_drinks)
            Card(
              margin: const EdgeInsets.only(bottom: 12),
              color: theme.colorScheme.surfaceContainerHigh,
              child: ListTile(
                title: Text(
                  l10n.drinksSamePeriodTitle,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  sameDrink == null
                      ? l10n.notEnteredYet
                      : amount(sameDrink.value),
                ),
              ),
            ),
          Card(
            margin: EdgeInsets.zero,
            color: theme.colorScheme.surfaceContainerHigh,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _drinks ? l10n.last7Days : l10n.inOut7Days,
                    style: theme.textTheme.titleSmall,
                  ),
                  const SizedBox(height: 12),
                  if (!_drinks) Text(l10n.shortFluidIntake),
                  DailyBars(
                    totals: dailyTotals(drinks, now),
                    unit: unit,
                    goal: goal,
                  ),
                  if (!_drinks) ...[
                    const SizedBox(height: 12),
                    Text(l10n.shortUrineOutput),
                    DailyBars(
                      totals: dailyTotals(rows, now),
                      unit: unit,
                      color: theme.colorScheme.tertiary,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: FilledButton(
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
            ),
            onPressed: parseDecimal(_value.text) == null
                ? null
                : () => _save(p, unit, end),
            child: Text(l10n.save),
          ),
        ),
      ),
    );
  }

  String get _otherKey => _drinks ? 'urineOutput' : 'fluidIntake';
}
