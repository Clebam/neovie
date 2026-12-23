import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neovie/data/database.dart';
import 'package:neovie/data/providers.dart';
import 'package:neovie/data/suggestions.dart';
import 'package:neovie/domain/renewal.dart';
import 'package:neovie/l10n/app_localizations.dart';
import 'package:neovie/ui/drug_entry_screen.dart';

Drug _drug(int id) =>
    Drug(id: id, name: 'D$id', active: true, cleared: false, asNeeded: false);

DrugBox _box(int size, DateTime openedOn, {String? reserve}) => DrugBox(
  id: 1,
  drugId: 1,
  strength: '1 mg',
  size: size,
  openedOn: openedOn,
  reserve: reserve,
);

/// Drug 1 taken once a day, [units] from [box].
List<IntakeWithDrugs> _daily(DrugBox box, double units) => [
  IntakeWithDrugs(
    const Intake(id: 1, label: 'Matin', minutes: 480, active: true),
    [
      IntakeLine(
        const IntakeDrug(
          id: 1,
          intakeId: 1,
          drugId: 1,
          dose: '1',
          weekdays: 127,
        ),
        _drug(1),
        [(box: box, units: units)],
      ),
    ],
  ),
];

void main() {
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

  Future<DrugBox> stockedBox({
    int size = 28,
    String? reserve,
    DateTime? openedOn,
  }) async {
    final id = await db.addDrug(
      DrugsCompanion.insert(name: 'Testdrug'),
      strength: '5 mg',
    );
    final box = (await db.boxesOf(id)).single;
    await (db.update(db.drugBoxes)..where((b) => b.id.equals(box.id))).write(
      DrugBoxesCompanion(
        size: Value(size),
        openedOn: Value(openedOn ?? DateTime(2026, 12, 1)),
        reserve: Value(reserve),
      ),
    );
    return (await db.boxesOf(id)).single;
  }

  Future<DrugBox> reload(DrugBox box) async =>
      (await db.boxesOf(box.drugId)).single;

  testWidgets('B1 editing a drug, going back in the steps, keeps its box and '
      'reserve', (tester) async {
    final box = (await tester.runAsync(() => stockedBox(reserve: '30')))!;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          drugCatalogProvider.overrideWithValue(DrugCatalog.empty),
          clockProvider.overrideWithValue(() => DateTime(2026, 12, 7, 10)),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('fr'),
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => DrugEntryScreen(
                    drugId: box.drugId,
                    initialStep: DrugEntryStep.check,
                  ),
                ),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();
    expect(find.text('Modifier le médicament'), findsOneWidget);
    expect(find.text('Tout est juste\u202f?'), findsOneWidget);

    // Unchanged: « Enregistrer » stays greyed.
    expect(
      tester
          .widget<FilledButton>(
            find.widgetWithText(FilledButton, 'Enregistrer'),
          )
          .onPressed,
      isNull,
    );
    // The boxes block opens on its creation page, « Valider » comes back.
    await tester.tap(find.text('Modifier').at(1));
    await tester.pumpAndSettle();
    final plus = find.byKey(const Key('stepperPlus'));
    await tester.ensureVisible(plus);
    await tester.pumpAndSettle();
    await tester.tap(plus);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('drugBlockValidate')));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView).first, const Offset(0, 2000));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Modifier').at(1));
    await tester.pumpAndSettle();
    expect(find.text('29'), findsOneWidget);
    await tester.tap(find.byKey(const Key('drugBlockValidate')));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Enregistrer'));
    await tester.pumpAndSettle();
    expect(find.text('open'), findsOneWidget);

    final saved = (await tester.runAsync(() => db.boxesOf(box.drugId)))!;
    expect(saved.single.id, box.id);
    expect(saved.single.size, 29);
    expect(saved.single.reserve, '30');
    expect(saved.single.strength, '5 mg');
    expect(saved.single.openedOn, DateTime(2026, 12, 1));
    final drugs = (await tester.runAsync(() => db.select(db.drugs).get()))!;
    expect(drugs.single.name, 'Testdrug');
  });

  group('B2 addBoxes', () {
    test('B2 after the stock: boxes go to the end of the reserve', () async {
      final box = await stockedBox(reserve: '28');
      await db.addBoxes(box.id, count: 2, size: 30);
      final after = await reload(box);
      expect(after.reserve, '28,30,30');
      expect(after.size, 28);
      expect(after.openedOn, DateTime(2026, 12, 1));
    });

    test('B2 opened today: the first replaces the current box, the others '
        'go first in reserve', () async {
      final box = await stockedBox(reserve: '28');
      await db.addBoxes(
        box.id,
        count: 3,
        size: 30,
        openedOn: DateTime(2026, 12, 7),
      );
      final after = await reload(box);
      expect(after.size, 30);
      expect(after.openedOn, DateTime(2026, 12, 7));
      expect(after.reserve, '30,30,28');
    });

    test('B2 opened on a picked date: stored as that day, one box keeps the '
        'reserve', () async {
      final box = await stockedBox(reserve: '28,60');
      await db.addBoxes(
        box.id,
        count: 1,
        size: 90,
        openedOn: DateTime(2026, 12, 3, 17, 45),
      );
      final after = await reload(box);
      expect(after.size, 90);
      expect(after.openedOn, DateTime(2026, 12, 3));
      expect(after.reserve, '28,60');
    });

    test('B2 a single box after an empty stock creates the reserve', () async {
      final box = await stockedBox();
      await db.addBoxes(box.id, count: 1, size: 30);
      expect((await reload(box)).reserve, '30');
    });
  });

  test('B3 rollOverBoxes writes the box that took over', () async {
    final box = await stockedBox(size: 10, reserve: '30,20');
    await db.saveIntake(IntakesCompanion.insert(label: 'Matin', minutes: 480), [
      (drugId: box.drugId, dose: '1', parts: {box.id: 1}),
    ], now: DateTime(2026, 11, 30));
    final intakes = await db.activeIntakes();
    await db.rollOverBoxes([box], intakes, DateTime(2026, 12, 15));
    final after = await reload(box);
    // 10 units from 01/12: last day 10/12, the 30 units start on 11/12.
    expect(after.size, 30);
    expect(after.openedOn, DateTime(2026, 12, 11));
    expect(after.reserve, '20');

    await db.rollOverBoxes([after], intakes, DateTime(2026, 12, 15));
    final again = await reload(box);
    expect(
      (again.size, again.openedOn, again.reserve),
      (30, DateTime(2026, 12, 11), '20'),
    );
  });

  group('B4 renewal', () {
    // 60 units, 3 a day from 01/12: stock ends 20/12.
    final one = _box(60, DateTime(2026, 12, 1));
    final intakes = _daily(one, 3);

    List<BoxToRenew> due(int delay, DateTime now) =>
        boxesToRenew([_drug(1)], [one], intakes, delay, 30, now);

    test('B4 delay 5 and 21 days: due from end minus delay, not before', () {
      expect(due(5, DateTime(2026, 12, 14, 23, 59)), isEmpty);
      expect(due(5, DateTime(2026, 12, 15)), hasLength(1));
      expect(due(21, DateTime(2026, 11, 28, 23, 59)), isEmpty);
      expect(due(21, DateTime(2026, 11, 29)), hasLength(1));
      expect(
        pharmacyVisits(
          [_drug(1)],
          [one],
          intakes,
          minRenewalDelayDays,
          30,
        ).single.on,
        DateTime(2026, 12, 15),
      );
      expect(
        pharmacyVisits(
          [_drug(1)],
          [one],
          intakes,
          maxRenewalDelayDays,
          30,
        ).single.on,
        DateTime(2026, 11, 29),
      );
    });

    test('B4 the D-2 check already passed is not planned, the stock end '
        'one is', () {
      List<RenewalKind> kinds(DateTime now) => [
        for (final r in planRenewalReminders(
          [_drug(1)],
          [one],
          intakes,
          7,
          30,
          now,
        ))
          r.kind,
      ];
      expect(kinds(DateTime(2026, 12, 18, 9, 59)), [
        RenewalKind.renewedCheck,
        RenewalKind.ended,
      ]);
      expect(kinds(DateTime(2026, 12, 18, 10)), [RenewalKind.ended]);
      expect(kinds(DateTime(2026, 12, 19)), [RenewalKind.ended]);
    });

    test('B4 a malformed reserve counts as no reserve', () {
      for (final raw in ['', ',,', '0', ' , ', '-5', 'abc']) {
        final b = _box(60, DateTime(2026, 12, 1), reserve: raw);
        expect(reserveOf(b), isEmpty, reason: raw);
        final end = estimateBoxEnd(b, _daily(b, 3)) as BoxEnd;
        expect(end.stockEnd, DateTime(2026, 12, 20), reason: raw);
        expect(rollOver(b, _daily(b, 3), DateTime(2027, 1, 1)), isNull);
      }
      expect(reserveOf(_box(1, DateTime(2026), reserve: ' 30 ,x,,0,20')), [
        30,
        20,
      ]);
    });

    test('B4 a box smaller than one day ends on its opening day and the '
        'reserve takes over with its units', () {
      final small = _box(2, DateTime(2026, 12, 7), reserve: '60');
      final daily = _daily(small, 3);
      final end = estimateBoxEnd(small, daily) as BoxEnd;
      expect(boxEnded(end.day, DateTime(2026, 12, 7)), isTrue);
      final r = rollOver(small, daily, DateTime(2026, 12, 7))!;
      expect((r.size, r.openedOn), (62, DateTime(2026, 12, 7)));
      expect(r.reserve, isEmpty);
    });

    test('B4 the stock end does not move when the reserve takes over', () {
      // 11 + 31 units at 3 a day: 14 days from 01/12, last day 14/12.
      final first = _box(11, DateTime(2026, 12, 1), reserve: '31');
      final before =
          (estimateBoxEnd(first, _daily(first, 3)) as BoxEnd).stockEnd;
      expect(before, DateTime(2026, 12, 14));
      final r = rollOver(first, _daily(first, 3), DateTime(2026, 12, 5))!;
      final next = DrugBox(
        id: 1,
        drugId: 1,
        strength: '1 mg',
        size: r.size,
        openedOn: r.openedOn,
        reserve: reserveText(r.reserve),
      );
      final after = (estimateBoxEnd(next, _daily(next, 3)) as BoxEnd).stockEnd;
      expect(after, before);
    });

    test('B4 the stock end does not move when two reserve boxes take over', () {
      // 11 + 31 + 20 units at 3 a day: 20 days from 01/12, last day 20/12.
      final first = _box(11, DateTime(2026, 12, 1), reserve: '31,20');
      final before =
          (estimateBoxEnd(first, _daily(first, 3)) as BoxEnd).stockEnd;
      expect(before, DateTime(2026, 12, 20));
      final r = rollOver(first, _daily(first, 3), DateTime(2026, 12, 18))!;
      expect(r.reserve, isEmpty);
      final next = DrugBox(
        id: 1,
        drugId: 1,
        strength: '1 mg',
        size: r.size,
        openedOn: r.openedOn,
      );
      expect(
        (estimateBoxEnd(next, _daily(next, 3)) as BoxEnd).stockEnd,
        before,
      );
    });
  });
}
