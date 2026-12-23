import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import '../domain/parameters.dart';
import '../l10n/app_localizations.dart';
import 'format.dart';
import 'large_text.dart';

enum ChartPeriod {
  months3(90),
  year(365),
  all(null);

  const ChartPeriod(this.days);
  final int? days;
}

typedef ChartPoint = ({DateTime at, double value, double? value2});

/// Oldest first, in [unit], limited to [period] before [now].
List<ChartPoint> chartPoints(
  List<Measurement> rows,
  MeasureUnit unit,
  ChartPeriod period,
  DateTime now,
) {
  final from = switch (period.days) {
    final d? => now.subtract(Duration(days: d)),
    null => null,
  };
  return [
    for (final m in rows)
      if (from == null || !m.measuredAt.isBefore(from))
        (
          at: m.measuredAt,
          value: unit.fromCanonical(m.value),
          value2: switch (m.value2) {
            final v? => unit.fromCanonical(v),
            null => null,
          },
        ),
  ]..sort((a, b) => a.at.compareTo(b.at));
}

double _x(DateTime d) => d.millisecondsSinceEpoch / Duration.millisecondsPerDay;

DateTime _date(double x) => DateTime.fromMillisecondsSinceEpoch(
  (x * Duration.millisecondsPerDay).round(),
);

/// Line chart of one parameter (two lines for two-value parameters), with a period picker.
class MeasurementChart extends StatefulWidget {
  const MeasurementChart({
    super.key,
    required this.parameter,
    required this.unit,
    required this.rows,
    required this.now,
  });

  final Parameter parameter;
  final MeasureUnit unit;
  final List<Measurement> rows;
  final DateTime now;

  @override
  State<MeasurementChart> createState() => _MeasurementChartState();
}

/// Dashes of the second line, in dp: drawn, then empty.
const _dash = 8;
const _gap = 4;

class _MeasurementChartState extends State<MeasurementChart> {
  ChartPeriod _period = ChartPeriod.all;

