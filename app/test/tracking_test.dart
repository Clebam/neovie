import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neovie/app.dart';
import 'package:neovie/data/database.dart';
import 'package:neovie/data/providers.dart';
import 'package:neovie/domain/parameters.dart';
import 'package:neovie/ui/tracking_widgets.dart';

void main() {
  test('parameter icons: lab results share one, vitals have their own', () {
    IconData icon(String key) => parameterIcon(catalogParameter(key)!);
    expect(icon('creatinine'), Symbols.biotech_rounded);
    expect(icon('weight'), Symbols.monitor_weight_rounded);
    expect(icon('fluidIntake'), Symbols.water_full_rounded);
    expect(icon('urineOutput'), Symbols.water_drop_rounded);
    expect(icon('bloodPressure'), Symbols.blood_pressure_rounded);
  });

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

  Future<void> launch(WidgetTester tester, {DateTime? now}) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          clockProvider.overrideWithValue(
            () => now ?? DateTime(2026, 12, 7, 7),
          ),
        ],
        child: const NeovieApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> openPanel(WidgetTester tester) async {
    await tester.tap(find.text('Suivi'));
    await tester.pumpAndSettle();
    await showLabs(tester);
    await tester.tap(find.widgetWithText(FloatingActionButton, 'Ajouter'));
    await tester.pumpAndSettle();
    await tester.tap(find.text("Résultats d’une prise de sang"));
    await tester.pumpAndSettle();
  }

  Finder field(String key) => find.byKey(Key('panel$key'));

  testWidgets('a lab panel fills the latest values', (tester) async {
    await launch(tester);
    await tester.tap(find.text('Suivi'));
    await tester.pumpAndSettle();
    await showLabs(tester);
    expect(find.text('Créatinine'), findsOneWidget);
    expect(find.text('Aucune valeur'), findsWidgets);

    await tester.tap(find.widgetWithText(FloatingActionButton, 'Ajouter'));
    await tester.pumpAndSettle();
    await tester.tap(find.text("Résultats d’une prise de sang"));
    await tester.pumpAndSettle();
    expect(find.text('lun. 07/12/2026 07:00'), findsOneWidget);
    await tester.enterText(field('creatinine'), '120');
    await tester.enterText(field('egfr'), '58');
    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle();

    expect(
      find.text('120\u00a0µmol/L · le 07/12/2026', findRichText: true),
      findsOneWidget,
    );
    expect(
      find.text('58\u00a0mL/min/1,73 m² · le 07/12/2026', findRichText: true),
      findsOneWidget,
    );
    expect(find.text('1 bilan depuis le 07/12/2026'), findsOneWidget);
  });

  testWidgets('an empty or invalid lab panel is refused', (tester) async {
    await launch(tester);
    await openPanel(tester);
    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle();
    expect(find.text('Saisissez au moins une valeur'), findsOneWidget);
    await tester.enterText(field('creatinine'), 'abc');
    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle();
    expect(find.text('Nombre invalide'), findsOneWidget);
    final rows = await tester.runAsync(() => db.select(db.measurements).get());
    expect(rows, isEmpty);
  });

  testWidgets('values follow the preferred unit', (tester) async {
    await db.setUnitPreference('creatinine', 'mg/dL');
    await db.addLabPanel(DateTime(2026, 12, 7, 7), {'creatinine': 120});
    await launch(tester);
    await tester.tap(find.text('Suivi'));
    await tester.pumpAndSettle();
    await showLabs(tester);
    expect(
      find.text('1,36\u00a0mg/dL · le 07/12/2026', findRichText: true),
      findsOneWidget,
    );
  });

  testWidgets('blood pressure is entered in the quick panel', (tester) async {
    await launch(tester);
    await tester.tap(find.text('Suivi'));
    await tester.pumpAndSettle();
    await showLabs(tester);
    await tester.tap(find.widgetWithText(FloatingActionButton, 'Ajouter'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tension'));
    await tester.pumpAndSettle();
    expect(find.text('Tension du jour'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('quickValue')), '128');
    await tester.enterText(find.byKey(const Key('quickValue2')), '79');
    await tester.pump();
    expect(find.text("mmHg · aujourd’hui 07:00"), findsOneWidget);
    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Constantes'));
    await tester.pumpAndSettle();
    expect(
      find.text('128/79\u00a0mmHg · le 07/12/2026', findRichText: true),
      findsOneWidget,
    );
  });

  testWidgets('an unusual temperature asks for confirmation', (tester) async {
    await launch(tester);
    await tester.tap(find.text('Suivi'));
    await tester.pumpAndSettle();
    await showLabs(tester);
    await tester.tap(find.widgetWithText(FloatingActionButton, 'Ajouter'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Température'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('quickValue')), '368');
    await tester.pump();
    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle();
    expect(find.text('Valeur inhabituelle'), findsOneWidget);
    expect(find.textContaining('Température\u00a0: 368'), findsOneWidget);
    await tester.tap(find.text('Corriger'));
    await tester.pumpAndSettle();
    expect(
      await tester.runAsync(() => db.select(db.measurements).get()),
      isEmpty,
    );
    await tester.enterText(find.byKey(const Key('quickValue')), '36,8');
    await tester.pump();
    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle();
    expect(find.text('Valeur inhabituelle'), findsNothing);
    final saved = await tester.runAsync(() => db.select(db.measurements).get());
    expect(saved!.single.value, 36.8);
  });

  testWidgets('16/12: no « Ma zone »: the values are shown without any '
      'judgement', (tester) async {
    await db.addLabPanel(DateTime(2026, 11, 26, 7), {'creatinine': 122});
    await db.addLabPanel(DateTime(2026, 12, 7, 7), {'creatinine': 118});
    await launch(tester);
    await tester.tap(find.text('Suivi'));
    await tester.pumpAndSettle();
    await showLabs(tester);
    expect(find.text('-4 depuis le 26/11/2026'), findsOneWidget);
    await tester.tap(find.text('Créatinine'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Ma zone'), findsNothing);
  });

  testWidgets('fluid intake and urine output share the 24 h period', (
    tester,
  ) async {
    // Drinks are offered for a kidney, not tracked by default.
    await db.setTrackedKeys([
      ...defaultTrackedKeys(Organ.initial),
      'fluidIntake',
    ]);
    await launch(tester, now: DateTime(2026, 12, 8, 9, 30));
    await tester.tap(find.text('Suivi'));
    await tester.pumpAndSettle();
    await showLabs(tester);
    await tester.tap(find.widgetWithText(FloatingActionButton, 'Ajouter'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Boissons'));
    await tester.pumpAndSettle();
    expect(find.text('Boissons des dernières 24\u00a0h'), findsOneWidget);
    await tester.tap(find.text("Ajouter l’objectif donné par votre équipe"));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, '2');
    await tester.tap(find.text('Enregistrer').last);
    await tester.pumpAndSettle();
    expect(
      find.text('Objectif donné par votre équipe\u00a0: 2\u00a0L'),
      findsOneWidget,
    );
    await tester.tap(find.text('1,5'));
    await tester.pump();
    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FloatingActionButton, 'Ajouter'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Diurèse'));
    await tester.pumpAndSettle();
    expect(find.textContaining('lundi 09:00 à mardi 09:00'), findsOneWidget);
    expect(find.text('1,5\u00a0L'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('dailyValue')), '1,7');
    await tester.pump();
    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Constantes'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Boissons sur la même période\u00a0: 1,5\u00a0L'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    final rows = await tester.runAsync(() => db.select(db.measurements).get());
    expect(
      {for (final m in rows!) m.parameter: m.value},
      {'fluidIntake': 1500, 'urineOutput': 1700},
    );
  });

  testWidgets('the lab history groups results by blood test', (tester) async {
    await db.addLabPanel(DateTime(2026, 11, 26, 7), {
      'creatinine': 122,
      'egfr': 55,
    });
    await db.addLabPanel(DateTime(2026, 12, 7, 7), {'creatinine': 118});
    await launch(tester);
    await tester.tap(find.text('Suivi'));
    await tester.pumpAndSettle();
    await showLabs(tester);
    await tester.scrollUntilVisible(
      find.text('Historique des bilans'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('2 bilans depuis le 26/11/2026'), findsOneWidget);
    await tester.tap(find.text('Historique des bilans'));
    await tester.pumpAndSettle();
    expect(find.text('Bilan du 07/12/2026'), findsOneWidget);
    expect(find.text('Bilan du 26/11/2026'), findsOneWidget);
    expect(
      find.text('DFG 55\u00a0mL/min/1,73 m²', findRichText: true),
      findsOneWidget,
    );
  });

  testWidgets('the missed-dose alert shows the saved protocol', (tester) async {
    final m = await db.addDrug(DrugsCompanion.insert(name: 'Envarsus'));
    for (final (label, minutes) in [('Matin', 480), ('Soir', 1200)]) {
      await db.saveIntake(
        IntakesCompanion.insert(label: label, minutes: minutes),
        [(drugId: m, dose: '1', parts: null)],
        now: DateTime(2026, 12, 7),
      );
    }
    await db.setMissedDoseProtocol('Moins de 6 h de retard : prendre.');
    await launch(tester, now: DateTime(2026, 12, 7, 20, 5));
    await tester.tap(find.text('Régulariser'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Non'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Valider').last);
    await tester.pumpAndSettle();
    expect(find.text('Prise de médicaments non effectuée'), findsOneWidget);
    expect(find.byKey(const Key('alertProtocol')), findsOneWidget);
    expect(find.text('Moins de 6 h de retard : prendre.'), findsOneWidget);
  });

  testWidgets('a usual parameter is switched on from the list', (tester) async {
    await launch(tester);
    await tester.tap(find.text('Suivi'));
    await tester.pumpAndSettle();
    await showLabs(tester);
    expect(find.text('DFG'), findsOneWidget);
    expect(find.text('Tacrolimus (résiduel)'), findsNothing);

    await tester.tap(find.byTooltip('Modifier la liste'));
    await tester.pumpAndSettle();
    expect(find.text('Toujours suivis'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('usualtacrolimus')));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Tacrolimus (résiduel)'), findsOneWidget);
  });

  testWidgets('the liver brings its own essential results', (tester) async {
    await launch(tester);
    await tester.tap(find.text('Réglages'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Suivi (bilans, mesures)'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('organliver')));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Suivi'));
    await tester.pumpAndSettle();
    await showLabs(tester);
    expect(find.text('ALAT (TGP)'), findsOneWidget);
    expect(find.text('DFG'), findsNothing);
  });

  testWidgets('the add sheet searches, and turns the search into an entry', (
    tester,
  ) async {
    await launch(tester);
    await tester.tap(find.text('Suivi'));
    await tester.pumpAndSettle();
    await showLabs(tester);
    await tester.tap(find.byTooltip('Modifier la liste'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ajouter une ligne'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('parameterSearch')), 'gamma');
    await tester.pumpAndSettle();
    expect(find.text('Gamma-GT'), findsOneWidget);
    expect(find.text('Plaquettes'), findsNothing);
    await tester.enterText(
      find.byKey(const Key('parameterSearch')),
      'globules blancs',
    );
    await tester.pumpAndSettle();
    expect(find.text('Leucocytes'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('parameterSearch')), 'Zinc');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Créer «\u00a0Zinc\u00a0»'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(TextFormField, 'Zinc'), findsOneWidget);
  });

  testWidgets('a free entry is created from a lab panel', (tester) async {
    await launch(tester);
    await openPanel(tester);
    await tester.tap(find.text('Autre analyse'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Créer une entrée'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Nom'),
      'Vitamine D',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Unité (facultative)'),
      'ng/mL',
    );
    await tester.tap(find.text('Enregistrer').last);
    await tester.pumpAndSettle();

    await tester.enterText(field('custom.1'), '32,5');
    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('32,5\u00a0ng/mL · le 07/12/2026', findRichText: true),
      200,
      scrollable: find.byType(Scrollable).last,
    );
  });

  testWidgets('removing a line hides it but keeps its values', (tester) async {
    await db.addTracked('crp');
    await db.addLabPanel(DateTime(2026, 12, 7, 7), {'crp': 5});
    await launch(tester);
    await tester.tap(find.text('Suivi'));
    await tester.pumpAndSettle();
    await showLabs(tester);
    expect(find.text('CRP'), findsOneWidget);
    await tester.tap(find.byTooltip('Modifier la liste'));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.widgetWithText(ListTile, 'Créatinine'),
        matching: find.byTooltip('Retirer de la liste'),
      ),
      findsNothing,
    );
    await tester.scrollUntilVisible(
      find.text('CRP'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(
      find.descendant(
        of: find.widgetWithText(ListTile, 'CRP'),
        matching: find.byTooltip('Retirer de la liste'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('CRP'), findsNothing);
    final rows = await tester.runAsync(() => db.select(db.measurements).get());
    expect(rows, hasLength(1));
  });
}

/// Suivi opens on Rendez-vous: go to Analyses.
Future<void> showLabs(WidgetTester tester) async {
  if (find.text('Analyses').evaluate().isEmpty) return;
  await tester.tap(find.text('Analyses'));
  await tester.pumpAndSettle();
}
