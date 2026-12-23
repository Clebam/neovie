import 'package:flutter_test/flutter_test.dart';
import 'package:neovie/data/database.dart';
import 'package:neovie/domain/breakdown.dart';
import 'package:neovie/domain/renewal.dart';

import 'bdpm.dart';

Drug drug(int id, String name) =>
    Drug(id: id, name: name, active: true, cleared: false, asNeeded: false);

DrugBox box(
  int id,
  int drugId, {
  String? strength,
  int? size,
  DateTime? openedOn,
}) => DrugBox(
  id: id,
  drugId: drugId,
  strength: strength,
  size: size,
  openedOn: openedOn,
);

/// A line of [drugId] at [dose], taking [parts] from its boxes.
IntakeLine line(int drugId, String dose, [List<BoxPart> parts = const []]) =>
    IntakeLine(
      IntakeDrug(
        id: drugId * 100,
        intakeId: 0,
        drugId: drugId,
        dose: dose,
        weekdays: 127,
      ),
      drug(drugId, 'D$drugId'),
      parts,
    );

IntakeWithDrugs intake(int id, List<IntakeLine> lines, {int weekdays = 127}) =>
    IntakeWithDrugs(
      Intake(id: id, label: 'P$id', minutes: 8 * 60, active: true),
      [
        for (final l in lines)
          IntakeLine(
            l.line.copyWith(intakeId: id, weekdays: weekdays),
            l.drug,
            l.parts,
          ),
      ],
    );

