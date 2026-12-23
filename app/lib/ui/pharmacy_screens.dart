import 'dart:math';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import '../data/providers.dart';
import '../domain/renewal.dart';
import '../l10n/app_localizations.dart';
import 'box_edit_screens.dart';
import 'box_icons.dart';
import 'format.dart';
import 'pharmacy_visit_ui.dart';
import 'renewals.dart';
import 'screen_title.dart';
import 'theme.dart';

void openNextVisit(BuildContext context) =>
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const NextVisitScreen()));

void openPharmacyCalendar(BuildContext context) => Navigator.of(
  context,
).push(MaterialPageRoute<void>(builder: (_) => const PharmacyCalendarScreen()));

/// "Prograf 5 mg".
String itemLabel(AppLocalizations l10n, Drug drug, DrugBox box) =>
    '${drug.name} ${strengthOf(l10n, drug, box)}';

/// Day after [d].
DateTime _next(DateTime d) => DateTime(d.year, d.month, d.day + 1);

/// « Prochain passage »: what to pick up, quantities to last until the
/// next visit, the effect of each line on the stock end; then « J'ai récupéré
/// ces boîtes » adds them in reserve, notes the visit and the orders.
class NextVisitScreen extends ConsumerStatefulWidget {
  const NextVisitScreen({super.key});

  @override
  ConsumerState<NextVisitScreen> createState() => _NextVisitState();
}

class _NextVisitState extends ConsumerState<NextVisitScreen> {
  final _counts = <int, int>{};
  final _ordered = <int>{};

  /// Visit validated on this screen: its day, and the boxes added.
  DateTime? _validated;
  List<String> _added = const [];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final now = ref.watch(clockProvider)();
    final today = DateTime(now.year, now.month, now.day);
    final visits = watchPharmacyVisits(ref);
    final rules = pharmacyRules(ref);
    final orders = ref.watch(ordersProvider).value ?? const <PharmacyOrder>[];
    final visit = ref.watch(pharmacyVisitProvider).value;
    final next = _validated == null ? visits.firstOrNull : null;
    final intakes = ref.watch(intakesProvider).value ?? const [];
    final doses = ref.watch(asNeededDosesProvider).value ?? const [];
    final cycle = rules == null ? 30 : max(rules.interval, rules.minDelay);

    int prefilled(BoxToRenew r) {
      final perDay = switch (estimateBoxEnd(
        r.box,
        intakes,
        doses: doses,
        today: now,
      )) {
        BoxEnd(:final unitsPerDay) => unitsPerDay,
        _ => 0.0,
      };
      return refillCount(usualSize(ref, r.drug, r.box) ?? 1, perDay, cycle);
    }

