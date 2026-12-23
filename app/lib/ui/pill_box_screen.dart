import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import '../data/providers.dart';
import '../domain/breakdown.dart';
import '../domain/pill_box.dart';
import '../domain/pill_contents.dart';
import '../l10n/app_localizations.dart';
import 'format.dart';
import 'large_text.dart';
import 'screen_title.dart';
import 'stripe_banner.dart';
import 'theme.dart';
import 'treatment_overview.dart' show changeColors;
import 'unit_glyphs.dart';
import 'whole_word_text.dart';

String _slotShort(AppLocalizations l10n, PillSlot s) => switch (s) {
  PillSlot.morning => l10n.pillSlotMorningShort,
  PillSlot.noon => l10n.pillSlotNoon,
  PillSlot.evening => l10n.pillSlotEvening,
  PillSlot.night => l10n.pillSlotNightShort,
};

String _slotLong(AppLocalizations l10n, PillSlot s) => switch (s) {
  PillSlot.morning => l10n.pillSlotMorning,
  PillSlot.noon => l10n.pillSlotNoon,
  PillSlot.evening => l10n.pillSlotEvening,
  PillSlot.night => l10n.pillSlotNight,
};

String _formatLabel(AppLocalizations l10n, PillBoxSettings s) =>
    l10n.pillFormatValue(
      s.format == PillFormat.fourSlots
          ? l10n.pillFormatFour
          : l10n.pillFormatTwo,
    );

String _weekLabel(AppLocalizations l10n, DateTime monday) {
  return l10n.pillWeek(_weekStart(monday), dayMonth(_dayOf(monday, 6)));
}

/// "21", or "28/12" when the week ends in another month.
String _weekStart(DateTime monday) => _dayOf(monday, 6).month == monday.month
    ? DateFormat('d', 'fr').format(monday)
    : dayMonth(monday);

/// "dim. 13/12".
String _weekday(DateTime d) => DateFormat('EEE dd/MM', 'fr').format(d);

String _capitalized(String s) =>
    s.isEmpty ? s : '${s[0].toUpperCase()}${s.substring(1)}';

/// « Mar. 22 · Matin ».
String _cellName(AppLocalizations l10n, DateTime monday, PillCell cell) =>
    '${_capitalized(DateFormat('EEE d', 'fr').format(_dayOf(monday, cell.day)))}'
    ' · ${_slotLong(l10n, cell.slot)}';

DateTime _dayOf(DateTime monday, int day) =>
    DateTime(monday.year, monday.month, monday.day + day);

