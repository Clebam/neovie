import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

import '../data/providers.dart';
import '../domain/rhythm.dart';
import '../l10n/app_localizations.dart';
import 'format.dart';
import 'large_text.dart';
import 'screen_title.dart';
import 'steps.dart';

enum _Kind { daily, weekdays, days, months, parity }

/// « Rythme : tous les jours ▾ », opens [RhythmScreen].
class RhythmTile extends ConsumerWidget {
  const RhythmTile({
    super.key,
    required this.rhythm,
    required this.onChanged,
    this.title,
    this.isNew = true,
  });
  final Rhythm rhythm;
  final ValueChanged<Rhythm> onChanged;

  /// Drug or intake name shown in the screen title.
  final String? title;

  /// A last day already past is refused for a new drug line only.
  final bool isNew;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final today = ref.watch(clockProvider)();
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: const Icon(Symbols.event_repeat_rounded),
      title: Text(
        l10n.rhythmLine(lowerFirst(rhythmSummary(l10n, rhythm, today: today))),
      ),
      trailing: const Icon(Symbols.expand_more_rounded),
      onTap: () async {
        final r = await Navigator.of(context).push<Rhythm>(
          MaterialPageRoute(
            builder: (_) =>
                RhythmScreen(initial: rhythm, title: title, isNew: isNew),
          ),
        );
        if (r != null) onChanged(r);
      },
    );
  }
}

String lowerFirst(String s) =>
    s.isEmpty ? s : s[0].toLowerCase() + s.substring(1);

/// Which days and until when a drug is taken; pops the chosen [Rhythm].
class RhythmScreen extends ConsumerStatefulWidget {
  const RhythmScreen({
    super.key,
    required this.initial,
    this.title,
    this.isNew = true,
  });
  final Rhythm initial;
  final String? title;
  final bool isNew;

  @override
  ConsumerState<RhythmScreen> createState() => _RhythmScreenState();
}

class _RhythmScreenState extends ConsumerState<RhythmScreen> {
  late var _kind = widget.initial.parity != null
      ? _Kind.parity
      : !widget.initial.byWeek
      ? (widget.initial.everyMonths != null ? _Kind.months : _Kind.days)
      : widget.initial.weekdays == everyDay
      ? _Kind.daily
      : _Kind.weekdays;

  /// None when the days are still to pick.
  late var _weekdays = widget.initial.weekdays == everyDay
      ? 0
      : widget.initial.weekdays;
  late var _everyDays = widget.initial.everyDays ?? 2;
  late var _everyMonths = widget.initial.everyMonths ?? 1;
  late var _parity = widget.initial.parity ?? DayParity.odd;
  late DateTime? _startOn = widget.initial.startOn;
  late DateTime? _endOn = widget.initial.endOn;

  DateTime get _today => dateOf(ref.read(clockProvider)());

  /// Rhythms counted from a first day (every N days or months).
  bool get _anchored => _kind == _Kind.days || _kind == _Kind.months;

  /// First day of an every-N-days or every-N-months rhythm (today by default).
  DateTime get _anchor => _startOn ?? _today;

  String? _endIssue(AppLocalizations l10n) {
    final end = _endOn;
    if (end == null) return null;
    if (_anchored && end.isBefore(dateOf(_anchor))) return l10n.endBeforeStart;
    if (widget.isNew && end.isBefore(_today)) return l10n.endInPast;
    return null;
  }

  Rhythm get _rhythm => Rhythm(
    weekdays: _kind == _Kind.weekdays ? _weekdays : everyDay,
    everyDays: _kind == _Kind.days ? _everyDays : null,
    everyMonths: _kind == _Kind.months ? _everyMonths : null,
    parity: _kind == _Kind.parity ? _parity : null,
    startOn: _anchored ? _anchor : null,
    endOn: _endOn,
  );