    return Scaffold(
      appBar: AppBar(
        title: ScreenTitle(l10n.nextVisitTitle),
        actions: [
          IconButton(
            key: const Key('openPharmacyCalendar'),
            tooltip: l10n.pharmacyCalendarTitle,
            icon: const Icon(Symbols.calendar_month_rounded),
            onPressed: () => openPharmacyCalendar(context),
          ),
        ],
      ),
      bottomNavigationBar: next == null
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: FilledButton(
                  key: const Key('visitDone'),
                  onPressed: () => _validate(next.items, prefilled),
                  child: Text(l10n.visitDone),
                ),
              ),
            ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          if (_validated case final day?) ...[
            _ValidatedBanner(day: day, onChanged: _correctDay),
            for (final text in _added)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(text),
              ),
          ] else if (next != null) ...[
            _AdviceBanner(
              until: firstEndOf(next),
              from: next.on.isAfter(today) ? next.on : null,
              lastVisit: visit?.lastVisit,
              conflict: visitConflict(next) && visit?.lastVisit != null
                  ? l10n.visitConflictBanner(
                      rules?.minDelay ?? 0,
                      dayMonth(visit!.lastVisit!),
                      dayMonth(next.on),
                      dayMonth(firstEndOf(next)),
                    )
                  : null,
            ),
            if (visit != null && visit.lastVisit == null)
              ListTile(
                key: const Key('lastVisitMissing'),
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.lastVisitMissing),
                trailing: const Icon(Symbols.chevron_right_rounded),
                onTap: () => pickLastVisit(context, ref),
              ),
            for (final r in next.items)
              _VisitLine(
                key: ValueKey('visitLine${r.box.id}'),
                item: r,
                count: _counts[r.box.id] ?? prefilled(r),
                ordered: _ordered.contains(r.box.id),
                onCount: (n) => setState(() => _counts[r.box.id] = n),
                onOrdered: (v) => setState(
                  () => v ? _ordered.add(r.box.id) : _ordered.remove(r.box.id),
                ),
              ),
          ] else if (orders.isEmpty)
            Padding(
              padding: const EdgeInsets.all(24),
              child: Text(l10n.nothingToPickUp, textAlign: TextAlign.center),
            ),
          if (orders.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.only(top: 20, bottom: 4),
              child: Text(
                l10n.onOrderSection,
                style: theme.textTheme.titleSmall,
              ),
            ),
            for (final o in orders) OrderLine(order: o),
            if (_validated != null && visit?.lastVisit != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  l10n.ordersKeepVisit(dayMonth(visit!.lastVisit!)),
                  style: theme.textTheme.bodySmall,
                ),
              ),
          ],
        ],
      ),
    );
  }

  Future<void> _validate(
    List<BoxToRenew> items,
    int Function(BoxToRenew) prefilled,
  ) async {
    final l10n = AppLocalizations.of(context);
    final db = ref.read(databaseProvider);
    final now = ref.read(clockProvider)();
    final today = DateTime(now.year, now.month, now.day);
    final added = <String>[];
    await db.transaction(() async {
      for (final r in items) {
        final count = _counts[r.box.id] ?? prefilled(r);
        if (count <= 0) continue;
        final size = usualSize(ref, r.drug, r.box);
        if (_ordered.contains(r.box.id)) {
          await db.addOrder(
            r.box.id,
            count: count,
            size: size,
            orderedOn: today,
          );
          continue;
        }
        if (size == null) continue;
        await db.addBoxes(
          r.box.id,
          count: count,
          size: size,
          openedOn: boxEnded(r.end, now) ? today : null,
        );
        added.add(l10n.boxesAddedLine(itemLabel(l10n, r.drug, r.box), count));
      }
      final visit = await db.pharmacyVisit();
      await db.setPharmacyVisit(visit.copyWith(lastVisit: today, asked: true));
    });
    if (!mounted) return;
    setState(() {
      _validated = today;
      _added = added;
    });
  }

  Future<void> _correctDay(DateTime day) async {
    final db = ref.read(databaseProvider);
    final visit = await db.pharmacyVisit();
    await db.setPharmacyVisit(visit.copyWith(lastVisit: day, asked: true));
    if (mounted) setState(() => _validated = day);
  }
}

/// « Conseillé jusqu'au 25/12 » with the last visit and the prescription.
class _AdviceBanner extends StatelessWidget {
  const _AdviceBanner({
    required this.until,
    this.from,
    this.lastVisit,
    this.conflict,
  });
  final DateTime until;
  final DateTime? from;
  final DateTime? lastVisit;

