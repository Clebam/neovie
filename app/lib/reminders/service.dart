import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/services.dart';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../data/database.dart';
import '../domain/appointments.dart';
import '../domain/home_time.dart';
import '../domain/reminders.dart';
import '../domain/renewal.dart';
import '../domain/rhythm.dart' show addDays;

/// Logo blue, tints the small icon circle of every notification.
const notificationColor = Color(0xFF005EB8);

/// Android 16 silences ungrouped notifications as soon as two are displayed.
const notificationGroup = 'neovie';

/// A tap on a notification of the app.
sealed class NotificationTap {
  const NotificationTap();
}

/// Rescue dose check: opens « Ma dose de secours ».
class RescueTap extends NotificationTap {
  const RescueTap();
}

/// End of the pill box: opens « Préparer mon pilulier ».
class PillBoxTap extends NotificationTap {
  const PillBoxTap();
}

/// A renewal notification: opens the drug sheet.
class DrugTap extends NotificationTap {
  const DrugTap(this.drugId);
  final int drugId;
}

/// An appointment reminder: opens the appointment.
class AppointmentTap extends NotificationTap {
  const AppointmentTap(this.appointmentId);
  final int appointmentId;
}

/// What the user did on a reminder: tapped it ([action] null), « Voir », « Pris » or « Reporter ».
class ReminderResponse extends NotificationTap {
  const ReminderResponse(this.intakeId, this.scheduled, this.action);
  final int intakeId;
  final DateTime scheduled;
  final String? action;
}

class Permissions {
  const Permissions({
    required this.notifications,
    required this.exactAlarms,
    this.fullScreen = true,
  });
  final bool notifications;
  final bool exactAlarms;

  /// Android 14+: alarms may open full screen (only matters for « Alarme insistante »).
  final bool fullScreen;
  bool get complete => notifications && exactAlarms;
}

/// What the permissions banner says: nothing arrives, or reminders may be late.
enum PermissionsIssue { blocked, inexact }

PermissionsIssue? permissionsIssue(Permissions? p) => switch (p) {
  null => null,
  Permissions(notifications: false) => PermissionsIssue.blocked,
  Permissions(exactAlarms: false) => PermissionsIssue.inexact,
  _ => null,
};

/// Texts shown in notifications, provided by the UI layer (localized); neutral:
/// no drug name, dose or health value (other apps and the lock screen can read them).
/// A sound picked in Android's ringtone picker.
class PickedSound {
  const PickedSound(this.uri, this.title);
  final String? uri;
  final String? title;
}

class ReminderTexts {
  const ReminderTexts({
    required this.title,
    required this.body,
    required this.lastBody,
    required this.actionView,
    required this.actionTaken,
    required this.actionPostpone,
    required this.postponedBody,
    required this.remindersChannel,
    required this.alarmsChannel,
    required this.postponedChannel,
  });
  final String Function(int rank, DateTime scheduled, HomeTime home) title;
  final String body;

  /// Body of the last reminder planned ahead for an intake ([WeeklyReminder.last]).
  final String lastBody;

  /// Opens « Aujourd'hui » to see the drugs drawn, without settling anything.
  final String actionView;
  final String actionTaken;
  final String actionPostpone;

  /// Body of the silent notification shown until a postponed reminder rings.
  final String Function(DateTime fireAt) postponedBody;
  final String remindersChannel;
  final String alarmsChannel;
  final String postponedChannel;
}

/// Renewal notification texts, provided by the UI layer (localized).
class RenewalTexts {
  const RenewalTexts({
    required this.title,
    required this.body,
    required this.channel,
  });
  final String Function(RenewalReminder r) title;
  final String Function(RenewalReminder r) body;
  final String channel;
}

/// Appointment notification texts, provided by the UI layer (localized).
class AppointmentTexts {
  const AppointmentTexts({
    required this.title,
    required this.body,
    required this.channel,
  });
  final String Function(AppointmentReminder reminder) title;
  final String Function(AppointmentReminder reminder) body;
  final String channel;
}

/// End-of-pill-box notification texts (neutral, no drug name).
class PillBoxTexts {
  const PillBoxTexts({
    required this.title,
    required this.body,
    required this.prepare,
    required this.later,
    required this.channel,
  });
  final String title;
  final String body;
  final String prepare;
  final String later;
  final String channel;
}

