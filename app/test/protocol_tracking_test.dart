import 'dart:io';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neovie/data/database.dart';
import 'package:neovie/domain/appointments.dart';
import 'package:neovie/domain/parameters.dart';
import 'package:neovie/domain/tracking_summary.dart';
import 'package:neovie/ui/format.dart';

Measurement _m(double value, DateTime at, {String parameter = 'x'}) =>
    Measurement(
      id: at.millisecondsSinceEpoch ~/ 1000,
      parameter: parameter,
      value: value,
      measuredAt: at,
      recordedAt: at,
    );

void main() {
  group('E1 conversions', () {
    test('E1 a typed value is shown back as typed, in every unit', () {
      for (final p in catalogParameters) {
        for (final unit in p.units) {
          for (final x in [0.5, 1, 7.25, 98.6, 132, 1250]) {
            final typed = formatDecimal(x.toDouble(), unit.decimals);
            final canonical = unit.toCanonical(parseDecimal(typed)!);
            final m = _m(canonical, DateTime(2026, 12, 8), parameter: p.key);
            expect(
              measurementText(p, unit, m),
              '$typed\u00a0${unit.symbol}',
              reason: '${p.key} $typed ${unit.symbol}',
            );
          }
        }
      }
    });

    test('E1 switching units keeps the stored value', () {
      final creat = catalogParameter('creatinine')!;
      final stored = creat.unit('mg/dL').toCanonical(1.5);
      expect(creat.unit('µmol/L').fromCanonical(stored), closeTo(132.63, 0.01));
      expect(creat.unit('mg/dL').fromCanonical(stored), closeTo(1.5, 1e-9));
      final volume = catalogParameter('fluidIntake')!;
      expect(volume.unit('L').toCanonical(1.25), 1250);
      expect(volume.unit(null).symbol, 'L');
      final glucose = catalogParameter('glucose')!;
      expect(
        glucose
            .unit('mmol/L')
            .fromCanonical(glucose.unit('g/L').toCanonical(1)),
        closeTo(5.551, 1e-9),
      );
    });
  });

  test('16/12: limits stored by the removed « Ma zone » are deleted when '
      'the database opens', () async {
    final dir = Directory.systemTemp.createTempSync('zones');
    final file = File('${dir.path}/db.sqlite');
    var db = AppDatabase(NativeDatabase(file));
    await db
        .into(db.settings)
        .insert(
          SettingsCompanion.insert(key: 'zone.creatinine', value: ';150'),
        );
    await db.close();
    db = AppDatabase(NativeDatabase(file));
    final keys = [for (final r in await db.select(db.settings).get()) r.key];
    expect(keys.where((k) => k.startsWith('zone.')), isEmpty);
    await db.close();
    dir.deleteSync(recursive: true);
  });

  group('E3 24 h periods', () {
    test('E3 daily totals across a month change', () {
      final rows = [
        _m(500, DateTime(2026, 11, 30, 8)),
        _m(250, DateTime(2026, 11, 30, 23, 59)),
        _m(300, DateTime(2026, 12, 1, 0, 1)),
        _m(100, DateTime(2026, 11, 24, 12)),
      ];
      final totals = dailyTotals(rows, DateTime(2026, 12, 1, 10));
      expect(totals.first.day, DateTime(2026, 11, 25));
      expect(totals.last.day, DateTime(2026, 12, 1));
      expect(totals.map((t) => t.total), [
        null,
        null,
        null,
        null,
        null,
        750,
        300,
      ]);
    });

    test('E3 period end across a month change', () {
      final rows = [_m(500, DateTime(2026, 11, 29, 8))];
      expect(
        periodEnd(rows, DateTime(2026, 12, 1, 7)),
        DateTime(2026, 11, 30, 8),
      );
      expect(
        periodEnd(rows, DateTime(2026, 12, 1, 8)),
        DateTime(2026, 12, 1, 8),
      );
    });

    test('E3 samePeriod includes exactly 2 h, not 2 h 01', () {
      final at = DateTime(2026, 12, 1, 8);
      final twoHours = _m(1, DateTime(2026, 12, 1, 10));
      final later = _m(2, DateTime(2026, 12, 1, 10, 1));
      final before = _m(3, DateTime(2026, 12, 1, 6));
      expect(samePeriod([later], at), isNull);
      expect(samePeriod([twoHours, later], at), twoHours);
      expect(samePeriod([before], at), before);
      final closer = _m(4, DateTime(2026, 12, 1, 7));
      expect(samePeriod([twoHours, closer], at), closer);
    });
  });

  group('E4 appointments', () {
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

    final now = DateTime(2026, 12, 8, 10);

    Future<List<AppointmentReminder>> plan() async =>
        planAppointmentReminders(await db.watchAppointments().first, now);

    test('E4 a modified appointment moves its reminders, same ids', () async {
      final id = await db.addAppointment(
        AppointmentsCompanion.insert(
          kind: AppointmentKind.followUp,
          at: DateTime(2026, 12, 20, 9),
          reminders: '1440,60',
        ),
      );
      final before = await plan();
      expect(before.map((r) => r.fireAt), [
        DateTime(2026, 12, 19, 9),
        DateTime(2026, 12, 20, 8),
      ]);
      final a = (await db.appointment(id))!;
      await db.updateAppointment(
        a.copyWith(at: DateTime(2026, 12, 22, 14), reminders: '60'),
      );
      final after = await plan();
      expect(after.single.fireAt, DateTime(2026, 12, 22, 13));
      expect(after.single.id, appointmentReminderId(id, 0));
    });

    test('E4 a deleted appointment has no reminder left', () async {
      final id = await db.addAppointment(
        AppointmentsCompanion.insert(
          kind: AppointmentKind.bloodTest,
          at: DateTime(2026, 12, 20, 9),
          reminders: '1440,60',
        ),
      );
      // 24 h, 1 h and the results reminder one month later.
      expect(await plan(), hasLength(3));
      await db.deleteAppointment(id);
      expect(await plan(), isEmpty);
    });

    test('E4 at most 10 reminders, ids never reach the next appointment', () {
      Appointment a(int id) => Appointment(
        id: id,
        kind: AppointmentKind.exam,
        at: DateTime(2027, 1, 30, 9),
        reminders: [for (var i = 1; i <= 12; i++) i * 60].join(','),
        beforeIntake: false,
        resultsHandled: false,
      );
      final reminders = planAppointmentReminders([a(1), a(2)], now);
      // The last id of each appointment is kept for the results reminder.
      expect(reminders, hasLength(2 * (maxRemindersPerAppointment - 1)));
      final first = reminders.where((r) => r.appointment.id == 1);
      final second = reminders.where((r) => r.appointment.id == 2);
      expect(
        first
            .map((r) => r.id)
            .toSet()
            .intersection(second.map((r) => r.id).toSet()),
        isEmpty,
      );
      expect(first.map((r) => r.id).toSet(), hasLength(9));
    });

    test('E4 malformed offsets are dropped', () {
      expect(parseOffsets(''), isEmpty);
      expect(parseOffsets(',,'), isEmpty);
      expect(parseOffsets('abc, -5, 0, 1.5, 60 '), [60]);
      expect(parseOffsets('60,60'), [60, 60]);
      expect(encodeOffsets(parseOffsets('60,x,60,1440')), '1440,60');
    });
  });
}
