import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neovie/data/database.dart';
import 'package:neovie/domain/appointments.dart';
import 'package:neovie/domain/day.dart';
import 'package:neovie/domain/renewal.dart';
import 'package:neovie/reminders/service.dart';
import 'package:timezone/data/latest.dart' as tzdata;

import 'rhythm_helper.dart';

void main() {
  final messenger =
      TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;
  const plugin = MethodChannel('dexterous.com/flutter/local_notifications');
  const zone = MethodChannel('flutter_timezone');
  final posted = <Map<Object?, Object?>>[];

  setUp(() {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    AndroidFlutterLocalNotificationsPlugin.registerWith();
    tzdata.initializeTimeZones();
    posted.clear();
    messenger.setMockMethodCallHandler(
      zone,
      (_) async => {'identifier': 'Europe/Paris'},
    );
    messenger.setMockMethodCallHandler(plugin, (call) async {
      if (call.method == 'zonedSchedule' || call.method == 'show') {
        posted.add((call.arguments as Map)['platformSpecifics'] as Map);
      }
      return switch (call.method) {
        'pendingNotificationRequests' ||
        'getActiveNotifications' ||
        'getNotificationChannels' => <Object?>[],
        'canScheduleExactNotifications' => true,
        _ => null,
      };
    });
  });
  tearDown(() {
    debugDefaultTargetPlatformOverride = null;
    messenger.setMockMethodCallHandler(plugin, null);
    messenger.setMockMethodCallHandler(zone, null);
  });

  test('every notification carries the group of the app', () async {
    final reminders = AndroidReminders();
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    final intake = withRhythm(
      Intake(
        id: 1,
        label: 'P1',
        minutes: 480,
        createdAt: DateTime(2026, 12, 7),
        active: true,
      ),
      const Rhythm(weekdays: everyDay),
    );
    final due = IntakeWithDrugs(intake, [
      IntakeLine(
        lineOf(intake, id: 11, drugId: 1, dose: '1'),
        const Drug(
          id: 1,
          name: 'M1',
          active: true,
          cleared: false,
          asNeeded: false,
        ),
        const [],
      ),
    ]);
    final texts = ReminderTexts(
      title: (_, _, _) => 't',
      body: 'b',
      lastBody: 'b',
      actionView: 'v',
      actionTaken: 'a',
      actionPostpone: 'p',
      postponedBody: (_) => 'b',
      remindersChannel: 'c',
      alarmsChannel: 'c',
      postponedChannel: 'c',
    );

    for (final level in ReminderLevel.values) {
      await reminders.sync(
        intakes: [due],
        history: const [],
        globalLevel: level,
        texts: texts,
      );
    }
    await reminders.postpone(due, tomorrow, ReminderLevel.values.last, texts);
    await reminders.syncPillBox(
      [tomorrow],
      const PillBoxTexts(
        title: 't',
        body: 'b',
        prepare: 'p',
        later: 'l',
        channel: 'c',
      ),
    );
    await reminders.syncRescueCheck(
      tomorrow,
      const RescueTexts(title: 't', body: 'b', channel: 'c'),
    );
    await reminders.syncRenewals([
      (
        id: renewalIdBase,
        fireAt: tomorrow,
        items: const [],
        kind: RenewalKind.values.first,
      ),
    ], RenewalTexts(title: (_) => 't', body: (_) => 'b', channel: 'c'));
    await reminders.syncAppointments([
      Appointment(
        id: 1,
        kind: AppointmentKind.followUp,
        at: tomorrow.add(const Duration(days: 1)),
        reminders: '60',
        beforeIntake: false,
        resultsHandled: false,
      ),
    ], AppointmentTexts(title: (_) => 't', body: (_) => 'b', channel: 'c'));

    expect(posted.map((p) => p['channelId']).toSet(), hasLength(7));
    expect(posted.map((p) => p['groupKey']).toSet(), {notificationGroup});
  });
}