  /// The minimum delay ends after [until]: replaces the advised days.
  final String? conflict;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final status = StatusColors.of(context);
    return Card(
      key: const Key('adviceBanner'),
      margin: const EdgeInsets.only(bottom: 8),
      color: status.lateContainer,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Icon(Symbols.local_pharmacy_rounded, color: status.late),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    conflict != null
                        ? l10n.pharmacyBeforeCard(dayMonth(until))
                        : from == null
                        ? l10n.advisedUntil(dayMonth(until))
                        : l10n.advisedBetween(dayMonth(from!), dayMonth(until)),
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: status.late,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    conflict ??
                        (lastVisit == null
                            ? l10n.thinkOfPrescription
                            : l10n.lastVisitAndPrescription(
                                dayMonth(lastVisit!),
                              )),
                    style: TextStyle(color: status.late),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One strength to pick up: quantity, what is left, the added boxes in a
/// dotted blue pill, the new stock end, « En commande à la pharmacie ».
class _VisitLine extends ConsumerWidget {
  const _VisitLine({
    super.key,
    required this.item,
    required this.count,
    required this.ordered,
    required this.onCount,
    required this.onOrdered,
  });
  final BoxToRenew item;
  final int count;
  final bool ordered;
  final ValueChanged<int> onCount;
  final ValueChanged<bool> onOrdered;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final box = item.box;
    final size = usualSize(ref, item.drug, box);
    final after = size == null || ordered
        ? null
        : stockEndOf(
            ref,
            box.copyWith(
              reserve: Value(
                reserveText([
                  ...reserveOf(box),
                  for (var i = 0; i < count; i++) size,
                ]),
              ),
            ),
          );
    final opened = box.size != null && box.openedOn != null;
    return Card(
      margin: const EdgeInsets.only(top: 8),
      color: scheme.surfaceContainerHigh,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 10, 8, 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    itemLabel(l10n, item.drug, box),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                IconButton.filledTonal(
                  key: const Key('visitMinus'),
                  tooltip: l10n.decrease,
                  onPressed: count <= 0 ? null : () => onCount(count - 1),
                  icon: const Icon(Symbols.remove_rounded),
                ),
                SizedBox(
                  width: 36,
                  child: Text(
                    '$count',
                    key: const Key('visitCount'),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleLarge,
                  ),
                ),
                IconButton.filledTonal(
                  key: const Key('visitPlus'),
                  tooltip: l10n.increase,
                  onPressed: () => onCount(count + 1),
                  icon: const Icon(Symbols.add_rounded),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 4,
              children: [
                BoxCountIcons(
                  opened: opened,
                  full: reserveOf(box).length,
                  color: scheme.onSurface,
                ),
                if (count > 0) _AddedPill(count: count),
              ],
            ),
            if (after != null)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(text: l10n.stockLead),
                      TextSpan(
                        text: dayMonth(item.end),
                        style: TextStyle(
                          decoration: TextDecoration.lineThrough,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      const TextSpan(text: ' → '),
                      TextSpan(
                        text: dayMonth(after),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ),
            SwitchListTile(
              key: const Key('onOrderSwitch'),
              contentPadding: EdgeInsets.zero,
              dense: true,
              title: Text(l10n.onOrderSwitch),
              value: ordered,
              onChanged: onOrdered,
            ),
          ],
        ),
      ),
    );
  }
}

