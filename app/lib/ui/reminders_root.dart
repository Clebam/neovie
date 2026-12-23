import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import '../data/providers.dart';
import '../domain/day.dart';
import '../domain/pill_box.dart';
import '../domain/reminders.dart';
import '../domain/renewal.dart';
import '../domain/setup.dart';
import '../l10n/app_localizations.dart';
import '../reminders/providers.dart';
import '../reminders/service.dart';
import 'format.dart';
import 'intake_actions.dart';
import 'renewals.dart';
import 'zone_names.dart';
import 'zone_question.dart';

ReminderTexts reminderTexts(AppLocalizations l10n) => ReminderTexts(
  title: (rank, scheduled, home) => rank == 0
      ? l10n.notifTitle(zonedTime(l10n, scheduled, home))
      : l10n.notifRepeatTitle(zonedTime(l10n, scheduled, home)),
  body: l10n.notifBody,
  lastBody: l10n.notifLastBody,
  actionView: l10n.notifView,
  actionTaken: l10n.takenButton,
  actionPostpone: l10n.notifPostpone,
  postponedBody: (fireAt) => l10n.notifPostponedBody(timeOf(fireAt)),
  remindersChannel: l10n.remindersChannel,
  alarmsChannel: l10n.alarmsChannel,
  postponedChannel: l10n.postponedChannel,
);

RenewalTexts renewalTexts(AppLocalizations l10n) => RenewalTexts(
  title: (r) => switch (r.kind) {
    RenewalKind.ended => l10n.boxEndedTitle,
    RenewalKind.renew when r.items.length > 1 => l10n.pharmacyTitle(
      {for (final i in r.items) i.drug.id}.length,
    ),
    RenewalKind.renew => l10n.renewalTitle,
    RenewalKind.renewedCheck => l10n.renewedCheckTitle,
  },
  body: (r) {
    final end = midSentenceDate(r.items.first.end);
    return switch (r.kind) {
      RenewalKind.ended => l10n.boxEndedBody(end),
      RenewalKind.renew when r.items.length > 1 => l10n.pharmacyBody(end),
      RenewalKind.renew => l10n.renewalBody(end),
      RenewalKind.renewedCheck when r.items.length > 1 =>
        l10n.pharmacyCheckBody,
      RenewalKind.renewedCheck => l10n.renewedCheckBody(end),
    };
  },
  channel: l10n.renewalsChannel,
);

PillBoxTexts pillBoxTexts(AppLocalizations l10n) => PillBoxTexts(
  title: l10n.pillNotifTitle,
  body: l10n.pillNotifBody,
  prepare: l10n.pillNotifPrepare,
  later: l10n.pillNotifLater,
  channel: l10n.pillChannel,
);

RescueTexts rescueTexts(AppLocalizations l10n) => RescueTexts(
  title: l10n.rescueNotifTitle,
  body: l10n.rescueNotifBody,
  channel: l10n.rescueChannel,
);

AppointmentTexts appointmentTexts(AppLocalizations l10n) => AppointmentTexts(
  title: (r) => r.results
      ? l10n.resultsNotifTitle(dayMonth(r.appointment.at))
      : l10n.appointmentNotifTitle(appointmentWhen(r.appointment.at)),
  body: (r) => r.results
      ? l10n.resultsNotifBody
      : r.following.isEmpty
      ? l10n.appointmentNotifBody
      : l10n.appointmentChainBody(
          r.following.length,
          r.following.map((a) => timeOf(a.at)).join(', '),
        ),
  channel: l10n.appointmentsChannel,
);

/// Keeps scheduled reminders in sync with the data and handles taps on reminders.
class RemindersRoot extends ConsumerStatefulWidget {
  const RemindersRoot({super.key, required this.router, required this.child});
  final GoRouter router;
  final Widget child;

  /// Plans every reminder again, after a failure.
  static void planAgain(BuildContext context) =>
      context.findAncestorStateOfType<_RemindersRootState>()?._planAll();