/// « Pilulier » tab of Traitement: prepare the week, the pill box in use,
/// the end-of-pill-box reminder and the format.
class PillBoxTab extends ConsumerWidget {
  const PillBoxTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final settings = ref.watch(pillBoxProvider).value;
    final intakes = ref.watch(intakesProvider).value;
    if (settings == null || intakes == null) {
      return const Center(child: CircularProgressIndicator());
    }
    final now = ref.watch(clockProvider)();
    final target = weekToPrepare(now, settings.prepared);
    final format = settings.format ?? PillFormat.twoSlots;
    final change = buildPillWeek(
      intakes,
      target,
      format,
      from: firstPillDay(target, now),
    ).firstChange;
    final current = currentPillWeek(now, settings.prepared);
    final db = ref.read(databaseProvider);
    final lastCell = current == null
        ? null
        : buildPillWeek(intakes, current, format).lastCell;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          margin: EdgeInsets.zero,
          color: scheme.primaryContainer,
          child: ListTile(
            key: const Key('pillPrepare'),
            contentPadding: const EdgeInsets.fromLTRB(16, 8, 12, 8),
            leading: Icon(
              Symbols.calendar_view_week_rounded,
              color: scheme.onPrimaryContainer,
            ),
            title: Text(
              l10n.pillPrepareTitle,
              style: theme.textTheme.titleMedium?.copyWith(
                color: scheme.onPrimaryContainer,
              ),
            ),
            subtitle: Text(
              [
                _weekLabel(l10n, target),
                if (change case (final drug, final day))
                  l10n.pillChangesOn(drugLabel(drug), dayMonth(day)),
              ].join(' · '),
            ),
            trailing: const Icon(Symbols.chevron_right_rounded),
            onTap: () => openPillPrepare(context, ref),
          ),
        ),
        const SizedBox(height: 12),
        if (current != null)
          Card(
            margin: EdgeInsets.zero,
            color: scheme.surfaceContainerHigh,
            child: ListTile(
              key: const Key('pillCurrent'),
              title: Text(l10n.pillCurrent),
              subtitle: Text(
                [
                  l10n.pillCurrentWeek(
                    _weekStart(current),
                    dayMonth(_dayOf(current, 6)),
                    _weekday(settings.prepared[current]!),
                  ),
                  if (lastCell != null)
                    l10n.pillLastCell(
                      _weekday(_dayOf(current, lastCell.day)),
                      _slotLong(l10n, lastCell.slot).toLowerCase(),
                    ),
                ].join(' · '),
              ),
            ),
          ),
        if (current != null) const SizedBox(height: 12),
        for (final week in settings.contents.keys)
          if (!week.isBefore(mondayOf(now)))
            _PillToCheck(monday: week, settings: settings, intakes: intakes),
        Card(
          margin: EdgeInsets.zero,
          color: scheme.surfaceContainerHigh,
          child: Column(
            children: [
              SwitchListTile(
                key: const Key('pillReminder'),
                title: Text(l10n.pillReminder),
                subtitle: Text(
                  settings.prepared.isEmpty
                      ? l10n.pillReminderNeedsOne
                      : l10n.pillReminderDetail,
                ),
                value: settings.reminder,
                onChanged: settings.prepared.isEmpty
                    ? null
                    : (on) => db.setPillReminder(on: on),
              ),
              if (settings.reminder)
                EndTile(
                  title: Text(l10n.pillReminderWhen),
                  subtitle: Text(
                    l10n.pillReminderWhenValue(hhmm(settings.reminderMinutes)),
                  ),
                  end: TextButton(
                    key: const Key('pillReminderTime'),
                    onPressed: () async {
                      final picked = await showTimePicker(
                        context: context,
                        initialTime: TimeOfDay(
                          hour: settings.reminderMinutes ~/ 60,
                          minute: settings.reminderMinutes % 60,
                        ),
                      );
                      if (picked == null) return;
                      await db.setPillReminder(
                        on: true,
                        minutes: picked.hour * 60 + picked.minute,
                      );
                    },
                    child: Text(l10n.edit),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Card(
          margin: EdgeInsets.zero,
          color: scheme.surfaceContainerHigh,
          child: EndTile(
            key: const Key('pillFormat'),
            title: Text(
              settings.format == null
                  ? l10n.pillFormatUnset
                  : _formatLabel(l10n, settings),
            ),
            end: TextButton(
              onPressed: () => choosePillFormat(context, ref, settings),
              child: Text(l10n.edit),
            ),
          ),
        ),
      ],
    );
  }
}

/// Says which drugs changed since the week of [monday] was prepared.
class _PillToCheck extends ConsumerWidget {
  const _PillToCheck({
    required this.monday,
    required this.settings,
    required this.intakes,
  });
  final DateTime monday;
  final PillBoxSettings settings;
  final List<IntakeWithDrugs> intakes;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final now = ref.watch(clockProvider)();
    final prepared = settings.contents[monday]!;
    final changes = pillChangesSince(prepared, intakes, monday, now);
    final lines = [
      for (final (names, text) in [
        (changes.changed, l10n.pillToCheckChanged),
        (changes.added, l10n.pillToCheckAdded),
        (changes.stopped, l10n.pillToCheckStopped),
      ])
        if (names.isNotEmpty) text(names.length, names.join(', ')),
    ];
    if (lines.isEmpty) return const SizedBox.shrink();
    return StripeBanner(
      key: ValueKey('pillToCheck${monday.day}'),
      tone: BannerTone.warning,
      icon: Symbols.warning_rounded,
      title: l10n.pillToCheck,
      lines: [if (monday.isAfter(now)) _weekLabel(l10n, monday), ...lines],
      actions: [
        (
          l10n.pillToCheckDone,
          () => ref
              .read(databaseProvider)
              .setPillContents(
                monday,
                pillContentsOf(intakes, monday, prepared.format),
                now,
              ),
        ),
      ],
    );
  }
}

