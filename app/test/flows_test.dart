import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neovie/app.dart';
import 'package:neovie/data/database.dart';
import 'package:neovie/data/providers.dart';
import 'package:neovie/data/suggestions.dart';
import 'package:neovie/reminders/providers.dart';
import 'package:neovie/reminders/service.dart';
import 'package:neovie/ui/steps.dart';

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

  Future<void> launch(
    WidgetTester tester, {
    DateTime? now,
    DrugCatalog? catalog,
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          remindersProvider.overrideWithValue(reminders),
          drugCatalogProvider.overrideWithValue(catalog ?? bdpm),
          clockProvider.overrideWithValue(
            () => now ?? DateTime(2026, 12, 7, 7),
          ),
        ],
        child: const NeovieApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> next(WidgetTester tester, [String label = 'Continuer']) async {
    await tester.tap(find.widgetWithText(FilledButton, label));
    await tester.pumpAndSettle();
  }

  Future<void> plus(WidgetTester tester, int boxId, int times) async {
    final button = find.descendant(
      of: find.byKey(ValueKey('units$boxId')),
      matching: find.byKey(const Key('stepperPlus')),
    );
    expect(
      find.descendant(
        of: find.byKey(ValueKey('units$boxId')),
        matching: find.byTooltip('Diminuer'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(of: button, matching: find.byTooltip('Augmenter')),
      findsOneWidget,
    );
    await tester.ensureVisible(button);
    await tester.pumpAndSettle();
    for (var i = 0; i < times; i++) {
      await tester.tap(button);
      await tester.pump();
    }
  }

  testWidgets('add a drug from suggestions, create an intake, mark it taken', (
    tester,
  ) async {
    await launch(tester);

    // Drug, picked from the embedded suggestions.
    await tester.tap(find.widgetWithText(NavigationDestination, 'Traitement'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Nouveau médicament'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('firstDrugManual')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('drugSearch')), 'envars');
    await tester.pumpAndSettle();
    await tester.tap(
      find.text('Envarsus (tacrolimus)', findRichText: true).first,
    );
    await tester.pumpAndSettle();
    expect(
      find.text("Quelles boîtes d’Envarsus avez-vous\u202f?"),
      findsOneWidget,
    );
    await tester.tap(find.text('Comprimés de 1\u00a0mg'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continuer'));
    await tester.pumpAndSettle();
    expect(find.text('Tout est juste\u202f?'), findsOneWidget);
    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Quand prenez-vous'), findsOneWidget);
    await tester.tap(find.text('Plus tard'));
    await tester.pumpAndSettle();
    expect(find.text('Envarsus'), findsOneWidget);
    expect(find.text('tacrolimus'), findsOneWidget);
    expect(find.text('Comprimés'), findsOneWidget);
    expect(find.text('1\u00a0mg'), findsOneWidget);
    expect(find.byKey(const ValueKey('noIntakeTag')), findsOneWidget);

    // Intake at 08:00 with that drug.
    await tester.tap(find.widgetWithText(NavigationDestination, 'Traitement'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Planning'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Nouvelle prise de médicaments'));
    await tester.pumpAndSettle();
    expect(
      find.bySemanticsLabel(RegExp(r'^Question 1 sur \d+ · ')),
      findsWidgets,
    );
    await tester.ensureVisible(
      find.widgetWithText(TextField, 'Nom de la prise de médicaments'),
    );
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'Nom de la prise de médicaments'),
      'Matin',
    );
    await tester.pump();
    await next(tester);
    expect(
      find.text('Quels médicaments prenez-vous à 08:00\u202f?'),
      findsOneWidget,
    );
    await tester.tap(find.text('Envarsus (tacrolimus)'));
    await tester.pumpAndSettle();
    await next(tester);
    final box = (await tester.runAsync(
      () => db.select(db.drugBoxes).getSingle(),
    ))!;
    // Envarsus tablets are not scored in the drug database: whole tablets only.
    expect(box.splittable, isFalse);
    await plus(tester, box.id, 3);
    expect(find.text('À prendre\u00a0: 3\u00a0mg'), findsOneWidget);
    expect(find.text('soit 3\u00a0comprimés de 1\u00a0mg'), findsOneWidget);
    await next(tester);
    expect(find.text('Tout est juste\u202f?'), findsOneWidget);
    await next(tester, 'Enregistrer');
    expect(find.text('Matin'), findsOneWidget);

    // Day view: the intake is upcoming, then taken.
    await tester.tap(find.text("Aujourd’hui"));
    await tester.pumpAndSettle();
    expect(find.text('Matin'), findsOneWidget);
    expect(find.text('08:00'), findsOneWidget);
    expect(drugDose('Envarsus (tacrolimus) 3\u00a0mg'), findsOneWidget);
    expect(find.text('À prendre à 08:00'), findsOneWidget);

    // One hour early: a warning, cancel keeps it unmarked, then confirm.
    await tester.tap(
      find.widgetWithText(FilledButton, 'J’ai pris mes médicaments'),
    );
    await tester.pumpAndSettle();
    expect(find.text('Prise de médicaments en avance'), findsOneWidget);
    expect(
      find.textContaining('prévue à 08:00, dans 1\u00a0h.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();
    expect(find.text('À prendre à 08:00'), findsOneWidget);
    await tester.tap(
      find.widgetWithText(FilledButton, 'J’ai pris mes médicaments'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Valider quand même'));
    await tester.pumpAndSettle();
    expect(find.text('Validée à 07:00'), findsOneWidget);

    final h = (await tester.runAsync(() => db.select(db.history).getSingle()))!;
    expect(h.status, IntakeStatus.taken);
    expect(h.scheduledAt, DateTime(2026, 12, 7, 8));
    expect(h.dose, '3 mg');
  });

  testWidgets('an intake without drug is refused', (tester) async {
    await launch(tester);
    await tester.tap(find.widgetWithText(NavigationDestination, 'Traitement'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Planning'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Nouvelle prise de médicaments'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.widgetWithText(TextField, 'Nom de la prise de médicaments'),
    );
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'Nom de la prise de médicaments'),
      'Soir',
    );
    await tester.pump();
    await next(tester);
    expect(
      tester
          .widget<FilledButton>(find.widgetWithText(FilledButton, 'Continuer'))
          .onPressed,
      isNull,
    );
    expect(await tester.runAsync(() => db.select(db.intakes).get()), isEmpty);
  });

  testWidgets('a drug used in an intake cannot be deleted', (tester) async {
    final id = await db.addDrug(DrugsCompanion.insert(name: 'Cortancyl'));
    await db.saveIntake(IntakesCompanion.insert(label: 'Matin', minutes: 480), [
      (drugId: id, dose: '1', parts: null),
    ], now: DateTime(2026, 12, 1));
    await launch(tester);
    await tester.tap(find.widgetWithText(NavigationDestination, 'Traitement'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cortancyl'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Supprimer'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Supprimer'));
    await tester.pumpAndSettle();
    expect(find.text('Médicament utilisé'), findsOneWidget);
    expect(find.textContaining('Utilisé dans\u00a0: Matin'), findsOneWidget);
    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();
    expect((await tester.runAsync(() => db.drug(id)))!.active, isTrue);
  });

  testWidgets('stopping a drug, then adding the new one', (tester) async {
    final old = await db.addDrug(
      DrugsCompanion.insert(name: 'Prograf'),
      strength: '1 mg',
    );
    await db.saveIntake(IntakesCompanion.insert(label: 'Matin', minutes: 480), [
      (drugId: old, dose: '8 mg', parts: null),
    ], now: DateTime(2026, 12, 1));
    await launch(tester);
    await tester.tap(find.widgetWithText(NavigationDestination, 'Traitement'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Prograf'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Arrêter ce médicament'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Arrêter ce médicament'));
    await tester.pumpAndSettle();
    expect(find.text('Arrêter Prograf\u202f?'), findsOneWidget);
    expect(
      find.textContaining('Il sera retiré de\u00a0: Matin.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Arrêter'));
    await tester.pumpAndSettle();
    expect(find.text('Prograf est arrêté'), findsOneWidget);
    expect(
      find.textContaining(
        'Prises de médicaments supprimées car vides\u00a0: Matin.',
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('Ajouter le nouveau médicament'));
    await tester.pumpAndSettle();
    expect(find.text('Nouveau médicament'), findsWidgets);
    expect((await tester.runAsync(() => db.drug(old)))!.active, isFalse);
    expect((await tester.runAsync(() => db.activeIntakes()))!, isEmpty);
  });

  testWidgets('stopped drugs: folded group, resume, clear after a warning', (
    tester,
  ) async {
    await tester.runAsync(() async {
      await db.addDrug(DrugsCompanion.insert(name: 'Prednisone'));
      for (final name in ['Prograf (tacrolimus)', 'Bactrim']) {
        await db.archiveDrug(
          await db.addDrug(DrugsCompanion.insert(name: name)),
        );
      }
    });
    await launch(tester);
    await tester.tap(find.widgetWithText(NavigationDestination, 'Traitement'));
    await tester.pumpAndSettle();
    expect(find.text('Arrêtés (2)'), findsOneWidget);
    expect(find.text('Bactrim'), findsNothing);

    await tester.tap(find.text('Arrêtés (2)'));
    await tester.pumpAndSettle();
    expect(find.text('tacrolimus · Arrêté'), findsOneWidget);
    await tester.tap(find.text('Bactrim'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Reprendre ce médicament'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Arrêter ce médicament'), findsNothing);
    await tester.tap(find.text('Reprendre ce médicament'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Quand prenez-vous'), findsOneWidget);
    await tester.tap(find.text('Plus tard'));
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Bactrim'), findsOneWidget);
    await tester.dragUntilVisible(
      find.text('Arrêtés (1)'),
      find.text('Bactrim'),
      const Offset(0, -200),
    );
    expect(find.text('Arrêtés (1)'), findsOneWidget);

    await tester.ensureVisible(find.byKey(const ValueKey('clearStopped')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('clearStopped')));
    await tester.pumpAndSettle();
    expect(
      find.text('Vider la liste des médicaments arrêtés\u202f?'),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const ValueKey('confirmClearStopped')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Arrêtés'), findsNothing);
    expect(find.text('Prednisone'), findsOneWidget);
  });

  testWidgets('a drug in use offers to stop it instead of deleting', (
    tester,
  ) async {
    final id = await db.addDrug(DrugsCompanion.insert(name: 'Prograf'));
    await db.saveIntake(IntakesCompanion.insert(label: 'Matin', minutes: 480), [
      (drugId: id, dose: '8 mg', parts: null),
    ], now: DateTime(2026, 12, 1));
    await launch(tester);
    await tester.tap(find.widgetWithText(NavigationDestination, 'Traitement'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Prograf'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Supprimer'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Supprimer'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Arrêtez-le pour le retirer'), findsOneWidget);
    await tester.tap(find.text('Arrêter ce médicament').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Arrêter'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Terminé'));
    await tester.pumpAndSettle();
    expect((await tester.runAsync(() => db.drug(id)))!.active, isFalse);
  });

  testWidgets('swiping an intake no longer deletes it', (tester) async {
    final id = await db.addDrug(DrugsCompanion.insert(name: 'A'));
    await db.saveIntake(IntakesCompanion.insert(label: 'Soir', minutes: 1200), [
      (drugId: id, dose: '1', parts: null),
    ], now: DateTime(2026, 12, 1));
    await launch(tester);
    await tester.tap(find.widgetWithText(NavigationDestination, 'Traitement'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Planning'));
    await tester.pumpAndSettle();
    await tester.drag(find.text('Soir'), const Offset(-600, 0));
    await tester.pumpAndSettle();
    // The swipe moves to the next tab (« Pilulier »), nothing is deleted.
    expect(
      find.text('Supprimer cette prise de médicaments\u202f?'),
      findsNothing,
    );
    expect(await tester.runAsync(() => db.watchIntakes().first), hasLength(1));
  });

  testWidgets('global reminder level is saved', (tester) async {
    await launch(tester);
    await tester.tap(find.text('Réglages'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Rappels des prises de médicaments'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Alarme insistante'));
    await tester.pumpAndSettle();
    expect(
      await tester.runAsync(() => db.watchGlobalReminderLevel().first),
      ReminderLevel.alarm,
    );
  });

  testWidgets('a partial intake hides the one-tap "Pris" button', (
    tester,
  ) async {
    final a = await db.addDrug(DrugsCompanion.insert(name: 'A'));
    final b = await db.addDrug(DrugsCompanion.insert(name: 'B'));
    final id = await db.saveIntake(
      IntakesCompanion.insert(label: 'Matin', minutes: 480),
      [
        (drugId: a, dose: '1', parts: null),
        (drugId: b, dose: '1', parts: null),
      ],
      now: DateTime(2026, 12, 1),
    );
    final scheduled = DateTime(2026, 12, 7, 8);
    await db.markIntake(id, scheduled, IntakeStatus.taken);
    final lineB = (await db.select(db.intakeDrugs).get()).firstWhere(
      (l) => l.drugId == b,
    );
    await db.markDrug(lineB, scheduled, IntakeStatus.notTaken);

    await launch(tester);
    expect(find.text('Partielle'), findsOneWidget);
    expect(
      find.widgetWithText(FilledButton, 'J’ai pris mes médicaments'),
      findsNothing,
    );
  });

  Future<(int, int)> twoIntakes() async {
    final m = await db.addDrug(DrugsCompanion.insert(name: 'Envarsus'));
    final created = DateTime(2026, 12, 7);
    final morning = await db.saveIntake(
      IntakesCompanion.insert(label: 'Matin', minutes: 480),
      [(drugId: m, dose: '3', parts: null)],
      now: created,
    );
    final evening = await db.saveIntake(
      IntakesCompanion.insert(label: 'Soir', minutes: 1200),
      [(drugId: m, dose: '2', parts: null)],
      now: created,
    );
    return (morning, evening);
  }

  Future<List<HistoryEntry>> history(WidgetTester tester) async =>
      (await tester.runAsync(() => db.select(db.history).get()))!;

  testWidgets('a late "Pris" asks the actual intake time', (tester) async {
    await twoIntakes();
    await launch(tester, now: DateTime(2026, 12, 7, 9, 15));
    await tester.tap(
      find.widgetWithText(FilledButton, 'J’ai pris mes médicaments'),
    );
    await tester.pumpAndSettle();
    expect(
      find.text("À quelle heure avez-vous pris vos médicaments\u202f?"),
      findsOneWidget,
    );
    await tester.tap(find.text("À l’heure prévue (08:00)"));
    await tester.pumpAndSettle();
    final h = (await history(tester)).single;
    expect(h.status, IntakeStatus.taken);
    expect(h.takenAt, DateTime(2026, 12, 7, 8));
  });

  testWidgets(
    'an unmarked intake is settled before the next one; "Non" shows the missed-dose alert',
    (tester) async {
      final (morning, evening) = await twoIntakes();
      await launch(tester, now: DateTime(2026, 12, 7, 20, 5));
      expect(find.text('Non validée'), findsOneWidget);
      expect(find.text('Régulariser'), findsOneWidget);

      await tester.tap(
        find.widgetWithText(FilledButton, 'J’ai pris mes médicaments'),
      );
      await tester.pumpAndSettle();
      expect(find.text('Prise de médicaments oubliée'), findsOneWidget);
      expect(
        find.text(
          'Soir, lundi 07/12/2026 20:00\u00a0: prise de médicaments à 20:05 enregistrée.',
        ),
        findsOneWidget,
      );
      expect(find.text('Matin, lundi 07/12/2026 08:00'), findsOneWidget);
      expect(
        find.textContaining("Avez-vous finalement pris vos médicaments\u202f?"),
        findsOneWidget,
      );
      await tester.tap(find.text('Non'));
      await tester.pumpAndSettle();
      expect(find.text('Valider la régularisation'), findsOneWidget);
      expect(find.text('Médicaments non pris'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'Oubli au travail');
      await tester.tap(find.text('Valider').last);
      await tester.pumpAndSettle();
      expect(find.text('Prise de médicaments non effectuée'), findsOneWidget);
      expect(find.text('Matin, lundi 07/12/2026 08:00'), findsOneWidget);
      expect(find.textContaining('Ne doublez pas la dose'), findsOneWidget);
      expect(
        find.textContaining('Ajoutez le numéro de votre équipe'),
        findsOneWidget,
      );
      await tester.tap(find.text('Fermer'));
      await tester.pumpAndSettle();

      final h = await history(tester);
      expect(
        h.firstWhere((e) => e.intakeId == morning).status,
        IntakeStatus.notTaken,
      );
      expect(
        h.firstWhere((e) => e.intakeId == morning).note,
        'Oubli au travail',
      );
      expect(
        h.firstWhere((e) => e.intakeId == evening).status,
        IntakeStatus.taken,
      );
      expect(find.text('Non validée'), findsNothing);
      expect(find.text('Non effectuée'), findsOneWidget);
    },
  );

  testWidgets('the missed-dose alert offers to call the saved team', (
    tester,
  ) async {
    await twoIntakes();
    await tester.runAsync(
      () => db.setTeam(name: 'Néphro CHU', phone: '0200000000'),
    );
    await launch(tester, now: DateTime(2026, 12, 7, 20, 5));
    await tester.tap(find.text('Régulariser'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Non'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Valider').last);
    await tester.pumpAndSettle();
    expect(find.text('Néphro CHU'), findsOneWidget);
    expect(find.text('0200000000'), findsOneWidget);
    expect(find.byKey(const Key('callTeam')), findsOneWidget);
    expect(find.textContaining('Ajoutez le numéro'), findsNothing);
  });

  testWidgets('cancelling the validation saves nothing', (tester) async {
    final (morning, _) = await twoIntakes();
    await launch(tester, now: DateTime(2026, 12, 7, 20, 5));
    await tester.tap(find.text('Régulariser'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Non'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();
    expect(find.text('Prise de médicaments non effectuée'), findsNothing);
    final h = await history(tester);
    expect(h.where((e) => e.intakeId == morning), isEmpty);
    expect(find.text('Non validée'), findsOneWidget);
  });

  testWidgets('skipping the regularisation still marks the current intake', (
    tester,
  ) async {
    final (morning, evening) = await twoIntakes();
    await launch(tester, now: DateTime(2026, 12, 7, 20, 5));
    await tester.tap(
      find.widgetWithText(FilledButton, 'J’ai pris mes médicaments'),
    );
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();

    final h = await history(tester);
    expect(h.where((e) => e.intakeId == morning), isEmpty);
    expect(
      h.firstWhere((e) => e.intakeId == evening).status,
      IntakeStatus.taken,
    );
    expect(find.text('Non validée'), findsOneWidget);
  });

  group('late tiers on the day screen', () {
    testWidgets('a late intake stays in front with its delay', (tester) async {
      await twoIntakes();
      await launch(tester, now: DateTime(2026, 12, 7, 8, 40));
      expect(find.text('En retard de 40\u00a0min'), findsOneWidget);
      expect(find.text('À prendre à 20:00'), findsOneWidget);
    });

    testWidgets('after 2 h it is "Retard important"', (tester) async {
      await twoIntakes();
      await launch(tester, now: DateTime(2026, 12, 7, 13, 40));
      expect(
        find.text('Retard important\u00a0: 5\u00a0h\u00a040'),
        findsOneWidget,
      );
      expect(find.text('Non validée'), findsNothing);
    });

    testWidgets(
      'past half the interval, the next intake takes over and a late validation warns first',
      (tester) async {
        final (morning, _) = await twoIntakes();
        await launch(tester, now: DateTime(2026, 12, 7, 14, 5));
        expect(find.text('Non validée'), findsOneWidget);
        expect(find.text('En cas d’oubli'), findsOneWidget);
        expect(find.text('À prendre à 20:00'), findsOneWidget);
        expect(find.byType(FilledButton), findsOneWidget);

        await tester.tap(find.text('Régulariser'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Oui'));
        await tester.pumpAndSettle();
        expect(find.text('Prise de médicaments oubliée'), findsOneWidget);
        expect(
          find.textContaining('ne prenez pas ces médicaments sans l’avis'),
          findsOneWidget,
        );
        await tester.tap(find.text('Fermer'));
        await tester.pumpAndSettle();
        expect(
          (await history(tester)).where((h) => h.intakeId == morning),
          isEmpty,
        );
      },
    );

    testWidgets('a settled intake taken late shows the lateness alert', (
      tester,
    ) async {
      final (morning, _) = await twoIntakes();
      await launch(tester, now: DateTime(2026, 12, 7, 14, 5));
      await tester.tap(find.text('Régulariser'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Oui'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Je les ai déjà pris'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Maintenant (14:05)'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Valider').last);
      await tester.pumpAndSettle();
      expect(find.text('Prise de médicaments oubliée'), findsOneWidget);
      await tester.tap(find.text('Fermer'));
      await tester.pumpAndSettle();
      final h = (await history(tester))
          .singleWhere((e) => e.intakeId == morning);
      expect(h.status, IntakeStatus.taken);
      expect(h.takenAt, DateTime(2026, 12, 7, 14, 5));
    });

    testWidgets('a settled intake taken on time shows no alert', (
      tester,
    ) async {
      await twoIntakes();
      await launch(tester, now: DateTime(2026, 12, 7, 14, 5));
      await tester.tap(find.text('Régulariser'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Oui'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Je les ai déjà pris'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('À l’heure prévue (08:00)'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Valider').last);
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
    });

    testWidgets('intakes at the same time are both in front', (tester) async {
      final m = await db.addDrug(DrugsCompanion.insert(name: 'Envarsus'));
      for (final label in ['Matin', 'Vitamines']) {
        await db.saveIntake(
          IntakesCompanion.insert(label: label, minutes: 480),
          [(drugId: m, dose: '1', parts: null)],
          now: DateTime(2026, 12, 1),
        );
      }
      await launch(tester);
      expect(
        find.widgetWithText(FilledButton, 'J’ai pris mes médicaments'),
        findsNWidgets(2),
      );
    });

    testWidgets('an unmarked intake of yesterday is in a banner', (
      tester,
    ) async {
      final m = await db.addDrug(DrugsCompanion.insert(name: 'Envarsus'));
      for (final (label, minutes) in [('Matin', 480), ('Soir', 1200)]) {
        await db.saveIntake(
          IntakesCompanion.insert(label: label, minutes: minutes),
          [(drugId: m, dose: '1', parts: null)],
          now: DateTime(2026, 12, 6),
        );
      }
      await db.markIntake(
        1,
        DateTime(2026, 12, 6, 8),
        IntakeStatus.taken,
        takenAt: DateTime(2026, 12, 6, 8),
      );
      await launch(tester, now: DateTime(2026, 12, 7, 8, 10));
      expect(
        find.text("Une prise de médicaments précédente n’a pas été validée."),
        findsOneWidget,
      );
      expect(find.text('Soir, dimanche 06/12/2026 20:00'), findsOneWidget);
      expect(find.text('À prendre à 08:00'), findsOneWidget);
    });
  });

  testWidgets('reminders are re-planned when intakes change', (tester) async {
    await twoIntakes();
    await launch(tester);
    await tester.pump(const Duration(seconds: 1));
    expect(reminders.syncs, isNotEmpty);
    final plan = reminders.syncs.last;
    expect(plan.where((r) => r.rank == 0), hasLength(2 * 7));
    expect(plan.where((r) => r.rank > 0).every((r) => r.at != null), isTrue);
  });

  testWidgets('the drug sheet shows the box end and records a new box', (
    tester,
  ) async {
    final id = await db.saveDrug(DrugsCompanion.insert(name: 'Prograf'), [
      DrugBoxesCompanion(
        drugId: const Value(-1),
        strength: const Value('1 mg'),
        size: const Value(60),
        openedOn: Value(DateTime(2026, 12, 1)),
      ),
    ]);
    await db.saveIntake(IntakesCompanion.insert(label: 'Matin', minutes: 480), [
      (drugId: id, dose: '3 mg', parts: null),
    ], now: DateTime(2026, 12, 1));
    await launch(tester);
    await tester.tap(find.widgetWithText(NavigationDestination, 'Traitement'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Prograf'));
    await tester.pumpAndSettle();
    // 60 units, 3 a day from 01/12: last day 20/12.
    expect(find.text('Mon stock · jusqu’au 20/12'), findsOneWidget);

    // A: two boxes bought, always in reserve; « Annuler » undoes it.
    Future<void> receiveTwo() async {
      await tester.tap(find.byKey(const Key('receiveBoxes')));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byKey(const Key('receiveCount')),
          matching: find.byKey(const Key('stepperPlus')),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.text('Stock jusqu’au 20/12 → 29/01', findRichText: true),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const Key('addToStock')));
      await tester.pumpAndSettle();
    }

    await receiveTwo();
    var box = (await tester.runAsync(() => db.boxesOf(id)))!.single;
    expect(box.reserve, '60,60');
    expect(box.openedOn, DateTime(2026, 12, 1));
    expect(find.text('2 boîtes ajoutées à la réserve'), findsOneWidget);
    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();
    box = (await tester.runAsync(() => db.boxesOf(id)))!.single;
    expect(box.reserve, null);
    expect(
      (await tester.runAsync(() => db.pharmacyVisit()))!.lastVisit,
      isNot(DateTime(2026, 12, 7)),
    );
    await receiveTwo();
    expect(find.text('Mon stock · jusqu’au 29/01'), findsOneWidget);
    expect(find.text('×2'), findsOneWidget);

    // B: the current box is over, the next one is opened today.
    await tester.tap(find.byKey(const Key('openBoxTile')));
    await tester.pumpAndSettle();
    expect(find.text('La boîte en cours (ouverte le 01/12)…'), findsOneWidget);
    await tester.tap(find.byKey(const Key('openBox')));
    await tester.pumpAndSettle();
    box = (await tester.runAsync(() => db.boxesOf(id)))!.single;
    expect(box.size, 60);
    expect(box.openedOn, DateTime(2026, 12, 7));
    expect(box.reserve, '60');
    expect(find.text('Boîte ouverte le 07/12'), findsOneWidget);
    expect(reminders.renewalSyncs, isNotEmpty);

    // « J'ai récupéré des boîtes » noted today's pharmacy visit (switch on by
    // default); « Annuler » above put the old one back.
    final visit = (await tester.runAsync(() => db.pharmacyVisit()))!;
    expect(visit.lastVisit, DateTime(2026, 12, 7));

    // « Pharmacie » replaces the per-drug stock calendar.
    expect(find.text('Calendrier du stock'), findsNothing);
    await tester.scrollUntilVisible(
      find.byKey(const Key('pharmacyCalendarLink')),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.textContaining('Pharmacie possible dès le'), findsOneWidget);
    await tester.tap(find.byKey(const Key('pharmacyCalendarLink')));
    await tester.pumpAndSettle();
    expect(find.text('Décembre 2026'), findsOneWidget);
    expect(
      find.bySemanticsLabel(RegExp(r"^Lundi 07/12/2026, Aujourd’hui")),
      findsOneWidget,
    );
  });

  testWidgets('an implausible dose asks for confirmation', (tester) async {
    final id = await db.saveDrug(
      DrugsCompanion.insert(name: 'CellCept (mycophénolate mofétil)'),
      [],
    );
    await db.saveIntake(IntakesCompanion.insert(label: 'Matin', minutes: 480), [
      (drugId: id, dose: '1,5 g', parts: null),
    ], now: DateTime(2026, 12, 1));
    await launch(tester);
    await tester.tap(find.widgetWithText(NavigationDestination, 'Traitement'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Planning'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Matin'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ValueKey('summaryLine$id')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('amountUnit')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('mg').last);
    await tester.pumpAndSettle();
    await next(tester, 'Valider');
    await next(tester, 'Enregistrer');
    expect(find.text('Vérifiez votre saisie'), findsOneWidget);
    await tester.tap(find.text('Corriger').last);
    await tester.pumpAndSettle();
    final saved = await tester.runAsync(() => db.watchIntakes().first);
    expect(saved!.single.lines.single.line.dose, '1,5 g');
  });

  testWidgets('an implausible strength asks for confirmation', (tester) async {
    final id = await db.addDrug(
      DrugsCompanion.insert(name: 'Prograf (tacrolimus)'),
    );
    await db.saveIntake(IntakesCompanion.insert(label: 'Matin', minutes: 480), [
      (drugId: id, dose: '8 mg', parts: null),
    ], now: DateTime(2026, 12, 1));
    await launch(tester);
    await tester.tap(find.widgetWithText(NavigationDestination, 'Traitement'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Prograf'));
    await tester.pumpAndSettle();
    final box = (await tester.runAsync(() => db.boxesOf(id)))!.single;
    await tester.ensureVisible(find.byKey(ValueKey('format${box.id}')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ValueKey('format${box.id}')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('formatEdit')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Écrit sur la boîte'),
      '2',
    );
    await tester.ensureVisible(find.byKey(const Key('amountUnit')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('amountUnit')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('g').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continuer'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle();
    expect(find.text('Vérifiez votre saisie'), findsOneWidget);
    await tester.tap(find.text('Corriger').last);
    await tester.pumpAndSettle();
    expect(
      (await tester.runAsync(() => db.boxesOf(id)))!.single.strength,
      isNull,
    );
  });

  testWidgets('the intake detail saves only on "Valider", one alert', (
    tester,
  ) async {
    final a = await db.addDrug(DrugsCompanion.insert(name: 'A'));
    final b = await db.addDrug(DrugsCompanion.insert(name: 'B'));
    await db.saveIntake(IntakesCompanion.insert(label: 'Matin', minutes: 480), [
      (drugId: a, dose: '1', parts: null),
      (drugId: b, dose: '1', parts: null),
    ], now: DateTime(2026, 12, 1));
    await launch(tester, now: DateTime(2026, 12, 7, 8, 5));
    await tester.tap(find.text('Matin'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Non pris').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Non pris').last);
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    expect(await history(tester), isEmpty);

    await tester.tap(find.text('Tout marquer comme pris'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Non pris').last);
    await tester.pumpAndSettle();
    expect(await history(tester), isEmpty);

    await tester.tap(find.widgetWithText(FilledButton, 'Valider').last);
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
    final saved = {for (final h in await history(tester)) h.drugId: h.status};
    expect(saved, {a: IntakeStatus.taken, b: IntakeStatus.notTaken});
  });

  testWidgets('a suggestion fills form, strength and box size', (tester) async {
    await launch(
      tester,
      catalog: DrugCatalog.fromJson(
        '{"drugs":[["Cellcept","mycophénolate mofétil",'
        '[["250 mg","gélule",[100]],["500 mg","comprimé",[50]]]]]}',
      ),
    );
    await tester.tap(find.widgetWithText(NavigationDestination, 'Traitement'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Nouveau médicament'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('firstDrugManual')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('drugSearch')), 'cell');
    await tester.pumpAndSettle();
    await tester.tap(
      find.text('Cellcept (mycophénolate mofétil)', findRichText: true),
    );
    await tester.pumpAndSettle();
    expect(find.text('Gélules de 250\u00a0mg'), findsOneWidget);
    await tester.tap(find.text('Comprimés de 500\u00a0mg'));
    await tester.pumpAndSettle();
    // A single usual size is filled in.
    expect(
      find.text('Combien de comprimés dans la boîte\u202f?'),
      findsOneWidget,
    );
    expect(find.text('50'), findsNWidgets(2));
    await tester.tap(find.text('Continuer'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining(
        'Cellcept 500\u00a0mg · boîte de 50 · ouverte le 07/12/2026',
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle();
    final saved = (await tester.runAsync(() => db.select(db.drugs).get()))!;
    expect(saved.single.name, 'Cellcept (mycophénolate mofétil)');
    expect(saved.single.form, 'comprimé');
    final box = (await tester.runAsync(() => db.boxesOf(saved.single.id)))!
        .single;
    expect(box.strength, '500 mg');
    expect(box.size, 50);
    expect(box.openedOn, DateTime(2026, 12, 7));
  });

  testWidgets(
    'a drug outside the list is typed freely, box counted with + / −',
    (tester) async {
      await launch(tester, catalog: DrugCatalog.empty);
      await tester.tap(
        find.widgetWithText(NavigationDestination, 'Traitement'),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Nouveau médicament'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('firstDrugManual')));
      await tester.pumpAndSettle();
      expect(find.text('Continuer'), findsOneWidget);
      await tester.enterText(
        find.byKey(const Key('drugSearch')),
        'Bactrim forte',
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Utiliser «\u00a0Bactrim forte\u00a0»'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ChoiceChip, 'comprimé'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Continuer'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Autre boîte'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('stepperPlus')));
      await tester.pumpAndSettle();
      for (var i = 0; i < 3; i++) {
        await tester.tap(find.byKey(const Key('stepperPlus')));
        await tester.pump();
      }
      expect(
        find.descendant(
          of: find.byType(CountStepper),
          matching: find.text('3'),
        ),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const Key('stepperMinus')));
      await tester.pump();
      await tester.tap(find.text('Continuer'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Enregistrer'));
      await tester.pumpAndSettle();
      final drug = (await tester.runAsync(
        () => db.select(db.drugs).getSingle(),
      ))!;
      expect(drug.name, 'Bactrim forte');
      expect(drug.form, 'comprimé');
      final box = (await tester.runAsync(() => db.boxesOf(drug.id)))!.single;
      expect(box.strength, isNull);
      expect(box.size, 2);
    },
  );

  testWidgets('an intake dose is detailed per box and checked', (tester) async {
    await db.saveDrug(
      DrugsCompanion.insert(name: 'Prograf', form: const Value('gélule')),
      [
        const DrugBoxesCompanion(drugId: Value(-1), strength: Value('5 mg')),
        const DrugBoxesCompanion(drugId: Value(-1), strength: Value('1 mg')),
      ],
    );
    await launch(tester);
    await tester.tap(find.widgetWithText(NavigationDestination, 'Traitement'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Planning'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Nouvelle prise de médicaments'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.widgetWithText(TextField, 'Nom de la prise de médicaments'),
    );
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'Nom de la prise de médicaments'),
      'Matin',
    );
    await tester.pump();
    await next(tester);
    await tester.tap(find.text('Prograf'));
    await tester.pumpAndSettle();
    await next(tester);
    final [five, one] = (await tester.runAsync(
      () => db.select(db.drugBoxes).get(),
    ))!;
    expect(find.text('Ajoutez au moins une unité'), findsOneWidget);
    await plus(tester, five.id, 1);
    await plus(tester, one.id, 3);
    expect(find.text('À prendre\u00a0: 8\u00a0mg'), findsOneWidget);
    expect(
      find.text(
        'soit 1\u00a0gélule de 5\u00a0mg + 3\u00a0gélules de 1\u00a0mg',
      ),
      findsOneWidget,
    );
    await next(tester);
    expect(
      find.text('1\u00a0gélule de 5\u00a0mg + 3\u00a0gélules de 1\u00a0mg'),
      findsOneWidget,
    );
    await next(tester, 'Enregistrer');
    await tester.tap(find.text("Aujourd’hui"));
    await tester.pumpAndSettle();
    expect(drugDose('Prograf 8\u00a0mg'), findsOneWidget);
    expect(find.text('1\u00a0gélule de 5\u00a0mg'), findsOneWidget);
    expect(find.text('3\u00a0gélules de 1\u00a0mg'), findsOneWidget);
  });

  testWidgets('several lines to check: one dialog naming each drug', (
    tester,
  ) async {
    final a = await db.addDrug(
      DrugsCompanion.insert(name: 'Prograf'),
      strength: '5 mg',
    );
    final b = await db.addDrug(
      DrugsCompanion.insert(name: 'CellCept'),
      strength: '500 mg',
    );
    final intake = await db.saveIntake(
      IntakesCompanion.insert(label: 'Matin', minutes: 480),
      [
        (drugId: a, dose: '8 mg', parts: {}),
        (drugId: b, dose: '1,2 g', parts: {}),
      ],
      now: DateTime(2026, 12, 1),
    );
    await launch(tester);
    await tester.tap(find.widgetWithText(NavigationDestination, 'Traitement'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Planning'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Matin'));
    await tester.pumpAndSettle();
    // Unchanged: « Enregistrer » stays greyed.
    expect(
      tester
          .widget<FilledButton>(find.byKey(const Key('intakeMainButton')))
          .onPressed,
      isNull,
    );
    await tester.tap(find.byKey(const Key('ficheHeader')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Soir'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Valider'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle();
    expect(find.text('2 points à vérifier'), findsOneWidget);
    expect(find.textContaining('pour Prograf'), findsOneWidget);
    expect(find.textContaining('pour CellCept'), findsOneWidget);
    await tester.tap(find.text('Annuler').last);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('ficheHeader')), findsOneWidget);
    expect(intake, isPositive);
  });

  testWidgets('opening an intake fills an empty breakdown from new boxes', (
    tester,
  ) async {
    final id = await db.addDrug(DrugsCompanion.insert(name: 'Prograf'));
    await db.saveIntake(IntakesCompanion.insert(label: 'Matin', minutes: 480), [
      (drugId: id, dose: '8 mg', parts: null),
    ], now: DateTime(2026, 12, 1));
    final [box] = await db.boxesOf(id);
    await db.saveDrug(
      DrugsCompanion(id: Value(id), name: const Value('Prograf')),
      [
        DrugBoxesCompanion(
          id: Value(box.id),
          drugId: const Value(-1),
          strength: const Value('5 mg'),
        ),
        const DrugBoxesCompanion(drugId: Value(-1), strength: Value('1 mg')),
      ],
    );
    await launch(tester);
    await tester.tap(find.widgetWithText(NavigationDestination, 'Traitement'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Planning'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Matin'));
    await tester.pumpAndSettle();
    expect(find.text('1 × 5\u00a0mg + 3 × 1\u00a0mg'), findsOneWidget);
  });

  group('box end', () {
    Future<int> setUp() async {
      final prograf = await db.saveDrug(
        DrugsCompanion.insert(name: 'Prograf'),
        [
          DrugBoxesCompanion(
            drugId: const Value(-1),
            strength: const Value('1 mg'),
            size: const Value(30),
            openedOn: Value(DateTime(2026, 11, 20)),
          ),
        ],
      );
      final cellcept = await db.saveDrug(
        DrugsCompanion.insert(name: 'CellCept'),
        [
          DrugBoxesCompanion(
            drugId: const Value(-1),
            strength: const Value('500 mg'),
            size: const Value(100),
            openedOn: Value(DateTime(2026, 12, 1)),
          ),
        ],
      );
      await db.saveIntake(
        IntakesCompanion.insert(label: 'Matin', minutes: 480),
        [
          (drugId: prograf, dose: '3 mg', parts: null),
          (drugId: cellcept, dose: '1,5 g', parts: null),
        ],
        now: DateTime(2026, 11, 1),
      );
      return prograf;
    }

    testWidgets('banner on the day, badge on the list, both open the sheet', (
      tester,
    ) async {
      await setUp();
      await launch(tester);
      // Prograf: 30 units, 3 a day from 20/11 → last day 29/11.
      expect(
        find.text('Prograf 1\u00a0mg\u00a0: stock terminé le 29/11/2026'),
        findsOneWidget,
      );
      expect(find.text('Stock épuisé'), findsOneWidget);
      expect(find.textContaining('CellCept'), findsOneWidget);
      await tester.tap(find.widgetWithText(TextButton, 'Voir'));
      await tester.pumpAndSettle();
      expect(find.text('Fiche du médicament'), findsOneWidget);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(
        find.bySemanticsLabel(
          RegExp('^1 mg, 1 boîte entamée, stock terminé le 29 novembre'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('a box ending within the delay shows its end date', (
      tester,
    ) async {
      await setUp();
      await launch(tester, now: DateTime(2026, 11, 22, 7));
      final card = find.byKey(const ValueKey('pharmacyBeforeCard'));
      expect(
        find.descendant(
          of: card,
          matching: find.text('Pharmacie avant le 29/11'),
        ),
        findsOneWidget,
      );
      await tester.tap(
        find.widgetWithText(NavigationDestination, 'Traitement'),
      );
      await tester.pumpAndSettle();
      expect(
        find.bySemanticsLabel(RegExp('^1 mg, 1 boîte entamée, à renouveler')),
        findsOneWidget,
      );
      expect(find.text('29/11'), findsOneWidget);
    });

    testWidgets('a renewal notification opens the drug sheet', (tester) async {
      final prograf = await setUp();
      await launch(tester);
      reminders.simulate(DrugTap(prograf));
      await tester.pumpAndSettle();
      expect(find.text('Fiche du médicament'), findsOneWidget);
      expect(find.text('Prograf'), findsWidgets);
    });
  });

  testWidgets('settings are grouped by category, no « Avancé » menu', (
    tester,
  ) async {
    await launch(tester);
    await tester.tap(find.text('Réglages'));
    await tester.pumpAndSettle();
    expect(
      find.text('Renouvellement 7\u00a0jours avant la fin du stock'),
      findsOneWidget,
    );
    await tester.tap(find.text('Médicaments et pharmacie'));
    await tester.pumpAndSettle();
    expect(find.text('Rappel de renouvellement'), findsOneWidget);
    expect(find.text('Passage en pharmacie'), findsOneWidget);
    expect(find.text('Avancé'), findsNothing);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(
      find.text('Centre de greffe, médecin traitant, pharmacie'),
      findsOneWidget,
    );
  });

  testWidgets('the time taken can be changed for one drug only', (
    tester,
  ) async {
    final prograf = await db.addDrug(
      DrugsCompanion.insert(name: 'Prograf'),
      strength: '1 mg',
    );
    final cellcept = await db.addDrug(
      DrugsCompanion.insert(name: 'CellCept'),
      strength: '500 mg',
    );
    final soir = await db.saveIntake(
      IntakesCompanion.insert(label: 'Soir', minutes: 1200),
      [
        (drugId: prograf, dose: '4 mg', parts: null),
        (drugId: cellcept, dose: '1,5 g', parts: null),
      ],
      now: DateTime(2026, 12, 1),
    );
    final scheduled = DateTime(2026, 12, 7, 20);
    await db.markIntake(
      soir,
      scheduled,
      IntakeStatus.taken,
      takenAt: scheduled,
    );
    await launch(tester, now: DateTime(2026, 12, 7, 22, 45));
    await tester.tap(find.text('Soir'));
    await tester.pumpAndSettle();
    expect(find.text('Pris à 20:00'), findsNWidgets(2));
    await tester.tap(find.byKey(ValueKey('time$prograf')));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.keyboard_outlined));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), '22');
    await tester.enterText(find.byType(TextFormField).at(1), '40');
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.text('Pris à 22:40'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Valider'));
    await tester.pumpAndSettle();
    final rows = (await tester.runAsync(() => db.select(db.history).get()))!;
    final times = {for (final h in rows) h.drugId: h.takenAt};
    expect(times[prograf], DateTime(2026, 12, 7, 22, 40));
    expect(times[cellcept], scheduled);
  });

  testWidgets('a drug taken in several times keeps one time per box', (
    tester,
  ) async {
    final prograf = await db.saveDrug(DrugsCompanion.insert(name: 'Prograf'), [
      const DrugBoxesCompanion(drugId: Value(-1), strength: Value('5 mg')),
      const DrugBoxesCompanion(drugId: Value(-1), strength: Value('1 mg')),
    ]);
    final [five, _] = await db.boxesOf(prograf);
    final soir = await db.saveIntake(
      IntakesCompanion.insert(label: 'Soir', minutes: 1200),
      [(drugId: prograf, dose: '8 mg', parts: null)],
      now: DateTime(2026, 12, 1),
    );
    final scheduled = DateTime(2026, 12, 7, 20);
    await db.markIntake(
      soir,
      scheduled,
      IntakeStatus.taken,
      takenAt: scheduled,
    );
    await launch(tester, now: DateTime(2026, 12, 7, 22, 45));
    await tester.tap(find.text('Soir'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pris en plusieurs fois'));
    await tester.pumpAndSettle();
    expect(find.text('3 × 1\u00a0mg à 20:00'), findsOneWidget);
    await tester.tap(find.byKey(ValueKey('time$prograf-${five.id}')));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.keyboard_outlined));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), '22');
    await tester.enterText(find.byType(TextFormField).at(1), '40');
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.text('1 × 5\u00a0mg à 22:40'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Valider'));
    await tester.pumpAndSettle();
    final h = (await tester.runAsync(() => db.select(db.history).get()))!
        .single;
    expect(h.detail, '1 × 5 mg à 22:40 + 3 × 1 mg à 20:00');
    expect(h.takenAt, DateTime(2026, 12, 7, 22, 40));
    // One intake a day: 2 h 40 is "Retard important" (until 12 h).
    expect(find.text('Retard important'), findsOneWidget);
    expect(
      find.textContaining(
        'Prograf\u00a0: pris à 22:40 (2\u00a0h\u00a040 de retard)',
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('Fermer'));
    await tester.pumpAndSettle();

    // Reopened: the split is shown as saved.
    await tester.tap(find.text('Soir'));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'En plusieurs fois\u00a0: 1 × 5\u00a0mg à 22:40 + 3 × 1\u00a0mg à 20:00',
      ),
      findsOneWidget,
    );
  });

  testWidgets('a box part not taken is saved, alerted and shown as partial', (
    tester,
  ) async {
    final prograf = await db.saveDrug(DrugsCompanion.insert(name: 'Prograf'), [
      const DrugBoxesCompanion(drugId: Value(-1), strength: Value('5 mg')),
      const DrugBoxesCompanion(drugId: Value(-1), strength: Value('1 mg')),
    ]);
    final [five, one] = await db.boxesOf(prograf);
    final soir = await db.saveIntake(
      IntakesCompanion.insert(label: 'Soir', minutes: 1200),
      [(drugId: prograf, dose: '8 mg', parts: null)],
      now: DateTime(2026, 12, 1),
    );
    final scheduled = DateTime(2026, 12, 7, 20);
    await db.markIntake(
      soir,
      scheduled,
      IntakeStatus.taken,
      takenAt: scheduled,
    );
    await launch(tester, now: DateTime(2026, 12, 7, 20, 30));
    await tester.tap(find.text('Soir'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pris en plusieurs fois'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ValueKey('notTaken$prograf-${one.id}')));
    await tester.pumpAndSettle();
    expect(find.textContaining('mg · Non pris'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Valider'));
    await tester.pumpAndSettle();
    expect(find.text('Prise de médicaments non effectuée'), findsOneWidget);
    await tester.tap(find.text('Fermer'));
    await tester.pumpAndSettle();
    final h = (await tester.runAsync(() => db.select(db.history).get()))!
        .single;
    expect(h.status, IntakeStatus.taken);
    expect(h.detail, '1 × 5 mg à 20:00 + 3 × 1 mg non pris');
    expect(h.takenAt, scheduled);
    expect(find.text('Partielle'), findsOneWidget);
    expect(find.byIcon(Symbols.running_with_errors_rounded), findsWidgets);

    // Every part not taken: the drug is not taken.
    await tester.tap(find.text('Soir'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pris en plusieurs fois'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ValueKey('notTaken$prograf-${five.id}')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ValueKey('notTaken$prograf-${one.id}')));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Valider'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Fermer'));
    await tester.pumpAndSettle();
    final after = (await tester.runAsync(() => db.select(db.history).get()))!
        .single;
    expect(after.status, IntakeStatus.notTaken);
  });
}
