import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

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
import 'package:neovie/domain/appointments.dart';
import 'package:neovie/domain/parameters.dart';
import 'package:neovie/domain/zip.dart';
import 'package:neovie/reminders/providers.dart';
import 'package:neovie/reminders/service.dart';
import 'package:neovie/ui/appointment_sheet_screen.dart';
import 'package:neovie/ui/report_problem.dart';
import 'package:neovie/ui/unit_glyphs.dart';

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

  Future<void> launch(WidgetTester tester, DateTime now) async {
    await db.setOrgans(Organ.initial);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          remindersProvider.overrideWithValue(NoopReminders()),
          drugCatalogProvider.overrideWithValue(DrugCatalog.empty),
          clockProvider.overrideWithValue(() => now),
        ],
        child: const NeovieApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<int> appointment(DateTime at, {String? notes, String? place}) =>
      db.addAppointment(
        AppointmentsCompanion.insert(
          kind: AppointmentKind.bloodTest,
          at: at,
          place: Value(place),
          notes: Value(notes),
          reminders: encodeOffsets(defaultReminderOffsets),
        ),
      );

  group('R1 drug icon by form', () {
    test('syringe for an injection, vial for a liquid, pill otherwise', () {
      expect(drugIcon('injection'), Symbols.vaccines_rounded);
      expect(drugIcon('solution buvable'), Symbols.medication_liquid_rounded);
      expect(drugIcon('gélule'), Symbols.pill_rounded);
      expect(drugIcon(null), Symbols.pill_rounded);
    });
  });

  group('R3 / R11 appointments', () {
    testWidgets('today: large card with the whole note; tap opens the sheet, '
        '« Modifier » the editor', (tester) async {
      await appointment(
        DateTime(2026, 12, 7, 11),
        notes: 'À jeun',
        place: 'CHU',
      );
      await launch(tester, DateTime(2026, 12, 7, 7));
      final card = find.byKey(const ValueKey('todayAppointment1'));
      expect(card, findsOneWidget);
      expect(
        find.descendant(of: card, matching: find.text('À jeun')),
        findsOneWidget,
      );
      expect(find.byKey(const Key('todayDirections')), findsOneWidget);
      await tester.tap(find.text('Rendez-vous aujourd’hui'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('appointmentNotes')), findsOneWidget);
      expect(find.byType(TextField), findsNothing);
      await tester.tap(find.byKey(const Key('editAppointment')));
      await tester.pumpAndSettle();
      expect(find.text('Modifier le rendez-vous'), findsOneWidget);
    });

    testWidgets('later: one compact line with the note mark', (tester) async {
      await appointment(DateTime(2026, 12, 9, 7, 30), notes: 'À jeun');
      await launch(tester, DateTime(2026, 12, 7, 7));
      final line = find.byKey(const ValueKey('nextAppointment1'));
      expect(line, findsOneWidget);
      expect(
        find.descendant(of: line, matching: find.byType(NoteMark)),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('todayAppointment1')), findsNothing);
    });
  });

  group('R10 day shown', () {
    testWidgets('relative day in the title; back in the app shows today', (
      tester,
    ) async {
      await launch(tester, DateTime(2026, 12, 7, 10));
      String relative() => tester
          .widget<Text>(
            find.descendant(
              of: find.byKey(const Key('dayRelative')),
              matching: find.byType(Text),
            ),
          )
          .data!;
      expect(relative(), 'Aujourd’hui');
      await tester.tap(find.byTooltip('Jour précédent'));
      await tester.pumpAndSettle();
      expect(relative(), 'Hier');
      await tester.tap(find.byTooltip('Jour précédent'));
      await tester.tap(find.byTooltip('Jour précédent'));
      await tester.pumpAndSettle();
      expect(relative(), 'Il y a 3 jours');
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      expect(relative(), 'Aujourd’hui');
    });
  });

  group('R8 pulse', () {
    testWidgets('a blood pressure with the pulse saves both', (tester) async {
      await launch(tester, DateTime(2026, 12, 7, 10));
      await tester.tap(find.text('Suivi'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Analyses'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FloatingActionButton, 'Ajouter'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tension'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('quickValue')), '130');
      await tester.enterText(find.byKey(const Key('quickValue2')), '80');
      await tester.enterText(find.byKey(const Key('quickPulse')), '72');
      await tester.pump();
      await tester.tap(find.text('Enregistrer'));
      await tester.pumpAndSettle();
      final rows = (await tester.runAsync(
        () => db.select(db.measurements).get(),
      ))!;
      expect(
        {for (final m in rows) m.parameter: m.value},
        {'bloodPressure': 130, 'heartRate': 72},
      );
      final tracked = (await tester.runAsync(db.tracking))!;
      expect(tracked.keys, contains('heartRate'));
    });
  });

  group('R15 validation', () {
    testWidgets('the card stays open with its stamp; « Annuler » undoes', (
      tester,
    ) async {
      final m = await db.addDrug(DrugsCompanion.insert(name: 'Envarsus'));
      final morning = await db.saveIntake(
        IntakesCompanion.insert(label: 'Matin', minutes: 480),
        [(drugId: m, dose: '3', parts: null)],
        now: DateTime(2026, 12, 7),
      );
      await db.saveIntake(
        IntakesCompanion.insert(label: 'Soir', minutes: 1200),
        [(drugId: m, dose: '2', parts: null)],
        now: DateTime(2026, 12, 7),
      );
      await launch(tester, DateTime(2026, 12, 7, 8, 5));
      await tester.tap(
        find.widgetWithText(FilledButton, 'J’ai pris mes médicaments').first,
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('takenStamp')), findsOneWidget);
      expect(find.byKey(const Key('undoTaken')), findsOneWidget);
      await tester.tap(find.byKey(const Key('undoTaken')));
      await tester.pumpAndSettle();
      final left = (await tester.runAsync(
        () => (db.select(
          db.history,
        )..where((h) => h.intakeId.equals(morning))).get(),
      ))!;
      expect(left, isEmpty);
    });
  });

  group('R7 notification', () {
    test('« Voir » comes back as its own action', () {
      final tap = decodeNotification(
        datedPayload(3, DateTime(2026, 12, 7, 8)),
        actionView,
        DateTime(2026, 12, 7, 8, 1),
      );
      expect((tap as ReminderResponse).action, actionView);
    });
  });

  group('R17 / R19 reports', () {
    test('crc32 of the standard check string', () {
      expect(crc32(ascii.encode('123456789')), 0xCBF43926);
    });

    test('the zip lists every entry; sent reports move aside', () async {
      final dir = Directory.systemTemp.createTempSync('neovie-zip');
      addTearDown(() => dir.deleteSync(recursive: true));
      final a = File('${dir.path}/neovie-signalement-a.txt')
        ..writeAsStringSync('Écran : /day');
      final b = File('${dir.path}/neovie-signalement-a.png')
        ..writeAsBytesSync([1, 2, 3]);
      final zip = await zipReports(dir, [a, b], DateTime(2026, 12, 13, 9, 5));
      expect(zip.path, endsWith('neovie-signalements-2026-12-13-0905.zip'));
      final bytes = zip.readAsBytesSync();
      final end = ByteData.sublistView(bytes, bytes.length - 22);
      expect(end.getUint32(0, Endian.little), 0x06054b50);
      expect(end.getUint16(10, Endian.little), 2);
      await markReportsSent(dir, [a, b]);
      expect(a.existsSync(), isFalse);
      expect(
        File('${dir.path}/sent/neovie-signalement-a.txt').existsSync(),
        isTrue,
      );
    });
  });
}
