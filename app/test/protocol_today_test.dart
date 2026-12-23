import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neovie/app.dart';
import 'package:neovie/data/database.dart';
import 'package:neovie/data/providers.dart';
import 'package:neovie/data/suggestions.dart';
import 'package:neovie/domain/appointments.dart';
import 'package:neovie/domain/day.dart';
import 'package:neovie/domain/lateness.dart';
import 'package:neovie/domain/parameters.dart';
import 'package:neovie/domain/reminders.dart';
import 'package:neovie/l10n/app_localizations.dart';
import 'package:neovie/reminders/providers.dart';
import 'package:neovie/reminders/service.dart';
import 'package:neovie/ui/intake_actions.dart';
import 'package:neovie/ui/settings_screen.dart';

const _monday = 1;
const _wednesday = 4;
const _friday = 16;

IntakeWithDrugs _intake(
  int id,
  int minutes,
  List<int> drugIds, {
  int weekdays = everyDay,
  DateTime? createdAt,
}) => IntakeWithDrugs(
  Intake(
    id: id,
    label: 'P$id',
    minutes: minutes,
    active: true,
    createdAt: createdAt,
  ),
  [
    for (final d in drugIds)
      IntakeLine(
        IntakeDrug(
          id: id * 10 + d,
          intakeId: id,
          drugId: d,
          dose: '1',
          weekdays: weekdays,
        ),
        Drug(id: d, name: 'M$d', active: true, cleared: false, asNeeded: false),
        const [],
      ),
  ],
);

HistoryEntry _taken(int intakeId, int drugId, DateTime scheduled) =>
    HistoryEntry(
      id: intakeId * 100000 + scheduled.day * 100 + drugId,
      intakeId: intakeId,
      drugId: drugId,
      scheduledAt: scheduled,
      dose: '1',
      status: IntakeStatus.taken,
      recordedAt: scheduled,
      takenAt: scheduled,
    );

class _NoExactAlarms extends NoopReminders {
  @override
  Future<Permissions> permissions() async =>
      const Permissions(notifications: true, exactAlarms: false);
}

class _Blocked extends NoopReminders {
  @override
  Future<Permissions> permissions() async =>
      const Permissions(notifications: false, exactAlarms: true);
}

