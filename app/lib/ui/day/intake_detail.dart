import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/database.dart';
import '../../data/providers.dart';
import '../../domain/breakdown.dart';
import '../../domain/day.dart';
import '../../l10n/app_localizations.dart';
import '../format.dart';
import '../intake_actions.dart';
import '../large_text.dart';
import '../whole_word_text.dart';
import '../zone_names.dart';

/// Per-drug "Pris" / "Non pris" and time taken, saved only by "Valider" (returns the
/// changed entries).
class IntakeDetail extends ConsumerStatefulWidget {
  const IntakeDetail(this.initial, {super.key});
  final DayIntake initial;

  @override
  ConsumerState<IntakeDetail> createState() => _IntakeDetailState();
}

class _IntakeDetailState extends ConsumerState<IntakeDetail>
    with WidgetsBindingObserver {
  static final _compact = TextButton.styleFrom(
    padding: EdgeInsets.zero,
    visualDensity: VisualDensity.compact,
  );

  Map<int, IntakeStatus>? _draft;

  /// Shows the day of the intake once midnight has passed.
  Timer? _midnight;

  /// Time taken per drug; null = asked once for all at "Valider".
  final Map<int, DateTime?> _times = {};

  /// Drugs taken in several times: time per box, null when that box was not taken.
  final Map<int, Map<int, DateTime?>> _split = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final now = ref.read(clockProvider)();
    _midnight = Timer(
      addDays(dateOf(now), 1).difference(now),
      () => setState(() {}),
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _midnight?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) setState(() {});
  }

  /// What "Valider" saves: the drugs whose answer or time changed.
  Map<int, DrugEntry> _changes(Map<int, HistoryEntry> saved) => {
    for (final MapEntry(key: drugId, value: status)
        in (_draft ?? const <int, IntakeStatus>{}).entries)
      if (_split[drugId] case final split? when status == IntakeStatus.taken)
        drugId: _splitEntry(drugId, split)
      else if (status != saved[drugId]?.status ||
          (status == IntakeStatus.taken &&
              _times[drugId] != saved[drugId]?.takenAt))
        drugId: (
          status: status,
          takenAt: status == IntakeStatus.taken ? _times[drugId] : null,
          detail: null,
        ),
  };

  DrugEntry _splitEntry(int drugId, Map<int, DateTime?> split) {
    final taken = split.values.nonNulls;
    if (taken.isEmpty) {
      return (status: IntakeStatus.notTaken, takenAt: null, detail: null);
    }
    final parts = widget.initial.intake.lines
        .firstWhere((l) => l.drug.id == drugId)
        .parts;
    return (
      status: IntakeStatus.taken,
      takenAt: taken.reduce((a, b) => a.isAfter(b) ? a : b),
      detail: _splitDetail(parts, split),
    );
  }

  /// "2 × 1 mg à 20:00 + 1 × 5 mg non pris".
  String _splitDetail(List<BoxPart> parts, Map<int, DateTime?> times) {
    final l10n = AppLocalizations.of(context);
    return [
      for (final p in parts)
        switch (times[p.box.id]) {
          final t? => '${detailLabel([p])} ${l10n.atTime(timeOf(t))}',
          null => l10n.partNotTaken(detailLabel([p])),
        },
    ].join(' + ');
  }

  Future<void> _clear() async {
    final DayIntake(:intake, :scheduled) = widget.initial;
    await ref.read(databaseProvider).clearIntake(intake.intake.id, scheduled);
    if (!mounted) return;
    setState(() {
      _draft = {};
      _times.clear();
      _split.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final DayIntake(:intake, :scheduled) = widget.initial;
    final history = ref.watch(dayHistoryProvider(dateOf(scheduled))).value;
    final saved = {
      for (final h in history ?? const <HistoryEntry>[])
        if (h.intakeId == intake.intake.id && h.scheduledAt == scheduled)
          h.drugId: h,
    };
    if (_draft == null && history != null) {
      _draft = saved.map((id, h) => MapEntry(id, h.status));
      _times.addAll(saved.map((id, h) => MapEntry(id, h.takenAt)));
    }
    final day = intakeDayLabel(l10n, scheduled, ref.watch(clockProvider)());
    final note = saved.values.map((h) => h.note).nonNulls.firstOrNull;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '${zonedTime(l10n, scheduled, intake.home)}  ${intake.intake.label}',
              style: text.titleLarge,
            ),
            if (day != null)
              Text(day, key: const Key('intakeDay'), style: text.bodyLarge),
            const SizedBox(height: 12),
            for (final l in intake.lines) _drugRow(l, saved[l.drug.id]),
            _allTaken(l10n),
            if (note != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(l10n.noteLabel(note), style: text.bodySmall),
              ),
            const SizedBox(height: 12),
            _buttons(l10n, saved),
          ],
        ),
      ),
    );
  }

  Widget _drugRow(IntakeLine l, HistoryEntry? saved) {
    final IntakeLine(:line, :drug, :parts) = l;
    final dose = lineDoseLabel(
      AppLocalizations.of(context),
      line.dose,
      drug,
      parts,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                WholeWordText('${drugLabel(drug)}\n$dose'),
                if (_draft?[drug.id] == IntakeStatus.taken)
                  if (_split[drug.id] case final split?)
                    ..._timePerBox(l, split)
                  else
                    ..._oneTime(l, saved),
              ],
            ),
          ),
          _answer(drug.id),
        ],
      ),
    );
  }

  Widget _answer(int drugId) {
    final l10n = AppLocalizations.of(context);
    final draft = _draft;
    return SegmentedButton<IntakeStatus>(
      direction: choicesAxis(context),
      style: choicesStyle(context),
      emptySelectionAllowed: true,
      showSelectedIcon: false,
      segments: [
        ButtonSegment(value: IntakeStatus.taken, label: Text(l10n.statusTaken)),
        ButtonSegment(
          value: IntakeStatus.notTaken,
          label: Text(l10n.statusNotTaken),
        ),
      ],
      selected: {?draft?[drugId]},
      onSelectionChanged: draft == null
          ? null
          : (s) => setState(() {
              if (s.isEmpty) {
                draft.remove(drugId);
              } else {
                draft[drugId] = s.single;
              }
            }),
    );
  }

  List<Widget> _oneTime(IntakeLine l, HistoryEntry? saved) {
    final l10n = AppLocalizations.of(context);
    final id = l.drug.id;
    final time = _times[id];
    final inSeveral = ' ${l10n.atTime('').trim()} ';
    return [
      if (saved?.detail case final d?
          when d.contains(inSeveral) && time == saved?.takenAt)
        Text(
          l10n.takenInSeveralSaved(nbspUnits(d)),
          style: Theme.of(context).textTheme.bodySmall,
        ),
      _timeButton(
        ValueKey('time$id'),
        time == null ? l10n.takenTimeAsked : l10n.takenAtTime(timeOf(time)),
        time,
        (t) => _times[id] = t,
      ),
      if (l.parts.length > 1)
        TextButton(
          key: ValueKey('split$id'),
          style: _compact,
          onPressed: () => setState(() {
            final t = _times[id] ?? ref.read(clockProvider)();
            _split[id] = {for (final p in l.parts) p.box.id: t};
          }),
          child: Text(l10n.takenInSeveral),
        ),
    ];
  }

  List<Widget> _timePerBox(IntakeLine l, Map<int, DateTime?> split) => [
    for (final p in l.parts) _boxRow(l.drug, p, split),
    TextButton(
      style: _compact,
      onPressed: () => setState(() => _split.remove(l.drug.id)),
      child: Text(AppLocalizations.of(context).takenAllAtOnce),
    ),
  ];

  Widget _boxRow(Drug drug, BoxPart p, Map<int, DateTime?> split) {
    final l10n = AppLocalizations.of(context);
    final box = p.box.id;
    final units = unitsDetailLabel(l10n, drug.form, [p]);
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      children: switch (split[box]) {
        final at? => [
          _timeButton(
            ValueKey('time${drug.id}-$box'),
            '$units ${l10n.atTime(timeOf(at))}',
            at,
            (t) => split[box] = t,
          ),
          _boxToggle(
            ValueKey('notTaken${drug.id}-$box'),
            l10n.statusNotTaken,
            () => split[box] = null,
          ),
        ],
        null => [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Symbols.close_rounded,
                size: 18,
                color: Theme.of(context).colorScheme.error,
              ),
              Text(l10n.partNotTakenRow(units)),
            ],
          ),
          _boxToggle(
            ValueKey('taken${drug.id}-$box'),
            l10n.partTakenAfterAll,
            () => split[box] =
                split.values.nonNulls.firstOrNull ?? ref.read(clockProvider)(),
          ),
        ],
      },
    );
  }

  Widget _boxToggle(Key key, String label, VoidCallback change) => TextButton(
    key: key,
    style: TextButton.styleFrom(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      visualDensity: VisualDensity.compact,
    ),
    onPressed: () => setState(change),
    child: Text(label),
  );

  /// Asks a time, starting from [time] or now.
  Widget _timeButton(
    Key key,
    String label,
    DateTime? time,
    ValueChanged<DateTime> onPicked,
  ) => TextButton.icon(
    key: key,
    style: _compact,
    icon: const Icon(Symbols.schedule_rounded, size: 18),
    label: Text(label),
    onPressed: () async {
      final t = await pickIntakeTime(
        context,
        widget.initial.scheduled,
        time ?? ref.read(clockProvider)(),
      );
      if (t != null && mounted) setState(() => onPicked(t));
    },
  );

  Widget _allTaken(AppLocalizations l10n) {
    final draft = _draft;
    return Align(
      alignment: Alignment.centerRight,
      child: TextButton.icon(
        icon: const Icon(Symbols.done_all_rounded),
        label: Text(l10n.allTaken),
        onPressed: draft == null
            ? null
            : () => setState(() {
                for (final l in widget.initial.intake.lines) {
                  draft[l.drug.id] = IntakeStatus.taken;
                }
              }),
      ),
    );
  }

  Widget _buttons(AppLocalizations l10n, Map<int, HistoryEntry> saved) {
    final changes = _changes(saved);
    return OverflowBar(
      alignment: MainAxisAlignment.spaceBetween,
      overflowAlignment: OverflowBarAlignment.end,
      overflowSpacing: 8,
      children: [
        TextButton(
          onPressed: saved.isEmpty ? null : _clear,
          child: Text(l10n.clearEntry),
        ),
        FilledButton(
          onPressed: changes.isEmpty
              ? null
              : () => Navigator.of(context).pop(changes),
          child: Text(l10n.confirm),
        ),
      ],
    );
  }
}
