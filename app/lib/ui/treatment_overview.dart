import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import '../data/providers.dart';
import '../domain/day.dart';
import '../domain/renewal.dart';
import '../domain/treatment_plan.dart';
import '../l10n/app_localizations.dart';
import 'day/drug_line_view.dart';
import 'format.dart';
import 'large_text.dart';
import 'unit_glyphs.dart';
import 'whole_word_text.dart';

enum PlanView { day, week, month }

/// A dose change is information (charter: `secondaryContainer`), not an alert.
({Color background, Color foreground}) changeColors(BuildContext context) {
  final scheme = Theme.of(context).colorScheme;
  return (
    background: scheme.secondaryContainer,
    foreground: scheme.onSecondaryContainer,
  );
}

/// Drug name as on the day cards: bold, never cut.
TextStyle? _nameStyle(ThemeData theme) =>
    theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold);

/// Dose as on the day cards: bold, plain text colour (blue is kept for what
/// is to do now).
TextStyle? _doseStyle(ThemeData theme) =>
    theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.bold);

/// The whole treatment by day, week or 30 days, each intake open to
/// correction (verifier-c.html: day cards, week grid, one strip per drug).
class TreatmentOverview extends ConsumerStatefulWidget {
  const TreatmentOverview({super.key, required this.onEdit, this.typicalDay});

  /// Opens the intake to correct it.
  final void Function(int intakeId) onEdit;

  /// Shown for « Jour » instead of one dated day (Traitement tab: the typical
  /// day, with swipe to delete and recently ended intakes).
  final Widget? typicalDay;

  @override
  ConsumerState<TreatmentOverview> createState() => _TreatmentOverviewState();
}

const _monthDays = 30;

class _TreatmentOverviewState extends ConsumerState<TreatmentOverview> {
  PlanView _view = PlanView.day;
  int _offset = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final now = ref.watch(clockProvider)();
    final today = DateTime(now.year, now.month, now.day);
    final intakes = <IntakeWithDrugs>[
      for (final i
          in ref.watch(intakesProvider).value ?? const <IntakeWithDrugs>[])
        if (i.lines.isNotEmpty) i,
    ];
    final asNeeded = [
      for (final d in ref.watch(drugsProvider).value ?? const <Drug>[])
        if (d.asNeeded) d,
    ];
    final span = switch (_view) {
      PlanView.day => 1,
      PlanView.week => 7,
      PlanView.month => _monthDays,
    };
    final start = addDays(today, _offset * span);
    final end = addDays(start, span - 1);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SegmentedButton<PlanView>(
          showSelectedIcon: false,
          segments: [
            ButtonSegment(
              value: PlanView.day,
              label: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(l10n.planDay),
              ),
            ),
            ButtonSegment(
              value: PlanView.week,
              label: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(l10n.planWeek),
              ),
            ),
            ButtonSegment(
              value: PlanView.month,
              label: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(l10n.planMonth),
              ),
            ),
          ],
          selected: {_view},
          onSelectionChanged: (s) => setState(() {
            _view = s.single;
            _offset = 0;
          }),
        ),
        const SizedBox(height: 8),
        if (_view == PlanView.day && widget.typicalDay != null)
          const SizedBox(height: 4)
        else
          Row(
            children: [
              IconButton(
                tooltip: l10n.planPreviousPeriod,
                icon: const Icon(Symbols.chevron_left_rounded),
                onPressed: _offset > 0 ? () => setState(() => _offset--) : null,
              ),
              Expanded(
                child: Text(
                  span == 1
                      ? longDate(start)
                      : l10n.planRange(shortDate(start), shortDate(end)),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
              IconButton(
                tooltip: l10n.planNextPeriod,
                icon: const Icon(Symbols.chevron_right_rounded),
                onPressed: () => setState(() => _offset++),
              ),
            ],
          ),
        const SizedBox(height: 4),
        switch (_view) {
          PlanView.day when widget.typicalDay != null => widget.typicalDay!,
          PlanView.day => _DayView(
            intakes: intakes,
            day: start,
            onEdit: widget.onEdit,
          ),
          PlanView.week => _WeekView(
            lanes: planLanes(intakes, start, 7),
            start: start,
            onEdit: widget.onEdit,
          ),
          PlanView.month => _MonthView(
            lanes: planLanes(intakes, start, _monthDays),
            start: start,
            onEdit: widget.onEdit,
          ),
        },
        if (asNeeded.isNotEmpty) ...[
          const SizedBox(height: 8),
          _AsNeededCard(asNeeded),
        ],
      ],
    );
  }
}

