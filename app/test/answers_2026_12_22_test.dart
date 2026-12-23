import 'dart:io';

import 'package:drift/drift.dart' hide Column, isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neovie/app.dart';
import 'package:neovie/data/database.dart';
import 'package:neovie/data/providers.dart';
import 'package:neovie/data/suggestions.dart';
import 'package:neovie/domain/contacts.dart';
import 'package:neovie/domain/lateness.dart';
import 'package:neovie/domain/ocr/layout.dart';
import 'package:neovie/domain/rhythm.dart';
import 'package:neovie/domain/setup.dart';
import 'package:neovie/l10n/app_localizations.dart';
import 'package:neovie/l10n/app_localizations_fr.dart';
import 'package:neovie/ocr/document_reader.dart';
import 'package:neovie/reminders/providers.dart';
import 'package:neovie/reminders/service.dart';
import 'package:neovie/ui/contacts_ui.dart';
import 'package:neovie/ui/day/banners.dart';
import 'package:neovie/ui/document_review_screen.dart';
import 'package:neovie/ui/drug_entry_screen.dart';
import 'package:neovie/ui/drug_intakes_screen.dart';
import 'package:neovie/ui/drug_sheet_screen.dart';
import 'package:neovie/ui/emergency_screen.dart';
import 'package:neovie/ui/entry_check.dart';
import 'package:neovie/ui/format.dart';
import 'package:neovie/ui/intake_edit_screen.dart';
import 'package:neovie/ui/missed_dose.dart';
import 'package:neovie/ui/pharmacy_screens.dart';
import 'package:neovie/ui/pill_box_screen.dart';
import 'package:neovie/ui/prescription_boxes_screen.dart';
import 'package:neovie/ui/settings_screen.dart';

import 'pill_helper.dart';
import 'rhythm_helper.dart';

/// Answers to the questions of the test pass of 22/12/2026.
class _LongPdf implements DocumentReader {
  @override
  Future<ReadDocument> readImage(File image) => readPdf(image);
  @override
  Future<ReadDocument> readPdf(File pdf) async => const ReadDocument([], [
    OcrLine('Potassium', 0, 0, 200, 20),
    OcrLine('53', 300, 0, 500, 20),
    OcrLine('mmol/L', 600, 0, 800, 20),
  ], morePages: true);
}

class _BrokenPdf implements DocumentReader {
  @override
  Future<ReadDocument> readImage(File image) => readPdf(image);
  @override
  Future<ReadDocument> readPdf(File pdf) async => throw const UnreadablePdf();
}

