import 'package:flutter_test/flutter_test.dart';
import 'package:neovie/data/database.dart';
import 'package:neovie/domain/day.dart';
import 'package:neovie/domain/emergency.dart';
import 'package:neovie/domain/gs1.dart';
import 'package:neovie/domain/reminders.dart';
import 'package:neovie/domain/setup.dart';
import 'package:neovie/l10n/app_localizations_fr.dart';
import 'package:neovie/ui/emergency_screen.dart';

import 'rhythm_helper.dart';

// Features of 09/12: J emergency info,
// K box scan, L rhythms and tapering plans.

final l10n = AppLocalizationsFr();
const _prograf = Drug(
  id: 1,
  name: 'Prograf',
  active: true,
  cleared: false,
  asNeeded: false,
);

Intake _intake({
  int id = 1,
  int minutes = 480,
  int weekdays = everyDay,
  int? everyDays,
  int? everyMonths,
  DateTime? startOn,
  DateTime? endOn,
}) => withRhythm(
  Intake(
    id: id,
    label: 'Matin',
    minutes: minutes,
    createdAt: DateTime(2026, 11, 1),
    active: true,
  ),
  Rhythm(
    weekdays: weekdays,
    everyDays: everyDays,
    everyMonths: everyMonths,
    startOn: startOn,
    endOn: endOn,
  ),
);

IntakeWithDrugs _with(
  Intake intake,
  String dose, {
  Map<int, List<PlannedStep>> steps = const {},
}) => IntakeWithDrugs(intake, [
  IntakeLine(
    lineOf(intake, id: intake.id, drugId: 1, dose: dose),
    _prograf,
    const [],
  ),
], steps: steps);

PlannedStep _step(DateTime startOn, String? dose) => PlannedStep(
  DoseStep(id: 1, intakeId: 1, drugId: 1, startOn: startOn, dose: dose),
  const [],
);

List<TreatmentLine> _lines(List<IntakeWithDrugs> intakes, [DateTime? today]) =>
    treatmentLines(l10n, intakes, today ?? DateTime(2026, 12, 10));

/// Whether the drug of [p] is due on [day] by its rhythm.
bool _due(Intake p, DateTime day) =>
    Rhythm.of(lineOf(p, id: 0, drugId: 1, dose: '1')).activeOn(day);