class _EditableCard extends StatelessWidget {
  const _EditableCard({
    required this.title,
    required this.onEdit,
    required this.children,
    this.cardKey,
  });
  final Widget title;
  final VoidCallback onEdit;
  final List<Widget> children;
  final Key? cardKey;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    // Charter: tinted cards without border, as on « Aujourd'hui ».
    return Card(
      key: cardKey,
      margin: const EdgeInsets.only(bottom: 8),
      color: scheme.surfaceContainerHigh,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: onEdit,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 8, 6, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              NameAndAction(
                name: title,
                action: TextButton(onPressed: onEdit, child: Text(l10n.edit)),
              ),
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: children,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DayView extends StatelessWidget {
  const _DayView({
    required this.intakes,
    required this.day,
    required this.onEdit,
  });
  final List<IntakeWithDrugs> intakes;
  final DateTime day;
  final void Function(int) onEdit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final ofDay = [
      for (final p in intakes)
        if (occursOn(p, day)) p.on(day),
    ]..sort((a, b) => a.intake.minutes.compareTo(b.intake.minutes));
    if (ofDay.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Text(l10n.planNothing, textAlign: TextAlign.center),
      );
    }
    return Column(
      children: [
        for (final p in ofDay)
          _EditableCard(
            cardKey: ValueKey('planIntake${p.intake.id}'),
            onEdit: () => onEdit(p.intake.id),
            title: Text(
              '${hhmm(p.intake.minutes)}\u00a0· ${p.intake.label}',
              style: theme.textTheme.titleMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            children: [
              for (final (k, l) in p.lines.indexed) ...[
                if (k > 0)
                  Divider(height: 1, color: theme.colorScheme.outlineVariant),
                DrugLineView(l),
              ],
            ],
          ),
      ],
    );
  }
}

/// Dose as written in a narrow cell: "20 mg" → "20" when the whole lane
/// uses the same unit is not worth it; keep it short with a non-breaking space.
String _cellDose(AppLocalizations l10n, IntakeLine l) =>
    doseLabel(l10n, l.line.dose, l.drug);

class _WeekView extends StatelessWidget {
  const _WeekView({
    required this.lanes,
    required this.start,
    required this.onEdit,
  });
  final List<PlanLane> lanes;
  final DateTime start;
  final void Function(int) onEdit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final byIntake = <int, List<PlanLane>>{};
    for (final l in lanes) {
      (byIntake[l.intake.id] ??= []).add(l);
    }
    final small = theme.textTheme.labelSmall;
    final change = changeColors(context);
    Widget header() => Row(
      children: [
        for (var i = 0; i < 7; i++)
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                weekdayDay(addDays(start, i)),
                maxLines: 1,
                style: small?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ),
          ),
      ],
    );
    Widget cell(IntakeLine? l, int trend) => Container(
      height: 34,
      margin: const EdgeInsets.all(1),
      decoration: BoxDecoration(
        color: l == null
            ? null
            : trend != 0
            ? change.background
            : scheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Stack(
        children: [
          Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: Text(
                  l == null ? '–' : _cellDose(l10n, l),
                  style: l == null
                      ? small?.copyWith(color: scheme.outline)
                      : _doseStyle(theme)?.copyWith(
                          color: trend != 0 ? change.foreground : null,
                        ),
                ),
              ),
            ),
          ),
          if (trend != 0)
            Positioned(
              top: 0,
              right: 1,
              child: Icon(
                trend < 0
                    ? Symbols.trending_down_rounded
                    : Symbols.trending_up_rounded,
                size: 12,
                color: change.foreground,
                semanticLabel: trend < 0 ? l10n.planDoseDown : l10n.planDoseUp,
              ),
            ),
        ],
      ),
    );
    return Column(
      children: [
        for (final group in byIntake.values)
          _EditableCard(
            onEdit: () => onEdit(group.first.intake.id),
            title: Text(
              '${hhmm(group.first.intake.minutes)}\u00a0· ${group.first.intake.label}',
              style: theme.textTheme.titleMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            children: [
              header(),
              for (final lane in group) ...[
                Padding(
                  padding: const EdgeInsets.only(top: 8, bottom: 2),
                  child: WholeWordText(
                    drugLabel(lane.drug),
                    style: _nameStyle(theme),
                  ),
                ),
                Row(
                  children: [
                    if (lane.runs.length == 1)
                      Expanded(
                        child: Container(
                          constraints: const BoxConstraints(minHeight: 34),
                          margin: const EdgeInsets.all(1),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: scheme.surfaceContainerLowest,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          // Wraps at large text sizes instead of cutting the dose.
                          child: Wrap(
                            spacing: 6,
                            runSpacing: 2,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                _cellDose(l10n, lane.first),
                                style: _doseStyle(theme),
                              ),
                              ..._glyphs(lane.first),
                              Text(l10n.planEveryDay, style: small),
                            ],
                          ),
                        ),
                      )
                    else
                      for (var i = 0; i < 7; i++)
                        Expanded(child: cell(lane.days[i], _trend(lane, i))),
                  ],
                ),
              ],
            ],
          ),
      ],
    );
  }
}

