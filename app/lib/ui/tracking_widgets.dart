import 'dart:math' as math;

import 'package:drift/drift.dart' show Value;
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import '../data/providers.dart';
import '../domain/parameters.dart';
import '../domain/tracking_summary.dart';
import '../l10n/app_localizations.dart';
import 'document_review_screen.dart';
import 'format.dart';
import 'large_text.dart';
import 'tracking_screen.dart';

/// 24 h totals entered on their own screen.
const dailyTotalKeys = {'fluidIntake', 'urineOutput'};

/// "Tension", "Boissons", "Diurèse": short names for tiles and titles.
/// One entered value and its display unit, checked by [confirmUnusualValues].
typedef EnteredValue = ({
  Parameter parameter,
  MeasureUnit unit,
  double canonical,
});

/// Asks to confirm the values outside their plausible range; true to save.
Future<bool> confirmUnusualValues(
  BuildContext context,
  List<EnteredValue> values,
) async {
  final l10n = AppLocalizations.of(context);
  final unusual = [
    for (final v in values)
      if (!isPlausible(v.parameter.key, v.canonical))
        l10n.unusualValueLine(
          parameterLabel(l10n, v.parameter),
          formatDecimal(v.unit.fromCanonical(v.canonical), v.unit.decimals),
          v.unit.symbol,
        ),
  ];
  if (unusual.isEmpty) return true;
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(l10n.unusualValueTitle),
      content: Text(unusual.join('\n')),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(l10n.fixEntry),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text(l10n.confirm),
        ),
      ],
    ),
  );
  return ok ?? false;
}

String shortParameterLabel(AppLocalizations l10n, Parameter p) =>
    switch (p.key) {
      'bloodPressure' => l10n.shortBloodPressure,
      'fluidIntake' => l10n.shortFluidIntake,
      'urineOutput' => l10n.shortUrineOutput,
      _ => parameterLabel(l10n, p),
    };

/// Value without unit: "8,4", "128/80".
String valueText(Parameter p, MeasureUnit unit, Measurement m) {
  String v(double x) => formatDecimal(unit.fromCanonical(x), unit.decimals);
  return p.secondValue && m.value2 != null
      ? '${v(m.value)}/${v(m.value2!)}'
      : v(m.value);
}

/// Small line of the last values.
class Sparkline extends StatelessWidget {
  const Sparkline({super.key, required this.rows});

  /// Newest first.
  final List<Measurement> rows;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final points = rows.take(8).toList().reversed.toList();
    if (points.length < 2) return const SizedBox(width: 110, height: 44);
    final ys = [
      for (final p in points) ...[p.value, ?p.value2],
    ];
    var minY = ys.reduce(math.min);
    var maxY = ys.reduce(math.max);
    final margin = maxY == minY ? 1.0 : (maxY - minY) * 0.15;
    minY -= margin;
    maxY += margin;
    LineChartBarData line(List<FlSpot> spots, {bool dashed = false}) =>
        LineChartBarData(
          spots: spots,
          color: scheme.primary,
          barWidth: 2,
          dashArray: dashed ? [4, 3] : null,
          dotData: const FlDotData(show: false),
        );
    return SizedBox(
      width: 110,
      height: 44,
      child: LineChart(
        LineChartData(
          minY: minY,
          maxY: maxY,
          lineTouchData: const LineTouchData(enabled: false),
          gridData: const FlGridData(show: false),
          borderData: FlBorderData(show: false),
          titlesData: const FlTitlesData(show: false),
          lineBarsData: [
            line([
              for (final (i, p) in points.indexed)
                FlSpot(i.toDouble(), p.value),
            ]),
            if (points.every((p) => p.value2 != null))
              line([
                for (final (i, p) in points.indexed)
                  FlSpot(i.toDouble(), p.value2!),
              ], dashed: true),
          ],
        ),
      ),
    );
  }
}

/// Bars of the last 7 days, with the team goal as a dashed line.
class DailyBars extends StatelessWidget {
  const DailyBars({
    super.key,
    required this.totals,
    required this.unit,
    this.goal,
    this.color,
    this.height = 110,
    this.compact = false,
  });

  final List<({DateTime day, double? total})> totals;
  final MeasureUnit unit;

