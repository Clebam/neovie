import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neovie/data/database.dart';
import 'package:neovie/data/providers.dart';
import 'package:neovie/l10n/app_localizations.dart';
import 'package:neovie/reminders/providers.dart';
import 'package:neovie/reminders/service.dart';
import 'package:neovie/ui/box_edit_screens.dart';
import 'package:neovie/ui/box_scan_screen.dart';
import 'package:neovie/ui/drug_sheet_screen.dart';
import 'package:neovie/ui/theme.dart';

import 'bdpm.dart';

/// A barcode outside the drug database (food supplement, linear EAN-13)
/// linked to a product of the list, recognised next time, deletable.
void main() {
  late AppDatabase db;
  Object? camera;

  setUp(() {
    db = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
  });
  tearDown(() => db.close());

  const ean = '3760001234567';

  Future<(Drug, DrugBox)> seed() async {
    final id = await db.saveDrug(DrugsCompanion.insert(name: 'Gammazol'), [
      DrugBoxesCompanion.insert(drugId: 0, strength: const Value('25 µg')),
    ]);
    await db.saveDrug(DrugsCompanion.insert(name: 'Betacil'), const []);
    final drug = (await db.watchDrugs().first).firstWhere((d) => d.id == id);
    return (drug, (await db.boxesOf(id)).single);
  }

  Future<void> show(WidgetTester tester, Widget Function() screen) async {
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          remindersProvider.overrideWithValue(NoopReminders()),
          drugCatalogProvider.overrideWithValue(bdpm),
          clockProvider.overrideWithValue(() => DateTime(2026, 12, 22, 9)),
          boxCameraProvider.overrideWithValue((_) async => camera),
        ],
        child: MaterialApp(
          theme: buildTheme(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('fr'),
          // The lists are loaded as in the app, where « Traitement » shows them.
          home: Consumer(
            builder: (_, ref, _) {
              ref.watch(drugsProvider);
              ref.watch(boxesProvider);
              return screen();
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('« Associer à un produit » keeps the code on the phone', (
    tester,
  ) async {
    final (drug, box) = (await tester.runAsync(seed))!;
    LinkedCode? linked;
    await show(
      tester,
      () => Consumer(
        builder: (context, ref, _) => Scaffold(
          body: TextButton(
            onPressed: () async =>
                linked = await linkCodeToProduct(context, ref, ean),
            child: const Text('go'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();
    expect(find.text('Associer ce code à'), findsOneWidget);
    expect(find.text('Gammazol 25\u00a0µg'), findsOneWidget);
    expect(find.text('Betacil'), findsOneWidget);
    expect(find.text('+ Saisir un nouveau produit'), findsOneWidget);
    await tester.tap(find.byKey(ValueKey('linkTo${drug.id}-${box.id}')));
    await tester.pumpAndSettle();
    expect(linked, (code: ean, drugId: drug.id, boxId: box.id));
    final row = (await tester.runAsync(() => db.codeLink(ean)))!;
    expect((row.drugId, row.boxId), (drug.id, box.id));
  });

  testWidgets('a linked code opens « J’ai récupéré des boîtes » of its '
      'format; another product says so', (tester) async {
    final (drug, box) = (await tester.runAsync(seed))!;
    await show(
      tester,
      () => Consumer(
        builder: (context, ref, _) => Scaffold(
          body: TextButton(
            onPressed: () => scanIntoFormat(context, ref, drug, box),
            child: const Text('go'),
          ),
        ),
      ),
    );
    camera = (code: ean, drugId: drug.id + 1, boxId: null);
    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();
    expect(
      find.text('Ce code est associé à un autre produit de votre liste.'),
      findsOneWidget,
    );
    camera = (code: ean, drugId: drug.id, boxId: box.id);
    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('addToStock')), findsOneWidget);
  });

  testWidgets('the drug sheet lists the linked codes, each deletable', (
    tester,
  ) async {
    final (drug, box) = (await tester.runAsync(seed))!;
    await tester.runAsync(
      () => db.linkCode(
        ean,
        drugId: drug.id,
        boxId: box.id,
        now: DateTime(2026, 12, 20),
      ),
    );
    await show(tester, () => DrugSheetScreen(drugId: drug.id));
    expect(find.text('Codes-barres associés'), findsOneWidget);
    expect(find.text('Code $ean'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('deleteCode$ean')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('linkedCodes')), findsNothing);
    expect(await tester.runAsync(() => db.codeLink(ean)), isNull);
  });

  testWidgets('deleting the product deletes its codes', (tester) async {
    final (drug, _) = (await tester.runAsync(seed))!;
    await tester.runAsync(() async {
      await db.linkCode(ean, drugId: drug.id, now: DateTime(2026, 12, 20));
      await db.customStatement('PRAGMA foreign_keys = ON');
      await (db.delete(db.drugs)..where((d) => d.id.equals(drug.id))).go();
    });
    expect(await tester.runAsync(() => db.codeLink(ean)), isNull);
  });
}