/// Ids of the end-of-pill-box reminders, above the renewal ones.
const pillBoxIdBase = 2140000000;

/// Id of the rescue dose check reminder, above the pill box ones.
const rescueCheckId = 2147000000;

class RescueTexts {
  const RescueTexts({
    required this.title,
    required this.body,
    required this.channel,
  });
  final String title;
  final String body;
  final String channel;
}

const actionLater = 'later';

/// Time zone of the phone and the city naming it.
typedef PhoneZone = ({String id, String city});

/// Shown by Android when the phone's time leaves [zone], even with the app closed.
typedef ZoneNotice = ({String zone, String title, String text, String channel});

abstract class Reminders {
  Stream<NotificationTap> get responses;
  Future<NotificationTap?> launchResponse();
  Future<Permissions> permissions();
  Future<void> requestNotifications();
  Future<void> requestExactAlarms();
  Future<void> requestFullScreen();

  /// Android's ringtone picker on alarm sounds; null when cancelled.
  Future<PickedSound?> pickAlarmSound(String? current);

  /// Plays [uri] (null: default alarm sound) at the alarm volume.
  Future<void> playAlarmSound(String? uri);
  Future<void> stopAlarmSound();

  /// Replaces all weekly reminders by the current plan; skips occurrences already handled.
  Future<void> sync({
    required List<IntakeWithDrugs> intakes,
    required List<HistoryEntry> history,
    required ReminderLevel globalLevel,
    required ReminderTexts texts,
    AlarmSound alarmSound = AlarmSound.systemDefault,
  });

  /// Replaces all appointment reminders by the current plan.
  Future<void> syncAppointments(
    List<Appointment> appointments,
    AppointmentTexts texts,
  );

  /// Replaces all renewal reminders by the current plan.
  Future<void> syncRenewals(List<RenewalReminder> plan, RenewalTexts texts);

  /// Replaces the end-of-pill-box reminders by [fireAts].
  Future<void> syncPillBox(List<DateTime> fireAts, PillBoxTexts texts);

  /// Replaces the rescue dose check reminder by one at [fireAt] (none when null).
  Future<void> syncRescueCheck(DateTime? fireAt, RescueTexts texts);

  /// The phone's current time zone, null when unknown.
  Future<PhoneZone?> phoneZone();

  /// Keeps the time zone notification ready; none when [notice] is null.
  Future<void> saveZoneNotice(ZoneNotice? notice);

  /// The home time is kept in the current zone: no more notification for it.
  Future<void> zoneAnswered();

  /// Whether the time zone notification was tapped since the last call.
  Future<bool> takeZoneQuestion();

  /// Rings again [postponeDelay] from now, see [postponedReminders].
  Future<void> postpone(
    IntakeWithDrugs intake,
    DateTime scheduled,
    ReminderLevel level,
    ReminderTexts texts, {
    AlarmSound alarmSound = AlarmSound.systemDefault,
  });
}

/// Whether a refused notification request means Android did not show its
/// dialog at all (refused for good): asked before, and Android's rationale flag
/// false before and after. After a first refusal it turns true; after a second
/// one it was true before; a first dialog closed without answer leaves it false.
bool openSettingsAfterRefusal({
  required bool askedBefore,
  required bool before,
  required bool after,
}) => askedBefore && !before && !after;

const actionView = 'view';
const actionTaken = 'taken';
const actionPostpone = 'postpone';

/// Sets the local zone to the phone's [identifier]; true when it changed.
/// An identifier missing from the zone database keeps the current zone.
bool applyLocalZone(String identifier) {
  if (tz.local.name == identifier) return false;
  try {
    tz.setLocalLocation(tz.getLocation(identifier));
    return true;
  } on tz.LocationNotFoundException {
    return false;
  }
}

