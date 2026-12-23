import 'package:drift/drift.dart' show DatabaseConnection, Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neovie/app.dart';
import 'package:neovie/data/database.dart';
import 'package:neovie/data/providers.dart';
import 'package:neovie/domain/rhythm.dart';
import 'package:neovie/reminders/providers.dart';
import 'package:neovie/reminders/service.dart';
import 'package:neovie/ui/amount_field.dart';

import 'bdpm.dart';

/// Editing an intake is a « fiche » with one pencil per block.
void main() {
  late AppDatabase db;

  setUpAll(() => initializeDateFormatting('fr'));
  setUp(() {
    db = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
  });
  tearDown(() => db.close());

  Future<int> openFiche(
    WidgetTester tester, {
    List<({DateTime startOn, String? dose})> steps = const [],
    Rhythm rhythm = Rhythm.daily,
    String? strength = '1 mg',
    bool box = true,
  }) async {
    final entry = DrugsCompanion.insert(
      name: 'Exemplium',
      form: const Value('gélule'),
    );
    final drug = box
        ? await db.addDrug(entry, strength: strength)
        : await db.into(db.drugs).insert(entry);
    await db.saveIntake(
      IntakesCompanion.insert(label: 'Matin', minutes: 480),
      [(drugId: drug, dose: '8 mg', parts: null)],
      now: DateTime(2026, 12, 1),
      rhythms: {drug: rhythm},
      steps: {drug: steps},
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          remindersProvider.overrideWithValue(NoopReminders()),
          drugCatalogProvider.overrideWithValue(bdpm),
          clockProvider.overrideWithValue(() => DateTime(2026, 12, 16, 9)),
        ],
        child: const NeovieApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(NavigationDestination, 'Traitement'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Planning'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Matin'));
    await tester.pumpAndSettle();
    return drug;
  }

  VoidCallback? mainButton(WidgetTester tester) => tester
      .widget<FilledButton>(find.byKey(const Key('intakeMainButton')))
      .onPressed;

  testWidgets('a dose change: highlighted, dated, saved from now', (
    tester,
  ) async {
    final drug = await openFiche(tester);
    expect(find.byKey(const Key('ficheHeader')), findsOneWidget);
    expect(find.textContaining('Question'), findsNothing);
    expect(find.text('Paliers de dose'), findsOneWidget);
    expect(mainButton(tester), isNull);

    await tester.tap(find.byKey(ValueKey('summaryLine$drug')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Question'), findsNothing);
    expect(find.text('Valider'), findsOneWidget);
    final minus = find.byKey(const Key('stepperMinus')).first;
    await tester.ensureVisible(minus);
    await tester.pumpAndSettle();
    await tester.tap(minus);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Valider'));
    await tester.pumpAndSettle();

    expect(find.text('modifié'), findsOneWidget);
    expect(find.textContaining('demain 08:00'), findsOneWidget);
    expect(mainButton(tester), isNotNull);
    await tester.tap(find.byKey(const Key('intakeMainButton')));
    await tester.pumpAndSettle();
    final p = (await tester.runAsync(db.activeIntakes))!.single;
    expect(p.lines.single.line.dose, '7 mg');
    expect(p.closed.single.line.dose, '8 mg');
  });

  testWidgets('« Annuler » in a block restores it; leaving asks first', (
    tester,
  ) async {
    await openFiche(tester);
    await tester.tap(find.byKey(const Key('ficheHeader')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Soir'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();
    expect(find.text('modifié'), findsNothing);
    expect(mainButton(tester), isNull);

    await tester.tap(find.byKey(const Key('ficheHeader')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Soir'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Valider'));
    await tester.pumpAndSettle();
    expect(find.text('modifié'), findsOneWidget);
    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Rester'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('ficheHeader')), findsOneWidget);
  });

  group('the dose of a tapering plan, on 16/12:', () {
    Finder inBlock(int drug, Finder what) => find.descendant(
      of: find.byKey(ValueKey('summaryLine$drug')),
      matching: what,
    );
    void expectDose(int drug, {required String label, required String dose}) {
      expect(inBlock(drug, find.text(label)), findsOneWidget);
      expect(
        inBlock(drug, find.text(dose, findRichText: true)),
        findsOneWidget,
      );
    }

    testWidgets('the step in force, with its own boxes', (tester) async {
      final drug = await openFiche(
        tester,
        steps: [
          (startOn: DateTime(2026, 12, 10), dose: '5 mg'),
          (startOn: DateTime(2026, 12, 16), dose: '3 mg'),
          (startOn: DateTime(2026, 12, 17), dose: '2 mg'),
        ],
      );
      expectDose(drug, label: 'Dose aujourd’hui', dose: '3\u00a0mg');
      expect(inBlock(drug, find.text('Dose')), findsNothing);
      expect(
        inBlock(drug, find.textContaining('3\u00a0gélules')),
        findsOneWidget,
      );
      expect(inBlock(drug, find.textContaining('8\u00a0')), findsNothing);
      expect(find.text('modifié'), findsNothing);
    });

    testWidgets('the prescribed dose before the first step', (tester) async {
      final drug = await openFiche(
        tester,
        steps: [(startOn: DateTime(2026, 12, 17), dose: '5 mg')],
      );
      expectDose(drug, label: 'Dose', dose: '8\u00a0mg');
    });

    testWidgets('the stop, not a dose, once stopped', (tester) async {
      final drug = await openFiche(
        tester,
        steps: [
          (startOn: DateTime(2026, 12, 10), dose: '5 mg'),
          (startOn: DateTime(2026, 12, 15), dose: null),
        ],
      );
      expectDose(drug, label: 'Dose', dose: 'Arrêt le 15/12/2026');
      expect(inBlock(drug, find.textContaining('gélule')), findsNothing);
    });

    testWidgets('no « aujourd’hui » on a day without the drug', (tester) async {
      final drug = await openFiche(
        tester,
        steps: [(startOn: DateTime(2026, 12, 10), dose: '5 mg')],
        rhythm: const Rhythm(parity: DayParity.odd),
      );
      expectDose(drug, label: 'Dose', dose: '5\u00a0mg');
    });

    Future<int> openLine(
      WidgetTester tester,
      List<({DateTime startOn, String? dose})> steps, {
      String? strength = '1 mg',
      bool box = true,
    }) async {
      final drug = await openFiche(
        tester,
        steps: steps,
        strength: strength,
        box: box,
      );
      await tester.tap(find.byKey(ValueKey('summaryLine$drug')));
      await tester.pumpAndSettle();
      return drug;
    }

    Future<void> tap(WidgetTester tester, Finder what) async {
      await tester.ensureVisible(what);
      await tester.pumpAndSettle();
      await tester.tap(what);
      await tester.pumpAndSettle();
    }

    Future<void> deletePlan(WidgetTester tester) async {
      for (final key in ['taperOpen', 'taperDelete']) {
        await tester.scrollUntilVisible(
          find.byKey(Key(key)),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tap(tester, find.byKey(Key(key)));
      }
    }

    for (final box in [true, false]) {
      final suffix = box ? 'a box' : 'no box';
      testWidgets('editing before the plan: until when, $suffix', (
        tester,
      ) async {
        await openLine(tester, [
          (startOn: DateTime(2026, 12, 20), dose: '5 mg'),
        ], box: box);
        expect(find.text('Dose'), findsOneWidget);
        expect(find.text('À prendre\u00a0: 8\u00a0mg'), findsOneWidget);
        expect(find.text('jusqu’au 19/12/2026'), findsOneWidget);
        expect(find.byType(AmountField), findsOneWidget);
      });

      testWidgets('deleting a started plan proposes its dose, $suffix', (
        tester,
      ) async {
        final drug = await openLine(tester, [
          (startOn: DateTime(2026, 12, 10), dose: '5 mg'),
          (startOn: DateTime(2026, 12, 20), dose: '3 mg'),
        ], box: box);
        await deletePlan(tester);
        final field = find.byType(AmountField);
        expect(
          find.descendant(of: field, matching: find.text('5')),
          findsOneWidget,
        );
        expect(find.textContaining('dans le plan supprimé'), findsOneWidget);
        await tester.enterText(
          find.descendant(of: field, matching: find.byType(TextField)),
          '4',
        );
        await tester.pumpAndSettle();
        expect(find.textContaining('dans le plan supprimé'), findsNothing);
        await tap(tester, find.text('Valider'));
        expectDose(drug, label: 'Dose', dose: '5\u00a0mg  4\u00a0mg');
        await tap(tester, find.byKey(const Key('intakeMainButton')));
        final p = (await tester.runAsync(db.activeIntakes))!.single;
        String doseOn(int day) =>
            p.on(DateTime(2026, 12, day)).lines.single.line.dose;
        expect([9, 10, 16, 17].map(doseOn), ['8 mg', '5 mg', '5 mg', '4 mg']);
      });
    }

    testWidgets('deleting a started plan, box without strength: counters', (
      tester,
    ) async {
      await openLine(tester, [
        (startOn: DateTime(2026, 12, 10), dose: '5 mg'),
      ], strength: null);
      await deletePlan(tester);
      expect(find.widgetWithText(AmountField, '5 mg'), findsOneWidget);
      expect(find.textContaining('réglez boîte par boîte'), findsOneWidget);
      expect(find.textContaining('À prendre'), findsNothing);
      expect(
        tester
            .widget<FilledButton>(find.widgetWithText(FilledButton, 'Valider'))
            .onPressed,
        isNull,
      );
    });

    testWidgets('editing a started plan: today’s dose, no field', (
      tester,
    ) async {
      await openLine(tester, [
        (startOn: DateTime(2026, 12, 10), dose: '5 mg'),
        (startOn: DateTime(2026, 12, 20), dose: '3 mg'),
      ]);
      expect(find.text('Dose aujourd’hui'), findsOneWidget);
      expect(find.text('5\u00a0mg'), findsOneWidget);
      expect(find.textContaining('5\u00a0gélules'), findsOneWidget);
      expect(find.textContaining('dès le 20/12'), findsOneWidget);
      expect(find.byType(AmountField), findsNothing);
      expect(find.byKey(const Key('stepperMinus')), findsNothing);
      expect(find.textContaining('8\u00a0'), findsNothing);
      expect(find.textContaining('vant le plan'), findsNothing);

      await tap(tester, find.text('Modifier le plan'));
      expect(find.text('Notez les paliers de votre ordonnance.'), findsOne);
      expect(find.textContaining('Avant le premier palier'), findsNothing);
    });

    testWidgets('deleting a plan stopped today asks for a dose', (
      tester,
    ) async {
      await openLine(tester, [
        (startOn: DateTime(2026, 12, 10), dose: '5 mg'),
        (startOn: DateTime(2026, 12, 15), dose: null),
      ]);
      expect(find.text('Arrêt le 15/12/2026'), findsOneWidget);
      await deletePlan(tester);
      expect(find.byType(AmountField), findsOneWidget);
      expect(find.textContaining('dans le plan supprimé'), findsNothing);
      expect(find.textContaining('À prendre'), findsNothing);
      expect(
        tester
            .widget<FilledButton>(find.widgetWithText(FilledButton, 'Valider'))
            .onPressed,
        isNull,
      );
    });

    testWidgets('deleting a plan not started keeps the dose', (tester) async {
      await openLine(tester, [(startOn: DateTime(2026, 12, 20), dose: '5 mg')]);
      await deletePlan(tester);
      expect(find.text('À prendre\u00a0: 8\u00a0mg'), findsOneWidget);
      expect(find.textContaining('jusqu’au'), findsNothing);
      expect(find.textContaining('dans le plan supprimé'), findsNothing);
    });

    for (final (name, first) in [('started', 10), ('to come', 20)]) {
      testWidgets('the plan $name fits in large text', (tester) async {
        final drug = await openFiche(
          tester,
          steps: [
            (startOn: DateTime(2026, 12, first), dose: '5 mg'),
            (startOn: DateTime(2026, 12, 27), dose: null),
          ],
        );
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(360, 3000);
        addTearDown(tester.view.reset);
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await tester.pumpAndSettle();
        await tap(tester, find.byKey(ValueKey('summaryLine$drug')));
        expect(find.byKey(const Key('taperOpen')), findsOneWidget);
      });
    }

    testWidgets('a plain « Dose » without a plan', (tester) async {
      final drug = await openFiche(tester);
      await tester.tap(find.byKey(ValueKey('summaryLine$drug')));
      await tester.pumpAndSettle();
      expect(find.text('Dose'), findsOneWidget);
      expect(find.text('À prendre\u00a0: 8\u00a0mg'), findsOneWidget);
      expect(find.textContaining('vant le plan'), findsNothing);
    });
  });
}