  /// Names of the two lines; empty for a parameter with one value.
  List<String> _names(AppLocalizations l10n) => switch (widget.parameter) {
    Parameter(secondValue: false) => const [],
    Parameter(isCustom: true) => [l10n.value1, l10n.value2],
    _ => [l10n.systolic, l10n.diastolic],
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final points = chartPoints(widget.rows, widget.unit, _period, widget.now);
    final names = _names(l10n);

    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 8, bottom: 12),
            child: SegmentedButton<ChartPeriod>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(
                  value: ChartPeriod.months3,
                  label: Text(l10n.chartPeriod3Months),
                ),
                ButtonSegment(
                  value: ChartPeriod.year,
                  label: Text(l10n.chartPeriodYear),
                ),
                ButtonSegment(
                  value: ChartPeriod.all,
                  label: Text(l10n.chartPeriodAll),
                ),
              ],
              selected: {_period},
              onSelectionChanged: (s) => setState(() => _period = s.first),
            ),
          ),
          SizedBox(
            height: 220,
            child: points.length < 2
                ? Center(
                    child: Text(
                      l10n.chartNeedsTwo,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium,
                    ),
                  )
                : Semantics(
                    label: l10n.chartSummary(
                      points.length,
                      _spoken(points.first),
                      _spoken(points.last),
                    ),
                    child: ExcludeSemantics(
                      child: LineChart(_data(points, theme, names)),
                    ),
                  ),
          ),
          if (names case [final first, final second] when points.length >= 2)
            Padding(
              padding: const EdgeInsets.only(left: 8, top: 8),
              child: Wrap(
                spacing: 20,
                runSpacing: 4,
                children: [
                  _LegendItem(first, theme.colorScheme.primary),
                  _LegendItem(second, theme.colorScheme.tertiary, dashed: true),
                ],
              ),
            ),
        ],
      ),
    );
  }

  /// « 12/12/2026 : 8,4 ng/mL », for TalkBack.
  String _spoken(ChartPoint p) {
    String v(double x) => formatDecimal(x, widget.unit.decimals);
    final value = [v(p.value), if (p.value2 case final x?) v(x)].join('/');
    return '${DateFormat('dd/MM/yyyy', 'fr').format(p.at)} : '
        '$value ${widget.unit.symbol}';
  }

  LineChartData _data(
    List<ChartPoint> points,
    ThemeData theme,
    List<String> names,
  ) {
    final unit = widget.unit;
    final decimals = unit.decimals;
    final colors = theme.colorScheme;
    final small = theme.textTheme.bodySmall;
    final large = largeText(context);
    final line1 = MediaQuery.textScalerOf(context).scale(small?.fontSize ?? 12);

    final ys = [
      for (final p in points) ...[p.value, ?p.value2],
    ];
    var minY = ys.reduce(math.min);
    var maxY = ys.reduce(math.max);
    final margin = maxY == minY
        ? math.max(1.0, maxY.abs() * 0.1)
        : (maxY - minY) * 0.1;
    minY -= margin;
    maxY += margin;

    final minX = _x(points.first.at);
    final maxX = _x(points.last.at);
    final span = math.max(maxX - minX, 1.0);
    final dateFormat = DateFormat(span > 300 ? 'MM/yy' : 'dd/MM', 'fr');

    LineChartBarData line(
      List<FlSpot> spots,
      Color color, {
      bool dashed = false,
    }) => LineChartBarData(
      spots: spots,
      color: color,
      barWidth: 2.5,
      dashArray: dashed ? const [_dash, _gap] : null,
      dotData: const FlDotData(),
    );

    final second = [
      for (final p in points)
        if (p.value2 case final v?) FlSpot(_x(p.at), v),
    ];

    return LineChartData(
      minX: minX,
      maxX: math.max(maxX, minX + 1),
      minY: minY,
      maxY: maxY,
      lineBarsData: [
        line([
          for (final p in points) FlSpot(_x(p.at), p.value),
        ], colors.primary),
        if (widget.parameter.secondValue && second.isNotEmpty)
          line(second, colors.tertiary, dashed: true),
      ],
      gridData: const FlGridData(drawVerticalLine: false),
      borderData: FlBorderData(show: false),
      titlesData: FlTitlesData(
        topTitles: const AxisTitles(),
        rightTitles: const AxisTitles(),
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: math.max(
              48,
              line1 * 0.6 * formatDecimal(maxY, decimals).length + 12,
            ),
            minIncluded: false,
            maxIncluded: false,
            getTitlesWidget: (value, meta) => SideTitleWidget(
              meta: meta,
              child: Text(formatDecimal(value, decimals), style: small),
            ),
          ),
        ),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: line1 * 1.4 + 11,
            interval: span / 3,
            getTitlesWidget: (value, meta) {
              // A tick close to the first or last date would overlap it.
              final edge = value == meta.min || value == meta.max;
              if (!edge &&
                  (large ||
                      value - meta.min < span / 6 ||
                      meta.max - value < span / 6)) {
                return const SizedBox.shrink();
              }
              return SideTitleWidget(
                meta: meta,
                fitInside: SideTitleFitInsideData.fromTitleMeta(
                  meta,
                  enabled: large || value == meta.max,
                  distanceFromEdge: 0,
                ),
                child: Text(dateFormat.format(_date(value)), style: small),
              );
            },
          ),
        ),
      ),
      lineTouchData: LineTouchData(
        touchTooltipData: LineTouchTooltipData(
          fitInsideHorizontally: true,
          fitInsideVertically: true,
          maxContentWidth: 220,
          getTooltipColor: (_) => colors.inverseSurface,
          getTooltipItems: (spots) => [
            for (final (i, s) in spots.indexed)
              LineTooltipItem(
                [
                  [
                    if (names.isNotEmpty) '${names[s.barIndex]}\u00a0:',
                    '${formatDecimal(s.y, decimals)}\u00a0${unit.symbol}'
                        .trim(),
                  ].join(' '),
                  if (i == spots.length - 1) shortDateTime(_date(s.x)),
                ].join('\n'),
                TextStyle(color: colors.onInverseSurface),
              ),
          ],
        ),
      ),
    );
  }
}

/// « ▬ ▬ Diastolique »: a sample of the line, then its name.
class _LegendItem extends StatelessWidget {
  const _LegendItem(this.name, this.color, {this.dashed = false});

  final String name;
  final Color color;
  final bool dashed;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (var i = 0; i < 3; i++)
        Container(
          width: _dash.toDouble() + (dashed ? 0 : _gap),
          height: 3,
          margin: EdgeInsets.only(right: dashed ? _gap.toDouble() : 0),
          color: color,
        ),
      const SizedBox(width: 6),
      Flexible(child: Text(name)),
    ],
  );
}
