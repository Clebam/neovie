import 'dart:io';
import 'dart:ui' as ui;

import 'package:drift/drift.dart' show DatabaseConnection, Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neovie/app.dart';
import 'package:neovie/data/database.dart';
import 'package:neovie/data/providers.dart';
import 'package:neovie/reminders/providers.dart';
import 'package:neovie/reminders/service.dart';
import 'package:neovie/ui/prescription_boxes_screen.dart';
import 'package:neovie/ui/report_problem.dart';

import 'bdpm.dart';

void main() {
  late AppDatabase db;
  late Directory dir;

  setUpAll(() => initializeDateFormatting('fr'));

  setUp(() {
    db = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    dir = Directory.systemTemp.createTempSync('neovie-reports');
  });
  tearDown(() async {
    await db.close();
    dir.deleteSync(recursive: true);
  });

  test('saved boxes of a prescription, to correct them again', () async {
    final id = await db.saveDrug(DrugsCompanion.insert(name: 'Prednisone'), [
      DrugBoxesCompanion.insert(drugId: 0, strength: const Value('5 mg')),
    ]);
    final box = (await db.boxesOf(id)).single;
    expect((await prescribedBoxesOf(db, [id])).single.count, 0);
    await db.setBoxStock(
      box.id,
      size: 30,
      count: 3,
      openedOn: DateTime(2026, 12, 11),
    );
    final [b] = await prescribedBoxesOf(db, [id]);
    expect(
      (b.drug, b.strength, b.size, b.count),
      ('Prednisone', '5 mg', 30, 3),
    );
  });

  test('report text', () {
    expect(
      reportText(
        at: DateTime(2026, 12, 11, 14, 5),
        screen: '/day',
        description: ' Le bouton ne répond pas ',
        screenshot: false,
      ),
      contains(
        'Écran : /day\nVersion : dev\nCapture : non\n\nLe bouton ne répond pas\n',
      ),
    );
  });

  testWidgets('a report from the button, then the switch hides it', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          remindersProvider.overrideWithValue(NoopReminders()),
          drugCatalogProvider.overrideWithValue(bdpm),
          clockProvider.overrideWithValue(() => DateTime(2026, 12, 11, 14, 5)),
          reportsDirProvider.overrideWith((ref) async => dir),
          devToolsProvider.overrideWithValue(true),
        ],
        child: const NeovieApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('reportProblem')));
    // B: immediate feedback, a second tap is ignored.
    await tester.pump();
    expect(
      find.descendant(
        of: find.byKey(const Key('reportProblem')),
        matching: find.byType(CircularProgressIndicator),
      ),
      findsOneWidget,
    );
    await tester.tap(
      find.byKey(const Key('reportProblem')),
      warnIfMissed: false,
    );
    for (
      var i = 0;
      i < 120 && find.byKey(const Key('reportDialog')).evaluate().isEmpty;
      i++
    ) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump(const Duration(milliseconds: 50));
    }
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byKey(const Key('reportDialog')), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('reportText')),
      'Rien ne bouge',
    );
    await tester.tap(find.byKey(const Key('reportSave')));
    // The button spins until the report is written.
    for (
      var i = 0;
      i < 60 && find.byType(CircularProgressIndicator).evaluate().isNotEmpty;
      i++
    ) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.pumpAndSettle();
    // No screenshot under the test renderer: the text file only.
    final text = File('${dir.path}/neovie-signalement-2026-12-11-140500.txt')
        .readAsStringSync();
    expect(text, contains('Écran : /day'));
    expect(text, contains('Rien ne bouge'));
    expect(find.byIcon(Symbols.bug_report_rounded), findsOneWidget);

    await tester.runAsync(() => db.setReportButton(false));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('reportProblem')), findsNothing);
  });

  testWidgets('a fully transparent window capture is replaced', (tester) async {
    Future<List<int>> png(Color color) async {
      final recorder = ui.PictureRecorder();
      Canvas(recorder)
          .drawRect(const Rect.fromLTWH(0, 0, 8, 8), Paint()..color = color);
      final image = await recorder.endRecording().toImage(8, 8);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      return data!.buffer.asUint8List();
    }

    await tester.runAsync(() async {
      final blank = await png(const Color(0x00000000));
      final drawn = await png(const Color(0xFF005EB8));
      expect(await isBlankImage(blank), isTrue);
      expect(await isBlankImage(drawn), isFalse);
      expect(await isBlankImage([1, 2, 3]), isTrue);
      expect(await pickCapture(() async => blank, () async => [9]), [9]);
      expect(await pickCapture(() async => null, () async => [9]), [9]);
      expect(await pickCapture(() async => drawn, () async => [9]), drawn);
    });
  });
}