void main() {
  test('A7 permissions issue: blocked before inexact', () {
    expect(
      permissionsIssue(
        const Permissions(notifications: false, exactAlarms: false),
      ),
      PermissionsIssue.blocked,
    );
    expect(
      permissionsIssue(
        const Permissions(notifications: true, exactAlarms: false),
      ),
      PermissionsIssue.inexact,
    );
    expect(
      permissionsIssue(
        const Permissions(notifications: true, exactAlarms: true),
      ),
      isNull,
    );
  });

  group('A2 tier bounds', () {
    const forget = Duration(hours: 6);

    test('A2 delay equal to veryLate is late, not veryLate', () {
      expect(lateness(const Duration(hours: 2), forget), Lateness.late);
      expect(
        lateness(const Duration(hours: 2, minutes: 1), forget),
        Lateness.veryLate,
      );
    });

    test('A2 delay equal to forgetAfter is veryLate, not missed', () {
      expect(lateness(forget, forget), Lateness.veryLate);
      expect(
        lateness(forget + const Duration(minutes: 1), forget),
        Lateness.missed,
      );
    });

    test('A2 late equal to veryLate (60/60) skips the late tier', () {
      const delays = (
        late: Duration(minutes: 60),
        veryLate: Duration(minutes: 60),
      );
      expect(
        lateness(const Duration(minutes: 60), forget, delays),
        Lateness.onTime,
      );
      expect(
        lateness(const Duration(minutes: 61), forget, delays),
        Lateness.veryLate,
      );
    });
  });

  group('A3 forgetAfter', () {
    test('A3 an intake on some days only is capped at 24 h (12 h)', () {
      final mwf = _intake(1, 480, [
        1,
      ], weekdays: _monday | _wednesday | _friday);
      // Monday 07/12: next occurrence Wednesday, 48 h later.
      expect(
        forgetAfter(mwf, DateTime(2026, 12, 7, 8), [mwf]),
        const Duration(hours: 12),
      );
    });

    test('A3 a single intake in the week is capped at 24 h (12 h)', () {
      final weekly = _intake(1, 480, [1], weekdays: _monday);
      expect(
        forgetAfter(weekly, DateTime(2026, 12, 7, 8), [weekly]),
        const Duration(hours: 12),
      );
    });

    test('A3 a drug in several intakes uses its own next occurrence', () {
      final daily = _intake(1, 480, [1]);
      final mondayNoon = _intake(2, 14 * 60, [1], weekdays: _monday);
      final other = _intake(3, 10 * 60, [2]);
      final all = [daily, mondayNoon, other];
      expect(
        forgetAfter(daily, DateTime(2026, 12, 7, 8), all),
        const Duration(hours: 3),
      );
      expect(
        forgetAfter(daily, DateTime(2026, 12, 8, 8), all),
        const Duration(hours: 12),
      );
    });
  });

  group('A6 toSettle', () {
    test('A6 an unmarked late-evening intake is settled after midnight', () {
      final night = _intake(1, 23 * 60, [1], createdAt: DateTime(2026, 12, 1));
      final morning = _intake(2, 7 * 60, [1], createdAt: DateTime(2026, 12, 1));
      final history = [
        _taken(1, 1, DateTime(2026, 12, 5, 23)),
        _taken(2, 1, DateTime(2026, 12, 6, 7)),
      ];
      expect(
        toSettle([night, morning], history, DateTime(2026, 12, 7, 6, 59)),
        isEmpty,
      );
      final due = toSettle([night, morning], history, DateTime(2026, 12, 7, 7));
      expect(due.map((o) => o.scheduled), [DateTime(2026, 12, 6, 23)]);
    });

    test('A6 an occurrence before the intake creation is never settled', () {
      final created = DateTime(2026, 12, 7, 10);
      final intakes = [
        _intake(1, 480, [1], createdAt: created),
        _intake(2, 1200, [1], createdAt: created),
      ];
      expect(
        toSettle(intakes, const [], DateTime(2026, 12, 7, 20, 5)),
        isEmpty,
      );
      expect(
        toSettle(
          intakes,
          const [],
          DateTime(2026, 12, 8, 8, 5),
        ).map((o) => o.scheduled),
        [DateTime(2026, 12, 7, 20)],
      );
    });
  });

  group('A5 pickIntakeTime', () {
    Future<DateTime?> pick(
      WidgetTester tester,
      DateTime scheduled,
      DateTime initial,
    ) async {
      DateTime? result;
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('fr'),
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () async =>
                  result = await pickIntakeTime(context, scheduled, initial),
              child: const Text('open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      return result;
    }

    testWidgets('A5 a time more than 12 h before the intake is the next day', (
      tester,
    ) async {
      expect(
        await pick(
          tester,
          DateTime(2026, 12, 7, 23),
          DateTime(2026, 12, 8, 0, 30),
        ),
        DateTime(2026, 12, 8, 0, 30),
      );
    });

    testWidgets('A5 exactly 12 h before stays on the same day', (tester) async {
      expect(
        await pick(tester, DateTime(2026, 12, 7, 20), DateTime(2026, 12, 7, 8)),
        DateTime(2026, 12, 7, 8),
      );
      expect(
        await pick(
          tester,
          DateTime(2026, 12, 7, 20),
          DateTime(2026, 12, 7, 7, 59),
        ),
        DateTime(2026, 12, 8, 7, 59),
      );
    });
  });

  group('screens', () {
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

    Future<void> launch(
      WidgetTester tester,
      DateTime now, {
      Reminders? reminders,
    }) async {
      await db.setOrgans(Organ.initial);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
            remindersProvider.overrideWithValue(reminders ?? NoopReminders()),
            drugCatalogProvider.overrideWithValue(DrugCatalog.empty),
            clockProvider.overrideWithValue(() => now),
          ],
          child: const NeovieApp(),
        ),
      );
      await tester.pumpAndSettle();
    }

    Future<int> twoIntakes() async {
      final m = await db.addDrug(DrugsCompanion.insert(name: 'Envarsus'));
      final morning = await db.saveIntake(
        IntakesCompanion.insert(label: 'Matin', minutes: 480),
        [(drugId: m, dose: '3', parts: null)],
        now: DateTime(2026, 12, 1),
      );
      await db.saveIntake(
        IntakesCompanion.insert(label: 'Soir', minutes: 1200),
        [(drugId: m, dose: '2', parts: null)],
        now: DateTime(2026, 12, 1),
      );
      return morning;
    }

    Future<HistoryEntry?> morningEntry(WidgetTester tester, int id) async =>
        tester.runAsync<HistoryEntry?>(
          () => (db.select(
            db.history,
          )..where((h) => h.intakeId.equals(id))).getSingleOrNull(),
        );

    Future<void> validate(WidgetTester tester) async {
      await tester.tap(
        find.widgetWithText(FilledButton, 'J’ai pris mes médicaments').first,
      );
      await tester.pumpAndSettle();
    }

    const timeQuestion = "À quelle heure avez-vous pris vos médicaments\u202f?";
    const latePopup = 'Prise de médicaments en retard';

    testWidgets('A1 default delays: +40 min asks the time and shows the late '
        'popup', (tester) async {
      final id = await twoIntakes();
      await launch(tester, DateTime(2026, 12, 7, 8, 40));
      await validate(tester);
      expect(find.text(timeQuestion), findsOneWidget);
      await tester.tap(find.text('Maintenant (08:40)'));
      await tester.pumpAndSettle();
      expect(find.text(latePopup), findsOneWidget);
      expect(find.textContaining('40 min de retard'), findsOneWidget);
      expect(
        (await morningEntry(tester, id))!.takenAt,
        DateTime(2026, 12, 7, 8, 40),
      );
    });

    testWidgets('F2 « En retard » is noted with the count of 7 days, '
        'no protocol', (tester) async {
      final id = await twoIntakes();
      await db.markIntake(
        id,
        DateTime(2026, 12, 5, 8),
        IntakeStatus.taken,
        takenAt: DateTime(2026, 12, 5, 8, 50),
      );
      await launch(tester, DateTime(2026, 12, 7, 8, 40));
      await validate(tester);
      await tester.tap(find.text('Maintenant (08:40)'));
      await tester.pumpAndSettle();
      expect(find.text(latePopup), findsOneWidget);
      expect(find.text('C’est votre 2e retard en 7 jours.'), findsOneWidget);
      expect(find.byKey(const Key('alertProtocol')), findsNothing);
    });

    testWidgets('F2 « Retard important » recalls the instructions, the next '
        'follow-up and warns from the 2nd in 7 days', (tester) async {
      final id = await twoIntakes();
      await db.markIntake(
        id,
        DateTime(2026, 12, 6, 8),
        IntakeStatus.taken,
        takenAt: DateTime(2026, 12, 6, 11),
      );
      await db.addAppointment(
        AppointmentsCompanion.insert(
          kind: AppointmentKind.followUp,
          at: DateTime(2026, 12, 20, 9),
          reminders: '1440',
        ),
      );
      await launch(tester, DateTime(2026, 12, 7, 10, 40));
      await validate(tester);
      await tester.tap(find.text('Maintenant (10:40)'));
      await tester.pumpAndSettle();
      expect(find.text('Retard important'), findsWidgets);
      expect(
        find.textContaining('prochain rendez-vous de suivi (20/12)'),
        findsOneWidget,
      );
      expect(
        find.textContaining('2e retard important en 7 jours'),
        findsOneWidget,
      );
      expect(
        find.text(
          'Vous n’avez pas encore enregistré les consignes de votre '
          'équipe.',
        ),
        findsOneWidget,
      );
      await tester.tap(find.text('Enregistrer les consignes'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('teamInstructions')), findsOneWidget);
    });

    testWidgets(
      'A1 late delay 45 min: +40 min is on time, no time question, no popup',
      (tester) async {
        final id = await twoIntakes();
        await db.setLateDelays((
          late: const Duration(minutes: 45),
          veryLate: const Duration(hours: 2),
        ));
        await launch(tester, DateTime(2026, 12, 7, 8, 40));
        expect(find.textContaining('En retard'), findsNothing);
        await validate(tester);
        expect(find.text(timeQuestion), findsNothing);
        expect(find.text(latePopup), findsNothing);
        expect(
          (await morningEntry(tester, id))!.takenAt,
          DateTime(2026, 12, 7, 8, 40),
        );
      },
    );

    testWidgets(
      'A1 late delay 15 min: +20 min asks the time, then the late popup names '
      'the drug',
      (tester) async {
        await twoIntakes();
        await db.setLateDelays((
          late: const Duration(minutes: 15),
          veryLate: const Duration(hours: 2),
        ));
        await launch(tester, DateTime(2026, 12, 7, 8, 20));
        expect(find.text('En retard de 20 min'), findsOneWidget);
        await validate(tester);
        expect(find.text(timeQuestion), findsOneWidget);
        await tester.tap(find.text('Maintenant (08:20)'));
        await tester.pumpAndSettle();
        expect(find.text(latePopup), findsOneWidget);
        expect(
          find.textContaining(
            'Envarsus\u00a0: pris à 08:20 (20 min de retard)',
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets('A4 validating exactly 10 min early needs no confirmation', (
      tester,
    ) async {
      final id = await twoIntakes();
      await launch(tester, DateTime(2026, 12, 7, 7, 50));
      await validate(tester);
      expect(find.text('Prise de médicaments en avance'), findsNothing);
      expect(
        (await morningEntry(tester, id))!.takenAt,
        DateTime(2026, 12, 7, 7, 50),
      );
    });

    testWidgets('A4 validating 11 min early asks for confirmation', (
      tester,
    ) async {
      final id = await twoIntakes();
      await launch(tester, DateTime(2026, 12, 7, 7, 49));
      await validate(tester);
      expect(find.text('Prise de médicaments en avance'), findsOneWidget);
      expect(find.textContaining('dans 11 min'), findsOneWidget);
      await tester.tap(find.text('Annuler'));
      await tester.pumpAndSettle();
      expect(await morningEntry(tester, id), isNull);
    });

    testWidgets('A9 two intakes 30 min apart: the first stays to validate, '
        'settling it asks the actual time', (tester) async {
      final m = await db.addDrug(DrugsCompanion.insert(name: 'Envarsus'));
      final v = await db.addDrug(DrugsCompanion.insert(name: 'Vitamine D'));
      final first = await db.saveIntake(
        IntakesCompanion.insert(label: 'Réveil', minutes: 450),
        [(drugId: m, dose: '3', parts: null)],
        now: DateTime(2026, 12, 6, 12),
      );
      await db.saveIntake(
        IntakesCompanion.insert(label: 'Petit-déjeuner', minutes: 480),
        [(drugId: v, dose: '1', parts: null)],
        now: DateTime(2026, 12, 6, 12),
      );
      await launch(tester, DateTime(2026, 12, 7, 8, 5));
      expect(find.text('Non validée'), findsNothing);
      expect(find.text("En cas d’oubli"), findsNothing);
      expect(
        find.widgetWithText(FilledButton, 'J’ai pris mes médicaments'),
        findsNWidgets(2),
      );
      await tester.tap(
        find.widgetWithText(FilledButton, 'J’ai pris mes médicaments').last,
      );
      await tester.pumpAndSettle();
      expect(find.text('Prise de médicaments oubliée'), findsNothing);
      expect(find.text('Prise de médicaments à valider'), findsOneWidget);
      await tester.tap(find.text('Oui'));
      await tester.pumpAndSettle();
      expect(find.text(timeQuestion), findsOneWidget);
      await tester.tap(find.text("À l’heure prévue (07:30)"));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Valider').last);
      await tester.pumpAndSettle();
      expect(
        (await morningEntry(tester, first))!.takenAt,
        DateTime(2026, 12, 7, 7, 30),
      );
    });

    testWidgets('A10 the day screen follows the clock: late tier and day '
        'change', (tester) async {
      await twoIntakes();
      var now = DateTime(2026, 12, 7, 8, 29, 50);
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
      expect(find.text('À prendre à 08:00'), findsOneWidget);
      now = DateTime(2026, 12, 7, 8, 31);
      await tester.pump(const Duration(seconds: 11));
      await tester.pumpAndSettle();
      expect(find.text('En retard de 31\u00a0min'), findsOneWidget);

      now = DateTime(2026, 12, 8, 0, 0, 5);
      await tester.pump(const Duration(seconds: 60));
      await tester.pumpAndSettle();
      expect(find.text('Mardi 08/12/2026'), findsOneWidget);
    });

    testWidgets('A11 text size 2.0: tab labels and timeline hours stay on '
        'one line', (tester) async {
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await db.setTextScaleAsked();
      await twoIntakes();
      await launch(tester, DateTime(2026, 12, 7, 7));
      // The test font is too wide to measure wrapping: check the clamped scale.
      for (final label in [
        "Aujourd’hui",
        'Traitement',
        'Rendez-vous',
        'Réglages',
      ]) {
        // Last: the bottom bar (« Aujourd’hui » is also the day title).
        final scaler = MediaQuery.textScalerOf(
          tester.element(find.text(label).last),
        );
        expect(scaler.scale(10), 10, reason: label);
      }
      for (final hour in ['08:00']) {
        final paragraph = tester.renderObject<RenderParagraph>(find.text(hour));
        expect(paragraph.didExceedMaxLines, isFalse, reason: hour);
        expect(
          paragraph.size.width,
          greaterThanOrEqualTo(
            paragraph.getMaxIntrinsicWidth(double.infinity) - 0.5,
          ),
          reason: hour,
        );
      }
    });

    testWidgets('A7 missing exact alarms show the banner, which opens the '
        'reminder settings', (tester) async {
      await twoIntakes();
      await launch(
        tester,
        DateTime(2026, 12, 7, 7),
        reminders: _NoExactAlarms(),
      );
      final banner = find.byKey(const ValueKey('permissions-banner'));
      expect(banner, findsOneWidget);
      await tester.tap(
        find.descendant(of: banner, matching: find.text('Autoriser')),
      );
      await tester.pumpAndSettle();
      expect(find.byType(SettingsCategoryScreen), findsOneWidget);
    });

    testWidgets('A7 blocked notifications say no reminder will arrive', (
      tester,
    ) async {
      await twoIntakes();
      await launch(tester, DateTime(2026, 12, 7, 7), reminders: _Blocked());
      final banner = find.byKey(const ValueKey('permissions-banner'));
      expect(
        find.descendant(
          of: banner,
          matching: find.text(
            "Notifications bloquées\u00a0: aucun rappel n’arrivera.",
          ),
        ),
        findsOneWidget,
      );
    });

    testWidgets('A7 complete permissions show no banner', (tester) async {
      await twoIntakes();
      await launch(tester, DateTime(2026, 12, 7, 7));
      expect(find.byKey(const ValueKey('permissions-banner')), findsNothing);
    });

    testWidgets('A8 previous and next day hide stock banners and the intake '
        'in front', (tester) async {
      final m = await db.addDrug(DrugsCompanion.insert(name: 'Envarsus'));
      final box = (await db.boxesOf(m)).single;
      await (db.update(db.drugBoxes)..where((b) => b.id.equals(box.id))).write(
        DrugBoxesCompanion(
          size: const Value(10),
          openedOn: Value(DateTime(2026, 11, 1)),
        ),
      );
      for (final (label, minutes) in [('Matin', 480), ('Soir', 1200)]) {
        await db.saveIntake(
          IntakesCompanion.insert(label: label, minutes: minutes),
          [
            (drugId: m, dose: '1', parts: {box.id: 1}),
          ],
          now: DateTime(2026, 12, 1),
        );
      }
      await launch(tester, DateTime(2026, 12, 7, 8, 40));
      expect(find.byKey(const ValueKey('stock-out-banner')), findsOneWidget);
      expect(find.text('En retard de 40 min'), findsOneWidget);

      for (final tooltip in [
        'Jour précédent',
        'Jour suivant',
        'Jour suivant',
      ]) {
        await tester.tap(find.byTooltip(tooltip));
        await tester.pumpAndSettle();
      }
      // Two days after the previous one: 08/12.
      for (final _ in [0, 1]) {
        expect(find.byKey(const ValueKey('stock-out-banner')), findsNothing);
        expect(find.byKey(const ValueKey('pharmacyBeforeCard')), findsNothing);
        expect(find.textContaining('En retard de'), findsNothing);
        expect(
          find.widgetWithText(FilledButton, 'J’ai pris mes médicaments'),
          findsNothing,
        );
        expect(find.byTooltip("Revenir à aujourd’hui"), findsOneWidget);
        await tester.tap(find.byTooltip('Jour précédent'));
        await tester.tap(find.byTooltip('Jour précédent'));
        await tester.pumpAndSettle();
      }
      await tester.tap(find.byTooltip("Revenir à aujourd’hui"));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('stock-out-banner')), findsOneWidget);
      expect(find.text('En retard de 40 min'), findsOneWidget);
    });
  });
}