  /// Canonical unit.
  final double? goal;
  final Color? color;
  final double height;

  /// Mini chart of a card: no day labels.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context);
    final barColor = color ?? scheme.primary;
    final maxY = [
      for (final t in totals) t.total ?? 0,
      ?goal,
      1.0,
    ].reduce(math.max);
    final values = [
      for (final t in totals)
        '${DateFormat.EEEE('fr').format(t.day)} ${t.total == null ? l10n.noValue : '${formatDecimal(unit.fromCanonical(t.total!), unit.decimals)}\u00a0${unit.symbol}'.trim()}',
    ].join(', ');
    return Semantics(
      label: l10n.dailyBarsSemantics(values),
      excludeSemantics: true,
      child: SizedBox(
        height: height,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final slot = constraints.maxWidth / math.max(totals.length, 1);
            final barWidth = math.min(22.0, slot * 0.6);
            String label(DateTime day) {
              final name = shortWeekday(day.weekday - 1);
              return slot >= 30 ? name : name[0].toUpperCase();
            }

            return BarChart(
              BarChartData(
                maxY: unit.fromCanonical(maxY * 1.15),
                minY: 0,
                gridData: const FlGridData(show: false),
                borderData: FlBorderData(show: false),
                barTouchData: const BarTouchData(enabled: false),
                extraLinesData: ExtraLinesData(
                  horizontalLines: [
                    if (goal case final g?)
                      HorizontalLine(
                        y: unit.fromCanonical(g),
                        color: scheme.onSurfaceVariant,
                        strokeWidth: 1,
                        dashArray: [4, 3],
                      ),
                  ],
                ),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(),
                  leftTitles: const AxisTitles(),
                  rightTitles: const AxisTitles(),
                  bottomTitles: compact
                      ? const AxisTitles()
                      : AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 22,
                            getTitlesWidget: (value, meta) => SideTitleWidget(
                              meta: meta,
                              child: Text(
                                label(totals[value.toInt()].day),
                                style: theme.textTheme.bodySmall,
                              ),
                            ),
                          ),
                        ),
                ),
                barGroups: [
                  for (final (i, t) in totals.indexed)
                    BarChartGroupData(
                      x: i,
                      barRods: [
                        BarChartRodData(
                          toY: unit.fromCanonical(t.total ?? 0),
                          width: barWidth,
                          color: i == totals.length - 1
                              ? barColor
                              : barColor.withValues(alpha: 0.55),
                          borderRadius: BorderRadius.circular(
                            math.min(6, barWidth / 3),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

/// One tracked parameter: last value, date, trend and small chart.
/// Icon of a tracked parameter: lab results share one, vitals have their own.
IconData parameterIcon(Parameter p) => p.kind == ParameterKind.lab
    ? Symbols.biotech_rounded
    : switch (p.key) {
        'fluidIntake' => Symbols.water_full_rounded,
        'urineOutput' => Symbols.water_drop_rounded,
        'bloodPressure' => Symbols.blood_pressure_rounded,
        'temperature' => Symbols.thermostat_rounded,
        'heartRate' => Symbols.cardiology_rounded,
        'spo2' => Symbols.spo2_rounded,
        'fev1' || 'fvc' => Symbols.pulmonology_rounded,
        'weight' => Symbols.monitor_weight_rounded,
        _ => Symbols.show_chart_rounded,
      };

class ParameterCard extends ConsumerWidget {
  const ParameterCard({super.key, required this.parameter});
  final Parameter parameter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final p = parameter;
    final unit = p.unit(ref.watch(unitPreferencesProvider).value?[p.key]);
    final all = ref.watch(allMeasurementsProvider).value ?? const [];
    final rows = [
      for (final m in all)
        if (m.parameter == p.key) m,
    ];
    final last = rows.firstOrNull;
    final daily = dailyTotalKeys.contains(p.key);
    final trend = trendOf(rows);
    final small = theme.textTheme.bodyMedium;

    String? sideLine() {
      if (last == null) return null;
      if (p.key == 'fluidIntake') {
        final goal = ref.watch(fluidGoalProvider).value;
        return goal == null
            ? null
            : l10n.goalShort(
                '${formatDecimal(unit.fromCanonical(goal), unit.decimals)}\u00a0${unit.symbol}',
              );
      }
      if (p.key == 'urineOutput') {
        final drink = samePeriod([
          for (final m in all)
            if (m.parameter == 'fluidIntake') m,
        ], last.measuredAt);
        return drink == null
            ? null
            : l10n.drinksSamePeriod(
                '${valueText(p, unit, drink)}\u00a0${unit.symbol}',
              );
      }
      return null;
    }

    final side = sideLine();
    final chart = daily
        ? SizedBox(
            width: 110,
            child: DailyBars(
              totals: dailyTotals(rows, ref.read(clockProvider)()),
              unit: unit,
              height: 50,
              compact: true,
            ),
          )
        : Sparkline(rows: rows);
    return Card(
      key: ValueKey('param${p.key}'),
      margin: const EdgeInsets.only(bottom: 12),
      color: theme.colorScheme.surfaceContainerHigh,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/tracking/${p.key}'),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 14),
                child: Icon(parameterIcon(p), color: theme.colorScheme.primary),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      parameterLabel(l10n, p),
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    if (last == null)
                      Text(l10n.noValue, style: small)
                    else
                      Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: valueText(p, unit, last),
                              style: theme.textTheme.headlineMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            TextSpan(
                              text: [
                                if (unit.symbol.isNotEmpty)
                                  '\u00a0${unit.symbol}',
                                daily
                                    ? appointmentWhen(last.measuredAt)
                                    : l10n.onDate(shortDate(last.measuredAt)),
                              ].join(' · '),
                              style: small,
                            ),
                          ],
                        ),
                      ),
                    if (side != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(side, style: small),
                      ),
                    if (largeText(context) && last != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: chart,
                      ),
                    if (trend != null && !daily)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Row(
                          children: [
                            Icon(
                              trend.delta > 0
                                  ? Symbols.trending_up_rounded
                                  : trend.delta < 0
                                  ? Symbols.trending_down_rounded
                                  : Symbols.trending_flat_rounded,
                              size: 16,
                            ),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                l10n.trendSince(
                                  '${trend.delta > 0 ? '+' : ''}${formatDecimal(unit.fromCanonical(trend.delta), unit.decimals)}',
                                  shortDate(trend.since),
                                ),
                                style: theme.textTheme.bodySmall,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              if (!largeText(context)) chart,
            ],
          ),
        ),
      ),
    );
  }
}

/// « Que voulez-vous noter ? », built from the tracked parameters.
Future<void> showAddSheet(BuildContext context, WidgetRef ref) {
  final l10n = AppLocalizations.of(context);
  final tracking = ref.read(trackingProvider).value;
  final labs = tracking?.trackedOf(ParameterKind.lab) ?? const [];
  final vitals = tracking?.trackedOf(ParameterKind.vital) ?? const [];
  final units = ref.read(unitPreferencesProvider).value ?? const {};
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheet) {
      final theme = Theme.of(sheet);
      void open(VoidCallback action) {
        Navigator.of(sheet).pop();
        action();
      }

      Widget tile(
        IconData icon,
        String title,
        String subtitle,
        VoidCallback onTap,
      ) => Card(
        margin: EdgeInsets.zero,
        color: theme.colorScheme.surfaceContainerHigh,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: theme.colorScheme.primary),
                const SizedBox(height: 4),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleSmall,
                ),
                Text(
                  subtitle,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ),
      );

      return SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.whatToNote, style: theme.textTheme.titleLarge),
              const SizedBox(height: 12),
              if (labs.isNotEmpty)
                Card(
                  margin: EdgeInsets.zero,
                  color: theme.colorScheme.surfaceContainerHigh,
                  child: ListTile(
                    leading: Icon(
                      Symbols.biotech_rounded,
                      color: theme.colorScheme.primary,
                    ),
                    title: Text(
                      l10n.bloodTestResults,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      [for (final p in labs.take(3)) parameterLabel(l10n, p)]
                              .join(', ') +
                          (labs.length > 3 ? '…' : ''),
                    ),
                    onTap: () => open(() => context.push('/tracking/panel')),
                  ),
                ),
              const SizedBox(height: 8),
              Card(
                margin: EdgeInsets.zero,
                color: theme.colorScheme.surfaceContainerHigh,
                child: ListTile(
                  key: const Key('readLabReport'),
                  leading: Icon(
                    Symbols.document_scanner_rounded,
                    color: theme.colorScheme.primary,
                  ),
                  title: Text(
                    l10n.readLabReport,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(l10n.readDocumentPrivacy),
                  onTap: () =>
                      open(() => readDocument(context, DocumentKind.labReport)),
                ),
              ),
              const SizedBox(height: 16),
              Text(l10n.todayMeasures, style: theme.textTheme.titleSmall),
              const SizedBox(height: 8),
              GridView.extent(
                maxCrossAxisExtent: 140,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                childAspectRatio: 0.95,
                children: [
                  for (final p in vitals)
                    tile(
                      parameterIcon(p),
                      shortParameterLabel(l10n, p),
                      dailyTotalKeys.contains(p.key)
                          ? l10n.over24h
                          : p.secondValue
                          ? l10n.twoNumbers
                          : p.unit(units[p.key]).symbol,
                      () => open(
                        () => dailyTotalKeys.contains(p.key)
                            ? context.push('/tracking/daily/${p.key}')
                            : showQuickMeasure(context, ref, p),
                      ),
                    ),
                  tile(
                    Symbols.calendar_month_rounded,
                    l10n.appointments,
                    l10n.upcomingShort,
                    () => open(() => newAppointment(context)),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(l10n.trackingHint, style: theme.textTheme.bodySmall),
            ],
          ),
        ),
      );
    },
  );
}

