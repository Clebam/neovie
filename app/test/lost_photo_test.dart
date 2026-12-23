import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart' hide Column, isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart' show ImageSource;
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neovie/app.dart';
import 'package:neovie/data/database.dart';
import 'package:neovie/data/providers.dart';
import 'package:neovie/data/suggestions.dart';
import 'package:neovie/domain/ocr/layout.dart';
import 'package:neovie/domain/photo_use.dart';
import 'package:neovie/l10n/app_localizations_fr.dart';
import 'package:neovie/ocr/document_reader.dart';
import 'package:neovie/ocr/photo.dart';
import 'package:neovie/reminders/providers.dart';
import 'package:neovie/reminders/service.dart';
import 'package:neovie/ui/document_review_screen.dart';

class _Reader implements DocumentReader {
  final read = <String>[];

  @override
  Future<ReadDocument> readImage(File image) async {
    read.add(image.path);
    return const ReadDocument([], [
      OcrLine('Appeler le centre', 0, 0, 300, 20),
    ]);
  }

  @override
  Future<ReadDocument> readPdf(File pdf) => throw UnimplementedError();
}

class _Picker implements PhotoPicker {
  _Picker({this.found});
  final File? found;
  int asked = 0;
  final taken = Completer<File?>();

  @override
  Future<File?> pick(ImageSource source) => taken.future;

  @override
  Future<File?> lost() async {
    asked++;
    return found;
  }
}

/// A photo cut short because
/// Android closed the app.
void main() {
  setUpAll(() => initializeDateFormatting('fr'));

  final l10n = AppLocalizationsFr();
  late AppDatabase db;
  late _Reader reader;
  late int purges;

  setUp(() {
    purges = 0;
    reader = _Reader();
    db = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
  });
  tearDown(() => db.close());

  final photo = File('unused.jpg');
  final dialog = find.text(l10n.lostPhotoTitle);

  Future<void> launch(
    WidgetTester tester,
    _Picker picker, {
    bool onboarding = false,
    double scale = 1,
  }) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    tester.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: [
          databaseProvider.overrideWithValue(db),
          remindersProvider.overrideWithValue(NoopReminders()),
          drugCatalogProvider.overrideWithValue(DrugCatalog.empty),
          documentReaderProvider.overrideWithValue(reader),
          documentCachePurgeProvider.overrideWithValue(() async => purges++),
          photoPickerProvider.overrideWithValue(picker),
          clockProvider.overrideWithValue(() => DateTime(2026, 12, 23, 10)),
        ],
        child: NeovieApp(onboarding: onboarding),
      ),
    );
    await tester.pumpAndSettle();
  }

  test('the use of a photo is remembered only while it is taken', () async {
    final picker = _Picker();
    final picked = pickPhoto(
      picker,
      db,
      PhotoUse.labReport,
      ImageSource.camera,
    );
    await pumpEventQueue();
    expect(await db.pendingPhoto(), PhotoUse.labReport);

    picker.taken.complete(photo);
    expect(await picked, photo);
    expect(await db.pendingPhoto(), isNull);
  });

  test('a refused camera forgets the use', () async {
    final picker = _Picker();
    final picked = pickPhoto(
      picker,
      db,
      PhotoUse.appointment,
      ImageSource.camera,
    );
    final refused = expectLater(picked, throwsStateError);
    await pumpEventQueue();
    picker.taken.completeError(StateError('refused'));
    await refused;
    expect(await db.pendingPhoto(), isNull);
  });

  testWidgets('nothing is asked when no photo was being taken', (tester) async {
    final picker = _Picker(found: photo);
    await launch(tester, picker);
    expect(picker.asked, 0);
    expect(dialog, findsNothing);
  });

  testWidgets('no photo came back: no question, and never asked again', (
    tester,
  ) async {
    await db.setPendingPhoto(PhotoUse.prescription);
    await launch(tester, _Picker());
    expect(dialog, findsNothing);
    expect(await db.pendingPhoto(), isNull);
    expect(purges, 1);
  });

  for (final (use, kind) in [
    (PhotoUse.prescription, DocumentKind.prescription),
    (PhotoUse.labReport, DocumentKind.labReport),
    (PhotoUse.appointment, DocumentKind.appointment),
  ]) {
    testWidgets('« Continuer » reviews the ${use.name}', (tester) async {
      await db.setPendingPhoto(use);
      await launch(tester, _Picker(found: photo));
      expect(dialog, findsOneWidget);
      expect(find.text(l10n.lostPhotoText(use.name)), findsOneWidget);

      await tester.tap(find.byKey(const Key('lostPhotoContinue')));
      await tester.pumpAndSettle();
      final review = tester.widget<DocumentReviewScreen>(
        find.byType(DocumentReviewScreen),
      );
      expect((review.kind, review.file, review.pdf), (kind, photo, false));
      expect(purges, 0);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(purges, 1);
    });
  }

  testWidgets('« Continuer » opens the instructions read', (tester) async {
    await db.setPendingPhoto(PhotoUse.instructions);
    await launch(tester, _Picker(found: photo));
    await tester.tap(find.byKey(const Key('lostPhotoContinue')));
    await tester.pumpAndSettle();
    expect(reader.read, [photo.path]);
    final field = tester.widget<TextField>(
      find.byKey(const Key('instructionsText')),
    );
    expect(field.controller!.text, 'Appeler le centre');
    await tester.tap(find.byKey(const Key('instructionsSave')));
    await tester.pumpAndSettle();
    expect(purges, 2);
  });

  testWidgets('« Supprimer la photo » deletes it, BACK does not', (
    tester,
  ) async {
    await db.setPendingPhoto(PhotoUse.prescription);
    await launch(tester, _Picker(found: photo));
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(dialog, findsOneWidget);
    expect(purges, 0);

    await tester.tap(find.byKey(const Key('lostPhotoDelete')));
    await tester.pumpAndSettle();
    expect(dialog, findsNothing);
    expect(find.byType(DocumentReviewScreen), findsNothing);
    expect(purges, 1);

    await launch(tester, _Picker(found: photo));
    expect(dialog, findsNothing);
  });

  testWidgets('a prescription found during the first steps', (tester) async {
    await db.setPendingPhoto(PhotoUse.prescription);
    await launch(tester, _Picker(found: photo), onboarding: true);
    await tester.tap(find.byKey(const Key('lostPhotoContinue')));
    await tester.pumpAndSettle();
    expect(find.byType(DocumentReviewScreen), findsOneWidget);

    await db.addDrug(DrugsCompanion.insert(name: 'Exemplium'));
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text(l10n.flDayAdded(1, 'Exemplium')), findsOneWidget);
  });

  testWidgets('readable at 200 %', (tester) async {
    await db.setPendingPhoto(PhotoUse.labReport);
    await launch(tester, _Picker(found: photo), scale: 2);
    expect(dialog, findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.tap(find.byKey(const Key('lostPhotoDelete')));
    await tester.pumpAndSettle();
  });
}