/// « + ▣▣ 2 boîtes » in a dotted blue pill: what this visit adds.
class _AddedPill extends StatelessWidget {
  const _AddedPill({required this.count});
  final int count;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final blue = Theme.of(context).colorScheme.primary;
    return CustomPaint(
      painter: _DottedBorder(blue),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '+ ',
              style: TextStyle(color: blue, fontWeight: FontWeight.bold),
            ),
            for (var i = 0; i < min(count, 3); i++)
              Padding(
                padding: const EdgeInsets.only(right: 2),
                child: BoxIcon(full: true, color: blue, size: 18),
              ),
            const SizedBox(width: 4),
            Text(
              l10n.boxCountLabel(count),
              style: TextStyle(color: blue, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}

class _DottedBorder extends CustomPainter {
  _DottedBorder(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Offset.zero & size,
          Radius.circular(size.height / 2),
        ),
      );
    for (final metric in path.computeMetrics()) {
      for (var d = 0.0; d < metric.length; d += 6) {
        canvas.drawPath(metric.extractPath(d, d + 3), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DottedBorder old) => old.color != color;
}

/// « Passage du 22/12 validé »: a tap corrects the day.
class _ValidatedBanner extends ConsumerWidget {
  const _ValidatedBanner({required this.day, required this.onChanged});
  final DateTime day;
  final ValueChanged<DateTime> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final status = StatusColors.of(context);
    Future<void> correct() async {
      final today = ref.read(clockProvider)();
      final picked = await showModalBottomSheet<DateTime>(
        context: context,
        showDragHandle: true,
        builder: (context) => SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                key: const Key('visitDayToday'),
                title: Text(l10n.today),
                onTap: () => Navigator.pop(context, day),
              ),
              ListTile(
                key: const Key('visitDayYesterday'),
                title: Text(l10n.yesterday),
                onTap: () => Navigator.pop(
                  context,
                  DateTime(day.year, day.month, day.day - 1),
                ),
              ),
              ListTile(
                key: const Key('visitDayOther'),
                title: Text(l10n.otherDate),
                trailing: const Icon(Symbols.calendar_month_rounded),
                onTap: () async {
                  final d = await showDatePicker(
                    context: context,
                    initialDate: day,
                    firstDate: DateTime(today.year - 1),
                    lastDate: day,
                  );
                  if (d != null && context.mounted) Navigator.pop(context, d);
                },
              ),
            ],
          ),
        ),
      );
      if (picked != null) onChanged(picked);
    }

    return Card(
      key: const Key('visitValidated'),
      margin: const EdgeInsets.only(bottom: 8),
      color: status.taken.withValues(alpha: 0.12),
      child: ListTile(
        leading: Icon(Symbols.check_circle_rounded, color: status.taken),
        title: Text(
          l10n.visitValidated(dayMonth(day)),
          style: theme.textTheme.titleMedium?.copyWith(
            color: status.taken,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(l10n.visitValidatedHint),
        trailing: const Icon(Symbols.edit_rounded),
        onTap: correct,
      ),
    );
  }
}

/// An order waiting at the pharmacy, with « Commande récupérée ».
class OrderLine extends ConsumerWidget {
  const OrderLine({super.key, required this.order});
  final PharmacyOrder order;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final drug = (ref.watch(drugsProvider).value ?? const <Drug>[])
        .where((d) => d.id == order.drugId)
        .firstOrNull;
    final box = (ref.watch(boxesProvider).value ?? const <DrugBox>[])
        .where((b) => b.id == order.boxId)
        .firstOrNull;
    if (drug == null || box == null) return const SizedBox.shrink();
    final end = stockEndOf(ref, box);
    return Card(
      key: ValueKey('order${order.id}'),
      margin: const EdgeInsets.only(top: 6),
      color: scheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 10, 8, 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    itemLabel(l10n, drug, box),
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                BoxIcon(full: true, color: scheme.onSecondaryContainer),
                Text(' ×${order.count}'),
              ],
            ),
            if (end != null) Text(l10n.currentStockUntil(dayMonth(end))),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                key: ValueKey('pickUp${order.id}'),
                icon: const Icon(Symbols.check_rounded),
                label: Text(l10n.orderPickedUp),
                onPressed: () => pickUpOrder(context, ref, order, box),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// « Commande récupérée »: the boxes go in reserve, with « Annuler ».
Future<void> pickUpOrder(
  BuildContext context,
  WidgetRef ref,
  PharmacyOrder order,
  DrugBox box,
) async {
  final l10n = AppLocalizations.of(context);
  final db = ref.read(databaseProvider);
  await db.pickUpOrder(order.id);
  if (!context.mounted) return;
  undoSnack(context, ref, l10n.orderAddedSnack, () async {
    await db.restoreBox(box);
    await db.into(db.pharmacyOrders).insert(order);
  });
}

enum DayMark { tooEarly, advised, lastStockDay, missing }