final _heartRate = catalogParameter('heartRate')!;

/// The pulse typed with a blood pressure, for [confirmUnusualValues].
EnteredValue? pulseCheck(double? bpm) => bpm == null
    ? null
    : (parameter: _heartRate, unit: _heartRate.unit(null), canonical: bpm);

/// Saves the pulse typed with a blood pressure as its own measure, tracked.
Future<void> savePulse(AppDatabase db, double bpm, DateTime at) async {
  await db.addMeasurement(
    MeasurementsCompanion.insert(
      parameter: _heartRate.key,
      value: bpm,
      measuredAt: at,
      recordedAt: DateTime.now(),
    ),
  );
  await db.addTracked(_heartRate.key);
}

/// Quick panel for one measure of the day (blood pressure, weight…).
Future<void> showQuickMeasure(
  BuildContext context,
  WidgetRef ref,
  Parameter parameter,
) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (_) => _QuickMeasure(parameter: parameter),
);

class _QuickMeasure extends ConsumerStatefulWidget {
  const _QuickMeasure({required this.parameter});
  final Parameter parameter;

  @override
  ConsumerState<_QuickMeasure> createState() => _QuickMeasureState();
}

class _QuickMeasureState extends ConsumerState<_QuickMeasure> {
  final _value = TextEditingController();
  final _value2 = TextEditingController();
  final _pulse = TextEditingController();
  late DateTime _at = ref.read(clockProvider)();

