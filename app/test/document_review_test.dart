import 'dart:io';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neovie/data/database.dart';
import 'package:neovie/data/providers.dart';
import 'package:neovie/domain/appointments.dart';
import 'package:neovie/domain/ocr/layout.dart';
import 'package:neovie/domain/rhythm.dart';
import 'package:neovie/l10n/app_localizations.dart';
import 'package:neovie/ocr/document_reader.dart';
import 'package:neovie/ui/document_review_screen.dart';

import 'bdpm.dart';

/// Returns [rows] as OCR lines, cells split on tabs, side by side.
class _FakeReader implements DocumentReader {
  _FakeReader(this.rows);
  final List<String> rows;

  ReadDocument get _document => ReadDocument(const [], [
    for (final (y, row) in rows.indexed)
      for (final (x, cell) in row.split('\t').indexed)
        OcrLine(cell, x * 300.0, y * 40.0, x * 300.0 + 200, y * 40.0 + 20),
  ]);

  @override
  Future<ReadDocument> readImage(File image) async => _document;
  @override
  Future<ReadDocument> readPdf(File pdf) async => _document;
}

void main() {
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

  Future<void> open(
    WidgetTester tester,
    DocumentKind kind,
    List<String> rows,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          drugCatalogProvider.overrideWithValue(bdpm),
          clockProvider.overrideWithValue(() => DateTime(2026, 3, 20, 10)),
          documentReaderProvider.overrideWithValue(_FakeReader(rows)),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('fr'),
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: FilledButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => DocumentReviewScreen(
                        kind: kind,
                        file: File('unused'),
                        pdf: false,
                      ),
                    ),
                  ),
                  child: const Text('open'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  const lab = [
    'Prélèvement du 18/03/2026 à 08:05',
    'Potassium\t53\tmmol/L',
    'Créatinine\t128 *\tµmol/L',
    'Tacrolimus (taux résiduel)\t7,4\tng/mL',
  ];

  testWidgets('ANO-31 BACK after « Tout valider » asks before leaving', (
    tester,
  ) async {
    await open(tester, DocumentKind.labReport, lab);
    await tap(tester, find.byKey(const Key('validateAll')));
    await tap(tester, find.widgetWithText(FilledButton, 'Tout valider'));
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Quitter sans enregistrer\u202f?'), findsOneWidget);
    await tap(tester, find.text('Rester'));
    expect(find.byKey(const Key('reviewSave')), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tap(tester, find.text('Quitter'));
    expect(find.text('open'), findsOneWidget);
    expect(await db.select(db.measurements).get(), isEmpty);
  });

  testWidgets('convocation: a missing time blocks, the other one is saved', (
    tester,
  ) async {
    await open(tester, DocumentKind.appointment, const [
      'Consultation de néphrologie le 15/04/2026 à 9h30',
      'Échographie rénale le 16/04/2026',
      'Clinique Exemple',
    ]);
    expect(find.byKey(const Key('reviewDate')), findsNothing);
    final buttons = find.byKey(const Key('validateOne'));
    Finder validateOf(int n) => find.descendant(
      of: find.byKey(ValueKey('reviewItem$n')),
      matching: buttons,
    );
    await tester.dragUntilVisible(
      validateOf(1),
      find.byType(ListView),
      const Offset(0, -200),
    );
    await tester.pumpAndSettle();
    expect(tester.widget<FilledButton>(validateOf(1)).onPressed, isNull);
    expect(find.text('Indiquez l’heure du rendez-vous.'), findsWidgets);
    await tester.dragUntilVisible(
      validateOf(0),
      find.byType(ListView),
      const Offset(0, 200),
    );
    await tap(tester, validateOf(0));
    await tap(tester, find.byKey(const Key('reviewSave')));
    final [saved] = await tester.runAsync(
      () => db.select(db.appointments).get(),
    ) as List<Appointment>;
    expect(saved.at, DateTime(2026, 4, 15, 9, 30));
    expect(saved.kind, AppointmentKind.followUp);
    expect(saved.place, 'Clinique Exemple');
    expect(saved.reminders, encodeOffsets(defaultReminderOffsets));
  });

  testWidgets('several appointments: « Lieu / Note pour tous »', (
    tester,
  ) async {
    await open(tester, DocumentKind.appointment, const [
      'Consultation de néphrologie le 15/04/2026 à 9h30',
      'Prise de sang le 16/04/2026 à 8h00',
    ]);
    await tester.enterText(
      find.byKey(const Key('allPlace')),
      'Hôpital Exemple',
    );
    await tester.enterText(
      find.byKey(const Key('allNote')),
      'Apporter la carte',
    );
    await tester.pumpAndSettle();
    final places = find.widgetWithText(TextField, 'Lieu (facultatif)');
    await tester.ensureVisible(places.first);
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(places.first).enabled, isFalse);
    expect(
      tester
          .widget<TextField>(
            find.widgetWithText(TextField, 'Titre (facultatif)').first,
          )
          .enabled,
      isTrue,
    );
    await tap(tester, find.byKey(const Key('validateAll')));
    await tap(tester, find.byType(FilledButton).last);
    await tap(tester, find.byKey(const Key('reviewSave')));
    final saved = (await tester.runAsync(
      () => db.select(db.appointments).get(),
    ))!;
    expect(saved, hasLength(2));
    for (final a in saved) {
      expect(a.place, 'Hôpital Exemple');
      expect(a.notes, 'Apporter la carte');
    }
  });

  testWidgets('lab report: warning, one by one, then « Tout valider »', (
    tester,
  ) async {
    await open(tester, DocumentKind.labReport, lab);
    expect(find.byKey(const Key('reviewWarning')), findsOneWidget);
    expect(find.text('18/03/2026'), findsOneWidget);
    // Potassium 53: impossible, cannot be validated until corrected.
    expect(
      tester
          .widget<FilledButton>(find.byKey(const Key('validateOne')).first)
          .onPressed,
      isNull,
    );
    await tap(tester, find.text('Corriger en 5,3 ?'));
    await tap(tester, find.byKey(const Key('validateOne')).first);
    expect(find.text('Enregistrer (1)'), findsOneWidget);

    await tap(tester, find.byKey(const Key('validateAll')));
    expect(
      find.text('Avez-vous comparé chaque valeur au document ?'),
      findsOneWidget,
    );
    await tap(tester, find.widgetWithText(FilledButton, 'Tout valider'));
    expect(find.text('Enregistrer (3)'), findsOneWidget);
    await tap(tester, find.byKey(const Key('reviewSave')));

    final saved = await db.select(db.measurements).get();
    expect(
      {for (final m in saved) m.parameter: m.value},
      {'potassium': 5.3, 'creatinine': 128, 'tacrolimus': 7.4},
    );
    expect(saved.first.measuredAt, DateTime(2026, 3, 18, 8, 5));
  });

  testWidgets('nothing validated, nothing saved', (tester) async {
    await open(tester, DocumentKind.labReport, lab);
    expect(
      tester
          .widget<FilledButton>(find.byKey(const Key('reviewSave')))
          .onPressed,
      isNull,
    );
  });

  testWidgets('prescription: drugs and intakes from the validated lines', (
    tester,
  ) async {
    await open(tester, DocumentKind.prescription, const [
      'Le 15/03/2026',
      '1) PROGRAF 1 mg gélule (tacrolimus)',
      '3 mg le matin et 3 mg le soir - QSP 1 mois',
      '2) BACTRIM FORTE 800 mg/160 mg comprimé',
      '1 comprimé par jour, 3 jours par semaine',
      '3) OMEPRAZOLE 20 mg gélule',
      '1 gélule le matin à jeun',
    ]);
    expect(find.text('Seulement certains jours'), findsOneWidget);
    expect(find.text('08:00 · 3 mg = 3 gélules'), findsOneWidget);
    await tap(tester, find.byKey(const Key('validateAll')));
    await tap(tester, find.widgetWithText(FilledButton, 'Tout valider'));
    await tap(tester, find.byKey(const Key('reviewSave')));
    // Omeprazole has no « QSP »: the patient is asked, does not know, and
    // counts the boxes at hand.
    expect(find.byKey(const Key('daysAsk')), findsOneWidget);
    await tap(tester, find.byKey(const Key('daysUnknown')));
    expect(find.textContaining('Comptez les boîtes'), findsOneWidget);

    final drugs = await db.select(db.drugs).get();
    expect(drugs.map((d) => d.name), [
      'Prograf (tacrolimus)',
      startsWith('Bactrim'),
      startsWith('Om'),
    ]);
    final intakes = await db.activeIntakes();
    final byLabel = {
      for (final i in intakes)
        i.intake.label: {for (final l in i.lines) l.drug.name: l.line.dose},
    };
    expect(byLabel.keys.toSet(), {'Matin', 'Soir'});
    expect(byLabel['Matin']!['Prograf (tacrolimus)'], '3 mg');
    expect(byLabel['Matin']!.length, 2, reason: 'omeprazole joins Matin');
    expect(byLabel['Soir']!.keys, ['Prograf (tacrolimus)']);
    expect(
      byLabel.values.expand((m) => m.keys).any((n) => n.startsWith('Bactrim')),
      isFalse,
      reason: 'some days only: drug without intake',
    );
  });

  testWidgets('hospital prescription: choices, steps asked, boxes proposed', (
    tester,
  ) async {
    await open(tester, DocumentKind.prescription, const [
      'Exempleville, Ie 15/03/2026',
      'Né(e) le 02/02/1960',
      'Nb médicaments prescrits : 6',
      'NON SUBSTITUABLE (MTE) - TACROLIMUS 0,5 mg gél [ADOPORT 0,5 mg Gél Plq/50]',
      '1 gélule(s) à 9H, 1 à 21H (par voie orale)',
      'NON SUBSTITUABLE (MTE) - TACROLIMUS 2 mg gél [ADOPORT 2 mg Gél Plq/50]',
      '1 gélule(s) à 9H, 1à 21H (par voie orale)',
      'PREDNISONE 5 mg cp [PREDNISONE ARROW 5 mg Cpr séc Plq/30]',
      '2 comprimé(s) le matin - puis 7,5 mg jusqu\'au 20/03/26 puis 5mg',
      'SULFAMETHOXAZOLE 800 mg + TRIMETHOPRIME 160 mg cp [BACTRIM FORTE Cpr Plq/10]',
      '1 comprimé(s) le matin - les jours pairs (par voie orale)',
      'PARACETAMOL 500 mg cp [DOLIPRANE 500 mg Cpr Plq/16]',
      '1 comprimé(s) toutes les 6 heures si besoin - si fièvre',
      'VALACICLOVIR 500 mg cp [CELLCEPT 500 mg Cpr Plq/50]',
      '1 comprimé(s) le soir',
      'QSP 3 mois',
    ]);
    expect(find.textContaining('15/03/2026'), findsOneWidget);
    expect(find.byKey(const Key('reviewAnnounced')), findsNothing);
    await tester.dragUntilVisible(
      find.byKey(const ValueKey('reviewChoice1')),
      find.byType(ListView),
      const Offset(0, -300),
    );
    expect(find.text('Choisissez une proposition'), findsOneWidget);
    await tap(tester, find.byKey(const ValueKey('reviewChoice1')));
    await tap(tester, find.byKey(const Key('validateAll')));
    await tap(tester, find.widgetWithText(FilledButton, 'Tout valider'));
    await tap(tester, find.byKey(const Key('reviewSave')));

    // Steps are asked, never filled from the reading.
    expect(find.byKey(const Key('taperAsk')), findsOneWidget);
    await tap(tester, find.text('Plus tard'));

    expect(find.text('Vos boîtes'), findsOneWidget);
    final boxes = await db.select(db.drugBoxes).get();
    int idOf(String strength) =>
        boxes.firstWhere((b) => b.strength == strength).id;
    String count(String strength) => tester
        .widget<Text>(
          find
              .descendant(
                of: find.byKey(ValueKey('prescribedCount${idOf(strength)}')),
                matching: find.byType(Text),
              )
              .first,
        )
        .data!;
    // 2 units a day for 90 days, boxes of 50: 4 boxes; even days: half.
    expect(count('0,5 mg'), '4');
    await tester.dragUntilVisible(
      find.byKey(ValueKey('prescribedCount${idOf('160 mg/800 mg')}')),
      find.byType(ListView).last,
      const Offset(0, -300),
    );
    expect(count('160 mg/800 mg'), '5');
    await tap(tester, find.byKey(const Key('prescribedBoxesSave')));

    final drugs = {for (final d in await db.select(db.drugs).get()) d.name: d};
    expect(drugs.keys, containsAll(['Adoport (tacrolimus)', 'Valaciclovir']));
    expect(drugs.keys.where((n) => n.startsWith('Cellcept')), isEmpty);
    expect(drugs['Doliprane (paracétamol)']!.asNeeded, isTrue);
    final adoport = await db.boxesOf(drugs['Adoport (tacrolimus)']!.id);
    expect(adoport.map((b) => (b.strength, b.size, b.reserve)), [
      ('0,5 mg', 50, '50,50,50'),
      ('2 mg', 50, '50,50,50'),
    ]);
    final intakes = await db.activeIntakes();
    final lines = {
      for (final i in intakes)
        for (final l in i.lines) '${l.drug.name} ${i.intake.minutes}': l,
    };
    expect(lines['Adoport (tacrolimus) 540']!.line.dose, '2,5 mg');
    expect(lines['Adoport (tacrolimus) 1260']!.line.dose, '2,5 mg');
    final bactrim = lines.entries.firstWhere(
      (e) => e.key.startsWith('Bactrim'),
    );
    expect(Rhythm.of(bactrim.value.line).parity, DayParity.even);
    expect(lines.keys.where((k) => k.startsWith('Doliprane')), isEmpty);
  });
}
