import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import '../data/providers.dart';
import '../domain/history_days.dart';
import '../domain/home_time.dart';
import '../domain/lateness.dart';
import '../domain/rhythm.dart';
import '../l10n/app_localizations.dart';
import 'format.dart';
import 'intake_actions.dart';
import 'screen_title.dart';
import 'theme.dart';
import 'zone_names.dart';

/// Past intakes by month and the notable ones in a list (historique.html,
/// option C): « quel jour j'ai eu un souci ? ».
class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final intakes = ref.watch(intakesProvider);
    final history = ref.watch(allHistoryProvider);
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: ScreenTitle(l10n.historyTitle),
          bottom: TabBar(
            tabs: [
              Tab(text: l10n.historyCalendar),
              Tab(text: l10n.historyEvents),
            ],
          ),
        ),
        body: asyncView(
          context,
          intakes,
          (intakes) => asyncView(context, history, (history) {
            final days = _HistoryDays.compute(ref, intakes, history);
            return TabBarView(children: [_CalendarTab(days), _EventsTab(days)]);
          }),
        ),
      ),
    );
  }
}

/// Past intakes of every day from the start of the follow-up to today.
class _HistoryDays {
  _HistoryDays(this.start, this.today, this.byDay, this.asNeeded, this.names);

  static _HistoryDays compute(
    WidgetRef ref,
    List<IntakeWithDrugs> intakes,
    List<HistoryEntry> history,
  ) {
    final now = ref.watch(clockProvider)();
    final delays = ref.watch(lateDelaysProvider).value ?? defaultLateDelays;
    final today = DateTime(now.year, now.month, now.day);
    final start = historyStart(intakes, history, now);
    final byDay = <DateTime, List<PastIntake>>{};
    for (final day in daysFrom(start, today)) {
      byDay[day] = pastIntakesOf(intakes, history, day, now, delays);
    }
    final asNeeded = <DateTime, List<AsNeededDose>>{};
    for (final a
        in ref.watch(asNeededDosesProvider).value ?? const <AsNeededDose>[]) {
      final day = DateTime(a.takenAt.year, a.takenAt.month, a.takenAt.day);
      (asNeeded[day] ??= []).add(a);
    }
    final names = {
      for (final d in ref.watch(drugsProvider).value ?? const <Drug>[])
        d.id: drugLabel(d),
    };
    return _HistoryDays(start, today, byDay, asNeeded, names);
  }

  final DateTime start;
  final DateTime today;
  final Map<DateTime, List<PastIntake>> byDay;
  final Map<DateTime, List<AsNeededDose>> asNeeded;
  final Map<int, String> names;

  DayMood mood(DateTime day) => dayMood(byDay[day] ?? const []);
}

/// Background, text colour and icon of a day mood, from the colour charter:
/// green taken, orange late, red missed.
({Color background, Color foreground, IconData? icon}) _moodLook(
  BuildContext context,
  DayMood mood,
) {
  final scheme = Theme.of(context).colorScheme;
  final status = StatusColors.of(context);
  return switch (mood) {
    // Charter: taken is a discreet green, icon and text, no background.
    DayMood.ok => (
      background: Colors.transparent,
      foreground: status.taken,
      icon: Symbols.check_rounded,
    ),
    DayMood.late => (
      background: status.lateContainer,
      foreground: status.late,
      icon: Symbols.priority_high_rounded,
    ),
    DayMood.missed => (
      background: scheme.errorContainer,
      foreground: scheme.onErrorContainer,
      icon: Symbols.close_rounded,
    ),
    DayMood.none => (
      background: Colors.transparent,
      foreground: scheme.outline,
      icon: null,
    ),
  };
}

String _outcomeText(AppLocalizations l10n, PastIntake p) => switch (p.outcome) {
  Outcome.onTime => switch (p.takenAt) {
    final t? => l10n.takenAtState(timeOf(t)),
    null => l10n.stateTaken,
  },
  Outcome.late => l10n.historyTakenLate(
    timeOf(p.takenAt!),
    delayLabel(p.lateMinutes),
  ),
  Outcome.postponed => l10n.statePostponed,
  Outcome.partial => l10n.statePartial,
  Outcome.notTaken => l10n.stateNotTaken,
  Outcome.unvalidated => l10n.notValidated,
};

class _CalendarTab extends StatefulWidget {
  const _CalendarTab(this.days);
  final _HistoryDays days;

  @override
  State<_CalendarTab> createState() => _CalendarTabState();
}