/// Marks of the pharmacy calendar (3A + 3C): too early (minimum delay since
/// the last visit), advised days of the next visit, last day of stock of a
/// drug, at least one drug missing.
({
  DateTime? earliest,
  DateTime? advisedFrom,
  DateTime? firstEnd,
  Map<DateTime, List<BoxToRenew>> ends,
  List<BoxToRenew> items,
})
calendarMarks(List<PharmacyVisit> visits, DateTime? lastVisit, int minDelay) {
  final all = [for (final v in visits) ...v.items];
  final ends = <DateTime, List<BoxToRenew>>{};
  for (final r in all) {
    ends.putIfAbsent(r.end, () => []).add(r);
  }
  final first = visits.firstOrNull;
  return (
    earliest: lastVisit == null
        ? null
        : DateTime(lastVisit.year, lastVisit.month, lastVisit.day + minDelay),
    advisedFrom: first?.on,
    firstEnd: first == null || first.items.isEmpty ? null : firstEndOf(first),
    ends: ends,
    items: first?.items ?? const [],
  );
}

/// « Pharmacie »: the month with the advised days, and an explanation of the
/// day tapped.
class PharmacyCalendarScreen extends ConsumerStatefulWidget {
  const PharmacyCalendarScreen({super.key});

  @override
  ConsumerState<PharmacyCalendarScreen> createState() => _CalendarState();
}

class _CalendarState extends ConsumerState<PharmacyCalendarScreen> {
  DateTime? _month;
  DateTime? _selected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final now = ref.watch(clockProvider)();
    final today = DateTime(now.year, now.month, now.day);
    final month = _month ?? DateTime(today.year, today.month);
    final visits = watchPharmacyVisits(ref);
    final visit = ref.watch(pharmacyVisitProvider).value;
    final rules = pharmacyRules(ref);
    final marks = calendarMarks(visits, visit?.lastVisit, rules?.minDelay ?? 0);

    Set<DayMark> marksOf(DateTime d) => {
      if (marks.earliest case final e?
          when visit?.lastVisit != null &&
              !d.isBefore(visit!.lastVisit!) &&
              d.isBefore(e))
        DayMark.tooEarly,
      if (marks.advisedFrom case final f?
          when !d.isBefore(f) &&
              marks.firstEnd != null &&
              !d.isAfter(marks.firstEnd!))
        DayMark.advised,
      if (d == marks.firstEnd) DayMark.lastStockDay,
      if (marks.firstEnd case final e? when d.isAfter(e)) DayMark.missing,
    };

    final selected = _selected;
    return Scaffold(
      appBar: AppBar(title: ScreenTitle(l10n.pharmacyCalendarTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          Row(
            children: [
              IconButton(
                key: const Key('previousMonth'),
                tooltip: l10n.previousMonth,
                icon: const Icon(Symbols.chevron_left_rounded),
                onPressed: () => setState(
                  () => _month = DateTime(month.year, month.month - 1),
                ),
              ),
              Expanded(
                child: Text(
                  monthYear(month),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleMedium,
                ),
              ),
              IconButton(
                key: const Key('nextMonth'),
                tooltip: l10n.nextMonth,
                icon: const Icon(Symbols.chevron_right_rounded),
                onPressed: () => setState(
                  () => _month = DateTime(month.year, month.month + 1),
                ),
              ),
            ],
          ),
          if (visits.firstOrNull case final v?
              when visitConflict(v) && visit?.lastVisit != null)
            Card(
              key: const Key('visitConflict'),
              margin: const EdgeInsets.only(bottom: 8),
              color: StatusColors.of(context).lateContainer,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Text(
                  l10n.visitConflictBanner(
                    rules?.minDelay ?? 0,
                    dayMonth(visit!.lastVisit!),
                    dayMonth(v.on),
                    dayMonth(firstEndOf(v)),
                  ),
                  style: TextStyle(color: StatusColors.of(context).late),
                ),
              ),
            ),
          _MonthGrid(
            month: month,
            today: today,
            selected: selected,
            marksOf: marksOf,
            onTap: (d) => setState(() => _selected = d),
          ),
          const SizedBox(height: 12),
          _Legend(minDelay: rules?.minDelay ?? 0),
          if (selected != null)
            _DayExplanation(
              day: selected,
              marks: marksOf(selected),
              ends: marks.ends[selected] ?? const [],
              items: marks.items,
              lastVisit: visit?.lastVisit,
              minDelay: rules?.minDelay ?? 0,
              firstEnd: marks.firstEnd,
            ),
        ],
      ),
    );
  }
}

