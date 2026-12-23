import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neovie/app.dart';
import 'package:neovie/data/database.dart';
import 'package:neovie/data/providers.dart';
import 'package:neovie/domain/appointments.dart';
import 'package:neovie/domain/care_places.dart';
import 'package:neovie/ui/format.dart';

Appointment _a(
  int id,
  DateTime at, {
  AppointmentKind kind = AppointmentKind.bloodTest,
  String reminders = '10080,1440,60',
  bool handled = false,
  bool beforeIntake = false,
}) => Appointment(
  id: id,
  kind: kind,
  at: at,
  reminders: reminders,
  beforeIntake: beforeIntake,
  resultsHandled: handled,
);

void main() {
  test(
    'reminder offsets: parsed newest first, labelled in days, hours, min',
    () {
      expect(parseOffsets('60, 10080,x,0,1440'), [10080, 1440, 60]);
      expect(encodeOffsets([60, 1440, 60]), '1440,60');
      expect(encodeOffsets(defaultReminderOffsets), '10080,1440,60');
      expect(offsetLabel(10080), '7 j');
      expect(offsetLabel(1440), '24\u00a0h');
      expect(offsetLabel(2880), '2\u00a0j');
      expect(offsetLabel(120), '2 h');
      expect(offsetLabel(30), '30 min');
    },
  );

  group('next appointment of a series', () {
    final now = DateTime(2026, 12, 8, 10);
    Appointment titled(int id, DateTime at, String? title) =>
        _a(id, at).copyWith(title: Value(title));

    test('months keep the day within the month', () {
      expect(addMonths(DateTime(2027, 1, 31, 9), 1), DateTime(2027, 2, 28, 9));
      expect(addMonths(DateTime(2026, 11, 15), 3), DateTime(2027, 2, 15));
    });

    test('the gap of the series, one month without history', () {
      final oct = titled(1, DateTime(2026, 10, 10, 8), 'Bilan');
      final nov = titled(2, DateTime(2026, 11, 10, 8), 'Bilan');
      expect(suggestNextDate(nov, [oct, nov], now), DateTime(2026, 12, 10, 8));
      final other = titled(3, DateTime(2026, 9, 10, 8), 'Autre');
      expect(
        suggestNextDate(oct, [other, oct], now),
        DateTime(2026, 12, 10, 8),
        reason: 'one month, moved forward until it is in the future',
      );
      final w1 = titled(4, DateTime(2026, 11, 24, 8), 'Hebdo');
      final w2 = titled(5, DateTime(2026, 12, 1, 8), 'Hebdo');
      expect(suggestNextDate(w2, [w1, w2], now), DateTime(2026, 12, 15, 8));
      final f1 = titled(8, DateTime(2026, 10, 20, 8), 'Quatre');
      final f2 = titled(9, DateTime(2026, 11, 17, 8), 'Quatre');
      expect(suggestNextDate(f2, [f1, f2], now), DateTime(2026, 12, 15, 8));
      final q1 = titled(6, DateTime(2026, 6, 2, 9), null);
      final q2 = titled(7, DateTime(2026, 9, 1, 9), null);
      expect(suggestNextDate(q2, [q1, q2], now), DateTime(2027, 3, 1, 9));
    });

    test('offered on the last past appointment of a series only', () {
      final oct = titled(1, DateTime(2026, 10, 10, 8), 'Bilan');
      final nov = titled(2, DateTime(2026, 11, 10, 8), ' bilan');
      final soon = titled(3, DateTime(2026, 12, 20, 8), 'Consultation');
      final all = [oct, nov, soon];
      expect(needsNext(oct, all, now), isFalse);
      expect(needsNext(nov, all, now), isTrue);
      expect(needsNext(soon, all, now), isFalse);
    });
  });

  test('only future reminders are planned, with stable ids', () {
    final plan = planAppointmentReminders([
      _a(3, DateTime(2026, 12, 15, 9)),
      _a(4, DateTime(2026, 12, 1, 9)),
    ], DateTime(2026, 12, 8, 10));
    expect(plan.map((r) => r.fireAt), [
      DateTime(2026, 12, 14, 9),
      DateTime(2026, 12, 15, 8),
      // Blood tests without results, one month later at 10:00.
      DateTime(2027, 1, 15, 10),
      DateTime(2027, 1, 1, 10),
    ]);
    expect(plan.map((r) => r.id), [
      appointmentReminderId(3, 1),
      appointmentReminderId(3, 2),
      appointmentReminderId(3, maxRemindersPerAppointment - 1),
      appointmentReminderId(4, maxRemindersPerAppointment - 1),
    ]);
    expect(plan.last.results, isTrue);
    expect(plan.first.id, greaterThanOrEqualTo(appointmentIdBase));
  });

  test(
    'D2 same place, same day: one series on the first, listing the next',
    () {
      Appointment at(int id, int hour, String? place) => _a(
        id,
        DateTime(2026, 12, 20, hour),
        kind: AppointmentKind.exam,
      ).copyWith(place: Value(place));
      final list = [
        at(1, 11, ' CHU '),
        at(2, 9, 'chu'),
        at(3, 10, 'CHU'),
        at(4, 14, 'Labo'),
        at(5, 15, null),
      ];
      final plan = planAppointmentReminders(list, DateTime(2026, 12, 1));
      expect(plan.map((r) => r.appointment.id).toSet(), {2, 4, 5});
      final first = plan.firstWhere((r) => r.appointment.id == 2);
      expect(first.following.map((a) => a.id), [3, 1]);
      expect(plan.where((r) => r.appointment.id == 2), hasLength(3));
    },
  );

  test('D2 a chain is recalled even when its first appointment has no '
      'reminder', () {
    final first = _a(
      1,
      DateTime(2026, 12, 20, 8),
      reminders: '',
    ).copyWith(place: const Value('CHU'));
    final second = _a(
      2,
      DateTime(2026, 12, 20, 10),
      kind: AppointmentKind.exam,
      reminders: '1440',
    ).copyWith(place: const Value('CHU'));
    final plan = planAppointmentReminders([
      first,
      second,
    ], DateTime(2026, 12, 1));
    expect(plan.where((r) => !r.results).map((r) => r.fireAt), [
      DateTime(2026, 12, 19, 8),
    ]);
  });

  test('D3 a blood test without results is recalled monthly, 6 months', () {
    final a = _a(1, DateTime(2026, 6, 10, 8));
    expect(
      planAppointmentReminders([a], DateTime(2026, 9, 12)).single.fireAt,
      DateTime(2026, 10, 10, 10),
    );
    expect(planAppointmentReminders([a], DateTime(2027, 1, 1)), isEmpty);
    expect(
      planAppointmentReminders([
        _a(1, DateTime(2026, 6, 10, 8), handled: true),
      ], DateTime(2026, 9, 12)),
      isEmpty,
    );
  });

  test('results are pending for passed, unhandled blood tests only', () {
    final now = DateTime(2026, 12, 8, 10);
    final list = [
      _a(1, DateTime(2026, 12, 8, 7, 30)),
      _a(2, DateTime(2026, 12, 7, 8), handled: true),
      _a(3, DateTime(2026, 12, 6, 8), kind: AppointmentKind.exam),
      _a(4, DateTime(2026, 12, 9, 8)),
    ];
    // Not on the day of the blood test itself.
    expect(resultsPending(list, now), isEmpty);
    expect(resultsPending(list, DateTime(2026, 12, 9, 7)).map((a) => a.id), [
      1,
    ]);
    expect(upcoming(list, now).map((a) => a.id), [4]);
    expect(onDay(list, DateTime(2026, 12, 8)).map((a) => a.id), [1]);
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

    Future<void> launch(WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
            clockProvider.overrideWithValue(() => DateTime(2026, 12, 8, 10)),
          ],
          child: const NeovieApp(),
        ),
      );
      await tester.pumpAndSettle();
    }

    Future<int> add(DateTime at, AppointmentKind kind, {String? title}) =>
        db.addAppointment(
          AppointmentsCompanion.insert(
            kind: kind,
            title: Value(title),
            at: at,
            reminders: encodeOffsets(defaultReminderOffsets),
          ),
        );

    testWidgets('an appointment is created from the Rendez-vous tab', (
      tester,
    ) async {
      await launch(tester);
      await tester.tap(
        find.widgetWithText(NavigationDestination, 'Rendez-vous'),
      );
      await tester.pumpAndSettle();
      expect(find.text('Aucun rendez-vous à venir.'), findsOneWidget);
      await tester.tap(find.text('Nouveau rendez-vous'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('appointmentManual')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Prise de sang'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextField, 'Lieu (facultatif)'),
        'Labo du centre',
      );
      await tester.scrollUntilVisible(
        find.text('Ajouter un rappel'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(find.text('7 j avant'), findsOneWidget);
      await tester.tap(
        find
            .descendant(
              of: find.widgetWithText(InputChip, '1 h avant'),
              matching: find.byType(Icon),
            )
            .last,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Enregistrer'));
      await tester.pumpAndSettle();

      expect(find.text('Prise de sang'), findsOneWidget);
      // Day card: place once, then the time on the appointment line.
      expect(find.text('Labo du centre'), findsOneWidget);
      expect(find.text('09:00'), findsOneWidget);
      final saved = (await tester.runAsync(
        () => db.select(db.appointments).getSingle(),
      ))!;
      expect(saved.reminders, '10080,1440');
    });

    testWidgets('« Planifier le suivant » prefills the next one', (
      tester,
    ) async {
      await tester.runAsync(() async {
        await add(
          DateTime(2026, 10, 10, 8),
          AppointmentKind.bloodTest,
          title: 'Bilan mensuel',
        );
        await add(
          DateTime(2026, 11, 10, 8),
          AppointmentKind.bloodTest,
          title: 'Bilan mensuel',
        );
      });
      await launch(tester);
      await tester.tap(
        find.widgetWithText(NavigationDestination, 'Rendez-vous'),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('pastAppointments')));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Planifier le suivant'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text('Planifier le suivant'), findsOneWidget);
      await tester.tap(find.text('Planifier le suivant'));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('planNextHint')), findsOneWidget);
      expect(find.text('jeu. 10/12/2026 08:00'), findsOneWidget);
      expect(find.text('Bilan mensuel'), findsOneWidget);
      await tester.tap(find.text('Enregistrer'));
      await tester.pumpAndSettle();
      expect(find.text('Planifier le suivant'), findsNothing);
      final saved = (await tester.runAsync(
        () => db.select(db.appointments).get(),
      ))!;
      expect(saved.last.at, DateTime(2026, 12, 10, 8));
      expect(saved.last.kind, AppointmentKind.bloodTest);
    });

    test('care places: a typed place is kept once, edited, deleted', () async {
      await db.rememberPlace(' Labo du centre ');
      await db.rememberPlace('labo du CENTRE');
      await db.rememberPlace('');
      var places = await db.carePlaces();
      expect(places.map((p) => p.name), ['Labo du centre']);
      await db.saveCarePlace(
        CarePlace(id: places.single.id, name: 'Labo', address: '1 rue X'),
      );
      places = await db.carePlaces();
      expect(places.single.query, '1 rue X');
      await db.deleteCarePlace(places.single.id);
      expect(await db.carePlaces(), isEmpty);
    });

    testWidgets('a saved place is picked as a chip', (tester) async {
      await tester.runAsync(
        () => db.saveCarePlace(
          const CarePlace(id: 0, name: 'CHU · Hôpital de jour'),
        ),
      );
      await launch(tester);
      await tester.tap(
        find.widgetWithText(NavigationDestination, 'Rendez-vous'),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Nouveau rendez-vous'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('appointmentManual')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('CHU · Hôpital de jour'));
      await tester.pumpAndSettle();
      expect(
        find.widgetWithText(TextField, 'CHU · Hôpital de jour'),
        findsOneWidget,
      );
      await tester.tap(find.text('Enregistrer'));
      await tester.pumpAndSettle();
      final saved = (await tester.runAsync(
        () => db.select(db.appointments).getSingle(),
      ))!;
      expect(saved.place, 'CHU · Hôpital de jour');
      expect(find.byKey(const Key('directions')), findsOneWidget);
    });

    testWidgets('past blood tests show their results state', (tester) async {
      late int todo, done;
      await tester.runAsync(() async {
        todo = await add(DateTime(2026, 11, 10, 8), AppointmentKind.bloodTest);
        done = await add(DateTime(2026, 10, 10, 8), AppointmentKind.bloodTest);
        await db.setResultsHandled(done);
      });
      await launch(tester);
      await tester.tap(
        find.widgetWithText(NavigationDestination, 'Rendez-vous'),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('pastAppointments')));
      await tester.pumpAndSettle();
      expect(find.byKey(ValueKey('resultsTodo$todo')), findsOneWidget);
      await tester.drag(find.byType(Scrollable).last, const Offset(0, -400));
      await tester.pumpAndSettle();
      expect(find.byKey(ValueKey('resultsDone$done')), findsOneWidget);
    });

    testWidgets('today shows the next appointment', (tester) async {
      await add(DateTime(2026, 12, 10, 14), AppointmentKind.followUp);
      await launch(tester);
      final line = find.byKey(const ValueKey('nextAppointment1'));
      expect(line, findsOneWidget);
      expect(
        find.descendant(
          of: line,
          matching: find.textContaining(
            RegExp('Prochain rendez-vous · .* Suivi greffe'),
            findRichText: true,
          ),
        ),
        findsOneWidget,
      );
    });

    testWidgets('a passed blood test asks for its results', (tester) async {
      final id = await add(
        DateTime(2026, 12, 7, 7, 30),
        AppointmentKind.bloodTest,
        title: 'Bilan J+30',
      );
      await launch(tester);
      expect(find.text('Résultats à saisir\u00a0:'), findsOneWidget);
      expect(find.text('Bilan J+30 · lun. 07/12/2026 07:30'), findsOneWidget);
      await tester.tap(find.text('Saisir'));
      await tester.pumpAndSettle();
      expect(find.text('lun. 07/12/2026 07:30'), findsOneWidget);
      await tester.enterText(find.byKey(const Key('panelcreatinine')), '250');
      await tester.tap(find.text('Enregistrer'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Résultats à saisir'), findsNothing);
      final rows = await tester.runAsync(
        () => db.select(db.measurements).get(),
      );
      expect(rows!.single.measuredAt, DateTime(2026, 12, 7, 7, 30));
      expect(
        (await tester.runAsync(() => db.appointment(id)))!.resultsHandled,
        isTrue,
      );
    });

    Future<void> twoIntakes() async {
      final m = await db.addDrug(DrugsCompanion.insert(name: 'Prograf'));
      for (final (label, minutes) in [('Matin', 480), ('Soir', 1200)]) {
        await db.saveIntake(
          IntakesCompanion.insert(label: label, minutes: minutes),
          [(drugId: m, dose: '8 mg', parts: null)],
          now: DateTime(2026, 12, 1),
        );
      }
    }

    test('a before-treatment blood test concerns the first intake', () async {
      await twoIntakes();
      final intakes = await db.watchIntakes().first;
      final test = _a(1, DateTime(2026, 12, 9, 7, 30), beforeIntake: true);
      expect(conflictingIntake(test.at, intakes), isNull);
      expect(
        conflictingIntake(DateTime(2026, 12, 9, 9, 30), intakes)!.intake.label,
        'Matin',
      );
      expect(bloodTestBefore(DateTime(2026, 12, 9, 8), intakes, [test]), test);
      expect(
        bloodTestBefore(DateTime(2026, 12, 9, 20), intakes, [test]),
        isNull,
      );
      expect(
        bloodTestBefore(DateTime(2026, 12, 9, 8), intakes, [_a(1, test.at)]),
        isNull,
      );
    });

    testWidgets('the first intake reminds the blood test, and asks before '
        'validating', (tester) async {
      await twoIntakes();
      await db.addAppointment(
        AppointmentsCompanion.insert(
          kind: AppointmentKind.bloodTest,
          at: DateTime(2026, 12, 8, 10, 30),
          reminders: '',
          beforeIntake: const Value(true),
        ),
      );
      await launch(tester);
      expect(
        find.text(
          'Prise de sang à 10:30, à faire avant cette prise de médicaments',
        ),
        findsOneWidget,
      );
      final validate = find.widgetWithText(
        FilledButton,
        'J’ai pris mes médicaments',
      );
      await tester.ensureVisible(validate);
      await tester.pumpAndSettle();
      await tester.tap(validate);
      await tester.pumpAndSettle();
      expect(find.text('Prise de sang avant le traitement'), findsOneWidget);
      await tester.tap(find.text('Annuler'));
      await tester.pumpAndSettle();
      final rows = await tester.runAsync(() => db.select(db.history).get());
      expect(rows, isEmpty);
    });

    testWidgets('an incompatible schedule is flagged on save', (tester) async {
      await twoIntakes();
      await launch(tester);
      await tester.tap(
        find.widgetWithText(NavigationDestination, 'Rendez-vous'),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Nouveau rendez-vous'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('appointmentManual')));
      await tester.pumpAndSettle();
      expect(find.text('Avant la prise de médicaments'), findsNothing);
      await tester.tap(find.text('Prise de sang'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Avant la prise de médicaments'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Enregistrer'));
      await tester.pumpAndSettle();
      expect(find.text('Horaire incompatible'), findsOneWidget);
      expect(
        find.textContaining(
          'La prise de médicaments «\u00a0Matin\u00a0» est prévue à 08:00',
        ),
        findsOneWidget,
      );
      await tester.tap(find.text("Modifier l’heure"));
      await tester.pumpAndSettle();
      expect(find.text('Nouveau rendez-vous'), findsOneWidget);
      await tester.tap(find.text('Enregistrer'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Enregistrer quand même'));
      await tester.pumpAndSettle();
      final saved = (await tester.runAsync(
        () => db.select(db.appointments).getSingle(),
      ))!;
      expect(saved.beforeIntake, isTrue);
    });

    testWidgets('pending results can be dismissed', (tester) async {
      await add(DateTime(2026, 12, 7, 7, 30), AppointmentKind.bloodTest);
      await launch(tester);
      await tester.tap(find.text('Ignorer'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Résultats à saisir'), findsNothing);
    });
  });
}