class _CalendarTabState extends State<_CalendarTab> {
  late DateTime _month = DateTime(
    widget.days.today.year,
    widget.days.today.month,
  );
  DateTime? _selected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final days = widget.days;
    final first = DateTime(days.start.year, days.start.month);
    final last = DateTime(days.today.year, days.today.month);
    final inMonth = DateTime(_month.year, _month.month + 1, 0).day;
    final lead = DateTime(_month.year, _month.month, 1).weekday - 1;
    final past = [
      for (var d = 1; d <= inMonth; d++)
        if (days.byDay[DateTime(_month.year, _month.month, d)] case final p?
            when p.isNotEmpty)
          dayMood(p),
    ];
    final ok = past.where((m) => m == DayMood.ok).length;
    final missed = past.where((m) => m == DayMood.missed).length;
    final late = past.where((m) => m == DayMood.late).length;
    final weekdays = [
      for (var i = 0; i < 7; i++)
        DateFormat('EEEEE', 'fr').format(DateTime(2026, 12, 7 + i)),
    ];
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            IconButton(
              tooltip: l10n.historyPreviousMonth,
              icon: const Icon(Symbols.chevron_left_rounded),
              onPressed: _month.isAfter(first)
                  ? () => setState(
                      () => _month = DateTime(_month.year, _month.month - 1),
                    )
                  : null,
            ),
            Expanded(
              child: Text(
                monthYear(_month),
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium,
              ),
            ),
            IconButton(
              tooltip: l10n.historyNextMonth,
              icon: const Icon(Symbols.chevron_right_rounded),
              onPressed: _month.isBefore(last)
                  ? () => setState(
                      () => _month = DateTime(_month.year, _month.month + 1),
                    )
                  : null,
            ),
          ],
        ),
        Row(
          children: [
            for (final w in weekdays)
              Expanded(
                child: Text(
                  w.toUpperCase(),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.labelSmall,
                ),
              ),
          ],
        ),
        const SizedBox(height: 4),
        GridView.count(
          crossAxisCount: 7,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 4,
          crossAxisSpacing: 4,
          childAspectRatio: 0.9,
          children: [
            for (var i = 0; i < lead; i++) const SizedBox.shrink(),
            for (var d = 1; d <= inMonth; d++)
              _DayCell(
                day: DateTime(_month.year, _month.month, d),
                mood: days.mood(DateTime(_month.year, _month.month, d)),
                today: DateTime(_month.year, _month.month, d) == days.today,
                selected: DateTime(_month.year, _month.month, d) == _selected,
                onTap:
                    days.byDay.containsKey(
                      DateTime(_month.year, _month.month, d),
                    )
                    ? () => setState(
                        () =>
                            _selected = DateTime(_month.year, _month.month, d),
                      )
                    : null,
              ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 12,
          runSpacing: 4,
          children: [
            for (final (m, text) in [
              (DayMood.ok, l10n.historyLegendOk),
              (DayMood.late, l10n.historyLegendLate),
              (DayMood.missed, l10n.historyLegendMissed),
            ])
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    _moodLook(context, m).icon,
                    size: 16,
                    color: _moodLook(context, m).foreground,
                  ),
                  const SizedBox(width: 4),
                  Text(text, style: theme.textTheme.bodySmall),
                ],
              ),
          ],
        ),
        if (past.isNotEmpty)
          Card(
            margin: const EdgeInsets.only(top: 12),
            color: theme.colorScheme.secondaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                [
                  l10n.historyMonthSummary(ok, past.length),
                  if (missed > 0) l10n.historyMissedCount(missed),
                  if (late > 0) l10n.historyLateCount(late),
                ].join(' · '),
                style: TextStyle(color: theme.colorScheme.onSecondaryContainer),
              ),
            ),
          ),
        if (_selected case final day?) ...[
          const SizedBox(height: 12),
          _DayDetail(day: day, days: days),
        ],
      ],
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.mood,
    required this.today,
    required this.selected,
    this.onTap,
  });
  final DateTime day;
  final DayMood mood;
  final bool today;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final look = _moodLook(context, mood);
    return Material(
      key: ValueKey('historyDay${day.day}'),
      color: look.background,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: selected
            ? BorderSide(color: scheme.primary, width: 2.5)
            : today
            ? BorderSide(color: scheme.onSurface, width: 1.5)
            : BorderSide.none,
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '${day.day}',
              style: TextStyle(
                color: onTap == null ? scheme.outlineVariant : look.foreground,
                fontWeight: mood == DayMood.none
                    ? FontWeight.normal
                    : FontWeight.bold,
              ),
            ),
            if (look.icon case final i?)
              Icon(i, size: 14, color: look.foreground),
          ],
        ),
      ),
    );
  }
}