void main() {
  test('leading number of a dose text', () {
    expect(leadingNumber('1,5 mg')?.value, 1.5);
    expect(leadingNumber('1/2 cp')?.value, 0.5);
    expect(leadingNumber('½ comprimé')?.rest, 'comprimé');
    expect(leadingNumber('2')?.value, 2);
    expect(leadingNumber('un comprimé'), isNull);
    expect(leadingNumber('${'9' * 400} mg'), isNull);
  });

  test('units per intake: counts, or mass divided by the box strength', () {
    expect(unitsPerIntake('2 gélules', '1 mg'), 2);
    expect(unitsPerIntake('1 cp', null), 1);
    expect(unitsPerIntake('1 g', '500 mg'), 2);
    expect(unitsPerIntake('5 mg', '5 mg'), 1);
    expect(unitsPerIntake('8 mg', null), isNull);
    expect(unitsPerIntake('10 mL', '5 mg'), isNull);
    expect(unitsPerIntake('selon bilan', '1 mg'), isNull);
  });

  test('a mass far from every known strength is implausible', () {
    final cellcept = drug(1, 'CellCept (mycophénolate mofétil)');
    expect(implausibleDose('1 mg', cellcept, const [], bdpm), isTrue);
    expect(implausibleDose('1 g', cellcept, const [], bdpm), isFalse);
    final prograf = drug(2, 'Prograf');
    final boxes = [box(1, 2, strength: '1 mg'), box(2, 2, strength: '5 mg')];
    expect(implausibleDose('8 mg', prograf, boxes, bdpm), isFalse);
    expect(implausibleDose('2 g', prograf, boxes, bdpm), isTrue);
    expect(implausibleDose('2 gélules', prograf, boxes, bdpm), isFalse);
    expect(implausibleDose('30 gélules', prograf, boxes, bdpm), isTrue);
    expect(implausibleDose('1 g', drug(3, 'Inconnu'), const [], bdpm), isFalse);
  });

  test('box end from the week average of the units taken from that box', () {
    final five = box(
      1,
      1,
      strength: '5 mg',
      size: 50,
      openedOn: DateTime(2026, 12, 1),
    );
    final one = box(
      2,
      1,
      strength: '1 mg',
      size: 60,
      openedOn: DateTime(2026, 12, 1),
    );
    final intakes = [
      intake(1, [
        line(1, '8 mg', [(box: five, units: 1), (box: one, units: 3)]),
      ]),
      intake(2, [
        line(1, '1 mg', [(box: one, units: 1)]),
      ]),
    ];
    final endOne = estimateBoxEnd(one, intakes) as BoxEnd;
    expect(endOne.unitsPerDay, 4);
    expect(endOne.day, DateTime(2026, 12, 15));
    final endFive = estimateBoxEnd(five, intakes) as BoxEnd;
    expect(endFive.unitsPerDay, 1);
    expect(endFive.day, DateTime(2027, 1, 19));

    final weekly = estimateBoxEnd(one, [
      intake(1, [
        line(1, '14 mg', [(box: one, units: 14)]),
      ], weekdays: 1),
    ]) as BoxEnd;
    expect(weekly.unitsPerDay, 2);
    expect(weekly.day, DateTime(2026, 12, 30));
  });

  test('box end unknown or not computable', () {
    final noSize = box(1, 1, strength: '1 mg');
    expect(
      estimateBoxEnd(noSize, [
        intake(1, [
          line(1, '2 mg', [(box: noSize, units: 2)]),
        ]),
      ]),
      isA<BoxUnknown>(),
    );
    final full = box(1, 1, size: 60, openedOn: DateTime(2026, 12, 1));
    expect(
      estimateBoxEnd(full, [
        intake(1, [line(1, '8 mg')]),
      ]),
      isA<BoxNotComputable>().having((e) => e.dose, 'dose', '8 mg'),
    );
    expect(estimateBoxEnd(full, const []), isA<BoxUnknown>());
  });

  test('renewal reminders per visit, daily ones after the stock end', () {
    final prograf = drug(1, 'Prograf');
    final one = box(
      4,
      1,
      strength: '1 mg',
      size: 60,
      openedOn: DateTime(2026, 12, 1),
    );
    final intakes = [
      intake(1, [
        line(1, '3 mg', [(box: one, units: 3)]),
      ]),
    ];
    // 60 units, 3 a day from 01/12 → last day 20/12.
    List<RenewalReminder> plan(DateTime now) =>
        planRenewalReminders([prograf], [one], intakes, 7, 30, now);
    final early = plan(DateTime(2026, 12, 8));
    expect(early.map((r) => r.fireAt), [
      DateTime(2026, 12, 13, 10),
      DateTime(2026, 12, 18, 10),
      DateTime(2026, 12, 21, 10),
    ]);
    expect(early.map((r) => r.kind), [
      RenewalKind.renew,
      RenewalKind.renewedCheck,
      RenewalKind.ended,
    ]);
    expect(early.first.id, renewalReminderId(4, 0));
    expect(early.first.items.single.box, one);
    expect(plan(DateTime(2026, 12, 14)).map((r) => r.kind), [
      RenewalKind.renewedCheck,
      RenewalKind.ended,
    ]);
    final after = plan(DateTime(2026, 12, 25, 11));
    expect(after.single.kind, RenewalKind.ended);
    expect(after.single.fireAt, DateTime(2026, 12, 26, 10));
  });

  group('reserve', () {
    final one = box(
      4,
      1,
      strength: '1 mg',
      size: 30,
      openedOn: DateTime(2026, 12, 1),
    );
    final stocked = DrugBox(
      id: 4,
      drugId: 1,
      strength: '1 mg',
      size: 30,
      openedOn: DateTime(2026, 12, 1),
      reserve: '30,90',
    );
    final intakes = [
      intake(1, [
        line(1, '3 mg', [(box: one, units: 3)]),
      ]),
    ];

    test('stock end counts the reserve', () {
      expect(reserveOf(stocked), [30, 90]);
      expect(reserveOf(one), isEmpty);
      final end = estimateBoxEnd(stocked, intakes) as BoxEnd;
      expect(end.day, DateTime(2026, 12, 10));
      expect(end.stockEnd, DateTime(2027, 1, 19));
    });

    test('the next box takes over once the current one has ended', () {
      expect(rollOver(stocked, intakes, DateTime(2026, 12, 10)), isNull);
      final r = rollOver(stocked, intakes, DateTime(2026, 12, 11))!;
      expect(r.openedOn, DateTime(2026, 12, 11));
      expect(r.size, 30);
      expect(r.reserve, [90]);
      final later = rollOver(stocked, intakes, DateTime(2026, 12, 25))!;
      expect(later.openedOn, DateTime(2026, 12, 21));
      expect(later.size, 90);
      expect(later.reserve, isEmpty);
      expect(rollOver(one, intakes, DateTime(2027, 1, 1)), isNull);
    });
  });

  test('one pharmacy visit buys what would end before the next one', () {
    final prograf = drug(1, 'Prograf');
    final cellcept = drug(2, 'CellCept');
    DrugBox stock(int id, int drugId, int size) => box(
      id,
      drugId,
      strength: '1 mg',
      size: size,
      openedOn: DateTime(2026, 12, 1),
    );
    final a = stock(1, 1, 20); // ends 20/12
    final b = stock(2, 2, 40); // ends 09/01
    final c = stock(3, 2, 70); // ends 08/02
    final intakes = [
      intake(1, [
        line(1, '1 mg', [(box: a, units: 1)]),
        line(2, '2 mg', [(box: b, units: 1), (box: c, units: 1)]),
      ]),
    ];
    final visits = pharmacyVisits(
      [prograf, cellcept],
      [a, b, c],
      intakes,
      7,
      30,
    );
    // Visit 13/12; next one 12/01: b (renew on 02/01) joins, c (01/02) waits.
    expect(visits.map((v) => v.on), [
      DateTime(2026, 12, 13),
      DateTime(2027, 2, 1),
    ]);
    expect(visits.first.items.map((r) => r.box.id), [1, 2]);
    expect(visits.last.items.map((r) => r.box.id), [3]);

    List<int> due(DateTime now) => [
      for (final r in boxesToRenew(
        [prograf, cellcept],
        [a, b, c],
        intakes,
        7,
        30,
        now,
      ))
        r.box.id,
    ];
    expect(due(DateTime(2026, 12, 12)), isEmpty);
    expect(due(DateTime(2026, 12, 13, 9)), [1, 2]);
    expect(
      boxEnded(DateTime(2026, 11, 30), DateTime(2026, 11, 30, 23)),
      isFalse,
    );
    expect(boxEnded(DateTime(2026, 11, 30), DateTime(2026, 12, 1)), isTrue);

    final plan = planRenewalReminders(
      [prograf, cellcept],
      [a, b, c],
      intakes,
      7,
      30,
      DateTime(2026, 12, 8),
    );
    final renew = plan.firstWhere((r) => r.kind == RenewalKind.renew);
    expect(renew.items.map((r) => r.box.id), [1, 2]);
  });

  test(
    'a strength far from usual strengths or from the doses is implausible',
    () {
      final intakes = [
        intake(1, [line(1, '8 mg')]),
      ];
      final prograf = drug(1, 'Prograf (tacrolimus)');
      expect(implausibleStrength('2kg', prograf, intakes, bdpm), isTrue);
      expect(implausibleStrength('5 mg', prograf, intakes, bdpm), isFalse);
      expect(
        implausibleStrength('1 g', drug(1, 'Inconnu'), intakes, bdpm),
        isTrue,
      );
      expect(
        implausibleStrength('1 g', drug(2, 'Inconnu'), intakes, bdpm),
        isFalse,
      );
    },
  );

  test('amounts split into number and unit, free text otherwise', () {
    expect(splitAmount('5 mg', strengthUnits), (number: '5', unit: 'mg'));
    expect(splitAmount('1000 ui', strengthUnits), (number: '1000', unit: 'UI'));
    expect(splitAmount('400 mg/80 mg', strengthUnits), isNull);
    expect(splitAmount('0,5 mg/mL', strengthUnits), (
      number: '0,5',
      unit: 'mg/mL',
    ));
    expect(splitAmount('2,4 %', strengthUnits), (number: '2,4', unit: '%'));
    expect(massInMg('0,5 mg/mL'), isNull);
    expect(splitAmount('2 gélules', doseUnits), (number: '2', unit: boxUnit));
    expect(splitAmount('½', doseUnits), (number: '½', unit: boxUnit));
    expect(splitAmount('1,5 g', doseUnits), (number: '1,5', unit: 'g'));
    expect(splitAmount('selon bilan', doseUnits), isNull);
    expect(joinAmount('2', boxUnit), '2');
    expect(joinAmount('0,5', 'mg'), '0,5 mg');
  });

  test('implausible doses: usual strengths always count, INN, unit counts', () {
    final prograf = drug(1, 'Prograf (tacrolimus)');
    final kg = [box(1, 1, strength: '2kg')];
    expect(implausibleDose('700000 mg', prograf, kg, bdpm), isTrue);
    const none = <DrugBox>[];
    expect(implausibleDose('500 g', drug(2, 'Prednisone'), none, bdpm), isTrue);
    expect(implausibleDose('5 mg', drug(2, 'Prednisone'), none, bdpm), isFalse);
    expect(
      implausibleDose('50 gélules', drug(3, 'Inconnu'), none, bdpm),
      isTrue,
    );
    expect(implausibleDose('3', drug(3, 'Inconnu'), none, bdpm), isFalse);
  });

  group('breakdown per box', () {
    final five = box(1, 1, strength: '5 mg');
    final one = box(2, 1, strength: '1 mg');
    final half = box(3, 1, strength: '0,5 mg');

    test('suggests the fewest units', () {
      String? suggest(String dose, List<DrugBox> boxes, {String? form}) {
        final parts = suggestBreakdown(dose, boxes, form: form);
        return parts == null ? null : detailLabel(parts);
      }

      expect(suggest('8 mg', [one, five]), '1 × 5 mg + 3 × 1 mg');
      expect(suggest('8 mg', [one]), '8 × 1 mg');
      expect(
        suggest('6,5 mg', [five, one, half]),
        '1 × 5 mg + 1 × 1 mg + 1 × 0,5 mg',
      );
      expect(suggest('2,5 mg', [five], form: 'comprimé'), '½ × 5 mg');
      expect(suggest('2,5 mg', [five], form: 'gélule'), isNull);
      expect(suggest('2', [one]), '2 × 1 mg');
      expect(suggest('2', [one, five]), isNull);
      expect(suggest('selon bilan', [one]), isNull);
    });

    test('checks the total against the dose', () {
      expect(
        breakdownMismatch('8 mg', [
          (box: five, units: 1),
          (box: one, units: 3),
        ]),
        isNull,
      );
      expect(breakdownMismatch('8 mg', [(box: five, units: 1)]), '5 mg');
      expect(breakdownMismatch('2', [(box: one, units: 3)]), '3');
      expect(breakdownMismatch('selon bilan', [(box: one, units: 3)]), isNull);
      expect(breakdownMismatch('1 g', const []), isNull);
      expect(breakdownMismatch('2', [(box: one, units: 0)]), isNull);
      expect(
        breakdownMismatch('8 mg', [(box: box(9, 1), units: 3)]),
        isNull,
        reason: 'a box without mass strength cannot be checked',
      );
    });
  });

  test('refill count covers one pharmacy interval, at least one box', () {
    expect(refillCount(30, 2, 30), 2);
    expect(refillCount(28, 1, 90), 4);
    expect(refillCount(100, 1, 30), 1);
    expect(refillCount(30, 1, 30), 1);
    expect(refillCount(30, 0, 30), 1);
  });
}