  bool get _valid =>
      (_kind != _Kind.weekdays || _weekdays != 0) &&
      _endIssue(AppLocalizations.of(context)) == null;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: ScreenTitle(
          widget.title == null
              ? l10n.rhythmTitle
              : l10n.rhythmTitleOf(elision(widget.title!), widget.title!),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _card([
            Text(l10n.whichDays, style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            RadioGroup<_Kind>(
              groupValue: _kind,
              onChanged: (v) => setState(() => _kind = v!),
              child: Column(
                children: [
                  for (final (k, label) in [
                    (_Kind.daily, l10n.rhythmEveryDay),
                    (_Kind.weekdays, l10n.rhythmWeekdays),
                    (_Kind.days, l10n.rhythmDays),
                    (_Kind.months, l10n.rhythmMonths),
                    (_Kind.parity, l10n.rhythmParity),
                  ])
                    RadioListTile<_Kind>(
                      key: ValueKey('rhythm${k.name}'),
                      contentPadding: EdgeInsets.zero,
                      title: Text(label),
                      value: k,
                    ),
                ],
              ),
            ),
            if (_kind != _Kind.daily) const Divider(),
            ...switch (_kind) {
              _Kind.daily => const <Widget>[],
              _Kind.weekdays => _weekdayChoice(l10n),
              _Kind.days => [
                CountStepper(
                  key: const Key('everyDays'),
                  value: _everyDays,
                  min: 2,
                  unit: l10n.daysWord(_everyDays),
                  onChanged: (v) => setState(() => _everyDays = v.round()),
                ),
                Text(l10n.everyNDays(_everyDays), textAlign: TextAlign.center),
                _dateRow(
                  l10n.firstDay,
                  _anchor,
                  (d) => _startOn = d,
                  key: const Key('startOn'),
                ),
              ],
              _Kind.months => [
                CountStepper(
                  key: const Key('everyMonths'),
                  value: _everyMonths,
                  unit: l10n.monthsWord,
                  onChanged: (v) => setState(() => _everyMonths = v.round()),
                ),
                Text(
                  l10n.everyNMonths(_everyMonths, _anchor.day),
                  textAlign: TextAlign.center,
                ),
                _dateRow(
                  l10n.firstDay,
                  _anchor,
                  (d) => _startOn = d,
                  key: const Key('startOn'),
                ),
                Text(l10n.monthDayHint, style: theme.textTheme.bodySmall),
              ],
              _Kind.parity => [
                RadioGroup<DayParity>(
                  groupValue: _parity,
                  onChanged: (v) => setState(() => _parity = v!),
                  child: Column(
                    children: [
                      for (final (p, label) in [
                        (DayParity.odd, l10n.rhythmOddDays),
                        (DayParity.even, l10n.rhythmEvenDays),
                      ])
                        RadioListTile<DayParity>(
                          key: ValueKey('parity${p.name}'),
                          contentPadding: EdgeInsets.zero,
                          title: Text(label),
                          value: p,
                        ),
                    ],
                  ),
                ),
                Text(l10n.parityHint, style: theme.textTheme.bodySmall),
              ],
            },
          ]),
          _card([
            Text(l10n.untilWhen, style: theme.textTheme.titleMedium),
            RadioGroup<bool>(
              groupValue: _endOn != null,
              onChanged: (withEnd) => setState(
                () => _endOn = withEnd == true
                    ? _endOn ??
                          DateTime(_anchor.year, _anchor.month, _anchor.day + 6)
                    : null,
              ),
              child: Column(
                children: [
                  RadioListTile<bool>(
                    key: const Key('noEnd'),
                    contentPadding: EdgeInsets.zero,
                    title: Text(l10n.noEndDate),
                    value: false,
                  ),
                  RadioListTile<bool>(
                    key: const Key('withEnd'),
                    contentPadding: EdgeInsets.zero,
                    title: Text(l10n.endOnChoice),
                    value: true,
                  ),
                ],
              ),
            ),
            if (_endOn case final end?) ...[
              _dateRow(
                l10n.lastDay,
                end,
                (d) => _endOn = d,
                key: const Key('endOn'),
              ),
              if (_endIssue(l10n) case final issue?)
                Text(issue, style: TextStyle(color: theme.colorScheme.error))
              else
                Text(l10n.lastDayHelp, style: theme.textTheme.bodySmall),
            ],
          ]),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: FilledButton(
            key: const Key('rhythmDone'),
            style: ButtonStyle(
              minimumSize: WidgetStateProperty.all(const Size.fromHeight(52)),
            ),
            onPressed: _valid ? () => Navigator.of(context).pop(_rhythm) : null,
            child: Text(l10n.validate),
          ),
        ),
      ),
    );
  }

  Widget _card(List<Widget> children) => Card(
    margin: const EdgeInsets.only(bottom: 12),
    color: Theme.of(context).colorScheme.surfaceContainerHigh,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    ),
  );

  List<Widget> _weekdayChoice(AppLocalizations l10n) => [
    Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (var i = 0; i < 7; i++)
          FilterChip(
            label: Text(shortWeekday(i)),
            selected: _weekdays & (1 << i) != 0,
            onSelected: (_) => setState(() => _weekdays ^= 1 << i),
          ),
      ],
    ),
    if (_weekdays == 0)
      Text(l10n.atLeastOneDay, style: Theme.of(context).textTheme.bodySmall),
  ];

  /// "Premier jour : jeudi 10 décembre", touched to pick another date.
  Widget _dateRow(
    String label,
    DateTime value,
    void Function(DateTime) set, {
    Key? key,
  }) {
    final l10n = AppLocalizations.of(context);
    return EndTile(
      key: key,
      contentPadding: EdgeInsets.zero,
      leading: const Icon(Symbols.event_rounded),
      title: Text(label),
      subtitle: Text(longDate(value)),
      end: Text(l10n.chooseDate),
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: value,
          firstDate: DateTime(_today.year - 1),
          lastDate: DateTime(_today.year + 5),
        );
        if (picked != null) setState(() => set(picked));
      },
    );
  }
}