  @override
  ConsumerState<RemindersRoot> createState() => _RemindersRootState();
}

class _RemindersRootState extends ConsumerState<RemindersRoot>
    with WidgetsBindingObserver {
  Timer? _debounce;
  StreamSubscription<NotificationTap>? _subscription;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final reminders = ref.read(remindersProvider);
    _subscription = reminders.responses.listen(_handle);
    unawaited(_handleLaunch(reminders));
    unawaited(_checkZone());
  }

  /// The notification that opened the app, if any.
  Future<void> _handleLaunch(Reminders reminders) async {
    try {
      final tap = await reminders.launchResponse();
      if (tap != null && mounted) await _handle(tap);
    } catch (error) {
      debugPrint('Launch notification not handled: ${error.runtimeType}');
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _debounce?.cancel();
    _subscription?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.invalidate(permissionsProvider);
      ref.invalidate(recentHistoryProvider);
      _planAll();
      unawaited(_checkZone());
    }
  }

  /// Keeps the zone of the intake times known, and asks about it when its
  /// notification was tapped.
  Future<void> _checkZone() async {
    final reminders = ref.read(remindersProvider);
    try {
      final phone = await reminders.phoneZone();
      if (phone == null || !mounted) return;
      final home = await _homeIn(phone);
      if (home == null || !mounted) return;
      final l10n = AppLocalizations.of(context);
      final HomeTime(:zone, :switches) = home;
      final used = ref.read(intakesProvider).value?.isNotEmpty ?? false;
      await reminders.saveZoneNotice(
        zone == null || !used
            ? null
            : (
                zone: zone,
                title: l10n.zoneNoticeTitle,
                text: l10n.zoneNoticeText(ofCity(l10n, switches.last.city)),
                channel: l10n.zoneChannel,
              ),
      );
      if (await reminders.takeZoneQuestion() && mounted) {
        await _askZone(home);
      }
    } catch (error) {
      debugPrint('Time zone not checked: ${error.runtimeType}');
    }
  }

  /// The home time, set to the zone of the phone the first time and while no
  /// intake uses it; null while the intakes are loading.
  Future<HomeTime?> _homeIn(PhoneZone phone) async {
    final intakes = ref.read(intakesProvider).value;
    if (intakes == null) return null;
    final db = ref.read(databaseProvider);
    final now = ref.read(clockProvider)();
    final home = await db.homeTime();
    final next = switch (home.zone) {
      null => HomeTime.of(phone.id, phone.city),
      final zone when intakes.isEmpty && zone != phone.id => home.switchedTo(
        phone.id,
        phone.city,
        now,
      ),
      _ => home,
    };
    if (next != home) await db.setHomeTime(next);
    return next;
  }

  Future<void> _askZone(HomeTime home) async {
    if (!home.current.differsAt(ref.read(clockProvider)())) return;
    widget.router.go('/day');
    await WidgetsBinding.instance.endOfFrame;
    final context = widget.router.routerDelegate.navigatorKey.currentContext;
    if (context == null || !context.mounted) return;
    await askZone(context, ref);
  }

  void _planAll() {
    _scheduleSync();
    _syncAppointments();
    _syncRenewals();
    _syncPillBox();
    _syncRescue();
  }

  /// Runs one planning and keeps its failure for the banner of the day.
  Future<void> _plan(ReminderKind kind, Future<void> Function() plan) async {
    var failed = false;
    try {
      await plan();
    } catch (error) {
      failed = true;
      debugPrint('Reminders not planned (${kind.name}): ${error.runtimeType}');
    }
    if (mounted) {
      ref.read(reminderFailuresProvider.notifier).mark(kind, failed: failed);
    }
  }

  /// The value once read, null while loading; throws when it cannot be read.
  T? _loaded<T>(AsyncValue<T> value) {
    if (value.hasValue) return value.value;
    if (value.hasError) {
      Error.throwWithStackTrace(value.error!, value.stackTrace!);
    }
    return null;
  }

  void _scheduleSync() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), _sync);
  }

  Future<void> _sync() => _plan(ReminderKind.intakes, () async {
    final intakes = _loaded(ref.read(intakesProvider));
    final history = _loaded(ref.read(recentHistoryProvider));
    final level = _loaded(ref.read(globalReminderLevelProvider));
    final alarmSound = _loaded(ref.read(alarmSoundProvider));
    if (intakes == null ||
        history == null ||
        level == null ||
        alarmSound == null ||
        !mounted) {
      return;
    }
    await ref
        .read(remindersProvider)
        .sync(
          intakes: intakes,
          history: history,
          globalLevel: level,
          texts: reminderTexts(AppLocalizations.of(context)),
          alarmSound: alarmSound,
        );
  });

  Future<void> _syncRescue() => _plan(ReminderKind.rescue, () async {
    final kit = ref.read(rescueKitProvider);
    final loaded = _loaded(kit);
    if (!kit.hasValue || !mounted) return;
    await ref
        .read(remindersProvider)
        .syncRescueCheck(
          loaded?.nextCheck(),
          rescueTexts(AppLocalizations.of(context)),
        );
  });

  Future<void> _syncPillBox() => _plan(ReminderKind.pillBox, () async {
    final settings = _loaded(ref.read(pillBoxProvider));
    final intakes = _loaded(ref.read(intakesProvider));
    if (settings == null || intakes == null || !mounted) return;
    await ref
        .read(remindersProvider)
        .syncPillBox(
          planPillBoxReminders(settings, intakes, ref.read(clockProvider)()),
          pillBoxTexts(AppLocalizations.of(context)),
        );
  });

  Future<void> _syncAppointments() =>
      _plan(ReminderKind.appointments, () async {
        final appointments = _loaded(ref.read(appointmentsProvider));
        if (appointments == null || !mounted) return;
        await ref
            .read(remindersProvider)
            .syncAppointments(
              appointments,
              appointmentTexts(AppLocalizations.of(context)),
            );
      });

  Future<void> _syncRenewals() => _plan(ReminderKind.renewals, () async {
    final drugs = _loaded(ref.read(drugsProvider));
    final boxes = _loaded(ref.read(boxesProvider));
    final intakes = _loaded(ref.read(intakesProvider));
    final rules = pharmacyRules(ref, watch: false);
    if (drugs == null ||
        boxes == null ||
        intakes == null ||
        rules == null ||
        !mounted) {
      return;
    }
    final setup = ref.read(setupProvider).value ?? AppSetup.initial;
    if (!setup.has(AppModule.boxes)) {
      await ref
          .read(remindersProvider)
          .syncRenewals(const [], renewalTexts(AppLocalizations.of(context)));
      return;
    }
    final now = ref.read(clockProvider)();
    final doses = ref.read(asNeededDosesProvider).value ?? const [];
    // The boxes stream brings the removed or rolled-over boxes back here.
    if (await ref.read(databaseProvider).dropFinishedFormats(now)) return;
    if (!mounted) return;
    if (boxes.any((b) => rollOver(b, intakes, now, doses: doses) != null)) {
      await ref
          .read(databaseProvider)
          .rollOverBoxes(boxes, intakes, now, doses: doses);
      return;
    }
    await ref
        .read(remindersProvider)
        .syncRenewals(
          planRenewalReminders(
            drugs,
            boxes,
            intakes,
            rules.delay,
            rules.interval,
            now,
            doses: doses,
            lastVisit: rules.lastVisit,
            minDelayDays: rules.minDelay,
            ordered: rules.ordered,
          ),
          renewalTexts(AppLocalizations.of(context)),
        );
  });

  Future<void> _handle(NotificationTap tap) async {
    switch (tap) {
      case DrugTap(:final drugId):
        widget.router.go('/drugs');
        if (await ref.read(databaseProvider).drug(drugId) != null) {
          unawaited(widget.router.push('/drugs/$drugId'));
        }
      case RescueTap():
        widget.router.go('/drugs');
        unawaited(widget.router.push('/drugs/rescue'));
      case PillBoxTap():
        widget.router.go('/pillbox');
        unawaited(widget.router.push('/pillbox/prepare'));
      case AppointmentTap(:final appointmentId):
        widget.router.go('/appointments');
        if (await ref.read(databaseProvider).appointment(appointmentId) !=
            null) {
          unawaited(
            widget.router.push('/tracking/appointments/$appointmentId'),
          );
        }
      case final ReminderResponse r:
        await _handleIntake(r);
    }
  }

  Future<void> _handleIntake(ReminderResponse r) async {
    widget.router.go('/day');
    // « Voir »: the drugs drawn on « Aujourd'hui », nothing settled.
    if (r.action == actionView) return;
    await WidgetsBinding.instance.endOfFrame;
    final context = widget.router.routerDelegate.navigatorKey.currentContext;
    if (context == null || !context.mounted) return;
    final db = ref.read(databaseProvider);
    final intakes = await db.activeIntakes();
    final day = DateTime(r.scheduled.year, r.scheduled.month, r.scheduled.day);
    final history = await db.historyBetween(
      day,
      DateTime(day.year, day.month, day.day + 1),
    );
    final item = intakesOfDay(intakes, history, day, ref.read(clockProvider)())
        .where(
          (p) => p.intake.intake.id == r.intakeId && p.scheduled == r.scheduled,
        )
        .firstOrNull;
    if (!context.mounted) return;
    if (item == null) {
      await settleBefore(context, ref, null);
      return;
    }
    switch (r.action) {
      case actionTaken:
        await markTaken(context, ref, item);
      case actionPostpone:
        await db.markIntake(
          r.intakeId,
          r.scheduled,
          IntakeStatus.postponed,
          onlyUnmarked: true,
        );
        final level =
            item.intake.intake.reminderLevel ??
            ref.read(globalReminderLevelProvider).value ??
            defaultReminderLevel;
        if (!context.mounted) return;
        final l10n = AppLocalizations.of(context);
        await ref
            .read(remindersProvider)
            .postpone(
              item.intake,
              item.scheduled,
              level,
              reminderTexts(l10n),
              alarmSound:
                  ref.read(alarmSoundProvider).value ??
                  AlarmSound.systemDefault,
            );
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                l10n.postponed15(
                  intakeReference(l10n, item.intake, item.scheduled),
                ),
              ),
            ),
          );
        }
      default:
        await settleBefore(context, ref, null);
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(intakesProvider, (_, _) => _scheduleSync());
    ref.listen(intakesProvider, (_, _) => unawaited(_checkZone()));
    ref.listen(recentHistoryProvider, (_, _) => _scheduleSync());
    ref.listen(globalReminderLevelProvider, (_, _) => _scheduleSync());
    ref.listen(alarmSoundProvider, (_, _) => _scheduleSync());
    ref.listen(appointmentsProvider, (_, _) => _syncAppointments());
    ref.listen(pillBoxProvider, (_, _) => _syncPillBox());
    ref.listen(rescueKitProvider, (_, _) => _syncRescue());
    // Kept loaded for the lateness alerts, whatever screen is open.
    ref.listen(lateDelaysProvider, (_, _) {});
    ref.listen(intakesProvider, (_, _) => _syncPillBox());
    ref.listen(drugsProvider, (_, _) => _syncRenewals());
    ref.listen(boxesProvider, (_, _) => _syncRenewals());
    ref.listen(asNeededDosesProvider, (_, _) => _syncRenewals());
    ref.listen(intakesProvider, (_, _) => _syncRenewals());
    ref.listen(renewalDelayProvider, (_, _) => _syncRenewals());
    ref.listen(pharmacyIntervalProvider, (_, _) => _syncRenewals());
    ref.listen(pharmacyVisitProvider, (_, _) => _syncRenewals());
    ref.listen(ordersProvider, (_, _) => _syncRenewals());
    ref.listen(setupProvider, (_, _) => _syncRenewals());
    return widget.child;
  }
}