class AndroidReminders implements Reminders {
  final _plugin = FlutterLocalNotificationsPlugin();
  static const _settings = MethodChannel('neovie/settings');
  final _responses = StreamController<NotificationTap>.broadcast();

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  Future<void> init() async {
    tzdata.initializeTimeZones();
    await _refreshZone();
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@drawable/ic_notification'),
      ),
      onDidReceiveNotificationResponse: (r) {
        final answer = decodeNotification(
          r.payload,
          r.actionId,
          DateTime.now(),
        );
        if (answer != null) _responses.add(answer);
      },
    );
  }

  @override
  Stream<NotificationTap> get responses => _responses.stream;

  @override
  Future<NotificationTap?> launchResponse() async {
    final details = await _plugin.getNotificationAppLaunchDetails();
    final r = details?.notificationResponse;
    if (details?.didNotificationLaunchApp != true || r == null) return null;
    return decodeNotification(r.payload, r.actionId, DateTime.now());
  }

  @override
  Future<Permissions> permissions() async => Permissions(
    notifications: await _android?.areNotificationsEnabled() ?? false,
    exactAlarms: await _android?.canScheduleExactNotifications() ?? false,
    fullScreen:
        await _settings.invokeMethod<bool>('canUseFullScreenIntent') ?? true,
  );

  /// Asks Android; once it no longer shows its dialog, opens the app's notification settings.
  @override
  Future<void> requestNotifications() async {
    final askedBefore =
        await _settings.invokeMethod<bool>('notificationAskedBefore') ?? false;
    final before = await _rationale();
    final granted = await _android?.requestNotificationsPermission();
    if (granted == true || await _android?.areNotificationsEnabled() == true) {
      return;
    }
    if (!openSettingsAfterRefusal(
      askedBefore: askedBefore,
      before: before,
      after: await _rationale(),
    )) {
      return;
    }
    await _settings.invokeMethod<void>('openNotificationSettings');
  }

  Future<bool> _rationale() async =>
      await _settings.invokeMethod<bool>('notificationRationale') ?? false;

  @override
  Future<void> requestExactAlarms() async =>
      _android?.requestExactAlarmsPermission();

  @override
  /// Opens Android's « Alarme en plein écran » page for Néovie (the plugin
  /// call did nothing when already allowed, or when a request was pending).
  Future<void> requestFullScreen() =>
      _settings.invokeMethod<void>('openFullScreenSettings');

  @override
  Future<PickedSound?> pickAlarmSound(String? current) async {
    final picked = await _settings.invokeMapMethod<String, String?>(
      'pickAlarmSound',
      {'current': current},
    );
    return picked == null ? null : PickedSound(picked['uri'], picked['title']);
  }

  @override
  Future<void> playAlarmSound(String? uri) =>
      _settings.invokeMethod<void>('playAlarmSound', {'uri': uri});

  @override
  Future<void> stopAlarmSound() =>
      _settings.invokeMethod<void>('stopAlarmSound');

  @override
  Future<PhoneZone?> phoneZone() async {
    final id = (await FlutterTimezone.getLocalTimezone()).identifier;
    final city = await _settings.invokeMethod<String>('zoneCity', {'id': id});
    return (id: id, city: city ?? zoneCity(id));
  }

  @override
  Future<void> saveZoneNotice(ZoneNotice? notice) =>
      _settings.invokeMethod<void>('saveZoneNotice', {
        'zone': notice?.zone,
        'title': notice?.title,
        'text': notice?.text,
        'channel': notice?.channel,
      });

  @override
  Future<void> zoneAnswered() => _settings.invokeMethod<void>('zoneAnswered');

  @override
  Future<bool> takeZoneQuestion() async =>
      await _settings.invokeMethod<bool>('takeZoneQuestion') ?? false;

  /// Removes the alarm channels of previously picked sounds.
  Future<void> _deleteOldAlarmChannels(AlarmSound sound) async {
    final android = _android;
    if (android == null) return;
    for (final c
        in await android.getNotificationChannels() ??
            const <AndroidNotificationChannel>[]) {
      if (c.id.startsWith(AlarmSound.channelPrefix) &&
          c.id != sound.channelId) {
        await android.deleteNotificationChannel(channelId: c.id);
      }
    }
  }

  /// The phone's zone can change while the app runs (travel, settings):
  /// re-read at each sync, as the weekly reminders are set in local time.
  Future<void> _refreshZone() async =>
      applyLocalZone((await FlutterTimezone.getLocalTimezone()).identifier);

  @override
  Future<void> sync({
    required List<IntakeWithDrugs> intakes,
    required List<HistoryEntry> history,
    required ReminderLevel globalLevel,
    required ReminderTexts texts,
    AlarmSound alarmSound = AlarmSound.systemDefault,
  }) async {
    await _refreshZone();
    await _deleteOldAlarmChannels(alarmSound);
    final plan = planReminders(intakes, globalLevel, now: DateTime.now());
    final intakesById = {for (final p in intakes) p.intake.id: p};
    // A reminder still displayed (an alarm keeps ringing) is removed once its intake is settled.
    for (final active in await _plugin.getActiveNotifications()) {
      final intakeId = int.tryParse(active.tag ?? '');
      if (intakeId == null) continue;
      if (cancelDisplayedReminder(
        intakesById[intakeId],
        history,
        DateTime.now(),
      )) {
        await _plugin.cancel(id: active.id ?? 0, tag: active.tag);
      }
    }
    final ids = plan.map((r) => r.id).toSet();
    for (final pending in await _plugin.pendingNotificationRequests()) {
      if (pending.id >= appointmentIdBase) continue;
      final obsolete = isPostponeId(pending.id)
          ? cancelPostponedReminder(pending.payload, intakesById, history)
          : !ids.contains(pending.id);
      if (obsolete) await _plugin.cancel(id: pending.id);
    }
    final mode = await _mode();
    final now = DateTime.now();
    for (final r in plan) {
      final intake = intakesById[r.intakeId]!;
      if (r.at case final at?) {
        if (occurrenceHandled(intake, at, history)) {
          await _plugin.cancel(id: r.id);
          continue;
        }
        await _plugin.zonedSchedule(
          id: r.id,
          scheduledDate: _inHomeZone(at.add(r.offset), r.home),
          notificationDetails: _details(
            r.level,
            intake,
            texts,
            alarmSound,
            finalRepeat: r.rank == repeatCount,
          ),
          androidScheduleMode: mode,
          title: texts.title(r.rank, at, r.home),
          body: r.last ? texts.lastBody : texts.body,
          payload: datedPayload(r.intakeId, at),
        );
        continue;
      }
      // Planned once when it can't repeat: the next sync makes it weekly again.
      final (:at, :repeats) = plannedOccurrence(
        r,
        now,
        handled: (at) => occurrenceHandled(intake, at, history),
      );
      await _plugin.zonedSchedule(
        id: r.id,
        scheduledDate: _inHomeZone(at.add(r.offset), r.home),
        notificationDetails: _details(
          r.level,
          intake,
          texts,
          alarmSound,
          finalRepeat: r.rank == repeatCount,
        ),
        androidScheduleMode: mode,
        title: texts.title(r.rank, at, r.home),
        body: texts.body,
        payload: repeats ? weeklyPayload(r) : datedPayload(r.intakeId, at),
        matchDateTimeComponents: repeats
            ? DateTimeComponents.dayOfWeekAndTime
            : null,
      );
    }
  }

  /// Android repeats a reminder in the zone of its date.
  tz.TZDateTime _inHomeZone(DateTime at, HomeTime home) => tz.TZDateTime.from(
    at,
    tz.timeZoneDatabase.locations[home.zone] ?? tz.local,
  );

  @override
  Future<void> syncAppointments(
    List<Appointment> appointments,
    AppointmentTexts texts,
  ) async {
    await _refreshZone();
    final plan = planAppointmentReminders(appointments, DateTime.now());
    final ids = plan.map((r) => r.id).toSet();
    for (final pending in await _plugin.pendingNotificationRequests()) {
      if (pending.id >= appointmentIdBase &&
          pending.id < renewalIdBase &&
          !ids.contains(pending.id)) {
        await _plugin.cancel(id: pending.id);
      }
    }
    final mode = await _mode();
    for (final r in plan) {
      final body = texts.body(r);
      await _plugin.zonedSchedule(
        id: r.id,
        scheduledDate: tz.TZDateTime.from(r.fireAt, tz.local),
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            'appointments_v1',
            texts.channel,
            color: notificationColor,
            groupKey: notificationGroup,
            importance: Importance.high,
            priority: Priority.high,
            category: AndroidNotificationCategory.event,
            visibility: NotificationVisibility.private,
            styleInformation: BigTextStyleInformation(body),
          ),
        ),
        androidScheduleMode: mode,
        title: texts.title(r),
        body: body,
        payload: 'a|${r.appointment.id}',
      );
    }
  }

  @override
  Future<void> syncRenewals(
    List<RenewalReminder> plan,
    RenewalTexts texts,
  ) async {
    await _refreshZone();
    final ids = plan.map((r) => r.id).toSet();
    for (final pending in await _plugin.pendingNotificationRequests()) {
      if (pending.id >= renewalIdBase &&
          pending.id < pillBoxIdBase &&
          !ids.contains(pending.id)) {
        await _plugin.cancel(id: pending.id);
      }
    }
    for (final r in plan) {
      final body = texts.body(r);
      await _plugin.zonedSchedule(
        id: r.id,
        scheduledDate: tz.TZDateTime.from(r.fireAt, tz.local),
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            'renewals_v1',
            texts.channel,
            color: notificationColor,
            groupKey: notificationGroup,
            importance: Importance.defaultImportance,
            category: AndroidNotificationCategory.reminder,
            visibility: NotificationVisibility.private,
            styleInformation: BigTextStyleInformation(body),
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        title: texts.title(r),
        body: body,
        // One drug: its sheet; several: the drug list (id 0).
        payload: 'r|${{for (final i in r.items) i.drug.id}.singleOrNull ?? 0}',
        // Repeating dates start from "now": daily only once the box has ended.
        matchDateTimeComponents:
            r.kind == RenewalKind.ended &&
                r.fireAt.difference(DateTime.now()) <= const Duration(days: 1)
            ? DateTimeComponents.time
            : null,
      );
    }
  }

  @override
  Future<void> syncRescueCheck(DateTime? fireAt, RescueTexts texts) async {
    await _refreshZone();
    await _plugin.cancel(id: rescueCheckId);
    if (fireAt == null) return;
    await _plugin.zonedSchedule(
      id: rescueCheckId,
      scheduledDate: tz.TZDateTime.from(
        fireAt.isAfter(DateTime.now())
            ? fireAt
            : DateTime.now().add(const Duration(minutes: 1)),
        tz.local,
      ),
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          'rescue_v1',
          texts.channel,
          color: notificationColor,
          groupKey: notificationGroup,
          importance: Importance.defaultImportance,
          category: AndroidNotificationCategory.reminder,
          visibility: NotificationVisibility.private,
          styleInformation: BigTextStyleInformation(texts.body),
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      title: texts.title,
      body: texts.body,
      payload: 's',
    );
  }

  @override
  Future<void> syncPillBox(List<DateTime> fireAts, PillBoxTexts texts) async {
    await _refreshZone();
    for (final pending in await _plugin.pendingNotificationRequests()) {
      if (pending.id >= pillBoxIdBase && pending.id < rescueCheckId) {
        await _plugin.cancel(id: pending.id);
      }
    }
    for (final (i, at) in fireAts.indexed) {
      await _plugin.zonedSchedule(
        id: pillBoxIdBase + i,
        scheduledDate: tz.TZDateTime.from(at, tz.local),
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            'pill_box_v1',
            texts.channel,
            color: notificationColor,
            groupKey: notificationGroup,
            importance: Importance.defaultImportance,
            category: AndroidNotificationCategory.reminder,
            visibility: NotificationVisibility.private,
            tag: 'pillbox',
            actions: [
              AndroidNotificationAction(
                'prepare',
                texts.prepare,
                showsUserInterface: true,
              ),
              AndroidNotificationAction(
                actionLater,
                texts.later,
                cancelNotification: true,
              ),
            ],
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        title: texts.title,
        body: texts.body,
        payload: 'k',
      );
    }
  }

  @override
  Future<void> postpone(
    IntakeWithDrugs intake,
    DateTime scheduled,
    ReminderLevel level,
    ReminderTexts texts, {
    AlarmSound alarmSound = AlarmSound.systemDefault,
  }) async {
    final p = intake.intake;
    final plan = postponedReminders(p.id, level, DateTime.now());
    // Same id and tag as the postponed reminder: it replaces this one when it rings.
    await _plugin.show(
      id: postponeId(p.id),
      title: texts.title(0, scheduled, intake.home),
      body: texts.postponedBody(plan.first.at),
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          'postponed_v1',
          texts.postponedChannel,
          color: notificationColor,
          groupKey: notificationGroup,
          importance: Importance.low,
          priority: Priority.low,
          category: AndroidNotificationCategory.reminder,
          visibility: NotificationVisibility.public,
          actions: [
            AndroidNotificationAction(
              actionView,
              texts.actionView,
              showsUserInterface: true,
            ),
            AndroidNotificationAction(
              actionTaken,
              texts.actionTaken,
              showsUserInterface: true,
            ),
          ],
          tag: '${p.id}',
        ),
      ),
      payload: datedPayload(p.id, scheduled),
    );
    final mode = await _mode();
    for (final r in plan) {
      await _plugin.zonedSchedule(
        id: r.id,
        scheduledDate: tz.TZDateTime.from(r.at, tz.local),
        notificationDetails: _details(
          level,
          intake,
          texts,
          alarmSound,
          finalRepeat: r.rank == repeatCount,
        ),
        androidScheduleMode: mode,
        title: texts.title(r.rank, scheduled, intake.home),
        body: texts.body,
        payload: datedPayload(p.id, scheduled),
      );
    }
  }

  Future<AndroidScheduleMode> _mode() async =>
      await _android?.canScheduleExactNotifications() == true
      ? AndroidScheduleMode.alarmClock
      : AndroidScheduleMode.inexactAllowWhileIdle;

  NotificationDetails _details(
    ReminderLevel level,
    IntakeWithDrugs intake,
    ReminderTexts texts,
    AlarmSound alarmSound, {
    bool finalRepeat = false,
  }) {
    final actions = [
      AndroidNotificationAction(
        actionView,
        texts.actionView,
        showsUserInterface: true,
      ),
      AndroidNotificationAction(
        actionTaken,
        texts.actionTaken,
        showsUserInterface: true,
      ),
      AndroidNotificationAction(
        actionPostpone,
        texts.actionPostpone,
        showsUserInterface: true,
      ),
    ];
    final style = BigTextStyleInformation(texts.body);
    // The last re-reminder of an alarm stays displayed, silent after its sound.
    if (level == ReminderLevel.alarm && !finalRepeat) {
      return NotificationDetails(
        android: AndroidNotificationDetails(
          alarmSound.channelId,
          texts.alarmsChannel,
          color: notificationColor,
          groupKey: notificationGroup,
          importance: Importance.max,
          priority: Priority.max,
          category: AndroidNotificationCategory.alarm,
          fullScreenIntent: true,
          audioAttributesUsage: AudioAttributesUsage.alarm,
          sound: UriAndroidNotificationSound(alarmSound.soundUri),
          // FLAG_INSISTENT: the sound loops until the notification is handled,
          // or removed after [alarmLoop] (never an endless alarm, e.g. driving).
          additionalFlags: Int32List.fromList([4]),
          timeoutAfter: alarmLoop.inMilliseconds,
          visibility: NotificationVisibility.public,
          styleInformation: style,
          actions: actions,
          tag: '${intake.intake.id}',
        ),
      );
    }
    return NotificationDetails(
      android: AndroidNotificationDetails(
        'reminders_v1',
        texts.remindersChannel,
        color: notificationColor,
        groupKey: notificationGroup,
        importance: Importance.high,
        priority: Priority.high,
        category: AndroidNotificationCategory.reminder,
        visibility: NotificationVisibility.public,
        styleInformation: style,
        actions: actions,
        tag: '${intake.intake.id}',
      ),
    );
  }
}

