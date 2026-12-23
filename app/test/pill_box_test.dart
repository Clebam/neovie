import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neovie/app.dart';
import 'package:neovie/data/database.dart';
import 'package:neovie/data/providers.dart';
import 'package:neovie/domain/pill_box.dart';
import 'package:neovie/domain/pill_contents.dart';
import 'package:neovie/reminders/providers.dart';
import 'package:neovie/reminders/service.dart';
import 'package:neovie/ui/unit_glyphs.dart';

import 'pill_helper.dart';

/// The pill box. Fictitious drugs only.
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

  final monday = DateTime(2026, 12, 21);

  /// Exemplium 6 mg (5 mg + 1 mg) morning and evening, from 23/12 4 mg in
  /// the morning; Vitaminex 1 tablet in the morning.
  Future<(int, int)> treatment() async {
    final exemplium = await db.saveDrug(
      DrugsCompanion.insert(name: 'Exemplium', form: const Value('gélule')),
      [
        const DrugBoxesCompanion(drugId: Value(-1), strength: Value('5 mg')),
        const DrugBoxesCompanion(drugId: Value(-1), strength: Value('1 mg')),
      ],
    );
    final vitaminex = await db.saveDrug(
      DrugsCompanion.insert(name: 'Vitaminex', form: const Value('comprimé')),
      [const DrugBoxesCompanion(drugId: Value(-1), strength: Value('10 mg'))],
    );
    final morning = await db.saveIntake(
      IntakesCompanion.insert(label: 'Matin', minutes: 480),
      [
        (drugId: exemplium, dose: '6 mg', parts: null),
        (drugId: vitaminex, dose: '10 mg', parts: null),
      ],
      now: DateTime(2026, 12, 1),
    );
    await db.saveIntake(IntakesCompanion.insert(label: 'Soir', minutes: 1200), [
      (drugId: exemplium, dose: '6 mg', parts: null),
    ], now: DateTime(2026, 12, 1));
    await db.setDoseSteps(morning, exemplium, [
      (startOn: DateTime(2026, 12, 23), dose: '4 mg'),
    ]);
    return (exemplium, vitaminex);
  }

  group('domain', () {
    test('slots by time and format', () {
      expect(slotOf(8 * 60, PillFormat.twoSlots), PillSlot.morning);
      expect(slotOf(13 * 60, PillFormat.twoSlots), PillSlot.morning);
      expect(slotOf(20 * 60, PillFormat.twoSlots), PillSlot.evening);
      expect(slotOf(12 * 60, PillFormat.fourSlots), PillSlot.noon);
      expect(slotOf(22 * 60, PillFormat.fourSlots), PillSlot.night);
    });

    test('the week to prepare skips the prepared ones', () {
      final now = DateTime(2026, 12, 16, 10);
      expect(weekToPrepare(now, {}), DateTime(2026, 12, 14));
      expect(
        weekToPrepare(now, {DateTime(2026, 12, 14): now}),
        DateTime(2026, 12, 21),
      );
      expect(currentPillWeek(now, {DateTime(2026, 12, 14): now}), isNotNull);
    });

    test(
      'the week lists each compartment, totals and the step change',
      () async {
        final (exemplium, _) = await treatment();
        final intakes = await db.watchIntakes().first;
        final week = buildPillWeek(intakes, monday, PillFormat.twoSlots);
        expect(week.orderedCells, hasLength(14));
        expect(week.drugs.map((d) => d.$1.name), ['Exemplium', 'Vitaminex']);
        final [five, one] = week.drugs.first.$2;
        expect(five.strength, '5 mg');
        // 6 mg = 5 + 1 every time except the mornings from 23/12 (4 × 1 mg).
        expect(week.totalOf(five), 9);
        expect(week.totalOf(one), 2 + 5 * 4 + 7);
        final wednesday = week.cells[(day: 2, slot: PillSlot.morning)]!;
        final line = wednesday.firstWhere((l) => l.drug.id == exemplium);
        expect(line.dose, '4 mg');
        expect(line.previousDose, '6 mg');
        expect(line.stepFrom, DateTime(2026, 12, 23));
        expect(
          week.cells[(day: 3, slot: PillSlot.morning)]!
              .firstWhere((l) => l.drug.id == exemplium)
              .changed,
          isFalse,
        );
        expect(week.firstChange?.$2, DateTime(2026, 12, 23));
      },
    );

    test(
      'review: a weekend offers the next week; reminders go on after a '
      'missed week; two intakes in one compartment are not a change',
      () async {
        expect(weekToPrepare(DateTime(2026, 12, 19, 10), {}), monday);
        expect(
          weekToPrepare(DateTime(2026, 12, 18, 10), {}),
          DateTime(2026, 12, 14),
        );
        final (exemplium, _) = await treatment();
        await db.saveIntake(
          IntakesCompanion.insert(label: 'Midi', minutes: 12 * 60),
          [(drugId: exemplium, dose: '1 mg', parts: null)],
          now: DateTime(2026, 12, 1),
        );
        final intakes = await db.watchIntakes().first;
        final week = buildPillWeek(
          intakes,
          DateTime(2026, 12, 28),
          PillFormat.twoSlots,
        );
        expect(week.firstChange, isNull);
        final plan = planPillBoxReminders(
          (
            format: PillFormat.twoSlots,
            daysAcross: true,
            reminder: true,
            reminderMinutes: 18 * 60,
            prepared: {DateTime(2026, 12, 7): DateTime(2026, 12, 6)},
            contents: const {},
          ),
          intakes,
          DateTime(2026, 12, 20, 19),
        );
        expect(plan.first, DateTime(2026, 12, 21, 18));
      },
    );

    test('16/12: a deleted box gets the steps re-split; a breakdown that '
        'does not add up is flagged', () async {
      final (exemplium, _) = await treatment();
      final boxes = await db.boxesOf(exemplium);
      final one = boxes.firstWhere((b) => b.strength == '1 mg');
      final five = boxes.firstWhere((b) => b.strength == '5 mg');
      // The 4 mg step from 23/12 was 4 x 1 mg; the 1 mg box gives way to 2 mg.
      await db.saveDrug(
        DrugsCompanion(id: Value(exemplium), name: const Value('Exemplium')),
        [
          DrugBoxesCompanion(
            id: Value(five.id),
            drugId: Value(exemplium),
            strength: const Value('5 mg'),
          ),
          DrugBoxesCompanion(
            drugId: Value(exemplium),
            strength: const Value('2 mg'),
          ),
        ],
        removedBoxIds: [one.id],
      );
      final intakes = await db.watchIntakes().first;
      final morning = intakes.firstWhere((p) => p.intake.label == 'Matin');
      final step = morning.steps[exemplium]!.single;
      expect(step.parts.map((p) => (p.box.strength, p.units)), [('2 mg', 2.0)]);
      final week = buildPillWeek(
        intakes,
        DateTime(2026, 12, 28),
        PillFormat.twoSlots,
      );
      final am = week.cells[(day: 0, slot: PillSlot.morning)]!.firstWhere(
        (l) => l.drug.id == exemplium,
      );
      expect((am.dose, am.partsTotal), ('4 mg', null));
      // The 6 mg lines kept only their 5 mg unit.
      final pm = week.cells[(day: 0, slot: PillSlot.evening)]!.single;
      expect(pm.partsTotal, '5 mg');
      expect(week.wrongParts.map((d) => d.name), ['Exemplium']);
    });

    test('L6-L7 half tablets are counted, a liquid stays out', () async {
      final half = await db.saveDrug(
        DrugsCompanion.insert(name: 'Exemplium', form: const Value('comprimé')),
        [
          const DrugBoxesCompanion(
            drugId: Value(-1),
            strength: Value('10 mg'),
            splittable: Value(true),
          ),
        ],
      );
      final syrup = await db.saveDrug(
        DrugsCompanion.insert(
          name: 'Vitaminex',
          form: const Value('solution buvable'),
        ),
        [
          const DrugBoxesCompanion(
            drugId: Value(-1),
            strength: Value('1 mg/ml'),
          ),
        ],
      );
      await db.saveIntake(
        IntakesCompanion.insert(label: 'Matin', minutes: 480),
        [
          (drugId: half, dose: '5 mg', parts: null),
          (drugId: syrup, dose: '5 ml', parts: null),
        ],
        now: DateTime(2026, 12, 1),
      );
      final week = buildPillWeek(
        await db.watchIntakes().first,
        monday,
        PillFormat.fourSlots,
      );
      expect(week.totalOf(week.drugs.single.$2.single), 3.5);
      expect(week.outside.map((d) => d.name), ['Vitaminex']);
      expect(week.unsplit, isEmpty);
    });

    test('16/12: a tablet whose dose no box can make is flagged, not just '
        'left out', () async {
      final drug = await db.saveDrug(
        DrugsCompanion.insert(name: 'Exemplium', form: const Value('comprimé')),
        [const DrugBoxesCompanion(drugId: Value(-1), strength: Value('5 mg'))],
      );
      await db.saveIntake(
        IntakesCompanion.insert(label: 'Matin', minutes: 480),
        [(drugId: drug, dose: '4 mg', parts: null)],
        now: DateTime(2026, 12, 1),
      );
      final week = buildPillWeek(
        await db.watchIntakes().first,
        monday,
        PillFormat.twoSlots,
      );
      expect(week.outside, isEmpty);
      expect(week.unsplit.map((d) => d.name), ['Exemplium']);
    });

    group('question 6: changes after the preparation', () {
      final wednesday = DateTime(2026, 12, 23, 10);

      Future<PillChanges> changes(DateTime now) async {
        final intakes = await db.watchIntakes().first;
        final contents = (await db.pillBox()).contents[monday]!;
        return pillChangesSince(contents, intakes, monday, now);
      }

      Future<void> prepared() async {
        await db.setPillFormat(PillFormat.twoSlots, daysAcross: true);
        await preparePillWeek(db, monday, DateTime(2026, 12, 20));
      }

      Future<void> saveMorning(
        List<({int drugId, String dose, Map<int, double>? parts})> lines, {
        int at = 480,
      }) async {
        final morning = (await db.watchIntakes().first).firstWhere(
          (p) => p.intake.label == 'Matin',
        );
        await db.saveIntake(
          IntakesCompanion(
            id: Value(morning.intake.id),
            label: const Value('Matin'),
            minutes: Value(at),
          ),
          lines,
          now: wednesday,
        );
      }

      test('nothing changed: the planned step is not a change', () async {
        await treatment();
        await prepared();
        final (:changed, :added, :stopped) = await changes(wednesday);
        expect(changed + added + stopped, isEmpty);
      });

      test('another dose, a stopped drug and a new one are told apart; a time '
          'in the same compartment is not a change', () async {
        final (exemplium, vitaminex) = await treatment();
        await prepared();
        await saveMorning([
          (drugId: exemplium, dose: '6 mg', parts: null),
          (drugId: vitaminex, dose: '10 mg', parts: null),
        ], at: 9 * 60);
        expect((await changes(wednesday)).changed, isEmpty);

        final other = await db.saveDrug(
          DrugsCompanion.insert(name: 'Placebix', form: const Value('gélule')),
          [
            const DrugBoxesCompanion(
              drugId: Value(-1),
              strength: Value('1 mg'),
            ),
          ],
        );
        await saveMorning([
          (drugId: exemplium, dose: '5 mg', parts: null),
          (drugId: other, dose: '1 mg', parts: null),
        ]);
        final morning = (await db.watchIntakes().first).first.intake.id;
        await db.setDoseSteps(morning, exemplium, []);
        final (:changed, :added, :stopped) = await changes(wednesday);
        expect(changed, ['Exemplium']);
        expect(added, ['Placebix']);
        expect(stopped, ['Vitaminex']);
        // The week over, nothing is left to check.
        final after = await changes(DateTime(2026, 12, 28));
        expect(after.changed + after.added + after.stopped, isEmpty);
      });

      test('the contents are stored; past weeks are forgotten', () async {
        await treatment();
        await preparePillWeek(
          db,
          DateTime(2026, 12, 14),
          DateTime(2026, 12, 13),
        );
        await prepared();
        await preparePillWeek(
          db,
          DateTime(2026, 12, 28),
          DateTime(2026, 12, 26),
        );
        final settings = await db.pillBox();
        expect(settings.prepared, hasLength(3));
        expect(settings.contents.keys, [monday, DateTime(2026, 12, 28)]);
        expect(
          settings.contents[monday]!.drugs.values.first.doses[(
            day: 0,
            slot: PillSlot.morning,
          )],
          '6.0 mg',
        );
        expect(decodePillContents('not json'), isEmpty);
      });
    });

    test('question 12: the current week starts today, its past days are left '
        'empty', () async {
      await treatment();
      final intakes = await db.watchIntakes().first;
      final wednesday = DateTime(2026, 12, 23, 22);
      expect(firstPillDay(monday, wednesday), DateTime(2026, 12, 23));
      expect(firstPillDay(DateTime(2026, 12, 28), wednesday).day, 28);
      final week = buildPillWeek(
        intakes,
        monday,
        PillFormat.twoSlots,
        from: firstPillDay(monday, wednesday),
      );
      expect(week.orderedCells.map((c) => c.day).toSet(), {2, 3, 4, 5, 6});
      expect(week.totalOf(week.drugs.last.$2.single), 5);
      // The step of the day is still told from the day before.
      expect(week.firstChange?.$2, DateTime(2026, 12, 23));
    });

    test('end reminders: last compartment day at 18:00, each day until the '
        'next week is prepared, off by default', () async {
      await treatment();
      final intakes = await db.watchIntakes().first;
      PillBoxSettings settings({bool reminder = true, bool next = false}) => (
        format: PillFormat.twoSlots,
        daysAcross: true,
        reminder: reminder,
        reminderMinutes: 18 * 60,
        prepared: {
          DateTime(2026, 12, 14): DateTime(2026, 12, 13),
          if (next) monday: DateTime(2026, 12, 19),
        },
        contents: const {},
      );
      final now = DateTime(2026, 12, 16, 10);
      final plan = planPillBoxReminders(settings(), intakes, now);
      expect(plan.first, DateTime(2026, 12, 20, 18));
      expect(plan, hasLength(7));
      expect(
        planPillBoxReminders(settings(reminder: false), intakes, now),
        <DateTime>[],
      );
      // Preparing the next week moves the reminders to its last compartment.
      expect(
        planPillBoxReminders(settings(next: true), intakes, now).first,
        DateTime(2026, 12, 27, 18),
      );
    });

    test(
      'the notification opens the preparation, « Plus tard » does nothing',
      () {
        expect(
          decodeNotification('k', null, DateTime(2026, 12, 20)),
          isA<PillBoxTap>(),
        );
        expect(
          decodeNotification('k', actionLater, DateTime(2026, 12, 20)),
          isNull,
        );
      },
    );
  });

  group('screens', () {
    late NoopReminders reminders;

    Future<void> launch(WidgetTester tester) async {
      reminders = NoopReminders();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
            remindersProvider.overrideWithValue(reminders),
            clockProvider.overrideWithValue(() => DateTime(2026, 12, 20, 10)),
          ],
          child: const NeovieApp(),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Traitement'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Pilulier'));
      await tester.pumpAndSettle();
    }

    Future<void> next(WidgetTester tester) async {
      await tester.tap(find.byKey(const Key('pillNext')));
      await tester.pumpAndSettle();
    }

    testWidgets('phone width, large text: the drug to take out keeps its '
        'words whole next to the total', (tester) async {
      await tester.runAsync(() async {
        await treatment();
        await db.setTextScaleAsked();
      });
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(411, 6000);
      addTearDown(tester.view.reset);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await launch(tester);
      await tester.tap(find.byKey(const Key('pillPrepare')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('pillFormatOk')));
      await tester.pumpAndSettle();
      final total = find.text('9 gélules');
      final found = total.evaluate().length;
      final height = found == 1
          ? tester
                .getSize(
                  find
                      .descendant(
                        of: find.ancestor(
                          of: total,
                          matching: find.byType(ListTile),
                        ),
                        matching: find.textContaining('Exemplium'),
                      )
                      .first,
                )
                .height
          : 0.0;
      await tester.pumpWidget(const SizedBox());
      expect(found, 1);
      expect(height, lessThan(120));
    });

    testWidgets('first use asks the format, then the preparation goes drug '
        'by drug and box by box, then the check; the week is prepared', (
      tester,
    ) async {
      await tester.runAsync(treatment);
      await tester.runAsync(
        () =>
            preparePillWeek(db, DateTime(2026, 12, 14), DateTime(2026, 12, 13)),
      );
      await launch(tester);
      expect(
        find.text('Semaine du 21 au 27/12 · Exemplium change le 23/12'),
        findsOneWidget,
      );
      expect(find.text('Pilulier en cours'), findsOneWidget);

      await tester.tap(find.byKey(const Key('pillPrepare')));
      await tester.pumpAndSettle();
      expect(find.text('Format du pilulier'), findsOneWidget);
      await tester.tap(find.byKey(const Key('pillFormatOk')));
      await tester.pumpAndSettle();

      expect(find.text('À sortir pour la semaine'), findsOneWidget);
      expect(find.text('9 gélules'), findsOneWidget);
      expect(find.text('7 comprimés'), findsOneWidget);
      await next(tester);

      // Exemplium 5 mg: the compartments that hold it are lit.
      expect(find.text('Médicament 1 sur 2'), findsOneWidget);
      expect(find.text('1 gélule de 5 mg par case'), findsOneWidget);
      expect(find.text('5 mg fait · Dosage suivant'), findsOneWidget);
      // The drawings are read by TalkBack.
      expect(
        find.bySemanticsLabel('Lun. 21 · Matin : 1\u00a0gélule de 5\u00a0mg'),
        findsOneWidget,
      );
      await next(tester);
      expect(
        find.bySemanticsLabel(
          'Lun. 21 · Matin : 1\u00a0gélule de 5\u00a0mg déjà dans la case, '
          '1\u00a0gélule de 1\u00a0mg à ajouter',
        ),
        findsOneWidget,
      );
      // Already put: the 5 mg drawn small with a check, then « + » the 1 mg.
      expect(
        find.text('déjà dans la case (5\u00a0mg)', skipOffstage: false),
        findsOneWidget,
      );
      expect(
        find.text('à ajouter (1\u00a0mg)', skipOffstage: false),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('pillPlaced0-morning')),
          matching: find.byType(UnitGlyphs),
        ),
        findsOneWidget,
      );
      expect(find.text('1 mg fait · Médicament suivant'), findsOneWidget);
      await next(tester);
      expect(find.text('Médicament 2 sur 2'), findsOneWidget);
      expect(find.text('10 mg fait · vérifier le pilulier'), findsOneWidget);
      await next(tester);

      expect(find.text('0 case sur 14'), findsOneWidget);
      // Monday morning, then Monday evening, Tuesday morning…
      for (var i = 0; i < 4; i++) {
        await next(tester);
      }
      expect(find.text('Mer. 23 · Matin'), findsOneWidget);
      expect(
        find.bySemanticsLabel('Lun. 21 · Matin, vérifiée'),
        findsOneWidget,
      );
      expect(find.text('change'), findsOneWidget);
      expect(find.text('au lieu de 6 mg (palier du 23/12)'), findsOneWidget);
      for (var i = 4; i < 13; i++) {
        await next(tester);
      }
      expect(find.text('Case vérifiée · terminer'), findsOneWidget);
      expect(find.byKey(const Key('pillAllChecked')), findsNothing);
      await next(tester);
      expect(
        find.text('Pilulier préparé : Semaine du 21 au 27/12'),
        findsOneWidget,
      );
      final settings = await tester.runAsync(() => db.watchPillBox().first);
      expect(settings!.prepared.keys, contains(monday));
      expect(settings.format, PillFormat.twoSlots);
    });

    testWidgets('19/12: above 2 units already put, the compartment shows '
        '« ✓ N » and the line below says which boxes', (tester) async {
      await tester.runAsync(() async {
        final drug = await db.saveDrug(
          DrugsCompanion.insert(name: 'Exemplium', form: const Value('gélule')),
          [
            const DrugBoxesCompanion(
              drugId: Value(-1),
              strength: Value('5 mg'),
            ),
            const DrugBoxesCompanion(
              drugId: Value(-1),
              strength: Value('1 mg'),
            ),
            const DrugBoxesCompanion(
              drugId: Value(-1),
              strength: Value('0,5 mg'),
            ),
          ],
        );
        await db.saveIntake(
          IntakesCompanion.insert(label: 'Matin', minutes: 480),
          [(drugId: drug, dose: '7,5 mg', parts: null)],
          now: DateTime(2026, 12, 1),
        );
        await db.setPillFormat(PillFormat.twoSlots, daysAcross: true);
      });
      await launch(tester);
      await tester.tap(find.byKey(const Key('pillPrepare')));
      await tester.pumpAndSettle();
      await next(tester);
      await next(tester);
      // 1 mg page: one 5 mg already put, still drawn.
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('pillPlaced0-morning')),
          matching: find.byType(UnitGlyphs),
        ),
        findsOneWidget,
      );
      await next(tester);
      final placed = find.byKey(const ValueKey('pillPlaced0-morning'));
      expect(
        find.descendant(of: placed, matching: find.byType(UnitGlyphs)),
        findsNothing,
      );
      expect(
        find.descendant(of: placed, matching: find.text('3')),
        findsOneWidget,
      );
      expect(
        find.text(
          'déjà dans la case (5\u00a0mg\u00a0×1, 1\u00a0mg\u00a0×2)',
          skipOffstage: false,
        ),
        findsOneWidget,
      );
      expect(
        find.text('à ajouter (0,5\u00a0mg)', skipOffstage: false),
        findsOneWidget,
      );
    });

    testWidgets('16/12: the check reads like « Aujourd’hui » and can be '
        'ended at once', (tester) async {
      await tester.runAsync(treatment);
      await tester.runAsync(
        () =>
            preparePillWeek(db, DateTime(2026, 12, 14), DateTime(2026, 12, 13)),
      );
      await launch(tester);
      await tester.tap(find.byKey(const Key('pillPrepare')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('pillFormatOk')));
      await tester.pumpAndSettle();
      for (var i = 0; i < 4; i++) {
        await next(tester);
      }
      expect(find.text('0 case sur 14'), findsOneWidget);
      expect(find.textContaining(' × '), findsNothing);
      expect(find.textContaining('gélule de 5\u00a0mg'), findsOneWidget);

      expect(find.byKey(const Key('pillAllChecked')), findsOneWidget);
      await tester.tap(find.byKey(const Key('pillAllChecked')));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pumpAndSettle();
      expect(
        find.text('Pilulier préparé\u00a0: Semaine du 21 au 27/12'),
        findsOneWidget,
      );
    });

    testWidgets('16/12: a breakdown that does not give the dose is shown '
        'before preparing and on the compartment', (tester) async {
      await tester.runAsync(() async {
        final (exemplium, _) = await treatment();
        final one = (await db.boxesOf(exemplium))
            .firstWhere((b) => b.strength == '1 mg');
        await db.saveDrug(
          DrugsCompanion(id: Value(exemplium), name: const Value('Exemplium')),
          [
            for (final b in await db.boxesOf(exemplium))
              if (b.id != one.id) b.toCompanion(false),
          ],
          removedBoxIds: [one.id],
        );
        await db.setPillFormat(PillFormat.twoSlots, daysAcross: true);
      });
      await launch(tester);
      await tester.tap(find.byKey(const Key('pillPrepare')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('pillWrongParts')), findsOneWidget);
      expect(find.textContaining('pour Exemplium'), findsOneWidget);
    });

    testWidgets('« Déjà fait » marks the week; the reminder is off by default '
        'and can be turned on', (tester) async {
      await tester.runAsync(treatment);
      await tester.runAsync(
        () => db.setPillFormat(PillFormat.fourSlots, daysAcross: false),
      );
      await launch(tester);
      expect(
        find.text('Format · 7 jours, Matin, Midi, Soir et Coucher'),
        findsOneWidget,
      );
      final toggle = tester.widget<SwitchListTile>(
        find.byKey(const Key('pillReminder')),
      );
      expect(toggle.value, isFalse);
      expect(toggle.onChanged, isNull);

      await tester.tap(find.byKey(const Key('pillPrepare')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('pillAlreadyDone')));
      await tester.pumpAndSettle();
      // On Sunday 20/12 the week offered is the next one (21-27/12).
      final settings = await tester.runAsync(() => db.watchPillBox().first);
      expect(settings!.prepared.keys, [monday]);
      await tester.tap(find.byKey(const Key('pillReminder')));
      await tester.pumpAndSettle();
      expect(find.text('Le jour de la dernière case, à 18:00'), findsOneWidget);
      expect(reminders.pillBoxSyncs.last.first, DateTime(2026, 12, 27, 18));
    });
  });
}
