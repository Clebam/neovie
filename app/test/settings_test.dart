import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neovie/app.dart';
import 'package:neovie/data/database.dart';
import 'package:neovie/data/providers.dart';
import 'package:neovie/domain/contacts.dart';
import 'package:neovie/domain/lateness.dart';
import 'package:neovie/ui/contacts_ui.dart';
import 'package:neovie/ui/missed_dose.dart';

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

  Future<void> launch(WidgetTester tester, {DateTime? now}) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          clockProvider.overrideWithValue(
            () => now ?? DateTime(2026, 12, 7, 10),
          ),
        ],
        child: const NeovieApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> openSettings(WidgetTester tester, String row) async {
    await tester.tap(find.text('Réglages'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text(row),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    // Mid-screen, clear of the navigation bar.
    await Scrollable.ensureVisible(
      tester.element(find.text(row)),
      alignment: 0.5,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text(row));
    await tester.pumpAndSettle();
  }

  group('team number', () {
    const team = (
      name: 'Greffe',
      place: '',
      phone: '01',
      afterHoursPhone: '02',
      email: '',
      opens: 540,
      closes: 1020,
      alwaysOpen: false,
    );

    test('opening hours give the day number', () {
      expect(teamNumberAt(team, DateTime(2026, 12, 7, 10)), (
        phone: '01',
        afterHours: false,
      ));
    });

    test('night and week-end give the HNO number', () {
      expect(teamNumberAt(team, DateTime(2026, 12, 7, 20))?.phone, '02');
      expect(teamNumberAt(team, DateTime(2026, 12, 12, 10))?.phone, '02');
    });

    test('a missing number falls back on the other', () {
      final dayOnly = (
        name: '',
        place: '',
        phone: '01',
        afterHoursPhone: '',
        email: '',
        opens: 540,
        closes: 1020,
        alwaysOpen: false,
      );
      expect(teamNumberAt(dayOnly, DateTime(2026, 12, 7, 20))?.phone, '01');
    });
  });

  testWidgets('the main contact and a pharmacy are saved', (tester) async {
    await launch(tester);
    await openSettings(tester, 'Équipe médicale et contacts');
    await tester.tap(find.text('Renseigner le contact principal'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'Nom du service'),
      'Transplantation rénale',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Téléphone').first,
      '01 00 00 00 00',
    );
    await tester.enterText(
      find.byKey(const Key('afterHoursPhone')),
      '01 00 00 00 99',
    );
    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle();
    expect(find.text('Transplantation rénale'), findsOneWidget);
    expect(find.text('01 00 00 00 99'), findsOneWidget);

    await tester.tap(find.text('Ajouter un contact'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pharmacie'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ma pharmacie habituelle'));
    await tester.enterText(find.byKey(const Key('contactName')), 'Pharma');
    await tester.enterText(find.byKey(const Key('contactPhone')), '03');
    await tester.pump();
    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle();
    expect(find.text('Pharma'), findsOneWidget);
    final contacts = (await tester.runAsync(db.contacts))!;
    expect(contacts.single.role, ContactRole.pharmacy);
    expect(contacts.single.usual, isTrue);
    final saved = (await tester.runAsync(db.team))!;
    expect(saved.afterHoursPhone, '01 00 00 00 99');
  });

  testWidgets('a contact picked from the phone, with an e-mail', (
    tester,
  ) async {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('neovie/settings'),
      (call) async => call.method == 'pickContact'
          ? {'name': 'Dr Exemple', 'phone': '02 00 00 00 00'}
          : null,
    );
    await launch(tester);
    await openSettings(tester, 'Équipe médicale et contacts');
    await tester.tap(find.text('Ajouter un contact'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('pickContact')));
    await tester.pumpAndSettle();
    expect(find.text('Dr Exemple'), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('contactEmail')),
      'dr@exemple.fr',
    );
    await tester.pump();
    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle();
    final [c] = (await tester.runAsync(db.contacts))!;
    expect(c.phone, '02 00 00 00 00');
    expect(c.email, 'dr@exemple.fr');
    expect(find.byTooltip('Envoyer un e-mail'), findsOneWidget);
  });

  testWidgets('19/12: the renewal banner no longer offers to call the '
      'pharmacy', (tester) async {
    await db.saveContact(
      const Contact(
        id: 1,
        role: ContactRole.pharmacy,
        name: 'Pharma',
        phone: '03',
      ),
    );
    final id = await db.saveDrug(DrugsCompanion.insert(name: 'Prograf'), [
      DrugBoxesCompanion(
        drugId: const Value(-1),
        strength: const Value('1 mg'),
        size: const Value(10),
        openedOn: Value(DateTime(2026, 12, 1)),
      ),
    ]);
    await db.saveIntake(IntakesCompanion.insert(label: 'Matin', minutes: 480), [
      (drugId: id, dose: '1 mg', parts: null),
    ], now: DateTime(2026, 12, 1));
    await launch(tester);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('pharmacyBeforeCard')),
        matching: find.text('Appeler la pharmacie'),
      ),
      findsNothing,
    );
  });

  testWidgets('19/12: several boxes to renew: one pharmacy card (4B-5)', (
    tester,
  ) async {
    Future<void> drug(String name, int size) async {
      final id = await db.saveDrug(DrugsCompanion.insert(name: name), [
        DrugBoxesCompanion(
          drugId: const Value(-1),
          strength: const Value('1 mg'),
          size: Value(size),
          openedOn: Value(DateTime(2026, 12, 1)),
        ),
      ]);
      await db.saveIntake(IntakesCompanion.insert(label: name, minutes: 480), [
        (drugId: id, dose: '1 mg', parts: null),
      ], now: DateTime(2026, 12, 1));
    }

    await drug('Prograf', 10);
    await drug('Cellcept', 12);
    await launch(tester);
    // 4B-5: folded to the last day of stock and the names; a tap unfolds it.
    final card = find.byKey(const ValueKey('pharmacyBeforeCard'));
    expect(
      find.descendant(
        of: card,
        matching: find.text('Pharmacie avant le 10/12'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(of: card, matching: find.text('Prograf, Cellcept')),
      findsOneWidget,
    );
    await tester.tap(card);
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: card, matching: find.text('Cellcept 1\u00a0mg')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: card, matching: find.text('12/12')),
      findsOneWidget,
    );
    expect(find.byKey(const Key('prepareVisitToday')), findsOneWidget);
  });

  testWidgets('after a stock out, the visit opens a box today', (tester) async {
    final id = await db.saveDrug(DrugsCompanion.insert(name: 'Prograf'), [
      DrugBoxesCompanion(
        drugId: const Value(-1),
        strength: const Value('1 mg'),
        size: const Value(10),
        openedOn: Value(DateTime(2026, 11, 20)),
      ),
    ]);
    await db.saveIntake(IntakesCompanion.insert(label: 'Matin', minutes: 480), [
      (drugId: id, dose: '1 mg', parts: null),
    ], now: DateTime(2026, 11, 20));
    await launch(tester);
    expect(find.byKey(const ValueKey('stock-out-banner')), findsOneWidget);
    // « Prochain passage »: 3 boxes of 10 last a 30-day rhythm.
    await tester.tap(find.text('J’ai récupéré mes boîtes'));
    await tester.pumpAndSettle();
    expect(find.text('Prochain passage'), findsOneWidget);
    await tester.tap(find.byKey(const Key('visitMinus')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('visitCount')), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    await tester.tap(find.byKey(const Key('visitDone')));
    await tester.pumpAndSettle();
    final box = (await tester.runAsync(() => db.boxesOf(id)))!.single;
    expect(box.openedOn, DateTime(2026, 12, 7));
    expect(box.reserve, '10');
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('stock-out-banner')), findsNothing);
  });

  testWidgets('the visit adds the boxes for one pharmacy rhythm', (
    tester,
  ) async {
    final id = await db.saveDrug(DrugsCompanion.insert(name: 'Prograf'), [
      DrugBoxesCompanion(
        drugId: const Value(-1),
        strength: const Value('1 mg'),
        size: const Value(10),
        openedOn: Value(DateTime(2026, 12, 1)),
      ),
    ]);
    await db.saveIntake(IntakesCompanion.insert(label: 'Matin', minutes: 480), [
      (drugId: id, dose: '1 mg', parts: null),
    ], now: DateTime(2026, 12, 1));
    await tester.runAsync(() => db.setPharmacyInterval(30));
    await launch(tester);
    await tester.tap(find.byKey(const ValueKey('pharmacyBeforeCard')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('prepareVisitToday')));
    await tester.pumpAndSettle();
    expect(find.text('3'), findsOneWidget);
    await tester.tap(find.byKey(const Key('visitDone')));
    await tester.pumpAndSettle();
    expect(find.text('Passage du 07/12 validé'), findsOneWidget);
    final box = (await tester.runAsync(() => db.boxesOf(id)))!.single;
    expect(box.reserve, '10,10,10');
    expect(box.openedOn, DateTime(2026, 12, 1));
  });

  test('"Retard important" choices are strictly after "En retard"', () {
    expect(veryLateChoicesAfter(60), [90, 120, 180, 240]);
    expect(veryLateChoicesAfter(15), veryLateChoices);
  });

  testWidgets('a late delay of 1 h moves "Retard important" after it', (
    tester,
  ) async {
    await tester.runAsync(
      () => db.setLateDelays((
        late: const Duration(minutes: 30),
        veryLate: const Duration(hours: 1),
      )),
    );
    await launch(tester);
    await openSettings(tester, "En cas d’oubli");
    expect(find.textContaining('Modifiés le'), findsOneWidget);
    await tester.tap(find.byKey(const Key('delaysEdit')));
    await tester.pumpAndSettle();
    // 30 min → 45 min → 1 h.
    await tester.tap(find.byKey(const Key('latePlus')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('latePlus')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('delaysSave')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('delaysSave')));
    await tester.pumpAndSettle();
    final delays = await tester.runAsync(() => db.watchLateDelays().first);
    expect(delays!.late, const Duration(hours: 1));
    expect(delays.veryLate, const Duration(minutes: 90));
  });

  testWidgets('late delays are editable and change the tier', (tester) async {
    await launch(tester);
    await openSettings(tester, "En cas d’oubli");
    expect(find.text('À valider'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.byKey(const Key('levelsExample')),
      200,
    );
    await tester.tap(find.byKey(const Key('levelsExample')));
    await tester.pumpAndSettle();
    expect(
      find.text('Exemple\u00a0: prise de médicaments de 08:00'),
      findsOneWidget,
    );
    expect(find.text('10:00'), findsOneWidget);
    await tester.tap(find.byKey(const Key('delaysEdit')));
    await tester.pumpAndSettle();
    // 2 h → 3 h.
    await tester.tap(find.byKey(const Key('veryLatePlus')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('delaysSave')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('delaysSave')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Modifiés le'), findsOneWidget);
    expect(find.text('11:00'), findsOneWidget);
    final delays = await tester.runAsync(() => db.watchLateDelays().first);
    expect(delays!.veryLate, const Duration(hours: 3));
    expect(
      lateness(
        const Duration(hours: 2, minutes: 30),
        const Duration(hours: 6),
        delays,
      ),
      Lateness.late,
    );
  });

  testWidgets('large text scales the app text', (tester) async {
    await launch(tester);
    await openSettings(tester, 'Affichage');
    await tester.tap(find.text('Grand texte'));
    await tester.pumpAndSettle();
    expect(
      MediaQuery.textScalerOf(tester.element(find.text('Aperçu'))).scale(10),
      13,
    );
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Grand texte\u00a0: activé'), findsOneWidget);
  });

  testWidgets('practical tips: « Être prêt » first with its actions, then '
      'the folded sections', (tester) async {
    await launch(tester);
    await openSettings(tester, 'Conseils pratiques');
    // Nothing filled yet: « Être prêt » is first and open (reminders allowed
    // by the test double).
    expect(find.text('1 sur 4 faits'), findsOneWidget);
    expect(find.text('Remplir'), findsOneWidget);
    expect(find.text('Sauvegarder'), findsOneWidget);
    expect(find.text('Fait'), findsOneWidget);
    for (final text in [
      'Au quotidien',
      'Pharmacie et ordonnance',
      'En voyage',
    ]) {
      await tester.scrollUntilVisible(
        find.text(text),
        300,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text(text), findsOneWidget);
    }
    // Folded: tips appear on tap.
    expect(find.text('Prenez vos médicaments à heure fixe.'), findsNothing);
    await tester.tap(find.text('Au quotidien'));
    await tester.pumpAndSettle();
    expect(find.text('Prenez vos médicaments à heure fixe.'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.textContaining('passent toujours en premier'),
      300,
      scrollable: find.byType(Scrollable).last,
    );
  });

  test('a phone number keeps only what the dialer needs', () {
    expect(dialable('01 23 45 67 89'), '0123456789');
    expect(dialable('01.23.45.67.89'), '0123456789');
    expect(dialable('+33 (0)1 23 45 67 89'), '+33123456789');
    expect(dialable(' +33 6-12-34-56-78 '), '+33612345678');
  });
}
