import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neovie/app.dart';
import 'package:neovie/data/database.dart';
import 'package:neovie/data/providers.dart';
import 'package:neovie/domain/breakdown.dart';
import 'package:neovie/domain/day.dart';
import 'package:neovie/domain/renewal.dart' show boxUnit;
import 'package:neovie/reminders/providers.dart';
import 'package:neovie/reminders/service.dart';

import 'bdpm.dart';

DrugBox _box(int id, String? strength) =>
    DrugBox(id: id, drugId: 1, strength: strength);

void main() {
  group('dose unit and proposed dose', () {
    test('one strength: one unit of it', () {
      expect(suggestedDose([_box(1, '10 mg')]), '10 mg');
      expect(doseUnitsFor([_box(1, '10 mg')]).first, 'mg');
    });

    test('several strengths: one unit of each', () {
      expect(suggestedDose([_box(1, '10 mg'), _box(2, '2 mg')]), '12 mg');
      expect(suggestedDose([_box(1, '1 g'), _box(2, '500 mg')]), '1,5 g');
    });

    test('UI and mL boxes keep their unit and split', () {
      expect(suggestedDose([_box(1, '1000 UI')]), '1000 UI');
      expect(doseUnitsFor([_box(1, '5 mL')]).first, 'mL');
      final parts = suggestBreakdown('3000 UI', [
        _box(1, '1000 UI'),
        _box(2, '2000 UI'),
      ])!;
      expect({for (final p in parts) p.box.id: p.units}, {1: 1, 2: 1});
    });

    test('no strength: a count of units of the form', () {
      expect(suggestedDose([_box(1, null)]), '1');
      expect(doseUnitsFor([_box(1, null)]).first, boxUnit);
    });
  });

  group('« Quand prenez-vous … ? »', () {
    late AppDatabase db;
    late int drug;
    late int morning;

    setUp(() async {
      db = AppDatabase(
        DatabaseConnection(
          NativeDatabase.memory(),
          closeStreamsSynchronously: true,
        ),
      );
    });
    tearDown(() => db.close());

    Future<void> seed([
      List<String> strengths = const ['10 mg', '2 mg'],
    ]) async {
      drug = await db.saveDrug(
        DrugsCompanion.insert(name: 'Exemplium', form: const Value('gélule')),
        [
          for (final s in strengths)
            DrugBoxesCompanion.insert(drugId: 0, strength: Value(s)),
        ],
      );
      morning = await db.saveIntake(
        IntakesCompanion.insert(label: 'Matin', minutes: 480),
        const [],
        now: DateTime(2026, 12, 1),
      );
      await db.saveIntake(
        IntakesCompanion.insert(label: 'Soir', minutes: 1200),
        const [],
        now: DateTime(2026, 12, 1),
      );
    }

    Future<void> launch(WidgetTester tester, {List<String>? strengths}) async {
      await tester.runAsync(() => strengths == null ? seed() : seed(strengths));
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
            remindersProvider.overrideWithValue(NoopReminders()),
            drugCatalogProvider.overrideWithValue(bdpm),
            clockProvider.overrideWithValue(() => DateTime(2026, 12, 7, 7)),
          ],
          child: const NeovieApp(),
        ),
      );
      await tester.pumpAndSettle();
    }

    Future<void> tap(WidgetTester tester, Finder f) async {
      await tester.ensureVisible(f);
      await tester.pumpAndSettle();
      await tester.tap(f);
      await tester.pumpAndSettle();
    }

    testWidgets('a time added then « Plus tard »: no empty intake left', (
      tester,
    ) async {
      await launch(tester);
      await tester.tap(
        find.widgetWithText(NavigationDestination, 'Traitement'),
      );
      await tester.pumpAndSettle();
      await tap(tester, find.byKey(const ValueKey('noIntakeTag')));
      await tap(tester, find.byKey(const Key('addIntakeTime')));
      await tap(tester, find.byIcon(Icons.keyboard_outlined));
      await tester.enterText(find.byType(TextField).first, '9');
      await tester.pumpAndSettle();
      await tap(tester, find.text('OK'));
      expect((await tester.runAsync(db.activeIntakes))!, hasLength(3));
      await tap(tester, find.text('Plus tard'));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pumpAndSettle();
      expect((await tester.runAsync(db.activeIntakes))!, hasLength(2));
    });

    testWidgets('one strength: the proposed dose is shown too', (tester) async {
      await launch(tester, strengths: const ['10 mg']);
      await tester.tap(
        find.widgetWithText(NavigationDestination, 'Traitement'),
      );
      await tester.pumpAndSettle();
      await tap(tester, find.byKey(const ValueKey('noIntakeTag')));
      expect(
        find.textContaining('Dose proposée : une gélule. Corrigez-la'),
        findsOne,
      );
      expect(find.textContaining('de chaque dosage'), findsNothing);
    });

    testWidgets('two strengths, two intakes, every other day', (tester) async {
      await launch(tester);
      // No drug yet: both intakes stay out of the day screen.
      expect(find.text('Matin'), findsNothing);
      await tester.tap(
        find.widgetWithText(NavigationDestination, 'Traitement'),
      );
      await tester.pumpAndSettle();
      await tap(tester, find.byKey(const ValueKey('noIntakeTag')));
      expect(find.text('Quand prenez-vous Exemplium ?'), findsOneWidget);
      expect(find.textContaining('Dose proposée : une gélule'), findsOne);

      await tap(tester, find.text('Matin'));
      await tap(tester, find.text('Soir'));
      expect(
        find.text('1 gélule de 10 mg + 1 gélule de 2 mg'),
        findsNWidgets(2),
      );

      await tap(tester, find.text('Rythme : tous les jours'));
      await tap(tester, find.byKey(const ValueKey('rhythmdays')));
      await tap(tester, find.byKey(const Key('rhythmDone')));
      expect(find.text('Rythme : un jour sur deux'), findsOneWidget);
      await tap(tester, find.byKey(const Key('saveDrugIntakes')));

      final intakes = (await tester.runAsync(db.activeIntakes))!;
      for (final i in intakes) {
        final l = i.lines.single;
        expect(l.line.dose, '12 mg');
        expect((l.line.everyDays, l.line.startOn), (2, DateTime(2026, 12, 7)));
        expect(l.parts.map((p) => p.units), [1, 1]);
      }
      final p = intakes.firstWhere((i) => i.intake.id == morning);
      expect(occursOn(p, DateTime(2026, 12, 7)), isTrue);
      expect(occursOn(p, DateTime(2026, 12, 8)), isFalse);
      expect(drug, isPositive);
    });

    testWidgets('odd days of the month', (tester) async {
      await launch(tester, strengths: const ['10 mg']);
      await tester.tap(
        find.widgetWithText(NavigationDestination, 'Traitement'),
      );
      await tester.pumpAndSettle();
      await tap(tester, find.byKey(const ValueKey('noIntakeTag')));
      await tap(tester, find.text('Matin'));
      await tap(tester, find.textContaining('tous les jours'));
      await tap(tester, find.byKey(const ValueKey('rhythmparity')));
      expect(find.textContaining('deux jours impairs de suite'), findsOne);
      await tap(tester, find.byKey(const Key('rhythmDone')));
      expect(find.textContaining('les jours impairs (1, 3, 5…)'), findsOne);
      await tap(tester, find.byKey(const Key('saveDrugIntakes')));
      final line = (await tester.runAsync(db.activeIntakes))!
          .firstWhere((i) => i.intake.id == morning)
          .lines
          .single
          .line;
      expect((line.dayParity, line.startOn), (DayParity.odd.code, null));
    });

    test('changing the intakes of a drug: dose, rhythm, untick', () async {
      await seed();
      await db.setDrugIntakes(drug, {
        morning: (dose: '10 mg', rhythm: Rhythm.daily),
      }, now: DateTime(2026, 12, 7));
      await db.setDrugIntakes(drug, {
        morning + 1: (dose: '2 mg', rhythm: const Rhythm(weekdays: 1)),
      }, now: DateTime(2026, 12, 7));
      final intakes = await db.activeIntakes();
      expect(intakes.firstWhere((i) => i.intake.id == morning).lines, isEmpty);
      final evening = intakes.firstWhere((i) => i.intake.id == morning + 1);
      expect(evening.lines.single.line.weekdays, 1);
      expect(evening.lines.single.parts.single.units, 1);
      await db.setDrugIntakes(drug, {
        morning + 1: (dose: '12 mg', rhythm: const Rhythm(weekdays: 1)),
      });
      final parts = (await db.intake(morning + 1))!.lines.single.parts;
      expect(parts.map((p) => p.units), [1, 1]);
    });
  });
}