void main() {
  setUpAll(() => initializeDateFormatting('fr'));

  final l10n = AppLocalizationsFr();
  late AppDatabase db;
  late DateTime now;

  setUp(() {
    now = DateTime(2026, 12, 22, 10);
    db = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
  });
  tearDown(() => db.close());

  String plain(String s) => s.replaceAll(RegExp('[\u00a0\u202f]'), ' ');

  void phoneSize(WidgetTester tester) {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
  }

  Future<void> show(
    WidgetTester tester,
    Widget home, {
    DocumentReader? reader,
  }) async {
    phoneSize(tester);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          remindersProvider.overrideWithValue(NoopReminders()),
          drugCatalogProvider.overrideWithValue(DrugCatalog.empty),
          documentReaderProvider.overrideWithValue(reader ?? _LongPdf()),
          clockProvider.overrideWithValue(() => now),
        ],
        child: home is NeovieApp
            ? home
            : MaterialApp(
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                locale: const Locale('fr'),
                home: home,
              ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<int> addIntake(int drug, int minutes) => db.saveIntake(
    IntakesCompanion.insert(label: 'Matin', minutes: minutes),
    [(drugId: drug, dose: '1 comprimé', parts: null)],
    now: DateTime(2026, 12, 1),
  );

  group('question 1: instructions too long', () {
    testWidgets('blocks the save above the limit, says it below the field', (
      tester,
    ) async {
      await show(tester, const MissedDoseScreen());
      await tester.tap(find.byKey(const Key('instructionsEdit')));
      await tester.pumpAndSettle();
      final field = find.byKey(const Key('instructionsText'));
      final save = find.byKey(const Key('instructionsSave'));

      await tester.enterText(field, 'a' * (maxProtocolLength + 1));
      await tester.pumpAndSettle();
      expect(
        find.text(
          l10n.instructionsTooLong(maxProtocolLength + 1, maxProtocolLength),
        ),
        findsOneWidget,
      );
      expect(tester.widget<FilledButton>(save).onPressed, isNull);

      await tester.enterText(field, 'a' * maxProtocolLength);
      await tester.pumpAndSettle();
      expect(tester.widget<FilledButton>(save).onPressed, isNotNull);
    });

    testWidgets('a document with more pages than read says it', (tester) async {
      await show(
        tester,
        DocumentReviewScreen(
          kind: DocumentKind.labReport,
          file: File('unused'),
          pdf: true,
        ),
      );
      expect(find.text(l10n.documentMorePages(maxPdfPages)), findsOneWidget);
    });
  });

  group('question 2: rhythm next to the dose', () {
    IntakeWithDrugs intake(int id, int minutes, Rhythm rhythm) =>
        IntakeWithDrugs(
          Intake(id: id, label: 'Matin', minutes: minutes, active: true),
          [
            IntakeLine(
              lineOf(
                withRhythm(
                  Intake(
                    id: id,
                    label: 'Matin',
                    minutes: minutes,
                    active: true,
                  ),
                  rhythm,
                ),
                id: id,
                drugId: 1,
                dose: '1 comprimé',
              ),
              const Drug(
                id: 1,
                name: 'Exemplium',
                active: true,
                cleared: false,
                asNeeded: false,
              ),
              const [],
            ),
          ],
        );
    List<String> doses(List<IntakeWithDrugs> intakes) => [
      for (final t in treatmentLines(l10n, intakes, now))
        for (final d in t.doses) plain(d),
    ];

    test('one dose, then several', () {
      const mwf = Rhythm(weekdays: 1 | 4 | 16);
      final everyOther = Rhythm(everyDays: 2, startOn: DateTime(2026, 12, 1));
      expect(doses([intake(1, 480, const Rhythm())]), ['1 comprimé à 08:00']);
      expect(doses([intake(1, 480, everyOther)]), [
        startsWith('1 comprimé à 08:00, un jour sur deux'),
      ]);
      expect(doses([intake(1, 480, mwf)]), [
        '1 comprimé à 08:00, lundi, mercredi, vendredi',
      ]);
      expect(doses([intake(1, 480, mwf), intake(2, 1200, const Rhythm())]), [
        '1 comprimé à 08:00 (lundi, mercredi, vendredi)',
        '1 comprimé à 20:00',
      ]);
    });
  });

  group('question 3: day of the intake', () {
    test('label', () {
      String? label(DateTime day) => intakeDayLabel(l10n, day, now);
      expect(label(DateTime(2026, 12, 22, 20)), isNull);
      expect(
        label(DateTime(2026, 12, 21, 20)),
        'Prise de médicaments d’hier, lundi 21/12',
      );
      expect(
        label(DateTime(2026, 12, 23, 8)),
        'Prise de médicaments de demain, mercredi 23/12',
      );
      expect(
        label(DateTime(2026, 12, 18, 8)),
        'Prise de médicaments du vendredi 18/12',
      );
    });

    testWidgets('an open sheet shows the day after midnight', (tester) async {
      now = DateTime(2026, 12, 22, 23, 50);
      final drug = await db.addDrug(DrugsCompanion.insert(name: 'Exemplium'));
      await addIntake(drug, 1200);
      await show(tester, const NeovieApp());
      await tester.tap(find.textContaining('Exemplium').first);
      await tester.pumpAndSettle();
      expect(find.textContaining('20:00  Matin'), findsOneWidget);
      expect(find.byKey(const Key('intakeDay')), findsNothing);
      now = DateTime(2026, 12, 23, 0, 1);
      await tester.pump(const Duration(minutes: 11));
      await tester.pumpAndSettle();
      expect(
        find.text('Prise de médicaments d’hier, mardi 22/12'),
        findsOneWidget,
      );
    });
  });

  group('question 4: a past day keeps its time', () {
    testWidgets('the day before a change is shown at the old time', (
      tester,
    ) async {
      final drug = await db.addDrug(DrugsCompanion.insert(name: 'Exemplium'));
      final id = await addIntake(drug, 480);
      await db.saveIntake(
        IntakesCompanion(
          id: Value(id),
          label: const Value('Matin'),
          minutes: const Value(560),
        ),
        [(drugId: drug, dose: '1 comprimé', parts: null)],
        now: now,
      );
      await show(tester, const NeovieApp());
      expect(find.text('09:20'), findsOneWidget);
      await tester.tap(find.byTooltip(l10n.previousDay));
      await tester.pumpAndSettle();
      expect(find.text('08:00'), findsOneWidget);
      expect(find.text('09:20'), findsNothing);
      await tester.tap(find.textContaining('Exemplium').first);
      await tester.pumpAndSettle();
      expect(find.textContaining('08:00  Matin'), findsOneWidget);
    });
  });

  group('questions 6 and 12: pill box', () {
    Future<int> weekly() async {
      final id = await db.saveDrug(
        DrugsCompanion.insert(name: 'Exemplium', form: const Value('gélule')),
        [const DrugBoxesCompanion(drugId: Value(-1), strength: Value('5 mg'))],
      );
      return db.saveIntake(
        IntakesCompanion.insert(label: 'Matin', minutes: 480),
        [(drugId: id, dose: '5 mg', parts: null)],
        now: DateTime(2026, 12, 1),
      );
    }

    testWidgets('a change after the preparation is said until it is checked', (
      tester,
    ) async {
      await tester.runAsync(() async {
        final intake = await weekly();
        await preparePillWeek(
          db,
          DateTime(2026, 12, 21),
          DateTime(2026, 12, 20),
        );
        final line = (await db.watchIntakes().first).single.lines.single;
        await db.saveIntake(
          IntakesCompanion(
            id: Value(intake),
            label: const Value('Matin'),
            minutes: const Value(480),
          ),
          [(drugId: line.drug.id, dose: '10 mg', parts: null)],
          now: now,
        );
      });
      await show(tester, const Scaffold(body: PillBoxTab()));
      expect(find.text(l10n.pillToCheck), findsOneWidget);
      expect(
        find.text('Exemplium a été modifié depuis sa préparation.'),
        findsOneWidget,
      );
      await tester.tap(find.text(l10n.pillToCheckDone));
      await tester.pumpAndSettle();
      expect(find.text(l10n.pillToCheck), findsNothing);
      // The preparation day does not move.
      final settings = (await tester.runAsync(db.pillBox))!;
      expect(settings.prepared.values, [DateTime(2026, 12, 20)]);
    });

    testWidgets('the current week is prepared from today', (tester) async {
      await tester.runAsync(weekly);
      await show(tester, const PillPrepareScreen());
      expect(find.byKey(const Key('pillFromToday')), findsOneWidget);
      expect(find.text('6 gélules'), findsOneWidget);
    });
  });

  /// A button opening the entry of a new drug, as the screens of the app do.
  Widget entryButton() => Scaffold(
    body: Builder(
      builder: (context) => TextButton(
        onPressed: () => openDrugEntry(context),
        child: const Text('open'),
      ),
    ),
  );

  Future<void> typeDrug(WidgetTester tester) async {
    // The test font is much wider than the real one.
    tester.view.physicalSize = const Size(2000, 5000);
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('drugSearch')), 'Exemplium');
    await tester.pumpAndSettle();
  }

  group('question 7: last visit to the pharmacy', () {
    final question = find.byKey(const Key('lastVisitAsk'));

    Future<void> saveFirstDrug(WidgetTester tester) async {
      await typeDrug(tester);
      for (final text in [
        l10n.entryUseFree('Exemplium'),
        l10n.entryContinue,
        'Autre boîte',
        l10n.entryContinue,
        l10n.save,
      ]) {
        await tester.tap(find.text(text));
        await tester.pumpAndSettle();
      }
    }

    testWidgets('asked once the first drug with a box is saved; closed, never '
        'again', (tester) async {
      await tester.runAsync(db.setOnboardingDone);
      await show(tester, entryButton());
      await saveFirstDrug(tester);
      expect(find.text('open'), findsOneWidget);
      expect(question, findsOneWidget);
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      expect(question, findsNothing);
      final visit = (await tester.runAsync(db.pharmacyVisit))!;
      expect((visit.asked, visit.lastVisit), (true, null));
      await saveFirstDrug(tester);
      expect(question, findsNothing);
    });

    testWidgets('not asked during the first launch', (tester) async {
      await show(tester, entryButton());
      await saveFirstDrug(tester);
      expect(question, findsNothing);
      expect((await tester.runAsync(db.pharmacyVisit))!.asked, isFalse);
    });

    testWidgets('no question at start-up without a box', (tester) async {
      await tester.runAsync(() async {
        await db.setOnboardingDone();
        await db.setTextScaleAsked();
        await db.addDrug(DrugsCompanion.insert(name: 'Exemplium'));
      });
      await show(tester, const NeovieApp());
      expect(question, findsNothing);
      expect((await tester.runAsync(db.pharmacyVisit))!.asked, isFalse);
    });

    testWidgets('« Pharmacie » says it is missing, and asks it', (
      tester,
    ) async {
      await tester.runAsync(() async {
        final id = await db.saveDrug(
          DrugsCompanion.insert(name: 'Exemplium', form: const Value('gélule')),
          [
            const DrugBoxesCompanion(
              drugId: Value(-1),
              strength: Value('5 mg'),
            ),
          ],
        );
        final [box] = await db.boxesOf(id);
        await db.setBoxStock(
          box.id,
          size: 10,
          count: 1,
          openedOn: DateTime(2026, 12, 20),
        );
        await db.saveIntake(
          IntakesCompanion.insert(label: 'Matin', minutes: 480),
          [(drugId: id, dose: '5 mg', parts: null)],
          now: DateTime(2026, 12, 1),
        );
      });
      await show(tester, const NextVisitScreen());
      final missing = find.byKey(const Key('lastVisitMissing'));
      expect(missing, findsOneWidget);
      await tester.tap(missing);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('lastVisitThisWeek')));
      await tester.pumpAndSettle();
      expect(missing, findsNothing);
      final visit = (await tester.runAsync(db.pharmacyVisit))!;
      expect(visit.lastVisit, DateTime(2026, 12, 19));
    });
  });

  group('question 10: leaving a new drug', () {
    testWidgets('untouched, the screen closes at once', (tester) async {
      await show(tester, entryButton());
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip(l10n.close));
      await tester.pumpAndSettle();
      expect(find.text('open'), findsOneWidget);
    });

    testWidgets('started, it asks first, with the button as with the back '
        'gesture', (tester) async {
      await show(tester, entryButton());
      await typeDrug(tester);
      await tester.tap(find.byTooltip(l10n.close));
      await tester.pumpAndSettle();
      expect(find.text(l10n.discardTitle), findsOneWidget);
      await tester.tap(find.text(l10n.discardStay));
      await tester.pumpAndSettle();
      expect(find.text('Exemplium'), findsWidgets);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text(l10n.discardTitle), findsOneWidget);
      await tester.tap(find.text(l10n.discardLeave));
      await tester.pumpAndSettle();
      expect(find.text('open'), findsOneWidget);
      expect(await tester.runAsync(() => db.select(db.drugs).get()), isEmpty);
    });
  });

  group('question 9: « Vos boîtes » without the units per box', () {
    PrescribedBox box(int id, {int? size}) => PrescribedBox(
      boxId: id,
      drug: 'Exemplium',
      strength: '$id mg',
      form: 'gélule',
      size: size,
      count: 1,
    );

    Future<List<DrugBox>> boxes(WidgetTester tester) async =>
        (await tester.runAsync(() => db.select(db.drugBoxes).get()))!;

    Future<void> open(WidgetTester tester) async {
      await tester.runAsync(
        () => db.saveDrug(DrugsCompanion.insert(name: 'Exemplium'), [
          for (final s in ['1 mg', '2 mg'])
            DrugBoxesCompanion(drugId: const Value(-1), strength: Value(s)),
        ]),
      );
      final [a, b] = await boxes(tester);
      await show(
        tester,
        PrescriptionBoxesScreen(
          boxes: [box(a.id, size: 30), box(b.id)],
          days: 30,
        ),
      );
      expect(find.byKey(ValueKey('boxSizeMissing${a.id}')), findsNothing);
      await tester.scrollUntilVisible(
        find.byKey(ValueKey('boxSizeMissing${b.id}')),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.byKey(const Key('prescribedBoxesSave')));
      await tester.pumpAndSettle();
      expect(find.text(l10n.boxSizeMissingTitle), findsOneWidget);
    }

    testWidgets('« Compléter » saves nothing yet', (tester) async {
      await open(tester);
      await tester.tap(find.byKey(const Key('boxSizeFill')));
      await tester.pumpAndSettle();
      expect(find.byType(PrescriptionBoxesScreen), findsOneWidget);
      expect((await boxes(tester)).map((b) => b.size), [null, null]);
    });

    testWidgets('« Enregistrer sans » saves the other box', (tester) async {
      await open(tester);
      await tester.tap(find.byKey(const Key('boxSizeSkip')));
      await tester.pumpAndSettle();
      expect((await boxes(tester)).map((b) => b.size), [30, null]);
    });
  });

  group('questions 8 and 13: small defects', () {
    testWidgets('« Aujourd’hui » does not ask for a drug already there', (
      tester,
    ) async {
      await tester.runAsync(() async {
        await db.setOnboardingDone();
        await db.setTextScaleAsked();
      });
      await show(tester, const NeovieApp());
      expect(find.text(l10n.noIntakeConfigured), findsOneWidget);
      await tester.runAsync(
        () => db.addDrug(DrugsCompanion.insert(name: 'Exemplium')),
      );
      await tester.pumpAndSettle();
      expect(find.text(l10n.noIntakeConfigured), findsNothing);
      expect(find.text(l10n.noIntakePlanned), findsOneWidget);
    });

    testWidgets('the banner asks each drug in turn during the first launch', (
      tester,
    ) async {
      await tester.runAsync(() async {
        for (final name in ['Exemplium', 'Modelium']) {
          await db.addDrug(DrugsCompanion.insert(name: name));
        }
      });
      await show(
        tester,
        const Scaffold(body: DrugsWithoutIntakeBanner(oneByOne: true)),
      );
      expect(find.text(l10n.seeDrugs), findsNothing);
      await tester.tap(find.text(l10n.addIntakeNow));
      await tester.pumpAndSettle();
      expect(find.byType(DrugIntakesScreen), findsOneWidget);
      expect(find.textContaining('Exemplium'), findsWidgets);
      await tester.tap(find.text(l10n.later));
      await tester.pumpAndSettle();
      expect(find.byType(DrugIntakesScreen), findsOneWidget);
      expect(find.textContaining('Modelium'), findsWidgets);
      await tester.tap(find.text(l10n.later));
      await tester.pumpAndSettle();
      expect(find.byType(DrugIntakesScreen), findsNothing);
    });

    testWidgets('a phone number is not an e-mail', (tester) async {
      await show(tester, const ContactEditScreen(role: ContactRole.pharmacy));
      FilledButton save() => tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, l10n.save),
      );
      await tester.enterText(find.byKey(const Key('contactName')), 'Centrale');
      await tester.pumpAndSettle();
      expect(save().onPressed, isNotNull);
      final email = find.byKey(const Key('contactEmail'));
      await tester.enterText(email, '06 00 00 00 00');
      await tester.pumpAndSettle();
      expect(find.text(l10n.emailInvalid), findsOneWidget);
      expect(save().onPressed, isNull);
      await tester.enterText(email, 'officine@exemple.fr');
      await tester.pumpAndSettle();
      expect(find.text(l10n.emailInvalid), findsNothing);
      expect(save().onPressed, isNotNull);
    });

    test('a pharmacy without a number completes the step', () {
      const facts = (
        hasDrug: true,
        drugWithoutIntake: false,
        team: null,
        contacts: [
          Contact(
            id: 1,
            role: ContactRole.pharmacy,
            name: 'Centrale',
            phone: '',
          ),
        ],
        hasEmergencyInfo: false,
        hasPlaces: true,
      );
      expect(stepDone(SetupStep.pharmacy, facts), isTrue);
      expect(usualPharmacy(facts.contacts), isNull);
    });

    test('drugs added together are named in the plural', () {
      expect(l10n.flDayAdded(1, joinAnd(l10n, ['A'])), 'A est ajouté.');
      expect(
        l10n.flDayAdded(3, joinAnd(l10n, ['A', 'B', 'C'])),
        'A, B et C sont ajoutés.',
      );
    });

    testWidgets('no organ shown as chosen before the choice', (tester) async {
      await show(
        tester,
        const SettingsCategoryScreen(SettingsCategory.tracking),
      );
      ChoiceChip kidney() =>
          tester.widget<ChoiceChip>(find.byKey(const ValueKey('organkidney')));
      expect(kidney().selected, isFalse);
      await tester.tap(find.byKey(const ValueKey('organkidney')));
      await tester.pumpAndSettle();
      expect(kidney().selected, isTrue);
    });
  });

  group('question 17: exact error messages', () {
    testWidgets('a damaged PDF is named, not « take a sharper photo »', (
      tester,
    ) async {
      await show(
        tester,
        DocumentReviewScreen(
          kind: DocumentKind.labReport,
          file: File('broken.pdf'),
          pdf: true,
        ),
        reader: _BrokenPdf(),
      );
      expect(find.text(l10n.pdfUnreadable), findsOneWidget);
      expect(find.text(l10n.reviewReadFailed), findsNothing);
    });

    testWidgets('no app for the call or the e-mail: the number is shown', (
      tester,
    ) async {
      const channel = MethodChannel('plugins.flutter.io/url_launcher');
      final messenger = tester.binding.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(channel, (_) async => false);
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
      await show(
        tester,
        Scaffold(
          body: Builder(
            builder: (context) => Column(
              children: [
                TextButton(
                  onPressed: () => callNumber(context, '01 02 03 04 05'),
                  child: const Text('call'),
                ),
                TextButton(
                  onPressed: () => sendEmail(context, 'team@example.org'),
                  child: const Text('mail'),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.tap(find.text('call'));
      await tester.pumpAndSettle();
      expect(find.text(l10n.noPhoneApp('01 02 03 04 05')), findsOneWidget);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      await tester.tap(find.text('mail'));
      await tester.pumpAndSettle();
      expect(find.text(l10n.noEmailApp('team@example.org')), findsOneWidget);
    });

    testWidgets('a deleted drug or intake says so instead of loading', (
      tester,
    ) async {
      await show(tester, const DrugSheetScreen(drugId: 99));
      expect(find.text(l10n.drugGone), findsOneWidget);
      await show(tester, const IntakeEditScreen(intakeId: 99));
      expect(find.text(l10n.intakeGone), findsOneWidget);
    });
  });

  group('question 19: « Vérifiez votre saisie »', () {
    test('what was typed, what to check, the known boxes', () {
      String message(String typed, List<double> strengths) => plain(
        entryCheckMessage(
          l10n,
          drug: 'Exemplium',
          typed: typed,
          strengthsMg: strengths,
        ),
      );
      expect(
        message('5 g', [500, 1000, 500]),
        'Exemplium : 5 g\n'
        'Vérifiez le nombre et l’unité.\n'
        'Boîtes connues : 500 mg, 1 g',
      );
      expect(
        message('30 gélules', const []),
        'Exemplium : 30 gélules\nVérifiez le nombre et l’unité.',
      );
      expect(
        message(l10n.entryCheckBox('5 g'), [0.5, 0.025]),
        'Exemplium : boîte de 5 g\n'
        'Vérifiez le nombre et l’unité.\n'
        'Boîtes connues : 25 µg, 0,5 mg',
      );
    });

    testWidgets('« Corriger » keeps the user on the form, nothing saved', (
      tester,
    ) async {
      final drug = await db.saveDrug(DrugsCompanion.insert(name: 'Exemplium'), [
        DrugBoxesCompanion.insert(drugId: 0, strength: const Value('500 mg')),
      ]);
      final intake = await db.saveIntake(
        IntakesCompanion.insert(label: 'Matin', minutes: 480),
        [(drugId: drug, dose: '50 g', parts: null)],
        now: DateTime(2026, 12, 1),
      );
      await show(tester, DrugIntakesScreen(drugId: drug));
      await tester.tap(find.byKey(const Key('saveDrugIntakes')));
      await tester.pumpAndSettle();
      expect(find.text(l10n.entryCheckTitle), findsOneWidget);
      expect(find.textContaining('500 mg'), findsWidgets);
      await tester.tap(find.text(l10n.fixEntry));
      await tester.pumpAndSettle();
      expect(find.byType(DrugIntakesScreen), findsOneWidget);
      expect((await db.intake(intake))!.lines.single.line.dose, '50 g');
    });
  });
}
