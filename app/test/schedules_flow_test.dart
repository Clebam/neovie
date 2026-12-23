import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neovie/app.dart';
import 'package:neovie/data/database.dart';
import 'package:neovie/data/providers.dart';
import 'package:neovie/domain/reminders.dart';
import 'package:neovie/domain/rhythm.dart';
import 'package:neovie/reminders/providers.dart';
import 'package:neovie/reminders/service.dart';

import 'bdpm.dart';
import 'finders.dart';

void main() {
  late AppDatabase db;
  late NoopReminders reminders;

  setUp(() {
    reminders = NoopReminders();
    db = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
  });
  tearDown(() => db.close());

  /// Monday 7 December 2026, 07:00.
  final now = DateTime(2026, 12, 7, 7);

  Future<void> launch(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          remindersProvider.overrideWithValue(reminders),
          drugCatalogProvider.overrideWithValue(bdpm),
          clockProvider.overrideWithValue(() => now),
        ],
        child: const NeovieApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<T> run<T>(WidgetTester tester, Future<T> Function() f) async =>
      (await tester.runAsync(f)) as T;

  Future<void> tap(WidgetTester tester, Finder finder) async {
    if (finder.evaluate().isEmpty) {
      await tester.scrollUntilVisible(
        finder,
        200,
        scrollable: find.byType(Scrollable).first,
      );
    }
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> next(WidgetTester tester, [String label = 'Continuer']) =>
      tap(tester, find.widgetWithText(FilledButton, label));

  testWidgets('a new drug line is every day; weekdays shows the day chips', (
    tester,
  ) async {
    await run(
      tester,
      () => db.addDrug(
        DrugsCompanion.insert(name: 'Bactrim'),
        strength: '400 mg',
      ),
    );
    await launch(tester);
    await tester.tap(find.widgetWithText(NavigationDestination, 'Traitement'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Planning'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Nouvelle prise de médicaments'));
    await tester.pumpAndSettle();
    expect(find.text('Quels jours\u202f?'), findsNothing);
    await tester.enterText(
      find.widgetWithText(TextField, 'Nom de la prise de médicaments'),
      'Matin',
    );
    await next(tester);
    await tap(tester, find.text('Bactrim'));
    await next(tester);
    await tap(tester, find.text('Rythme\u00a0: tous les jours'));
    expect(find.text('Tous les jours'), findsOneWidget);
    expect(find.byType(FilterChip), findsNothing);
    await tap(tester, find.byKey(const ValueKey('rhythmweekdays')));
    expect(find.byType(FilterChip), findsNWidgets(7));
    await tap(tester, find.byKey(const ValueKey('rhythmdaily')));
    expect(find.byType(FilterChip), findsNothing);
  });

  testWidgets('a typed decimal dose fills the box counters', (tester) async {
    // No form saved: the drug database says Prednisone 5 mg tablets are
    // scored and 1 mg ones are not.
    final drug = await run(
      tester,
      () => db.saveDrug(DrugsCompanion.insert(name: 'Prednisone'), [
        DrugBoxesCompanion.insert(drugId: 0, strength: const Value('5 mg')),
        DrugBoxesCompanion.insert(drugId: 0, strength: const Value('1 mg')),
      ]),
    );
    await launch(tester);
    await tester.tap(find.widgetWithText(NavigationDestination, 'Traitement'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Planning'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Nouvelle prise de médicaments'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'Nom de la prise de médicaments'),
      'Matin',
    );
    await next(tester);
    await tap(tester, find.text('Prednisone'));
    await next(tester);
    final field = find.descendant(
      of: find.byKey(ValueKey('typedDose$drug-0')),
      matching: find.byKey(const Key('amountNumber')),
    );
    await tester.enterText(field, '7.5');
    await tester.pumpAndSettle();
    expect(
      find.textContaining(RegExp(r'1\scomprimé et demi de\s5')),
      findsOneWidget,
    );
    expect(find.textContaining('barre de sécabilité'), findsNothing);
    await tester.enterText(field, '7,25');
    await tester.pumpAndSettle();
    expect(find.textContaining('ne tombe pas juste'), findsOneWidget);
    await tester.enterText(field, '7,5');
    await tester.pumpAndSettle();
    await next(tester);
    await next(tester, 'Enregistrer');
    final line = (await run(
      tester,
      () => db.activeIntakes(),
    )).single.lines.single.line;
    expect(line.dose, '7,5 mg');
  });

  testWidgets('an intake every other day for one week', (tester) async {
    final drug = await run(
      tester,
      () => db.addDrug(
        DrugsCompanion.insert(name: 'Bactrim', form: const Value('comprimé')),
        strength: '400 mg',
      ),
    );
    await launch(tester);
    await tester.tap(find.widgetWithText(NavigationDestination, 'Traitement'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Planning'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Nouvelle prise de médicaments'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'Nom de la prise de médicaments'),
      'Matin',
    );
    await next(tester);
    await tap(tester, find.text('Bactrim'));
    await next(tester);
    await tap(tester, find.text('Rythme\u00a0: tous les jours'));
    await tap(tester, find.byKey(const ValueKey('rhythmdays')));
    expect(find.text('Un jour sur deux'), findsOneWidget);
    await tap(tester, find.byKey(const Key('withEnd')));
    expect(find.text('Dimanche 13/12/2026'), findsOneWidget);
    await next(tester, 'Valider');
    final box = (await run(tester, () => db.boxesOf(drug))).single;
    await tap(
      tester,
      find.descendant(
        of: find.byKey(ValueKey('units${box.id}')),
        matching: find.byKey(const Key('stepperPlus')),
      ),
    );
    await tap(
      tester,
      find.descendant(
        of: find.byKey(ValueKey('units${box.id}')),
        matching: find.byKey(const Key('stepperPlus')),
      ),
    );
    await next(tester);
    expect(
      find.textContaining('Un jour sur deux · jusqu’au 13/12/2026'),
      findsOneWidget,
    );
    await next(tester, 'Enregistrer');

    final intake = (await run(
      tester,
      () => db.activeIntakes(),
    )).single.lines.single.line;
    expect(
      (intake.everyDays, intake.startOn, intake.endOn),
      (2, DateTime(2026, 12, 7), DateTime(2026, 12, 13)),
    );
    final plan = planReminders(
      await run(tester, () => db.activeIntakes()),
      ReminderLevel.simple,
      now: now,
    );
    expect(plan.map((r) => r.at).toSet(), {
      DateTime(2026, 12, 7, 8),
      DateTime(2026, 12, 9, 8),
      DateTime(2026, 12, 11, 8),
      DateTime(2026, 12, 13, 8),
    });

    await tester.tap(find.text('Aujourd’hui'));
    await tester.pumpAndSettle();
    expect(find.text('08:00'), findsOneWidget);
    await tester.tap(find.byTooltip('Jour suivant'));
    await tester.pumpAndSettle();
    expect(find.text('08:00'), findsNothing);
  });

  testWidgets('a tapering plan with a stop, then the dose of each day', (
    tester,
  ) async {
    final drug = await run(tester, () async {
      final id = await db.addDrug(
        DrugsCompanion.insert(
          name: 'Prednisone',
          form: const Value('comprimé'),
        ),
        strength: '5 mg',
      );
      final five = (await db.boxesOf(id)).single;
      await db.saveDrug(DrugsCompanion(id: Value(id)), [
        DrugBoxesCompanion(id: Value(five.id)),
        DrugBoxesCompanion.insert(drugId: id, strength: const Value('1 mg')),
      ]);
      await db.saveIntake(
        IntakesCompanion.insert(label: 'Matin', minutes: 480),
        [(drugId: id, dose: '25 mg', parts: null)],
        now: DateTime(2026, 12, 1),
      );
      return id;
    });
    await launch(tester);
    await tester.tap(find.widgetWithText(NavigationDestination, 'Traitement'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Planning'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Matin'));
    await tester.pumpAndSettle();
    await tap(tester, find.byKey(ValueKey('summaryLine$drug')));
    await tap(tester, find.byKey(const Key('taperOpen')));
    expect(find.text('Plan dégressif'), findsOneWidget);
    expect(find.text('Mardi 08/12/2026'), findsOneWidget);
    final boxes = await run(tester, () => db.boxesOf(drug));
    // Prednisone 5 mg is scored in the drug database: to confirm, « Oui » checked;
    // 1 mg is not: no question.
    expect(find.byKey(ValueKey('taperSplit${boxes[0].id}')), findsOneWidget);
    expect(find.byKey(ValueKey('taperSplit${boxes[1].id}')), findsNothing);

    Finder number(int i) => find.descendant(
      of: find.byKey(ValueKey('taperDose$i-0')),
      matching: find.byKey(const Key('amountNumber')),
    );
    await tester.enterText(number(0), '15');
    await tester.pumpAndSettle();
    expect(find.text('soit 3 comprimés de 5 mg'), findsOneWidget);
    await tap(tester, find.byKey(const Key('taperAdd')));
    await tester.enterText(number(1), '12,5');
    await tester.pumpAndSettle();
    expect(find.text('Palier 1 · 15\u00a0mg'), findsOneWidget);
    // The end date picked as printed on the prescription: the next step
    // keeps its days and moves.
    expect(find.text('jusqu’au 14/12/2026'), findsOneWidget);
    await tap(tester, find.byKey(const ValueKey('taperEnd0')));
    await tester.tap(find.text('10'));
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.text('jusqu’au 10/12/2026'), findsOneWidget);
    expect(find.text('à partir du 11/12/2026'), findsOneWidget);
    await tap(tester, find.byKey(const ValueKey('taperEnd0')));
    await tester.tap(find.text('14'));
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tap(tester, find.byKey(const Key('taperStop')));
    expect(find.text('Arrêt le 22/12/2026'), findsOneWidget);
    await tap(tester, find.byKey(const Key('taperDone')));
    await next(tester, 'Valider');
    expect(find.text('dès le 15/12/2026 : 12,5 mg'), findsOneWidget);
    await next(tester, 'Enregistrer');

    expect(
      (await run(tester, () => db.boxesOf(drug))).map((b) => b.splittable),
      [true, false],
    );
    final steps = await run(tester, () => db.select(db.doseSteps).get());
    expect(
      [for (final s in steps) (s.startOn, s.dose)],
      [
        (DateTime(2026, 12, 8), '15 mg'),
        (DateTime(2026, 12, 15), '12,5 mg'),
        (DateTime(2026, 12, 22), null),
      ],
    );
    final p = (await run(tester, () => db.activeIntakes())).single;
    final mid = p.on(DateTime(2026, 12, 16)).lines.single;
    expect(
      {for (final part in mid.parts) part.box.strength: part.units},
      {'5 mg': 2.5},
    );

    await tester.tap(find.text('Aujourd’hui'));
    await tester.pumpAndSettle();
    expect(drugDose('Prednisone 25 mg'), findsOneWidget);
    await tester.tap(find.byTooltip('Jour suivant'));
    await tester.pumpAndSettle();
    expect(drugDose('Prednisone 15 mg'), findsOneWidget);
  });

  testWidgets('an as-needed dose is logged from the day screen', (
    tester,
  ) async {
    await run(
      tester,
      () => db.addDrug(
        DrugsCompanion.insert(
          name: 'Doliprane',
          form: const Value('comprimé'),
          asNeeded: const Value(true),
          instruction: const Value('3 par jour au maximum'),
        ),
        strength: '1 g',
      ),
    );
    await launch(tester);
    expect(find.byKey(const Key('asNeededSection')), findsOneWidget);
    expect(find.text('Aucune prise de médicaments ce jour.'), findsOneWidget);
    await tap(tester, find.text('J’en ai pris'));
    expect(find.text('3 par jour au maximum'), findsOneWidget);
    expect(find.text('soit 1 g'), findsOneWidget);
    await tap(tester, find.byKey(const Key('asNeededSave')));
    final dose = (await run(
      tester,
      () => db.select(db.asNeededDoses).getSingle(),
    ));
    expect((dose.dose, dose.units, dose.takenAt), ('1 g', 1.0, now));
    expect(
      find.text('Doliprane\u00a0: pris à 07:00, c’est noté.'),
      findsOneWidget,
    );
    expect(find.text('1\u00a0g à 07:00'), findsOneWidget);
  });

  testWidgets(
    'a course ended over a month ago moves to « Prises de médicaments terminées »',
    (tester) async {
      await run(tester, () async {
        final id = await db.addDrug(DrugsCompanion.insert(name: 'Antibio'));
        await db.saveIntake(
          IntakesCompanion.insert(label: 'Cure', minutes: 480),
          [(drugId: id, dose: '1', parts: null)],
          rhythms: {id: Rhythm(endOn: DateTime(2026, 11, 6))},
          now: DateTime(2026, 10, 30),
        );
        await db.saveIntake(
          IntakesCompanion.insert(label: 'Cure récente', minutes: 600),
          [(drugId: id, dose: '1', parts: null)],
          rhythms: {id: Rhythm(endOn: DateTime(2026, 11, 8))},
          now: DateTime(2026, 10, 30),
        );
      });
      await launch(tester);
      await tester.tap(
        find.widgetWithText(NavigationDestination, 'Traitement'),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Planning'));
      await tester.pumpAndSettle();
      expect(find.text('Cure récente'), findsOneWidget);
      expect(find.textContaining('Terminé le 08/11/2026'), findsOneWidget);
      expect(find.text('Cure'), findsNothing);
      await tap(tester, find.byKey(const Key('endedIntakes')));
      expect(find.text('Cure'), findsOneWidget);
    },
  );
}