class _DayDetail extends StatelessWidget {
  const _DayDetail({required this.day, required this.days});
  final DateTime day;
  final _HistoryDays days;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final past = days.byDay[day] ?? const [];
    final asNeeded = days.asNeeded[day] ?? const [];
    return Card(
      margin: EdgeInsets.zero,
      color: theme.colorScheme.surfaceContainerLowest,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(longDate(day), style: theme.textTheme.titleMedium),
            const SizedBox(height: 4),
            if (past.isEmpty && asNeeded.isEmpty) Text(l10n.historyNothingDue),
            for (final p in past) _PastRow(p, names: days.names),
            for (final a in asNeeded) _AsNeededRow(a, days.names[a.drugId]),
          ],
        ),
      ),
    );
  }
}

class _PastRow extends ConsumerWidget {
  const _PastRow(this.p, {this.withDate = false, this.names = const {}});
  final PastIntake p;
  final bool withDate;
  final Map<int, String> names;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final look = _moodLook(context, moodOf(p.outcome));
    final home = ref.watch(homeTimeProvider).value ?? HomeTime.phone;
    final when = withDate
        ? '${DateFormat('EEE dd/MM', 'fr').format(p.scheduled)} · ${p.label}'
        : '${zonedTime(l10n, p.scheduled, home)} · ${p.label}';
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
        radius: 16,
        backgroundColor: look.background,
        child: Icon(look.icon, size: 18, color: look.foreground),
      ),
      title: Text(when, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            [
              _outcomeText(l10n, p),
              if (p.note case final n?) '« $n »',
            ].join(' · '),
          ),
          for (final d in p.drugs)
            Text(
              l10n.historyDrugStatus(
                d.name ?? names[d.drugId] ?? '',
                d.dose,
                switch (d.status) {
                  IntakeStatus.taken => l10n.historyDrugTaken,
                  IntakeStatus.notTaken => l10n.historyDrugNotTaken,
                  _ => l10n.historyDrugNotMarked,
                },
              ),
            ),
        ],
      ),
      titleTextStyle: theme.textTheme.bodyLarge,
    );
  }
}

class _AsNeededRow extends StatelessWidget {
  const _AsNeededRow(this.a, this.name, {this.withDate = false});
  final AsNeededDose a;
  final String? name;
  final bool withDate;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
        radius: 16,
        backgroundColor: scheme.secondaryContainer,
        child: Icon(
          Symbols.medication_rounded,
          size: 18,
          color: scheme.onSecondaryContainer,
        ),
      ),
      title: Text(
        withDate
            ? '${DateFormat('EEE dd/MM', 'fr').format(a.takenAt)} · ${name ?? ''}'
            : name ?? '',
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      subtitle: Text(
        [
          l10n.historyAsNeeded(nbspUnits(a.dose), timeOf(a.takenAt)),
          if (a.note case final n? when n.isNotEmpty) '« $n »',
        ].join(' · '),
      ),
    );
  }
}

class _EventsTab extends StatefulWidget {
  const _EventsTab(this.days);
  final _HistoryDays days;

  @override
  State<_EventsTab> createState() => _EventsTabState();
}

class _EventsTabState extends State<_EventsTab> {
  bool _asNeeded = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final days = widget.days;
    final items = <(DateTime, Widget)>[
      for (final p in days.byDay.values.expand((l) => l))
        if (p.outcome != Outcome.onTime)
          (p.scheduled, _PastRow(p, withDate: true, names: days.names)),
      if (_asNeeded)
        for (final a in days.asNeeded.values.expand((l) => l))
          (a.takenAt, _AsNeededRow(a, days.names[a.drugId], withDate: true)),
    ]..sort((a, b) => b.$1.compareTo(a.$1));
    final children = <Widget>[];
    DateTime? month;
    for (final (at, w) in items) {
      final m = DateTime(at.year, at.month);
      if (m != month) {
        month = m;
        children.add(
          Padding(
            padding: const EdgeInsets.only(top: 12, bottom: 2),
            child: Text(monthYear(m), style: theme.textTheme.titleSmall),
          ),
        );
      }
      children.add(w);
    }
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      children: [
        CheckboxListTile(
          key: const Key('historyShowAsNeeded'),
          contentPadding: EdgeInsets.zero,
          value: _asNeeded,
          title: Text(l10n.historyShowAsNeeded),
          onChanged: (v) => setState(() => _asNeeded = v ?? false),
        ),
        if (children.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 24),
            child: Text(l10n.historyNoEvent, textAlign: TextAlign.center),
          ),
        ...children,
      ],
    );
  }
}
