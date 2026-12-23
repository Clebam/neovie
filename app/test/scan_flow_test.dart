import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neovie/app.dart';
import 'package:neovie/data/database.dart';
import 'package:neovie/data/providers.dart';
import 'package:neovie/domain/gs1.dart';
import 'package:neovie/reminders/providers.dart';
import 'package:neovie/reminders/service.dart';
import 'package:neovie/ui/box_scan_screen.dart';

import 'bdpm.dart';

void main() {
  late AppDatabase db;
  late String nextCode;
  Object? unknown;

  setUp(() {
    db = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
  });
  tearDown(() {
    unknown = null;
    return db.close();
  });

  // Public BDPM box codes: Envarsus 1 mg and 4 mg, 30 tablets.
  const envarsus1 = '0103400930001226172805311012AB';
  const envarsus4 = '3400930001264';

  BoxScan? fakeCamera() {
    final code = parseBoxCode(nextCode);
    final box = code == null ? null : bdpm.byCip(code.cip13);
    return code == null || box == null ? null : (code: code, box: box);
  }

  Future<void> launch(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          remindersProvider.overrideWithValue(NoopReminders()),
          drugCatalogProvider.overrideWithValue(bdpm),
          clockProvider.overrideWithValue(() => DateTime(2026, 12, 10, 9)),
          boxCameraProvider.overrideWithValue(
            (_) async => unknown ?? fakeCamera(),
          ),
        ],
        child: const NeovieApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('a scanned box fills the drug after confirmation', (
    tester,
  ) async {
    nextCode = envarsus1;
    await launch(tester);
    await tester.tap(find.widgetWithText(NavigationDestination, 'Traitement'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Nouveau médicament'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('firstDrugManual')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('scanBox')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('boxConfirm')), findsOneWidget);
    expect(find.text('Envarsus 1 mg'), findsOneWidget);
    expect(find.text('comprimé · boîte de 30'), findsOneWidget);
    expect(
      find.text('Péremption indiquée sur la boîte : 31/05/2028'),
      findsOneWidget,
    );
    await tester.tap(find.text('Utiliser'));
    await tester.pumpAndSettle();
    expect(find.text('Combien de boîtes avez-vous\u202f?'), findsOneWidget);
    expect(
      find.text(
        '1 boîte d’Envarsus 1\u00a0mg de 30 comprimés = 30 comprimés en stock',
      ),
      findsOneWidget,
    );
    await tester.tap(
      find.descendant(
        of: find.byKey(const ValueKey('boxCount-1 mg')),
        matching: find.byKey(const Key('stepperPlus')),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.text(
        '2 boîtes d’Envarsus 1\u00a0mg de 30 comprimés = 60 comprimés en stock',
      ),
      findsOneWidget,
    );

    // Another strength: one line per strength.
    nextCode = envarsus4;
    await tester.tap(find.byKey(const Key('scanAnother')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Utiliser'));
    await tester.pumpAndSettle();
    expect(find.text('Vos boîtes d’Envarsus'), findsOneWidget);
    expect(find.byKey(const ValueKey('scanned-4 mg')), findsOneWidget);

    await tester.ensureVisible(find.text('Continuer'));
    await tester.tap(find.text('Continuer'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle();
    final boxes = await db.select(db.drugBoxes).get();
    expect(
      [for (final b in boxes) (b.strength, b.size, b.reserve)],
      [('1 mg', 30, '30'), ('4 mg', 30, null)],
    );
  });

  testWidgets('« Saisir à la main » in the confirmation fills nothing', (
    tester,
  ) async {
    nextCode = envarsus1;
    await launch(tester);
    await tester.tap(find.widgetWithText(NavigationDestination, 'Traitement'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Nouveau médicament'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('firstDrugManual')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('scanBox')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Saisir à la main'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('drugSearch')), findsOneWidget);
    expect(find.textContaining('Quelles boîtes'), findsNothing);
  });

  testWidgets('another strength scanned on a box card asks first', (
    tester,
  ) async {
    final id = await db.saveDrug(DrugsCompanion.insert(name: 'Envarsus'), [
      DrugBoxesCompanion.insert(
        drugId: 0,
        strength: const Value('1 mg'),
        size: const Value(30),
        openedOn: Value(DateTime(2026, 12, 1)),
      ),
    ]);
    final boxId = (await db.select(db.drugBoxes).getSingle()).id;
    nextCode = envarsus4;
    await launch(tester);
    await tester.tap(find.widgetWithText(NavigationDestination, 'Traitement'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Envarsus').first);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(ValueKey('format$boxId')));
    await tester.tap(find.byKey(ValueKey('format$boxId')));
    await tester.pumpAndSettle();
    expect(find.byKey(ValueKey('scanBox$boxId')), findsOneWidget);
    await tester.ensureVisible(find.byKey(ValueKey('scanBox$boxId')));
    await tester.tap(find.byKey(ValueKey('scanBox$boxId')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Utiliser'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('scanMismatch')), findsOneWidget);
    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('scanMismatch')), findsNothing);
    expect(id, isPositive);
  });

  testWidgets('a code outside the database, typed by hand: linked to the new '
      'product on save', (tester) async {
    unknown = (unknownCode: '3614819998228');
    await launch(tester);
    await tester.tap(find.widgetWithText(NavigationDestination, 'Traitement'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Nouveau médicament'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('firstDrugManual')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('scanBox')));
    await tester.pumpAndSettle();
    expect(
      find.text('Code 3614819998228 : il sera associé à ce produit.'),
      findsOneWidget,
    );
    await tester.enterText(find.byKey(const Key('drugSearch')), 'envars');
    await tester.pumpAndSettle();
    await tester.tap(
      find.text('Envarsus (tacrolimus)', findRichText: true).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Comprimés de 1\u00a0mg'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continuer'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle();
    final drug = (await tester.runAsync(() => db.watchDrugs().first))!.single;
    final link = (await tester.runAsync(() => db.codeLink('3614819998228')))!;
    expect(link.drugId, drug.id);
    expect(link.boxId, isNotNull);
  });
}