/// Unit shapes of a line, one group per box.
List<Widget> _glyphs(IntakeLine l) {
  final active = [
    for (final p in l.parts)
      if (p.units > 0) p,
  ];
  final shades = partShades(active);
  return [
    for (final (k, p) in active.indexed)
      if (UnitGlyphs.drawable(p.units))
        Padding(
          padding: const EdgeInsets.only(right: 4),
          child: UnitGlyphs(
            shape: unitShape(l.drug.form),
            units: p.units,
            shade: shades[k],
            scored: showsScore(l.drug.form, p.box.splittable),
          ),
        ),
  ];
}

class _MonthView extends StatelessWidget {
  const _MonthView({
    required this.lanes,
    required this.start,
    required this.onEdit,
  });
  final List<PlanLane> lanes;
  final DateTime start;
  final void Function(int) onEdit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final byDrug = <int, List<PlanLane>>{};
    for (final l in lanes) {
      (byDrug[l.drug.id] ??= []).add(l);
    }
    String day(int i) => dayMonth(addDays(start, i));
    // Hour column: « 08:00 » on one line at any text size.
    final hour = MediaQuery.textScalerOf(context).scale(44);
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.only(left: hour + 14, right: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (final i in [0, 10, 20, _monthDays - 1])
                Text(day(i), style: theme.textTheme.labelSmall),
            ],
          ),
        ),
        for (final group in byDrug.values)
          _EditableCard(
            cardKey: ValueKey('planDrug${group.first.drug.id}'),
            onEdit: () => onEdit(group.first.intake.id),
            title: WholeWordText(
              drugLabel(group.first.drug),
              style: _nameStyle(theme),
            ),
            children: [
              for (final lane in group) ...[
                InkWell(
                  onTap: () => onEdit(lane.intake.id),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: Row(
                      children: [
                        SizedBox(
                          width: hour,
                          child: Text(
                            hhmm(lane.intake.minutes),
                            maxLines: 1,
                            softWrap: false,
                            style: theme.textTheme.labelMedium,
                          ),
                        ),
                        Expanded(child: _Strip(lane)),
                      ],
                    ),
                  ),
                ),
                if (lane.changes)
                  Padding(
                    padding: EdgeInsets.only(left: hour, top: 2),
                    child: Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        for (final r in lane.runs.skip(1))
                          if (r.line case final l?)
                            _Chip(
                              l10n.planChangeOn(
                                day(r.from),
                                doseLabel(l10n, l.line.dose, l.drug),
                              ),
                            ),
                      ],
                    ),
                  ),
              ],
            ],
          ),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    final change = changeColors(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: change.background,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelSmall
            ?.copyWith(color: change.foreground),
      ),
    );
  }
}

