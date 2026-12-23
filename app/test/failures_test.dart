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
import 'package:neovie/domain/reminders.dart';
import 'package:neovie/l10n/app_localizations_fr.dart';
import 'package:neovie/reminders/providers.dart';
import 'package:neovie/reminders/service.dart';
import 'package:neovie/ui/unsaved_change.dart';

/// Android refuses the reminders while [refused] is set.
class _RefusingReminders extends NoopReminders {
  bool refused = true;
  bool appointmentsRefused = false;

  @override
  Future<void> sync({
    required List<IntakeWithDrugs> intakes,
    required List<HistoryEntry> history,
    required ReminderLevel globalLevel,
    required ReminderTexts texts,
    AlarmSound alarmSound = AlarmSound.systemDefault,
  }) {
    if (refused) throw PlatformException(code: 'error');
    return super.sync(
      intakes: intakes,
      history: history,
      globalLevel: globalLevel,
      texts: texts,
      alarmSound: alarmSound,
    );
  }

  @override
  Future<void> syncAppointments(
    List<Appointment> appointments,
    AppointmentTexts texts,
  ) {
    if (appointmentsRefused) throw PlatformException(code: 'error');
    return super.syncAppointments(appointments, texts);
  }
}

void main() {
  setUpAll(() => initializeDateFormatting('fr'));

  final l10n = AppLocalizationsFr();
  final now = DateTime(2026, 12, 22, 10);
  late AppDatabase db;
  late _RefusingReminders reminders;

  setUp(() {
    reminders = _RefusingReminders();
    db = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
  });
  tearDown(() => db.close());

  Future<void> open(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    final drug = await db.addDrug(DrugsCompanion.insert(name: 'Exemplium'));
    await db.saveIntake(IntakesCompanion.insert(label: 'Soir', minutes: 1200), [
      (drugId: drug, dose: '1 comprimé', parts: null),
    ], now: DateTime(2026, 12, 22, 9));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          remindersProvider.overrideWithValue(reminders),
          drugCatalogProvider.overrideWithValue(DrugCatalog.empty),
          clockProvider.overrideWithValue(() => now),
        ],
        child: const NeovieApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
  }

  final banner = find.byKey(const ValueKey('not-planned-banner'));

  testWidgets('says that the reminders are not planned, until they are', (
    tester,
  ) async {
    await open(tester);
    expect(banner, findsOneWidget);
    expect(find.text(l10n.remindersNotPlanned), findsOneWidget);

    await tester.tap(find.text(l10n.planAgain));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    expect(banner, findsOneWidget);

    reminders.refused = false;
    await tester.tap(find.text(l10n.planAgain));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    expect(banner, findsNothing);
    expect(reminders.syncs, isNotEmpty);
  });

  testWidgets('does not blame the drug reminders for another kind', (
    tester,
  ) async {
    reminders
      ..refused = false
      ..appointmentsRefused = true;
    await open(tester);
    expect(find.text(l10n.otherRemindersNotPlanned), findsOneWidget);
    expect(find.text(l10n.remindersNotPlanned), findsNothing);
  });

  testWidgets('no banner when everything is planned', (tester) async {
    reminders.refused = false;
    await open(tester);
    expect(banner, findsNothing);
  });

  group('a change that is not saved', () {
    Future<(Object, StackTrace)> failure(Future<void> Function() write) async {
      try {
        await write();
      } catch (error, stack) {
        return (error, stack);
      }
      fail('The write should have failed');
    }

    testWidgets('shows a message on the open screen', (tester) async {
      reminders.refused = false;
      await open(tester);
      await db.customStatement('PRAGMA query_only = ON');
      final (error, stack) = await failure(
        () => db.setGlobalReminderLevel(ReminderLevel.simple),
      );
      expect(onUncaughtError(error, stack), isFalse);
      await tester.pumpAndSettle();
      expect(find.text(l10n.unsavedChange), findsOneWidget);
    });

    testWidgets('another error shows nothing', (tester) async {
      reminders.refused = false;
      await open(tester);
      expect(onUncaughtError(StateError('x'), StackTrace.empty), isFalse);
      await tester.pumpAndSettle();
      expect(find.text(l10n.unsavedChange), findsNothing);
    });
  });
}