/// No-op implementation for tests and unsupported platforms.
class NoopReminders implements Reminders {
  final _responses = StreamController<NotificationTap>.broadcast();
  final syncs = <List<WeeklyReminder>>[];

  void simulate(NotificationTap r) => _responses.add(r);

  @override
  Stream<NotificationTap> get responses => _responses.stream;
  @override
  Future<NotificationTap?> launchResponse() async => null;
  @override
  Future<Permissions> permissions() async =>
      const Permissions(notifications: true, exactAlarms: true);
  @override
  Future<void> requestNotifications() async {}
  @override
  Future<void> requestExactAlarms() async {}
  @override
  Future<void> requestFullScreen() async {}
  @override
  Future<void> sync({
    required List<IntakeWithDrugs> intakes,
    required List<HistoryEntry> history,
    required ReminderLevel globalLevel,
    required ReminderTexts texts,
    AlarmSound alarmSound = AlarmSound.systemDefault,
  }) async => syncs.add(planReminders(intakes, globalLevel));
  final appointmentSyncs = <List<AppointmentReminder>>[];
  @override
  Future<void> syncAppointments(
    List<Appointment> appointments,
    AppointmentTexts texts,
  ) async => appointmentSyncs.add(
    planAppointmentReminders(appointments, DateTime.now()),
  );
  final renewalSyncs = <List<RenewalReminder>>[];
  @override
  Future<void> syncRenewals(
    List<RenewalReminder> plan,
    RenewalTexts texts,
  ) async => renewalSyncs.add(plan);
  final pillBoxSyncs = <List<DateTime>>[];
  final rescueSyncs = <DateTime?>[];
  @override
  Future<void> syncRescueCheck(DateTime? fireAt, RescueTexts texts) async =>
      rescueSyncs.add(fireAt);
  @override
  Future<void> syncPillBox(List<DateTime> fireAts, PillBoxTexts texts) async =>
      pillBoxSyncs.add(fireAts);
  @override
  Future<void> postpone(
    IntakeWithDrugs intake,
    DateTime scheduled,
    ReminderLevel level,
    ReminderTexts texts, {
    AlarmSound alarmSound = AlarmSound.systemDefault,
  }) async {}
  PhoneZone? zone;
  final zoneNotices = <ZoneNotice?>[];
  var zoneAnswers = 0;
  var zoneTapped = false;
  @override
  Future<PhoneZone?> phoneZone() async => zone;
  @override
  Future<void> saveZoneNotice(ZoneNotice? notice) async =>
      zoneNotices.add(notice);
  @override
  Future<void> zoneAnswered() async => zoneAnswers++;
  @override
  Future<bool> takeZoneQuestion() async {
    final tapped = zoneTapped;
    zoneTapped = false;
    return tapped;
  }