/// One lane over 30 days: a plain bar for a steady dose, ticks for a drug not
/// taken every day, a staircase when the dose changes (tapering plan).
class _Strip extends StatelessWidget {
  const _Strip(this.lane);
  final PlanLane lane;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final dose = doseLabel(l10n, lane.first.line.dose, lane.first.drug);
    if (lane.changes) {
      final doses = lane.doses;
      return SizedBox(
        height: 46,
        child: CustomPaint(
          painter: _StairPainter(
            lane: lane,
            levels: {for (final d in doses) d: doseLevel(d, doses)},
            line: scheme.onSurfaceVariant,
            fill: scheme.surfaceContainerLowest,
          ),
          child: LayoutBuilder(
            builder: (context, c) {
              final w = c.maxWidth / lane.days.length;
              return Stack(
                children: [
                  for (final r in lane.runs)
                    if (r.line case final l?)
                      Positioned(
                        left: r.from * w + 3,
                        width: r.length * w - 3,
                        bottom: 2,
                        child: Text(
                          doseLabel(l10n, l.line.dose, l.drug),
                          maxLines: 1,
                          overflow: TextOverflow.clip,
                          style: _doseStyle(theme),
                        ),
                      ),
                ],
              );
            },
          ),
        ),
      );
    }
    final rest = lane.rhythmic
        ? ' · ${rhythmSummary(l10n, Rhythm.of(lane.first.line), today: lane.firstDay)}'
        : ' ${l10n.planEveryDay}';
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 30),
      child: Stack(
        children: [
          Positioned.fill(
            child: lane.rhythmic
                ? Row(
                    children: [
                      for (final d in lane.days)
                        Expanded(
                          child: Container(
                            margin: const EdgeInsets.symmetric(horizontal: 0.5),
                            color: d == null
                                ? scheme.surfaceContainerHighest
                                : scheme.surfaceContainerLowest,
                          ),
                        ),
                    ],
                  )
                : DecoratedBox(
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerLowest,
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Align(
              alignment: Alignment.centerLeft,
              // Dose, unit shapes, rhythm: as in the week view.
              child: Wrap(
                spacing: 6,
                runSpacing: 2,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(dose, style: _doseStyle(theme)),
                  ..._glyphs(lane.first),
                  Text(
                    rest.trim().replaceFirst(RegExp(r'^· '), ''),
                    style: theme.textTheme.labelMedium,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StairPainter extends CustomPainter {
  _StairPainter({
    required this.lane,
    required this.levels,
    required this.line,
    required this.fill,
  });
  final PlanLane lane;
  final Map<String, double> levels;
  final Color line;
  final Color fill;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width / lane.days.length;
    const top = 4.0;
    final usable = size.height - top - 18;
    final fillPaint = Paint()..color = fill;
    final path = Path();
    var open = false;
    for (final r in lane.runs) {
      final x0 = r.from * w;
      final x1 = (r.from + r.length) * w;
      if (r.line case final l?) {
        final y = top + (1 - levels[l.line.dose]!) * usable;
        canvas.drawRect(Rect.fromLTRB(x0, y, x1, size.height), fillPaint);
        if (open) {
          path.lineTo(x0, y);
        } else {
          path.moveTo(x0, y);
          open = true;
        }
        path.lineTo(x1, y);
      } else {
        open = false;
      }
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = line
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
  }

  @override
  bool shouldRepaint(_StairPainter old) =>
      old.lane != lane || old.line != line || old.fill != fill;
}

/// -1 when the dose goes down on day [i], 1 when it goes up, 0 otherwise
/// (also for a day off before or after).
int _trend(PlanLane lane, int i) {
  if (i == 0) return 0;
  final (a, b) = (lane.days[i - 1], lane.days[i]);
  if (a == null || b == null || a.line.dose == b.line.dose) return 0;
  final (va, vb) = (
    quantityOf(a.line.dose)?.value,
    quantityOf(b.line.dose)?.value,
  );
  if (va == null || vb == null) return 1;
  return vb < va ? -1 : 1;
}

/// Drugs without a fixed time, as a card like the intakes: easy to spot.
class _AsNeededCard extends StatelessWidget {
  const _AsNeededCard(this.drugs);
  final List<Drug> drugs;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Card(
      key: const Key('planAsNeeded'),
      margin: const EdgeInsets.only(bottom: 8),
      color: scheme.surfaceContainerHigh,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Symbols.front_hand_rounded,
                  size: 20,
                  color: scheme.onSurfaceVariant,
                ),
                const SizedBox(width: 8),
                Text(
                  l10n.planNoFixedTime,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            for (final (i, d) in drugs.indexed) ...[
              if (i > 0) const Divider(height: 1),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    WholeWordText(drugLabel(d), style: _nameStyle(theme)),
                    Text(
                      [
                        l10n.planAsNeededLong,
                        if (d.instruction case final t?
                            when t.trim().isNotEmpty)
                          t.trim(),
                      ].join(' · '),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
