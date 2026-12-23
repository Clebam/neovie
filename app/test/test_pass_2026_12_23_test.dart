import 'dart:io';

import 'package:drift/drift.dart' hide Column, isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neovie/app.dart';
import 'package:neovie/data/database.dart';
import 'package:neovie/data/providers.dart';
import 'package:neovie/data/suggestions.dart';
import 'package:neovie/domain/appointments.dart';
import 'package:neovie/domain/ocr/layout.dart';
import 'package:neovie/domain/parameters.dart';
import 'package:neovie/l10n/app_localizations.dart';
import 'package:neovie/l10n/app_localizations_fr.dart';
import 'package:neovie/ocr/document_reader.dart';
import 'package:neovie/reminders/providers.dart';
import 'package:neovie/reminders/service.dart';
import 'package:neovie/ui/amount_field.dart';
import 'package:neovie/ui/appointments_screen.dart';
import 'package:neovie/ui/document_review_screen.dart';
import 'package:neovie/ui/emergency_screen.dart';
import 'package:neovie/ui/large_text.dart';
import 'package:neovie/ui/measurement_chart.dart';

/// Defects of the test pass of 23/12/2026.
class _Reader implements DocumentReader {
  _Reader(this.rows);

  final List<String> rows;

  @override
  Future<ReadDocument> readImage(File image) => readPdf(image);
  @override
  Future<ReadDocument> readPdf(File pdf) async => ReadDocument([], [
    for (final (i, row) in rows.indexed)
      OcrLine(row, 0, i * 30, 200, i * 30 + 20),
  ]);
}

void main() {
  setUpAll(() => initializeDateFormatting('fr'));

  final l10n = AppLocalizationsFr();
  late AppDatabase db;
  late DateTime now;

  setUp(() {
    now = DateTime(2026, 12, 23, 10);
    db = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
  });
  tearDown(() => db.close());

  Future<void> show(
    WidgetTester tester,
    Widget home, {
    double scale = 1,
    List<String> rows = const [],
  }) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    tester.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          remindersProvider.overrideWithValue(NoopReminders()),
          drugCatalogProvider.overrideWithValue(DrugCatalog.empty),
          documentReaderProvider.overrideWithValue(_Reader(rows)),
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

  for (final (rows, text) in [
    (<String>[], l10n.reviewNothingRead),
    (['Potassium'], l10n.reviewNothingFound),
  ]) {
    testWidgets('ANO-68 nothing recognised, ${rows.length} line(s) read', (
      tester,
    ) async {
      await show(
        tester,
        DocumentReviewScreen(
          kind: DocumentKind.labReport,
          file: File('unused'),
          pdf: false,
        ),
        rows: rows,
      );
      expect(find.text(text), findsOneWidget);
    });
  }

  testWidgets('ANO-69 the last date stays inside the chart', (tester) async {
    final creatinine = catalogParameter('creatinine')!;
    await show(
      tester,
      Scaffold(
        body: MeasurementChart(
          parameter: creatinine,
          unit: creatinine.unit('µmol/L'),
          now: now,
          rows: [
            for (final (day, value) in [(1, 120.0), (12, 130.0), (22, 125.0)])
              Measurement(
                id: day,
                parameter: 'creatinine',
                value: value,
                measuredAt: DateTime(2026, 12, day),
                recordedAt: DateTime(2026, 12, day),
              ),
          ],
        ),
      ),
    );
    final chart = tester.getRect(find.byType(MeasurementChart));
    expect(find.textContaining('22'), findsWidgets);
    for (final e in find.textContaining('22').evaluate()) {
      final box = e.renderObject! as RenderBox;
      final right = box.localToGlobal(Offset(box.size.width, 0)).dx;
      expect(right, lessThanOrEqualTo(chart.right));
    }
  });

  testWidgets('ANO-70 stacked choices have small corners', (tester) async {
    Future<OutlinedBorder?> shape(double scale) async {
      await show(tester, const AppointmentEditScreen(), scale: scale);
      final button = tester.widget<SegmentedButton<AppointmentKind>>(
        find.byType(SegmentedButton<AppointmentKind>),
      );
      return button.style?.shape?.resolve({});
    }

    expect(await shape(1), isNull);
    expect(await shape(2), isA<RoundedRectangleBorder>());
    expect(largeText(tester.element(find.byType(Scaffold).first)), isTrue);
  });

  testWidgets('ANO-71 a week over two months gives both months', (
    tester,
  ) async {
    now = DateTime(2026, 12, 27, 10);
    await tester.runAsync(() async {
      final id = await db.addDrug(DrugsCompanion.insert(name: 'Exemplium'));
      await db.saveIntake(
        IntakesCompanion.insert(label: 'Matin', minutes: 480),
        [(drugId: id, dose: '1 comprimé', parts: null)],
        now: DateTime(2026, 12, 1),
      );
    });
    await show(tester, const NeovieApp());
    await tester.tap(find.text('Traitement'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pilulier'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Semaine du 28/12 au 03/01'), findsOneWidget);
  });

  for (final scale in [1.0, 2.0]) {
    testWidgets('ANO-72 long emergency labels are whole at size $scale', (
      tester,
    ) async {
      await show(tester, const EmergencyEditScreen(), scale: scale);
      final label = find.text(l10n.emergencyInstructions);
      await tester.scrollUntilVisible(
        label,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      final field = find.ancestor(of: label, matching: find.byType(TextField));
      expect(field, scale == 1 ? findsOneWidget : findsNothing);
    });
  }

  for (final (at, text) in [
    (DateTime(2026, 12, 23, 21), 'Il est plus de'),
    (DateTime(2026, 12, 24, 7), 'L’heure limite était le 23/12 à'),
  ]) {
    testWidgets('ANO-73 forgotten, seen on ${at.day}/12', (tester) async {
      now = at;
      await tester.runAsync(() async {
        final id = await db.addDrug(DrugsCompanion.insert(name: 'Exemplium'));
        for (final minutes in [480, 1410]) {
          await db.saveIntake(
            IntakesCompanion.insert(label: 'Matin', minutes: minutes),
            [(drugId: id, dose: '1 comprimé', parts: null)],
            now: DateTime(2026, 12, 23),
          );
        }
      });
      await show(tester, const NeovieApp());
      if (at.day == 24) {
        await tester.tap(find.byTooltip(l10n.previousDay));
        await tester.pumpAndSettle();
      }
      await tester.tap(find.text(l10n.settle).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Oui'));
      await tester.pumpAndSettle();
      expect(find.textContaining(text), findsOneWidget);
    });
  }

  testWidgets('ANO-74 the example is the hint, not the label', (tester) async {
    await show(
      tester,
      Scaffold(
        body: AmountField(
          value: '',
          units: const ['mg'],
          label: l10n.entryWrittenOnBox,
          hint: l10n.entryWrittenOnBoxHint,
          autofocus: true,
          onChanged: (_) {},
        ),
      ),
    );
    expect(find.text('Écrit sur la boîte'), findsOneWidget);
    expect(find.text('ex. 5'), findsOneWidget);
  });
}