  final played = <String?>[];
  @override
  Future<PickedSound?> pickAlarmSound(String? current) async => nextPick;
  PickedSound? nextPick;
  @override
  Future<void> playAlarmSound(String? uri) async => played.add(uri);
  @override
  Future<void> stopAlarmSound() async {}
}

/// Payload of a dated reminder: the exact occurrence.
String datedPayload(int intakeId, DateTime scheduled) =>
    'd|$intakeId|${scheduled.millisecondsSinceEpoch}';

/// Payload of a weekly reminder: its weekday and time in the home zone.
String weeklyPayload(WeeklyReminder r) =>
    ['p', r.intakeId, r.weekday, r.minutes, ?r.home.zone].join('|');

/// Weekly payloads carry the weekday and time: the occurrence is the latest one not after [now].
NotificationTap? decodeNotification(
  String? payload,
  String? action,
  DateTime now,
) {
  final parts = payload?.split('|');
  if (parts case ['r', final id]) {
    return switch (int.tryParse(id)) {
      final drugId? => DrugTap(drugId),
      null => null,
    };
  }
  // « Plus tard »: the next day's reminder is already planned.
  if (parts case ['s']) return const RescueTap();
  if (parts case ['k']) {
    return action == actionLater ? null : const PillBoxTap();
  }
  if (parts case ['a', final id]) {
    return switch (int.tryParse(id)) {
      final appointmentId? => AppointmentTap(appointmentId),
      null => null,
    };
  }
  if (parts case ['d', final id, final ms]) {
    return switch ((int.tryParse(id), int.tryParse(ms))) {
      (final intakeId?, final millis?) => ReminderResponse(
        intakeId,
        DateTime.fromMillisecondsSinceEpoch(millis),
        action,
      ),
      _ => null,
    };
  }
  return switch (parts) {
    ['p', final id, final weekday, final minutes, ...final zone]
        when zone.length < 2 =>
      _weeklyResponse(
        int.tryParse(id),
        int.tryParse(weekday),
        int.tryParse(minutes),
        zone.isEmpty ? HomeTime.phone : HomeTime.of(zone.single),
        action,
        now,
      ),
    _ => null,
  };
}

ReminderResponse? _weeklyResponse(
  int? intakeId,
  int? weekday,
  int? minutes,
  HomeTime home,
  String? action,
  DateTime now,
) {
  if (intakeId == null || weekday == null || minutes == null) return null;
  final today = home.dayOf(now);
  for (var i = 0; i <= 7; i++) {
    final day = addDays(today, -i);
    final scheduled = home.at(day, minutes);
    if (day.weekday == weekday && !scheduled.isAfter(now)) {
      return ReminderResponse(intakeId, scheduled, action);
    }
  }
  return null;
}