  @override
  void dispose() {
    _value.dispose();
    _value2.dispose();
    _pulse.dispose();
    super.dispose();
  }

  bool get _offersPulse => widget.parameter.key == 'bloodPressure';

  MeasureUnit get _unit => widget.parameter.unit(
    ref.read(unitPreferencesProvider).value?[widget.parameter.key],
  );

  bool get _valid =>
      parseDecimal(_value.text) != null &&
      (!widget.parameter.secondValue || parseDecimal(_value2.text) != null) &&
      (_pulse.text.trim().isEmpty || parseDecimal(_pulse.text) != null);

  Future<void> _save() async {
    final p = widget.parameter;
    final unit = _unit;
    final value = unit.toCanonical(parseDecimal(_value.text)!);
    final value2 = p.secondValue
        ? unit.toCanonical(parseDecimal(_value2.text)!)
        : null;
    final pulse = _offersPulse ? parseDecimal(_pulse.text) : null;
    if (!await confirmUnusualValues(context, [
      (parameter: p, unit: unit, canonical: value),
      if (value2 != null) (parameter: p, unit: unit, canonical: value2),
      ?pulseCheck(pulse),
    ])) {
      return;
    }
    final db = ref.read(databaseProvider);
    await db.addMeasurement(
      MeasurementsCompanion.insert(
        parameter: p.key,
        value: value,
        value2: Value(value2),
        measuredAt: _at,
        recordedAt: DateTime.now(),
      ),
    );
    if (pulse != null) await savePulse(db, pulse, _at);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final p = widget.parameter;
    final unit = _unit;
    final now = ref.read(clockProvider)();
    final sameDay =
        _at.year == now.year && _at.month == now.month && _at.day == now.day;

    Widget field(
      TextEditingController c,
      String label,
      Key key, {
      double width = 130,
    }) => SizedBox(
      width: width,
      child: TextField(
        key: key,
        controller: c,
        autofocus: c == _value,
        textAlign: TextAlign.center,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        style: theme.textTheme.headlineMedium?.copyWith(
          fontWeight: FontWeight.bold,
        ),
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        onChanged: (_) => setState(() {}),
      ),
    );

    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        0,
        16,
        16 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.measureOfDay(shortParameterLabel(l10n, p)),
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (p.secondValue) ...[
                field(
                  _value,
                  p.isCustom ? l10n.value1 : l10n.bigNumber,
                  const Key('quickValue'),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Text('/', style: theme.textTheme.headlineMedium),
                ),
                field(
                  _value2,
                  p.isCustom ? l10n.value2 : l10n.smallNumber,
                  const Key('quickValue2'),
                ),
              ] else
                field(
                  _value,
                  l10n.value,
                  const Key('quickValue'),
                  width: largeText(context) ? 200 : 130,
                ),
            ],
          ),
          if (_offersPulse) ...[
            const SizedBox(height: 12),
            Center(
              child: SizedBox(
                width: 180,
                child: TextField(
                  key: const Key('quickPulse'),
                  controller: _pulse,
                  textAlign: TextAlign.center,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: l10n.pulseOptional,
                    suffixText: _heartRate.unit(null).symbol,
                    border: const OutlineInputBorder(),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ),
            ),
          ],
          const SizedBox(height: 8),
          Center(
            child: TextButton.icon(
              iconAlignment: IconAlignment.end,
              icon: const Icon(Symbols.edit_rounded, size: 18),
              label: Text(
                [
                  if (unit.symbol.isNotEmpty) unit.symbol,
                  sameDay ? l10n.todayAt(timeOf(_at)) : shortDateTime(_at),
                ].join(' · '),
              ),
              onPressed: () async {
                final d = await pickDateTime(context, _at);
                if (d != null) setState(() => _at = d);
              },
            ),
          ),
          const SizedBox(height: 12),
          FilledButton(
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
            ),
            onPressed: _valid ? _save : null,
            child: Text(l10n.save),
          ),
        ],
      ),
    );
  }
}