void main() {
  group('I drugs without intake (ANO-25)', () {
    final today = DateTime(2026, 12, 10);
    const cellcept = Drug(
      id: 2,
      name: 'Cellcept',
      active: true,
      cleared: false,
      asNeeded: false,
    );
    const doliprane = Drug(
      id: 3,
      name: 'Doliprane',
      active: true,
      cleared: false,
      asNeeded: true,
    );
    const archived = Drug(
      id: 4,
      name: 'Ancien',
      active: false,
      cleared: false,
      asNeeded: false,
    );

    test(
      'a drug at fixed times in no intake is flagged, not « au besoin »',
      () {
        final left = drugsWithoutIntake(
          [_prograf, cellcept, doliprane, archived],
          [_with(_intake(), '8 mg')],
          today,
        );
        expect(left, [cellcept]);
      },
    );

    test('an intake whose last day is past no longer counts', () {
      final left = drugsWithoutIntake(
        [_prograf],
        [_with(_intake(endOn: DateTime(2026, 12, 9)), '8 mg')],
        today,
      );
      expect(left, [_prograf]);
      expect(
        drugsWithoutIntake(
          [_prograf],
          [_with(_intake(endOn: today), '8 mg')],
          today,
        ),
        isEmpty,
      );
    });
  });

  group('J emergency info', () {
    const team = (
      name: 'Néphrologie',
      place: '',
      phone: '0102030405',
      afterHoursPhone: '',
      email: '',
      opens: 540,
      closes: 1020,
      alwaysOpen: false,
    );

    test('J1 treatment and team line, no dose advice added', () {
      final lines = _lines([
        _with(_intake(), '8 mg'),
        _with(_intake(id: 2, minutes: 1200), '4 mg'),
      ]);
      final text = [
        for (final f in AndroidField.values)
          androidFieldText(
            l10n,
            f,
            const EmergencyInfo(allergies: 'Pénicilline'),
            lines,
            team,
            null,
          ),
      ].join('\n').replaceAll(RegExp('[\u00a0\u202f]'), ' ');
      expect(text, contains('Pénicilline'));
      expect(text, contains('Prograf 8 mg à 08:00, 4 mg à 20:00'));
      expect(text, contains('Équipe médicale référente : 0102030405'));
      expect(text, isNot(contains('greffe :')));
      expect(text, isNot(contains('Équipe de greffe')));
    });

    test(
      'J1 an intake whose last day is past is not in the current treatment',
      () {
        final lines = _lines([
          _with(_intake(endOn: DateTime(2026, 11, 20)), '5 mg'),
        ]);
        expect(lines, isEmpty);
      },
    );

    test('J1 an intake starting later is not in the current treatment', () {
      expect(
        _lines([_with(_intake(startOn: DateTime(2026, 12, 20)), '5 mg')]),
        isEmpty,
      );
    });

    test(
      'J1 a tapering plan shows the dose in force, a stopped drug disappears',
      () {
        final tapering = _with(
          _intake(),
          '20 mg',
          steps: {
            1: [
              _step(DateTime(2026, 12, 1), '10 mg'),
              _step(DateTime(2026, 12, 5), null),
            ],
          },
        );
        expect(_lines([tapering]), isEmpty);
        expect(
          _lines([tapering], DateTime(2026, 12, 3)).single.doses.single,
          matches(RegExp(r'^10\s?mg à 08:00$')),
        );
      },
    );

    test('J2 the copied text is outdated once the treatment changes', () {
      String treatment(String dose) => androidFieldText(
        l10n,
        AndroidField.treatment,
        const EmergencyInfo(),
        _lines([_with(_intake(), dose)]),
        team,
        null,
      );
      final info = EmergencyInfo(
        fieldCopies: {
          AndroidField.treatment.name: (
            at: DateTime(2026, 12, 1),
            text: treatment('8 mg'),
          ),
        },
      );
      CopyState state(EmergencyInfo info, String dose) =>
          copyState(info, AndroidField.treatment, treatment(dose));
      expect(state(info, '8 mg'), CopyState.upToDate);
      expect(state(info, '4 mg'), CopyState.outdated);
      expect(state(const EmergencyInfo(), '4 mg'), isNot(CopyState.outdated));
    });
  });

  group('K box scan', () {
    const cip = '3400935875723';
    const gs = '\u001d';

    test('K1 day 00 in February of a leap year is the 29th', () {
      expect(parseBoxCode('010${cip}17280200')!.expiry, DateTime(2028, 2, 29));
      expect(parseBoxCode('010${cip}17270200')!.expiry, DateTime(2027, 2, 28));
    });

    test('K1 an impossible expiry keeps the box, drops the date', () {
      final code = parseBoxCode('010${cip}17270230${'10'}LOT1')!;
      expect(code.cip13, cip);
      expect(code.expiry, isNull);
      expect(code.batch, 'LOT1');
    });

    test('K1 expiry before the GTIN, batch last without separator', () {
      final code = parseBoxCode('17280531${'01'}0$cip${'10'}B7')!;
      expect(code.cip13, cip);
      expect(code.expiry, DateTime(2028, 5, 31));
      expect(code.batch, 'B7');
    });

    test(
      'K1 an unknown field before the GTIN gives nothing, never a guess',
      () {
        expect(parseBoxCode('91ABC${gs}010$cip'), isNull);
      },
    );

    test('K1 a non-pharmaceutical EAN-13 or another GTIN gives nothing', () {
      expect(parseBoxCode('3017620422003'), isNull);
      expect(parseBoxCode('0130176204220036'), isNull);
      expect(parseBoxCode('011$cip'), isNull, reason: 'indicator digit 1');
    });
  });

  group('L rhythms and tapering plans', () {
    test('L1 every 2 days ending today: today yes, then nothing', () {
      final today = DateTime(2026, 12, 10);
      final p = _intake(
        everyDays: 2,
        startOn: DateTime(2026, 12, 6),
        endOn: today,
      );
      expect(_due(p, today), isTrue);
      expect(_due(p, DateTime(2026, 12, 11)), isFalse);
      expect(_due(p, DateTime(2026, 12, 12)), isFalse);
      final plan = planReminders(
        [_with(p, '1 mg')],
        ReminderLevel.simple,
        now: DateTime(2026, 12, 10, 7),
      );
      expect(plan.map((r) => r.at).toSet(), {DateTime(2026, 12, 10, 8)});
    });

    test('L2 the stop step removes the drug from its day on', () {
      final p = _with(
        _intake(),
        '20 mg',
        steps: {
          1: [
            _step(DateTime(2026, 12, 1), '10 mg'),
            _step(DateTime(2026, 12, 5), null),
          ],
        },
      );
      expect(p.on(DateTime(2026, 12, 4)).lines.single.line.dose, '10 mg');
      expect(occursOn(p, DateTime(2026, 12, 4)), isTrue);
      expect(occursOn(p, DateTime(2026, 12, 5)), isFalse);
      expect(occursOn(p, DateTime(2027, 1, 5)), isFalse);
    });

    test('L3 every month from the 31st: last day of shorter months', () {
      final p = _intake(everyMonths: 1, startOn: DateTime(2027, 1, 31));
      expect(_due(p, DateTime(2027, 1, 31)), isTrue);
      expect(_due(p, DateTime(2027, 2, 28)), isTrue);
      expect(_due(p, DateTime(2027, 3, 31)), isTrue);
      expect(_due(p, DateTime(2027, 3, 28)), isFalse);
      expect(_due(p, DateTime(2027, 4, 30)), isTrue);
      expect(_due(p, DateTime(2028, 2, 29)), isTrue);
      expect(_due(p, DateTime(2028, 2, 28)), isFalse);
    });

    test('L3 every 3 months skips the months in between', () {
      final p = _intake(everyMonths: 3, startOn: DateTime(2026, 11, 30));
      expect(_due(p, DateTime(2026, 12, 30)), isFalse);
      expect(_due(p, DateTime(2027, 2, 28)), isTrue);
      expect(_due(p, DateTime(2027, 5, 30)), isTrue);
    });
  });
}