/// Opens the preparation, asking the format first on the first use.
Future<void> openPillPrepare(BuildContext context, WidgetRef ref) async {
  final settings = ref.read(pillBoxProvider).value;
  if (settings == null) return;
  if (settings.format == null &&
      !await choosePillFormat(context, ref, settings)) {
    return;
  }
  if (context.mounted) await context.push('/pillbox/prepare');
}

/// « Format du pilulier »: Matin et Soir or 4 moments, and its direction.
Future<bool> choosePillFormat(
  BuildContext context,
  WidgetRef ref,
  PillBoxSettings settings,
) async {
  final l10n = AppLocalizations.of(context);
  var format = settings.format ?? PillFormat.twoSlots;
  var across = settings.daysAcross;
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) => AlertDialog(
        title: Text(l10n.pillFormatTitle),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.pillFormatQuestion),
              RadioGroup<PillFormat>(
                groupValue: format,
                onChanged: (v) => setState(() => format = v ?? format),
                child: Column(
                  children: [
                    RadioListTile(
                      key: const Key('pillFormatTwo'),
                      value: PillFormat.twoSlots,
                      title: Text(l10n.pillFormatTwo),
                    ),
                    RadioListTile(
                      key: const Key('pillFormatFour'),
                      value: PillFormat.fourSlots,
                      title: Text(l10n.pillFormatFour),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Text(l10n.pillDirectionQuestion),
              RadioGroup<bool>(
                groupValue: across,
                onChanged: (v) => setState(() => across = v ?? across),
                child: Column(
                  children: [
                    RadioListTile(
                      value: true,
                      title: Text(l10n.pillDaysAcross),
                    ),
                    RadioListTile(
                      key: const Key('pillDaysDown'),
                      value: false,
                      title: Text(l10n.pillDaysDown),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            key: const Key('pillFormatOk'),
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.save),
          ),
        ],
      ),
    ),
  );
  if (ok != true) return false;
  await ref.read(databaseProvider).setPillFormat(format, daysAcross: across);
  return true;
}

/// The pill box grid, days across or down; [cell] draws a compartment.
class PillGrid extends StatelessWidget {
  const PillGrid({
    super.key,
    required this.format,
    required this.daysAcross,
    required this.cell,
  });
  final PillFormat format;
  final bool daysAcross;
  final Widget Function(PillCell cell) cell;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final days = l10n.pillDayLetters.split(' ');
    final slots = slotsOf(format);
    Widget header(String t) => Center(
      child: Padding(
        padding: const EdgeInsets.all(2),
        child: Text(
          t,
          maxLines: 1,
          overflow: TextOverflow.fade,
          softWrap: false,
          style: theme.textTheme.labelMedium,
        ),
      ),
    );
    Widget box(PillCell c) => Padding(
      padding: const EdgeInsets.all(2),
      child: AspectRatio(aspectRatio: 1, child: cell(c)),
    );
    final labelWidth = MediaQuery.textScalerOf(context).scale(44);
    if (daysAcross) {
      return Column(
        children: [
          Row(
            children: [
              SizedBox(width: labelWidth),
              for (final d in days) Expanded(child: header(d)),
            ],
          ),
          for (final s in slots)
            Row(
              children: [
                SizedBox(width: labelWidth, child: header(_slotShort(l10n, s))),
                for (var d = 0; d < 7; d++)
                  Expanded(child: box((day: d, slot: s))),
              ],
            ),
        ],
      );
    }
    return Column(
      children: [
        Row(
          children: [
            SizedBox(width: labelWidth),
            for (final s in slots) Expanded(child: header(_slotShort(l10n, s))),
          ],
        ),
        for (var d = 0; d < 7; d++)
          Row(
            children: [
              SizedBox(width: labelWidth, child: header(days[d])),
              for (final s in slots)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(2),
                    child: SizedBox(height: 40, child: cell((day: d, slot: s))),
                  ),
                ),
            ],
          ),
      ],
    );
  }
}

/// Shade of [box] among the boxes of its drug: very different strengths.
double _shadeOf(DrugBox box, List<DrugBox> boxes) => partShades([
  for (final b in boxes) (box: b, units: 1.0),
])[boxes.indexWhere((b) => b.id == box.id)];

