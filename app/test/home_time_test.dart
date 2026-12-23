import 'package:flutter_test/flutter_test.dart';
import 'package:neovie/data/database.dart';
import 'package:neovie/domain/day.dart';
import 'package:neovie/domain/reminders.dart';
import 'package:neovie/reminders/service.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import 'rhythm_helper.dart';

/// Valid whatever the time zone of the machine: `TZ=Pacific/Auckland` too.
void main() {
  tzdata.initializeTimeZones();

  final paris = HomeTime.of('Europe/Paris');

  /// Instant shown as [hour]:[minute] by a clock in [zone].
  DateTime clock(
    String zone,
    int y,
    int m,
    int d,
    int hour, [
    int minute = 0,
  ]) => DateTime.fromMillisecondsSinceEpoch(
    tz.TZDateTime(
      tz.getLocation(zone),
      y,
      m,
      d,
      hour,
      minute,
    ).millisecondsSinceEpoch,
  );

  IntakeWithDrugs intake(
    int minutes,
    HomeTime home, {
    int id = 1,
    Rhythm rhythm = Rhythm.daily,
  }) {
    final intake = withRhythm(
      Intake(
        id: id,
        label: '',
        minutes: minutes,
        active: true,
        createdAt: DateTime(2026),
      ),
      rhythm,
    );
    const drug = Drug(
      id: 1,
      name: 'Exemplium',
      active: true,
      cleared: false,
      asNeeded: false,
    );
    return IntakeWithDrugs(intake, [
      IntakeLine(lineOf(intake, id: id, drugId: 1, dose: '1'), drug, const []),
    ], home: home);
  }

  test('the times stay those of Paris all year, clock changes included', () {
    for (
      var day = DateTime(2026);
      day.isBefore(DateTime(2028));
      day = addDays(day, 1)
    ) {
      for (final minutes in [0, 8 * 60, 20 * 60, 23 * 60 + 50]) {
        final at = paris.at(day, minutes);
        expect(
          at,
          clock(
            'Europe/Paris',
            day.year,
            day.month,
            day.day,
            minutes ~/ 60,
            minutes % 60,
          ),
        );
        expect(paris.dayOf(at), day);
        final wall = paris.wallTime(at);
        expect(wall.hour * 60 + wall.minute, minutes);
      }
    }
  });

  test('without a home, the times are those of the phone', () {
    final at = HomeTime.phone.at(DateTime(2026, 7, 14), 8 * 60);
    expect(at, DateTime(2026, 7, 14, 8));
    expect(HomeTime.phone.differsAt(at), isFalse);
    expect(HomeTime.phone.cityAt(at), isNull);
  });

  test('the clock changes of the phone are no time difference', () {
    final phone = DateTime(2026, 1, 1).timeZoneOffset;
    if (phone != const Duration(hours: 1)) return;
    for (final month in [1, 3, 4, 7, 10, 11]) {
      expect(paris.differsAt(DateTime(2026, month, 29, 12)), isFalse);
    }
  });

  group('local time chosen in Montréal on 10/06 at 15:00', () {
    final switchAt = clock('America/Toronto', 2026, 6, 10, 15);
    final home = paris.switchedTo('America/Toronto', 'Montréal', switchAt);

    test('the doses already due keep their instant', () {
      expect(
        home.at(DateTime(2026, 6, 9), 20 * 60),
        clock('Europe/Paris', 2026, 6, 9, 20),
      );
      expect(
        home.at(DateTime(2026, 6, 10), 8 * 60),
        clock('Europe/Paris', 2026, 6, 10, 8),
      );
      expect(home.cityAt(clock('Europe/Paris', 2026, 6, 10, 8)), 'Paris');
    });

    test('the 20:00 of Paris had passed: no second one the same day', () {
      // 20:00 in Paris is 14:00 in Montréal, before the switch.
      expect(
        home.at(DateTime(2026, 6, 10), 20 * 60),
        clock('Europe/Paris', 2026, 6, 10, 20),
      );
    });

    test('the next ones are local', () {
      expect(
        home.at(DateTime(2026, 6, 11), 8 * 60),
        clock('America/Toronto', 2026, 6, 11, 8),
      );
      expect(home.cityAt(clock('America/Toronto', 2026, 6, 11, 8)), 'Montréal');
      expect(home.zone, 'America/Toronto');
      expect(home.current.switches, hasLength(1));
    });

    test('back in Paris, the days before the return stay as they were', () {
      final back = home.switchedTo(
        'Europe/Paris',
        'Paris',
        clock('Europe/Paris', 2026, 6, 20, 12),
      );
      expect(
        back.at(DateTime(2026, 6, 15), 8 * 60),
        clock('America/Toronto', 2026, 6, 15, 8),
      );
      expect(
        back.at(DateTime(2026, 6, 20), 20 * 60),
        clock('Europe/Paris', 2026, 6, 20, 20),
      );
      expect(
        back.at(DateTime(2026, 6, 21), 8 * 60),
        clock('Europe/Paris', 2026, 6, 21, 8),
      );
    });

    test('is read back from the settings', () {
      final read = HomeTime.decode(home.encode());
      expect(read.switches.last.city, 'Montréal');
      expect(read.zone, home.zone);
      expect(read.switches.last.from.isAtSameMomentAs(switchAt), isTrue);
      expect(HomeTime.decode(null).zone, isNull);
      expect(HomeTime.decode('not json').zone, isNull);
      expect(HomeTime.decode('{"from":1}').zone, isNull);
    });
  });

  group('doses already past once the local time is chosen', () {
    List<String> passed(String zone, DateTime now) => [
      for (final at in passedBySwitch(
        [intake(8 * 60, paris), intake(20 * 60, paris, id: 2)],
        paris.switchedTo(zone, zone, now),
        now,
      ))
        tz.TZDateTime.from(
          at,
          tz.getLocation(zone),
        ).toString().substring(0, 16),
    ];

    test('towards the west, nothing is lost', () {
      expect(
        passed('America/Toronto', clock('America/Toronto', 2026, 6, 10, 10)),
        isEmpty,
      );
    });

    test('towards the east, the 08:00 passed in the plane', () {
      // 14:00 in Auckland is 04:00 in Paris: 08:00 Paris was still to come.
      expect(
        passed('Pacific/Auckland', clock('Pacific/Auckland', 2026, 6, 10, 14)),
        ['2026-06-10 08:00'],
      );
    });

    test('one hour east, before the dose', () {
      expect(
        passed('Europe/Athens', clock('Europe/Athens', 2026, 6, 10, 7, 30)),
        isEmpty,
      );
    });

    test('one hour east, between the two times', () {
      expect(
        passed('Europe/Athens', clock('Europe/Athens', 2026, 6, 10, 8, 30)),
        ['2026-06-10 08:00'],
      );
    });
  });

  group('reminders of Paris times', () {
    WeeklyReminder reminder(
      HomeTime home, {
      int weekday = DateTime.wednesday,
    }) => WeeklyReminder(
      id: 1,
      intakeId: 1,
      weekday: weekday,
      minutes: 8 * 60,
      rank: 0,
      level: ReminderLevel.simple,
      home: home,
    );

    test('ring at the Paris time, over a clock change', () {
      final next = nextOccurrence(
        reminder(paris, weekday: DateTime.sunday),
        clock('Europe/Paris', 2026, 10, 24, 12),
      );
      expect(next, clock('Europe/Paris', 2026, 10, 25, 8));
    });

    test('the one already handled moves to next week and does not repeat', () {
      final now = clock('Europe/Paris', 2026, 6, 10, 7);
      final (:at, :repeats) = plannedOccurrence(
        reminder(paris),
        now,
        handled: (at) => at == clock('Europe/Paris', 2026, 6, 10, 8),
      );
      expect(at, clock('Europe/Paris', 2026, 6, 17, 8));
      expect(repeats, isFalse);
    });

    test('repeat once the switch is behind', () {
      final home = paris.switchedTo(
        'America/Toronto',
        'Montréal',
        clock('America/Toronto', 2026, 6, 8, 15),
      );
      final (:at, :repeats) = plannedOccurrence(
        reminder(home),
        clock('America/Toronto', 2026, 6, 9, 12),
        handled: (_) => false,
      );
      expect(at, clock('America/Toronto', 2026, 6, 10, 8));
      expect(repeats, isTrue);
    });
  });

  test('dated reminders keep the Paris time over the clock change', () {
    final plan = planReminders(
      [
        intake(
          8 * 60,
          paris,
          rhythm: Rhythm(everyDays: 2, startOn: DateTime(2026, 3, 25)),
        ),
      ],
      ReminderLevel.simple,
      now: clock('Europe/Paris', 2026, 3, 25, 9),
    );
    final times = [for (final r in plan) r.at!];
    expect(times.take(2), [
      clock('Europe/Paris', 2026, 3, 27, 8),
      clock('Europe/Paris', 2026, 3, 29, 8),
    ]);
  });

  group('notification of a weekly reminder', () {
    final now = clock('Europe/Paris', 2026, 6, 10, 8, 5);

    test('belongs to the Paris occurrence', () {
      final tap = decodeNotification('p|1|3|480|Europe/Paris', null, now);
      expect(
        (tap as ReminderResponse).scheduled,
        clock('Europe/Paris', 2026, 6, 10, 8),
      );
    });

    test('planned by an earlier version, it follows the phone', () {
      final tap = decodeNotification('p|1|3|480', null, now);
      final scheduled = (tap as ReminderResponse).scheduled;
      expect((scheduled.weekday, scheduled.hour, scheduled.minute), (3, 8, 0));
    });
  });
}