class _MonthGrid extends StatelessWidget {
  const _MonthGrid({
    required this.month,
    required this.today,
    required this.selected,
    required this.marksOf,
    required this.onTap,
  });
  final DateTime month;
  final DateTime today;
  final DateTime? selected;
  final Set<DayMark> Function(DateTime) marksOf;
  final ValueChanged<DateTime> onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final status = StatusColors.of(context);
    final first = DateTime(month.year, month.month);
    final days = DateTime(month.year, month.month + 1, 0).day;
    final lead = first.weekday - 1;
    final names = [
      for (var i = 0; i < 7; i++)
        DateFormat(
          'EEEEE',
          'fr',
        ).format(DateTime(2024, 1, 1 + i)).toUpperCase(),
    ];
    final cells = <Widget>[
      for (final n in names)
        Center(
          child: ExcludeSemantics(
            child: Text(
              n,
              style: theme.textTheme.labelMedium?.copyWith(
                color: scheme.onSurfaceVariant,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      for (var i = 0; i < lead; i++) const SizedBox.shrink(),
      for (var d = 1; d <= days; d++)
        _DayCell(
          day: DateTime(month.year, month.month, d),
          marks: marksOf(DateTime(month.year, month.month, d)),
          isToday: DateTime(month.year, month.month, d) == today,
          isSelected: DateTime(month.year, month.month, d) == selected,
          onTap: onTap,
          scheme: scheme,
          status: status,
        ),
    ];
    return GridView.count(
      crossAxisCount: 7,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 4,
      crossAxisSpacing: 4,
      children: cells,
    );
  }
}

String markLabel(AppLocalizations l10n, DayMark m, int minDelay) => switch (m) {
  DayMark.tooEarly => l10n.markTooEarly(minDelay),
  DayMark.advised => l10n.markAdvised,
  DayMark.lastStockDay => l10n.markLastStockDay,
  DayMark.missing => l10n.markMissing,
};

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.marks,
    required this.isToday,
    required this.isSelected,
    required this.onTap,
    required this.scheme,
    required this.status,
  });
  final DateTime day;
  final Set<DayMark> marks;
  final bool isToday;
  final bool isSelected;
  final ValueChanged<DateTime> onTap;
  final ColorScheme scheme;
  final StatusColors status;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final background = marks.contains(DayMark.missing)
        ? scheme.errorContainer
        : marks.contains(DayMark.advised)
        ? status.taken.withValues(alpha: 0.18)
        : null;
    return Semantics(
      button: true,
      selected: isSelected,
      label: [
        longDate(day),
        if (isToday) l10n.today,
        for (final m in marks)
          m == DayMark.tooEarly
              ? l10n.markTooEarlyShort
              : markLabel(l10n, m, 0),
      ].join(', '),
      child: ExcludeSemantics(
        child: InkWell(
          key: ValueKey('day-${day.year}-${day.month}-${day.day}'),
          borderRadius: BorderRadius.circular(10),
          onTap: () => onTap(day),
          child: CustomPaint(
            painter: marks.contains(DayMark.tooEarly)
                ? _Hatch(scheme.outlineVariant)
                : null,
            child: Container(
              decoration: BoxDecoration(
                color: background,
                borderRadius: BorderRadius.circular(10),
                border: isSelected
                    ? Border.all(color: scheme.onSurface, width: 2)
                    : isToday
                    ? Border.all(color: scheme.primary, width: 2)
                    : null,
              ),
              alignment: Alignment.center,
              child: Container(
                width: 30,
                height: 30,
                alignment: Alignment.center,
                decoration: marks.contains(DayMark.lastStockDay)
                    ? BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: status.late, width: 2),
                      )
                    : null,
                child: Text(
                  '${day.day}',
                  style: TextStyle(
                    color: marks.contains(DayMark.missing)
                        ? scheme.onErrorContainer
                        : scheme.onSurface,
                    fontWeight: isToday ? FontWeight.bold : null,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Diagonal hatching: too early.
class _Hatch extends CustomPainter {
  _Hatch(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5;
    canvas.save();
    canvas.clipRRect(
      RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(10)),
    );
    for (var x = -size.height; x < size.width; x += 7) {
      canvas.drawLine(
        Offset(x, size.height),
        Offset(x + size.height, 0),
        paint,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Hatch old) => old.color != color;
}

class _Legend extends StatelessWidget {
  const _Legend({required this.minDelay});
  final int minDelay;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final status = StatusColors.of(context);
    Widget item(Widget swatch, String text) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        swatch,
        const SizedBox(width: 6),
        Flexible(child: Text(text)),
      ],
    );
    Widget square(Color? color, {CustomPainter? painter, Border? border}) =>
        CustomPaint(
          painter: painter,
          child: Container(
            width: 18,
            height: 18,
            decoration: BoxDecoration(
              color: color,
              border: border,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        );
    return Wrap(
      spacing: 16,
      runSpacing: 6,
      children: [
        if (minDelay > 0)
          item(
            square(null, painter: _Hatch(scheme.outlineVariant)),
            l10n.markTooEarly(minDelay),
          ),
        item(square(status.taken.withValues(alpha: 0.18)), l10n.markAdvised),
        item(
          Container(
            width: 18,
            height: 18,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: status.late, width: 2),
            ),
          ),
          l10n.markLastStockDay,
        ),
        item(square(scheme.errorContainer), l10n.markMissing),
      ],
    );
  }
}

/// Explanation of the day tapped, and « Préparer mon passage ».
class _DayExplanation extends StatelessWidget {
  const _DayExplanation({
    required this.day,
    required this.marks,
    required this.ends,
    required this.items,
    required this.lastVisit,
    required this.minDelay,
    required this.firstEnd,
  });
  final DateTime day;
  final Set<DayMark> marks;
  final List<BoxToRenew> ends;
  final List<BoxToRenew> items;
  final DateTime? lastVisit;
  final int minDelay;
  final DateTime? firstEnd;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    String names(List<BoxToRenew> list) =>
        list.map((r) => itemLabel(l10n, r.drug, r.box)).join(', ');
    final title = [
      longDayMonth(day),
      if (marks.isEmpty) l10n.markNothing,
      for (final m in marks)
        m == DayMark.tooEarly
            ? l10n.markTooEarlyShort
            : markLabel(l10n, m, minDelay),
    ].join(' · ');
    final lines = [
      if (marks.contains(DayMark.tooEarly) && lastVisit != null)
        l10n.explainTooEarly(minDelay, dayMonth(lastVisit!)),
      if (marks.contains(DayMark.advised) && items.isNotEmpty)
        l10n.explainAdvised(names(items)),
      if (ends.isNotEmpty)
        day == firstEnd
            ? l10n.explainLastStockDay(names(ends), dayMonth(_next(day)))
            : l10n.explainStockEnd(names(ends)),
      if (marks.contains(DayMark.missing) && firstEnd != null)
        l10n.explainMissing(dayMonth(firstEnd!)),
    ];
    return Card(
      key: const Key('dayExplanation'),
      margin: const EdgeInsets.only(top: 16),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: theme.textTheme.titleMedium),
            for (final l in lines)
              Padding(padding: const EdgeInsets.only(top: 4), child: Text(l)),
            const SizedBox(height: 8),
            FilledButton.tonalIcon(
              key: const Key('prepareVisit'),
              icon: const Icon(Symbols.local_pharmacy_rounded),
              label: Text(l10n.prepareVisit),
              onPressed: () => openNextVisit(context),
            ),
          ],
        ),
      ),
    );
  }
}

/// "Vendredi 25/12".
String longDayMonth(DateTime d) {
  final s = DateFormat('EEEE dd/MM', 'fr').format(d);
  return s[0].toUpperCase() + s.substring(1);
}