Widget _glyphs(
  Drug drug,
  DrugBox box,
  double units,
  double shade, {

  /// In a compartment: above 2 units, one drawing and « ×N » stay readable.
  bool compact = false,
}) {
  if (!UnitGlyphs.drawable(units)) return Text(formatUnits(units));
  final many = compact && units > 2 && units == units.roundToDouble();
  final glyph = UnitGlyphs(
    shape: unitShape(drug.form),
    units: many ? 1 : units,
    shade: shade,
    scored: showsScore(drug.form, box.splittable),
  );
  return FittedBox(
    child: many
        ? Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              glyph,
              Text(
                '×${formatUnits(units)}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          )
        : glyph,
  );
}

/// Units already put in [cell] by the [done] boxes of the drug page.
List<(DrugBox, double)> _placedIn(
  PillWeek week,
  List<DrugBox> done,
  PillCell cell,
) => [
  for (final b in done)
    if (week.unitsOf(b)[cell] case final u?) (b, u),
];

/// Above 2 units already put, the drawings get too small: « ✓ N » instead.
bool _placedDrawn(List<(DrugBox, double)> placed) =>
    placed.fold(0.0, (a, p) => a + p.$2) <= 2 &&
    placed.every((p) => UnitGlyphs.drawable(p.$2));

/// « Préparer mon pilulier »: what to take out, then drug by drug, then the
/// check of each compartment; the week is then marked as prepared.
class PillPrepareScreen extends ConsumerStatefulWidget {
  const PillPrepareScreen({super.key});

  @override
  ConsumerState<PillPrepareScreen> createState() => _PillPrepareScreenState();
}

class _PillPrepareScreenState extends ConsumerState<PillPrepareScreen> {
  /// 0: before starting; 1..n: one page per drug; n + 1: the check.
  int _page = 0;

  /// Boxes done on the current drug page.
  int _boxDone = 0;
  int _checked = 0;
  PillWeek? _week;
  PillContents? _contents;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final settings = ref.watch(pillBoxProvider).value;
    final intakes = ref.watch(intakesProvider).value;
    if (settings == null || intakes == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final now = ref.read(clockProvider)();
    final monday = weekToPrepare(now, settings.prepared);
    final format = settings.format ?? PillFormat.twoSlots;
    final week = _week ??= buildPillWeek(
      intakes,
      monday,
      format,
      from: firstPillDay(monday, now),
    );
    _contents ??= pillContentsOf(intakes, monday, format);
    final drugs = week.drugs;
    final checking = _page > drugs.length;
    final (title, body, button) = _page == 0
        ? (
            l10n.pillPrepareTitleShort,
            _intro(context, week, intakes, now),
            drugs.isEmpty
                ? null
                : (
                    l10n.pillStart(drugs.length),
                    () => setState(() => _page = 1),
                  ),
          )
        : checking
        ? (
            l10n.pillCheckTitle,
            _check(context, week, settings),
            _checked < week.orderedCells.length - 1
                ? (l10n.pillCellChecked, () => setState(() => _checked++))
                : (l10n.pillDone, () => _finish(week)),
          )
        : _drugPage(context, week, settings, drugs);
    return Scaffold(
      appBar: AppBar(
        title: ScreenTitle(title),
        leading: _page == 0
            ? null
            : BackButton(
                onPressed: () => setState(() {
                  if (checking && _checked > 0) {
                    _checked--;
                  } else {
                    _page--;
                    _boxDone = 0;
                  }
                }),
              ),
      ),
      body: body,
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (button case (final label, final onPressed))
                FilledButton(
                  key: const Key('pillNext'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                  ),
                  onPressed: onPressed,
                  child: Text(label, textAlign: TextAlign.center),
                ),
              if (checking && _checked < week.orderedCells.length - 1)
                TextButton(
                  key: const Key('pillAllChecked'),
                  onPressed: () => _finish(week),
                  child: Text(l10n.pillAllChecked),
                ),
              if (_page == 0)
                TextButton(
                  key: const Key('pillAlreadyDone'),
                  onPressed: () => _finish(week),
                  child: Text(l10n.pillAlreadyDone),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _finish(PillWeek week) async {
    final l10n = AppLocalizations.of(context);
    await ref
        .read(databaseProvider)
        .markPillWeekPrepared(
          week.monday,
          ref.read(clockProvider)(),
          _contents!,
        );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.pillPrepared(_weekLabel(l10n, week.monday)))),
    );
    Navigator.of(context).pop();
  }

  Widget _intro(
    BuildContext context,
    PillWeek week,
    List<IntakeWithDrugs> intakes,
    DateTime now,
  ) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final doses = ref.watch(asNeededDosesProvider).value ?? const [];
    Widget tip(IconData icon, String text) => Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: scheme.primary),
          const SizedBox(width: 12),
          Expanded(child: Text(text)),
        ],
      ),
    );
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(_weekLabel(l10n, week.monday), style: theme.textTheme.titleLarge),
        if (firstPillDay(week.monday, now).isAfter(week.monday))
          Text(l10n.pillFromToday, key: const Key('pillFromToday')),
        const SizedBox(height: 12),
        for (final (key, text) in [
          if (week.unsplit.isNotEmpty)
            (
              'pillNoParts',
              l10n.pillNoParts(week.unsplit.map(drugLabel).join(', ')),
            ),
          if (week.wrongParts.isNotEmpty)
            (
              'pillWrongParts',
              l10n.pillWrongParts(week.wrongParts.map(drugLabel).join(', ')),
            ),
        ])
          Card(
            key: Key(key),
            color: scheme.errorContainer,
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Symbols.warning_rounded, color: scheme.onErrorContainer),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      text,
                      style: TextStyle(color: scheme.onErrorContainer),
                    ),
                  ),
                ],
              ),
            ),
          ),
        tip(Symbols.description_rounded, l10n.pillTipCalm),
        tip(Symbols.inventory_2_rounded, l10n.pillTipBlister),
        tip(Symbols.pill_rounded, l10n.pillTipDrawings),
        const SizedBox(height: 8),
        Text(l10n.pillToTakeOut, style: theme.textTheme.titleMedium),
        const SizedBox(height: 4),
        if (week.drugs.isEmpty) Text(l10n.pillNothing),
        for (final (drug, boxes) in week.drugs)
          for (final box in boxes)
            Builder(
              builder: (context) {
                final total = week.totalOf(box);
                final stock = unitsInStock(box, intakes, now, doses: doses);
                return ListTile(
                  key: ValueKey('pillOut${box.id}'),
                  contentPadding: EdgeInsets.zero,
                  title: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 16,
                    children: [
                      WholeWordText(
                        '${drugLabel(drug)} ${nbspUnits(box.strength ?? '')}'
                            .trim(),
                      ),
                      Text(
                        '${formatUnits(total)} '
                        '${unitsWord(l10n, drug.form, total)}',
                        style: theme.textTheme.titleSmall,
                      ),
                    ],
                  ),
                  subtitle: stock != null && stock < total
                      ? Text(
                          l10n.pillStockShort(
                            stock,
                            formatUnits(total - stock),
                          ),
                          style: TextStyle(color: scheme.error),
                        )
                      : null,
                );
              },
            ),
        if (week.outside.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            l10n.pillOutside(week.outside.map(drugLabel).join(', ')),
            style: theme.textTheme.bodySmall,
          ),
        ],
      ],
    );
  }

  (String, Widget, (String, VoidCallback)?) _drugPage(
    BuildContext context,
    PillWeek week,
    PillBoxSettings settings,
    List<(Drug, List<DrugBox>)> drugs,
  ) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final (drug, boxes) = drugs[_page - 1];
    final box = boxes[_boxDone.clamp(0, boxes.length - 1)];
    final units = week.unitsOf(box);
    final shade = _shadeOf(box, boxes);
    final done = boxes.take(_boxDone).toList();
    final perCell = units.values.toSet();
    final lastBox = _boxDone >= boxes.length - 1;
    final lastDrug = _page == drugs.length;
    final drawn = week.orderedCells.every(
      (c) => _placedDrawn(_placedIn(week, done, c)),
    );
    Widget plus(double size) => Text(
      '+',
      style: TextStyle(
        color: scheme.primary,
        fontWeight: FontWeight.w900,
        fontSize: size,
        height: 1,
      ),
    );
    // « 5 mg », or « 1 mg ×2 » when the drawings are replaced by « ✓ N ».
    String placedLabel(DrugBox b) {
      final strength = nbspUnits(b.strength ?? '');
      final counts = week.unitsOf(b).values.toSet();
      return !drawn && counts.length == 1
          ? '$strength\u00a0×${formatUnits(counts.single)}'
          : strength;
    }

    Widget chip(Key key, List<Widget> leading, String text) => Container(
      key: key,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLowest,
        border: Border.all(color: scheme.outlineVariant),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ...leading,
          const SizedBox(width: 6),
          Flexible(child: Text(text, style: theme.textTheme.bodySmall)),
        ],
      ),
    );

    final body = ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          l10n.pillDrugOf(_page, drugs.length),
          style: theme.textTheme.labelLarge,
        ),
        const SizedBox(height: 8),
        for (final (i, b) in boxes.indexed)
          Container(
            key: ValueKey('pillBox${b.id}'),
            margin: const EdgeInsets.only(bottom: 6),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: i == _boxDone
                  ? scheme.primaryContainer
                  : scheme.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                _glyphs(drug, b, 1, _shadeOf(b, boxes)),
                const SizedBox(width: 12),
                Expanded(
                  child: WholeWordText(
                    nbspUnits(b.strength ?? drugLabel(drug)),
                    style: theme.textTheme.titleSmall,
                  ),
                ),
                if (i < _boxDone)
                  Icon(
                    Symbols.check_rounded,
                    color: StatusColors.of(context).taken,
                  ),
                const SizedBox(width: 8),
                Text(
                  '${formatUnits(week.totalOf(b))} '
                  '${unitsWord(l10n, drug.form, week.totalOf(b))}',
                ),
              ],
            ),
          ),
        const SizedBox(height: 12),
        PillGrid(
          format: week.format,
          daysAcross: settings.daysAcross,
          cell: (c) {
            final n = units[c];
            final placed = _placedIn(week, done, c);
            final taken = StatusColors.of(context).taken;
            final name = _cellName(l10n, week.monday, c);
            String read(Iterable<(DrugBox, double)> units) => unitsDetailLabel(
              l10n,
              drug.form,
              [for (final (b, u) in units) (box: b, units: u)],
            );
            final container = Container(
              key: ValueKey('pillCell${c.day}-${c.slot.name}'),
              decoration: BoxDecoration(
                color: n != null
                    ? scheme.primaryContainer
                    : scheme.surfaceContainerLowest,
                border: Border.all(
                  color: n != null ? scheme.primary : scheme.outlineVariant,
                  width: n != null ? 2 : 1,
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              padding: const EdgeInsets.all(3),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (placed.isNotEmpty) ...[
                      // Same split with or without units to add: the top
                      // stays small in every compartment.
                      Expanded(
                        flex: drawn ? 2 : 1,
                        child: FittedBox(
                          key: ValueKey('pillPlaced${c.day}-${c.slot.name}'),
                          fit: BoxFit.scaleDown,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (drawn)
                                for (final (b, u) in placed)
                                  _glyphs(drug, b, u, _shadeOf(b, boxes)),
                              Icon(
                                Symbols.check_rounded,
                                color: taken,
                                weight: 700,
                                size: drawn ? 24 : 16,
                              ),
                              if (!drawn)
                                Text(
                                  formatUnits(
                                    placed.fold(0.0, (a, p) => a + p.$2),
                                  ),
                                  style: TextStyle(
                                    color: taken,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                    height: 1,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                      Expanded(
                        flex: drawn ? 3 : 1,
                        child: n == null
                            ? const SizedBox.shrink()
                            : FittedBox(
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    plus(20),
                                    _glyphs(drug, box, n, shade, compact: true),
                                  ],
                                ),
                              ),
                      ),
                    ] else if (n != null)
                      Flexible(
                        child: _glyphs(drug, box, n, shade, compact: true),
                      ),
                  ],
                ),
              ),
            );
            if (n == null && placed.isEmpty) return container;
            return Semantics(
              container: true,
              excludeSemantics: true,
              label: placed.isEmpty
                  ? l10n.pillCellRead(name, read([(box, n!)]))
                  : n == null
                  ? l10n.pillCellReadPlaced(name, read(placed))
                  : l10n.pillCellReadBoth(name, read(placed), read([(box, n)])),
              child: container,
            );
          },
        ),
        const SizedBox(height: 12),
        Text(
          perCell.length == 1
              ? l10n.pillPerCell(
                  formatUnits(perCell.single),
                  unitsWord(l10n, drug.form, perCell.single),
                  nbspUnits(box.strength ?? ''),
                )
              : l10n.pillPerCellVaries,
          style: theme.textTheme.titleMedium,
        ),
        if (done.isNotEmpty) ...[
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              chip(const Key('pillLegendPlaced'), [
                if (drawn)
                  for (final b in done) _glyphs(drug, b, 1, _shadeOf(b, boxes)),
                Icon(
                  Symbols.check_rounded,
                  color: StatusColors.of(context).taken,
                  weight: 700,
                  size: 18,
                ),
              ], l10n.pillAlreadyIn(done.map(placedLabel).join(', '))),
              chip(const Key('pillLegendAdd'), [
                plus(18),
                _glyphs(drug, box, 1, shade),
              ], l10n.pillToAdd(nbspUnits(box.strength ?? ''))),
            ],
          ),
        ],
      ],
    );
    final strength = nbspUnits(box.strength ?? '');
    final label = !lastBox
        ? l10n.pillBoxDoneNextBox(strength)
        : lastDrug
        ? l10n.pillBoxDoneCheck(strength)
        : l10n.pillBoxDoneNextDrug(strength);
    return (
      drugLabel(drug),
      body,
      (
        label,
        () => setState(() {
          if (!lastBox) {
            _boxDone++;
          } else {
            _page++;
            _boxDone = 0;
            _checked = 0;
          }
        }),
      ),
    );
  }

  Widget _check(BuildContext context, PillWeek week, PillBoxSettings settings) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final changes = changeColors(context);
    final cells = week.orderedCells;
    if (cells.isEmpty) return Center(child: Text(l10n.pillNothing));
    final current = cells[_checked.clamp(0, cells.length - 1)];
    final lines = week.cells[current]!;
    final changed = lines.any((l) => l.changed);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          l10n.pillCellsOf(_checked, cells.length),
          style: theme.textTheme.labelLarge,
        ),
        const SizedBox(height: 8),
        PillGrid(
          format: week.format,
          daysAcross: settings.daysAcross,
          cell: (c) {
            final index = cells.indexOf(c);
            final isCurrent = c == current;
            return Container(
              key: ValueKey('pillCheck${c.day}-${c.slot.name}'),
              decoration: BoxDecoration(
                color: index < 0
                    ? scheme.surfaceContainerLowest
                    : isCurrent
                    ? scheme.primaryContainer
                    : scheme.surfaceContainerHigh,
                border: Border.all(
                  color: isCurrent ? scheme.primary : scheme.outlineVariant,
                  width: isCurrent ? 2 : 1,
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: index >= 0 && index < _checked
                  ? Semantics(
                      container: true,
                      label: l10n.pillCellReadChecked(
                        _cellName(l10n, week.monday, c),
                      ),
                      child: Icon(
                        Symbols.check_rounded,
                        color: StatusColors.of(context).taken,
                      ),
                    )
                  : null,
            );
          },
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: Text(
                _cellName(l10n, week.monday, current),
                style: theme.textTheme.titleMedium,
              ),
            ),
            if (changed)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: changes.background,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  l10n.pillChanges,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: changes.foreground,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        for (final l in lines)
          Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: l.changed
                  ? changes.background
                  : scheme.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                WholeWordText(
                  countDose(l.dose) != null && l.parts.isNotEmpty
                      ? drugLabel(l.drug)
                      : '${drugLabel(l.drug)} ${nbspUnits(l.dose)}',
                  style: theme.textTheme.titleSmall,
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    for (final p in l.parts)
                      _glyphs(
                        l.drug,
                        p.box,
                        p.units,
                        _shadeOf(p.box, [for (final q in l.parts) q.box]),
                      ),
                  ],
                ),
                Text(unitsDetailLabel(l10n, l.drug.form, l.parts)),
                if (l.partsTotal case final total?)
                  Text(
                    l10n.pillLineWrongParts(nbspUnits(total)),
                    style: TextStyle(
                      color: scheme.error,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                if (l.previousDose case final before?)
                  Text(
                    l.stepFrom == null
                        ? l10n.pillInsteadOf(nbspUnits(before))
                        : l10n.pillInsteadOfStep(
                            nbspUnits(before),
                            dayMonth(l.stepFrom!),
                          ),
                    style: TextStyle(color: changes.foreground),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
