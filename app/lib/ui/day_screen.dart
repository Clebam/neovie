import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../data/database.dart';
import '../data/providers.dart';
import '../domain/appointments.dart';
import '../domain/day.dart';
import '../domain/lateness.dart';
import '../domain/reminders.dart';
import '../l10n/app_localizations.dart';
import 'appointment_sheet_screen.dart';
import 'appointments_screen.dart';
import 'as_needed.dart';
import 'day/banners.dart';
import 'day/timeline_row.dart';
import 'format.dart';
import 'history_screen.dart';
import 'large_text.dart';
import 'setup_steps.dart';
import 'today_pharmacy_card.dart';
import 'wordmark.dart';

class DayScreen extends ConsumerStatefulWidget {
  const DayScreen({super.key});

  @override
  ConsumerState<DayScreen> createState() => _DayScreenState();
}

/// Bumped when « Aujourd'hui » is touched again in the bottom bar: back to today.
final dayResetSignal = ValueNotifier<int>(0);

class _DayScreenState extends ConsumerState<DayScreen>
    with WidgetsBindingObserver {
  int _offset = 0;

  /// Untouched for this long, the screen may turn off again.
  static const _restDelay = Duration(minutes: 10);

  Timer? _tick;
  bool _visible = false;
  bool _screenOn = false;
  late DateTime _lastTouch;

  /// Occurrences validated from their card since this screen was opened.
  final _justTaken = <String>{};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    dayResetSignal.addListener(_backToToday);
    _lastTouch = ref.read(clockProvider)();
    _scheduleTick();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    dayResetSignal.removeListener(_backToToday);
    _tick?.cancel();
    if (_screenOn) _keepScreenOn(false);
    super.dispose();
  }

  /// Coming back to the app always shows today.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;
    _touched();
    _backToToday();
  }

  void _touched() {
    _lastTouch = ref.read(clockProvider)();
    if (_visible && !_screenOn) setState(() {});
  }

  void _backToToday() {
    if (!mounted || (_offset == 0 && _justTaken.isEmpty)) return;
    setState(() {
      _offset = 0;
      _justTaken.clear();
    });
  }

  /// The screen stays on while this screen is in use (drugs being prepared).
  void _syncScreenOn(bool visible, DateTime now) {
    if (visible != _visible) {
      _visible = visible;
      _lastTouch = now;
      // Leaving the screen closes the cards just validated.
      if (!visible) _justTaken.clear();
    }
    final on = visible && now.difference(_lastTouch) < _restDelay;
    if (on == _screenOn) return;
    _screenOn = on;
    WidgetsBinding.instance.addPostFrameCallback((_) => _keepScreenOn(on));
  }

  static void _keepScreenOn(bool on) =>
      WakelockPlus.toggle(enable: on).catchError((_) {});

  /// Rebuilds at each new minute (late tiers, day change).
  void _scheduleTick() {
    final now = ref.read(clockProvider)();
    _tick = Timer(Duration(seconds: 60 - now.second), () {
      if (!mounted) return;
      final later = ref.read(clockProvider)();
      if (later.day != now.day) ref.invalidate(recentHistoryProvider);
      setState(() {});
      _scheduleTick();
    });
  }

  @override
  Widget build(BuildContext context) {
    final now = ref.watch(clockProvider)();
    final day = addDays(dateOf(now), _offset);
    _syncScreenOn(
      TickerMode.valuesOf(context).enabled &&
          (ModalRoute.of(context)?.isCurrent ?? true),
      now,
    );
    // On another day, system back returns to today first.
    return PopScope(
      canPop: _offset == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _offset = 0);
      },
      child: Listener(
        onPointerDown: (_) => _touched(),
        child: Scaffold(appBar: _appBar(day), body: _body(day, now)),
      ),
    );
  }

  AppBar _appBar(DateTime day) {
    final l10n = AppLocalizations.of(context);
    return AppBar(
      title: _DayTitle(day: day, offset: _offset),
      leading: IconButton(
        tooltip: l10n.previousDay,
        icon: const Icon(Symbols.chevron_left_rounded),
        onPressed: () => setState(() => _offset--),
      ),
      actions: [
        if (largeText(context))
          IconButton(
            key: const Key('openHistory'),
            tooltip: l10n.historyTitle,
            icon: const Icon(Symbols.calendar_month_rounded),
            onPressed: _openHistory,
          )
        else
          TextButton.icon(
            key: const Key('openHistory'),
            icon: const Icon(Symbols.calendar_month_rounded),
            label: Text(l10n.historyTitle),
            onPressed: _openHistory,
          ),
        if (_offset != 0)
          IconButton(
            tooltip: l10n.backToToday,
            icon: const Icon(Symbols.today_rounded),
            onPressed: () => setState(() => _offset = 0),
          ),
        IconButton(
          tooltip: l10n.nextDay,
          icon: const Icon(Symbols.chevron_right_rounded),
          onPressed: () => setState(() => _offset++),
        ),
      ],
    );
  }

  void _openHistory() => Navigator.of(
    context,
    rootNavigator: true,
  ).push(MaterialPageRoute<void>(builder: (_) => const HistoryScreen()));

  Widget _body(DateTime day, DateTime now) {
    final history = ref.watch(dayHistoryProvider(day));
    return asyncView(context, ref.watch(intakesProvider), (intakes) {
      final l10n = AppLocalizations.of(context);
      final appointments = ref.watch(appointmentsProvider).value ?? const [];
      final drugs = ref.watch(drugsProvider).value ?? const <Drug>[];
      final asNeeded = [
        for (final d in drugs)
          if (d.asNeeded) d,
      ];
      if (intakes.isEmpty && appointments.isEmpty && asNeeded.isEmpty) {
        return _Empty(
          drugs.any((d) => d.active)
              ? l10n.noIntakePlanned
              : l10n.noIntakeConfigured,
        );
      }
      return asyncView(context, history, (history) {
        final entries = intakesOfDay(intakes, history, day, now);
        return ListView(
          padding: const EdgeInsets.all(12),
          children: [
            ..._banners(day, now, intakes, entries, appointments),
            ..._appointments(day, now, appointments),
            if (entries.isEmpty && intakes.isNotEmpty)
              Padding(
                padding: const EdgeInsets.all(24),
                child: Text(l10n.noIntakeThisDay, textAlign: TextAlign.center),
              ),
            ..._timeline(now, intakes, entries, appointments),
            if (asNeeded.isNotEmpty) AsNeededSection(drugs: asNeeded, day: day),
            if (_offset == 0)
              for (final card in [
                ?rescueBanner(context, ref),
                const ToCompleteCard(),
              ])
                Padding(padding: const EdgeInsets.only(top: 12), child: card),
            const Padding(
              padding: EdgeInsets.only(top: 32, bottom: 8),
              child: Center(child: Wordmark(height: 24)),
            ),
          ],
        );
      });
    });
  }

  List<Widget> _banners(
    DateTime day,
    DateTime now,
    List<IntakeWithDrugs> intakes,
    List<DayIntake> entries,
    List<Appointment> appointments,
  ) {
    final today = _offset == 0;
    final recent = ref.watch(recentHistoryProvider).value ?? const [];
    final shown = {for (final e in entries) e.occurrence};
    return [
      if (today) const DrugsWithoutIntakeBanner(),
      ...resultsBanners(context, ref, appointments, now),
      if (today) ...[
        ?stockOutBanner(context, ref, now),
        const OrderTodayCards(),
        const PharmacyTodayCard(),
      ],
      ?organBanner(context, ref),
      ?notPlannedBanner(context, ref),
      ?permissionsBanner(context, ref),
      if (today) ?zoneBanner(context, ref, now),
      ?settleBanner(context, ref, day, [
        for (final o in toSettle(intakes, recent, now))
          if (!shown.contains(o.occurrence)) o,
      ]),
    ];
  }

  List<Widget> _appointments(
    DateTime day,
    DateTime now,
    List<Appointment> appointments,
  ) {
    final ofDay = onDay(appointments, day);
    if (_offset != 0) {
      return [
        if (ofDay.isNotEmpty)
          _AppointmentsCard(AppLocalizations.of(context).appointments, ofDay),
      ];
    }
    final next = upcoming(appointments, now).firstOrNull;
    return [
      for (final a in ofDay) TodayAppointmentCard(a),
      if (next != null && !ofDay.contains(next)) NextAppointmentLine(next),
    ];
  }

  List<Widget> _timeline(
    DateTime now,
    List<IntakeWithDrugs> intakes,
    List<DayIntake> entries,
    List<Appointment> appointments,
  ) {
    final front = {
      if (_offset == 0)
        for (final f in frontIntakes(entries, intakes, now)) f.occurrence,
    };
    return [
      for (final (i, p) in entries.indexed)
        TimelineRow(
          p,
          key: ValueKey(p.occurrence),
          isLast: i == entries.length - 1,
          focus: front.contains(p.occurrence),
          overdue:
              isUnmarked(p) &&
              p.scheduled.isBefore(now) &&
              !front.contains(p.occurrence),
          bloodTest: bloodTestBefore(p.scheduled, intakes, appointments),
          justTaken: _justTaken.contains(p.occurrence),
          onTaken: () => setState(() => _justTaken.add(p.occurrence)),
        ),
    ];
  }
}