typedef NumberField = ({Key key, String label, String suffix, String initial});

/// Dialog of number fields; the typed texts, or null when cancelled.
Future<List<String>?> showNumberFieldsDialog(
  BuildContext context, {
  required String title,
  String? help,
  required List<NumberField> fields,
}) => showDialog<List<String>>(
  context: context,
  builder: (_) => _NumberFieldsDialog(title: title, help: help, fields: fields),
);

class _NumberFieldsDialog extends StatefulWidget {
  const _NumberFieldsDialog({
    required this.title,
    required this.help,
    required this.fields,
  });
  final String title;
  final String? help;
  final List<NumberField> fields;

  @override
  State<_NumberFieldsDialog> createState() => _NumberFieldsDialogState();
}

class _NumberFieldsDialogState extends State<_NumberFieldsDialog> {
  late final _controllers = [
    for (final f in widget.fields) TextEditingController(text: f.initial),
  ];

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(widget.title),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.help case final h?) Text(h),
          for (final (i, f) in widget.fields.indexed)
            TextField(
              key: f.key,
              controller: _controllers[i],
              autofocus: i == 0,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: f.label.isEmpty ? null : f.label,
                suffixText: f.suffix.isEmpty ? null : f.suffix,
              ),
            ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        TextButton(
          onPressed: () =>
              Navigator.pop(context, [for (final c in _controllers) c.text]),
          child: Text(l10n.save),
        ),
      ],
    );
  }
}
