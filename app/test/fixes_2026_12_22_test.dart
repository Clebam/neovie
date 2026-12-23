import 'dart:io';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neovie/app.dart';
import 'package:neovie/data/backup.dart';
import 'package:neovie/data/database.dart';
import 'package:neovie/data/database_key.dart';
import 'package:neovie/data/providers.dart';
import 'package:neovie/data/suggestions.dart';
import 'package:neovie/domain/gs1.dart';
import 'package:neovie/domain/parameters.dart';
import 'package:neovie/reminders/providers.dart';
import 'package:neovie/reminders/service.dart';
import 'package:neovie/ui/appointments_screen.dart';
import 'package:neovie/ui/box_scan_screen.dart';
import 'package:neovie/ui/contacts_ui.dart';
import 'package:neovie/ui/measurement_chart.dart';

/// Test pass of 22/12/2026, one test per fix or gap found.
class _FailingLaunch extends NoopReminders {
  @override
  Future<NotificationTap?> launchResponse() =>
      Future.error(PlatformException(code: 'broken'));
}

void main() {
  const cip = '3400935875723';
  const gs = '\u001d';

  group('codes', () {
    test('a code too long to be linked is not offered', () {
      expect(linkableCode(' 3760001234567 '), '3760001234567');
      expect(linkableCode('a' * 64), 'a' * 64);
      expect(linkableCode('https://example.org/${'a' * 64}'), isNull);
      expect(linkableCode('  '), isNull);
    });

    test('damaged GS1 codes never throw', () {
      expect(parseBoxCode('010${cip}10AB12$gs')?.batch, 'AB12');
      for (final raw in [
        '010${cip}17',
        '010${cip}1728',
        '010${cip}10',
        '010$cip$gs$gs$gs',
        '\u0000\u0001\u0002',
        '010${cip}10${'A' * 10000}',
        'A' * 10000,
      ]) {
        expect(() => parseBoxCode(raw), returnsNormally, reason: raw);
      }
    });
  });

  test('the dialer gets the first number only', () {
    expect(dialable('01 23 45 67 89 poste 12'), '0123456789');
    expect(dialable('01 23 45 67 89 / 06 12 34 56 78'), '0123456789');
    expect(dialable('01/23/45/67/89'), '0123456789');
    expect(dialable('(+33) (0)1 23 45 67 89'), '+33123456789');
    expect(dialable('+33 1 23 45 67 89 - 06 12 34 56 78'), '+33123456789');
    expect(dialable('+32 2 555 12 12'), '+3225551212');
    expect(dialable('0033 1 23 45 67 89'), '0033123456789');
    expect(dialable('01\u00a023\u202f45 67 89'), '0123456789');
    expect(dialable('15'), '15');
    expect(dialable('voir carnet'), '');
  });

  test('a reminder is at most one year before the appointment', () {
    expect(reminderMinutes('3', ReminderUnit.days), 3 * 24 * 60);
    expect(reminderMinutes('365', ReminderUnit.days), 365 * 24 * 60);
    expect(reminderMinutes('366', ReminderUnit.days), isNull);
    expect(reminderMinutes('9223372036854775807', ReminderUnit.days), isNull);
    expect(reminderMinutes('0', ReminderUnit.hours), isNull);
    expect(reminderMinutes('abc', ReminderUnit.hours), isNull);
  });

  test('database keys are 256 random bits', () {
    final keys = {for (var i = 0; i < 1000; i++) newDatabaseKey()};
    expect(keys, hasLength(1000));
    expect(keys.every(RegExp(r'^[0-9a-f]{64}$').hasMatch), isTrue);
  });

  test('an exported backup is encrypted and leaves no other file', () async {
    final dir = await Directory.systemTemp.createTemp('neovie_export');
    addTearDown(() => dir.delete(recursive: true));
    final db = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    addTearDown(db.close);
    final file = File('${dir.path}/export.neovie');
    await exportBackup(db, file, 'mot de passe');
    final head = String.fromCharCodes((await file.readAsBytes()).take(15));
    expect(head, isNot('SQLite format 3'));
    expect(dir.listSync().map((f) => f.path), [file.path]);
  });

  test('two values at once, or equal values, stay on the chart', () {
    final at = DateTime(2026, 12, 1);
    Measurement m(double v) => Measurement(
      id: 0,
      parameter: 'x',
      value: v,
      measuredAt: at,
      recordedAt: at,
    );
    final unit = catalogParameter('creatinine')!.unit('mg/dL');
    final points = chartPoints([m(88.42), m(88.42)], unit, ChartPeriod.all, at);
    expect(points, hasLength(2));
  });

  group('app', () {
    late AppDatabase db;
    setUp(() {
      db = AppDatabase(
        DatabaseConnection(
          NativeDatabase.memory(),
          closeStreamsSynchronously: true,
        ),
      );
    });
    tearDown(() => db.close());

    Future<int> seed() async {
      final drug = await db.addDrug(DrugsCompanion.insert(name: 'Gammazol'));
      return db.saveIntake(
        IntakesCompanion.insert(label: 'Matin', minutes: 480),
        [(drugId: drug, dose: '3', parts: null)],
        now: DateTime(2026, 12, 1),
      );
    }

    Future<void> launch(WidgetTester tester, NoopReminders reminders) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
            remindersProvider.overrideWithValue(reminders),
            drugCatalogProvider.overrideWithValue(DrugCatalog.empty),
            clockProvider.overrideWithValue(() => DateTime(2026, 12, 7, 8, 5)),
          ],
          child: const NeovieApp(),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('a failing launch notification does not stop the app', (
      tester,
    ) async {
      await seed();
      await launch(tester, _FailingLaunch());
      expect(tester.takeException(), isNull);
      expect(find.textContaining('Gammazol'), findsWidgets);
    });

    testWidgets('the same « Pris » handled twice records one entry', (
      tester,
    ) async {
      final id = await seed();
      final reminders = NoopReminders();
      await launch(tester, reminders);
      final tap = ReminderResponse(id, DateTime(2026, 12, 7, 8), actionTaken);
      reminders
        ..simulate(tap)
        ..simulate(tap);
      await tester.pump();
      await tester.pumpAndSettle();
      final rows = await tester.runAsync(() => db.select(db.history).get());
      expect(rows, hasLength(1));
    });

    testWidgets('one changed intake replans the reminders once', (
      tester,
    ) async {
      final id = await seed();
      final reminders = NoopReminders();
      await launch(tester, reminders);
      await tester.pump(const Duration(seconds: 1));
      reminders.syncs.clear();
      await tester.runAsync(
        () => db.saveIntake(
          IntakesCompanion(id: Value(id), minutes: const Value(540)),
          const [],
          now: DateTime(2026, 12, 7),
        ),
      );
      await tester.pumpAndSettle(const Duration(milliseconds: 100));
      await tester.pump(const Duration(seconds: 1));
      expect(reminders.syncs, hasLength(1));
    });
  });
}