/// « Aujourd'hui », « Hier », « Dans 3 jours »… in a chip, the date below.
class _DayTitle extends StatelessWidget {
  const _DayTitle({required this.day, required this.offset});
  final DateTime day;
  final int offset;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final (Color bg, Color fg, BorderSide? side) = switch (offset) {
      0 => (scheme.primary, scheme.onPrimary, null),
      < 0 => (scheme.surfaceContainerHighest, scheme.onSurfaceVariant, null),
      _ => (
        Colors.transparent,
        scheme.primary,
        BorderSide(color: scheme.primary),
      ),
    };
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            key: const Key('dayRelative'),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(8),
              border: side == null ? null : Border.fromBorderSide(side),
            ),
            child: Text(
              relativeDay(l10n, offset),
              style: theme.textTheme.titleMedium?.copyWith(
                color: fg,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Text(longDate(day), style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}

class _AppointmentsCard extends StatelessWidget {
  const _AppointmentsCard(this.title, this.appointments);
  final String title;
  final List<Appointment> appointments;

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(bottom: 12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Text(title, style: Theme.of(context).textTheme.titleSmall),
        ),
        ...appointments.map(AppointmentTile.new),
      ],
    ),
  );
}

class _Empty extends StatelessWidget {
  const _Empty(this.message);
  final String message;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Wordmark(height: 64),
            const SizedBox(height: 16),
            Text(
              l10n.slogan,
              style: text.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 24),
            const DrugsWithoutIntakeBanner(),
            const ToCompleteCard(),
            const SizedBox(height: 24),
            Text(
              l10n.medicalDisclaimer,
              style: text.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
