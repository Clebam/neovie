import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neovie/app.dart';
import 'package:neovie/data/database.dart';
import 'package:neovie/data/providers.dart';
import 'package:neovie/domain/contacts.dart';
import 'package:neovie/domain/emergency.dart';
import 'package:neovie/domain/parameters.dart';
import 'package:neovie/domain/setup.dart';
import 'package:neovie/l10n/app_localizations_fr.dart';
import 'package:neovie/reminders/providers.dart';
import 'package:neovie/reminders/service.dart';
import 'package:neovie/ui/emergency_screen.dart';

import 'bdpm.dart';

/// Reminders whose permissions start refused and are granted on request.
class _AskingReminders extends NoopReminders {
  bool notifications = false;
  bool exact = false;
  @override
  Future<Permissions> permissions() async =>
      Permissions(notifications: notifications, exactAlarms: exact);
  @override
  Future<void> requestNotifications() async => notifications = true;
  @override
  Future<void> requestExactAlarms() async => exact = true;
}

void main() {
  late AppDatabase db;
  late NoopReminders reminders;
  final l10n = AppLocalizationsFr();

  setUpAll(() => initializeDateFormatting('fr'));
  setUp(() {
    reminders = NoopReminders();
    db = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
  });
  tearDown(() => db.close());

  Future<void> launch(WidgetTester tester, {bool onboarding = true}) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          remindersProvider.overrideWithValue(reminders),
          drugCatalogProvider.overrideWithValue(bdpm),
          clockProvider.overrideWithValue(() => DateTime(2026, 12, 10, 9)),
        ],
        child: NeovieApp(onboarding: onboarding),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text(text).last);
    await tester.pumpAndSettle();
  }

  /// Settings rows are built lazily: scroll to them first.
  /// « Quel organe vous a été greffé ? » answered with the kidney.
  Future<void> chooseOrgan(WidgetTester tester) async {
    await tester.tap(find.byKey(const ValueKey('organ-kidney')));
    await tester.pumpAndSettle();
    await tapText(tester, 'Continuer');
  }

  Future<void> tapSetting(WidgetTester tester, String text) async {
    await tester.scrollUntilVisible(
      find.text(text),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  group('setup rules', () {
    const empty = (
      hasDrug: false,
      drugWithoutIntake: false,
      team: null,
      contacts: <Contact>[],
      hasEmergencyInfo: false,
      hasPlaces: false,
    );

    test('steps in order: treatment, team, pharmacy, emergency, places', () {
      expect(stepsLeft(empty), [
        SetupStep.treatment,
        SetupStep.team,
        SetupStep.pharmacy,
        SetupStep.emergency,
        SetupStep.places,
      ]);
    });

    test('a step is done from the data itself', () {
      final facts = (
        hasDrug: true,
        drugWithoutIntake: false,
        team: (
          name: '',
          place: '',
          phone: '',
          afterHoursPhone: '01 02 03 04 05',
          email: '',
          opens: defaultOpens,
          closes: defaultCloses,
          alwaysOpen: false,
        ),
        contacts: const [
          Contact(
            id: 1,
            role: ContactRole.pharmacy,
            name: 'Pharmacie',
            phone: '01',
          ),
        ],
        hasEmergencyInfo: true,
        hasPlaces: true,
      );
      expect(stepsLeft(facts), isEmpty);
    });
  });

  group('storage', () {
    test('modules are all on until turned off, and kept', () async {
      expect((await db.setup()).modules, AppModule.values.toSet());
      await db.setModules({AppModule.boxes});
      final setup = await db.setup();
      expect(setup.has(AppModule.boxes), isTrue);
      expect(setup.has(AppModule.tracking), isFalse);
      expect(setup.has(AppModule.appointments), isFalse);
    });

    test('an app that already holds drugs skips the onboarding', () async {
      expect(await db.onboardingNeeded(), isTrue);
      await db.addDrug(DrugsCompanion.insert(name: 'Exemple'));
      expect(await db.onboardingNeeded(), isFalse);
      expect((await db.setup()).onboardingDone, isTrue);
    });

    test('emergency info round trip, bad JSON gives an empty sheet', () async {
      final info = EmergencyInfo(
        transplantDate: DateTime(2026, 3, 12),
        allergies: 'Pénicilline',
        contactName: 'Proche',
        contactPhone: '06 00 00 00 00',
      );
      await db.setEmergencyInfo(info);
      final back = await db.emergencyInfo();
      expect(back.transplantDate, DateTime(2026, 3, 12));
      expect(back.allergies, 'Pénicilline');
      expect(back.isEmpty, isFalse);
      expect(decodeEmergencyInfo('{oops').isEmpty, isTrue);
      expect(decodeEmergencyInfo('[1]').isEmpty, isTrue);
    });
  });

  testWidgets('first launch: presentation, setup, hands-on, final screen', (
    tester,
  ) async {
    await launch(tester);
    expect(find.text(l10n.onboardingWelcomeText), findsOneWidget);
    expect(find.text(l10n.slogan), findsNothing);
    await tapText(tester, l10n.flStart);
    expect(find.text(l10n.flP1Title), findsOneWidget);
    for (var k = 0; k < 6; k++) {
      await tapText(tester, 'Suivant');
    }
    expect(find.text(l10n.flP7Title), findsOneWidget);
    await tapText(tester, l10n.flSetupNeovie);
    expect(find.text(l10n.flT1Title), findsOneWidget);
    await tapText(tester, l10n.flLetsGo);
    await chooseOrgan(tester);
    expect(find.text(l10n.modulesTitle), findsOneWidget);
    await tapText(tester, 'Continuer');
    expect(find.text(l10n.flTimesTitle), findsOneWidget);
    for (final label in ['Matin', 'Midi', 'Soir', 'Coucher']) {
      expect(find.byKey(ValueKey('time-$label')), findsOneWidget);
    }
    await tapText(tester, 'Continuer');
    // Permissions already granted by the test double: no reminders page.
    expect(find.text(l10n.flT2Title), findsOneWidget);
    await tapText(tester, l10n.flLetsGo);
    expect(find.text(l10n.flStepsTitle), findsOneWidget);
    await tapText(tester, l10n.flShowHow);
    expect(find.text(l10n.flPhotoTitle), findsOneWidget);
    expect(find.text(l10n.discoveryMode), findsOneWidget);
    await tester.tap(find.byKey(const Key('tutoTakePhoto')));
    await tester.pumpAndSettle();
    expect(find.text(l10n.flPhotoExplain), findsOneWidget);
    await tapText(tester, 'Suivant');
    expect(find.text(l10n.flReadTitle), findsOneWidget);
    await tapText(tester, 'Suivant');
    expect(find.text(l10n.flCheckTitle), findsOneWidget);
    await tapText(tester, 'Suivant');
    expect(find.text(l10n.flBoxesTitle), findsOneWidget);
    await tester.tap(find.byKey(const Key('tutoBoxPlus')));
    await tester.pumpAndSettle();
    expect(
      tester.widget<Text>(find.byKey(const Key('tutoBoxCount'))).data,
      '7',
    );
    expect(find.text(l10n.flBoxesExplainMore), findsOneWidget);
    await tapText(tester, 'Suivant');
    expect(find.text(l10n.flTickTitle), findsOneWidget);
    await tapText(tester, 'Suivant');
    expect(find.text(l10n.flFirstTitle), findsOneWidget);
    await tapText(tester, l10n.later);
    expect(find.text(l10n.flContactsTitle), findsOneWidget);
    expect(find.byKey(const ValueKey('contact-team')), findsOneWidget);
    expect(find.byKey(const ValueKey('contact-pharmacy')), findsOneWidget);
    // The late-dose delays are validated before « Continuer ».
    FilledButton next() =>
        tester.widget<FilledButton>(find.byKey(const Key('onboardingNext')));
    expect(next().onPressed, isNull);
    await tester.scrollUntilVisible(
      find.byKey(const Key('delaysConfirm')),
      100,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -100));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('delaysConfirm')));
    await tester.pumpAndSettle();
    expect(next().onPressed, isNotNull);
    await tapText(tester, l10n.later);
    expect(find.text(l10n.slogan), findsOneWidget);
    await tapText(tester, l10n.flLetsGo);

    final setup = await db.setup();
    expect(setup.onboardingDone, isTrue);
    expect(setup.modules, AppModule.values.toSet());
    final intakes = await db.activeIntakes();
    expect(
      [for (final i in intakes) i.intake.minutes],
      [8 * 60, 12 * 60, 20 * 60, 22 * 60],
    );
    expect(find.byKey(const Key('toComplete')), findsOneWidget);
  });

  testWidgets('each phase can be skipped', (tester) async {
    await launch(tester);
    await tapText(tester, l10n.flSkipPresentation);
    expect(find.text(l10n.flT1Title), findsOneWidget);
    await tapText(tester, l10n.flLetsGo);
    await tapText(tester, l10n.flSkipSetup);
    expect(find.text(l10n.flT2Title), findsOneWidget);
    await tapText(tester, l10n.flLetsGo);
    await tapText(tester, l10n.flSkipHandsOn);
    expect(find.text(l10n.slogan), findsOneWidget);
    await tapText(tester, l10n.flLetsGo);
    expect((await db.setup()).onboardingDone, isTrue);
    expect(await db.activeIntakes(), isEmpty);
  });

  Future<void> toSetup(WidgetTester tester) async {
    await tapText(tester, l10n.flSkipPresentation);
    await tapText(tester, l10n.flLetsGo);
  }

  testWidgets('modules unticked hide the Suivi tab, data kept', (tester) async {
    await launch(tester);
    await toSetup(tester);
    await chooseOrgan(tester);
    await tester.tap(find.byKey(const ValueKey('module-tracking')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('module-appointments')));
    await tester.pumpAndSettle();
    await tapText(tester, 'Continuer');
    await tapText(tester, 'Continuer');
    await tapText(tester, l10n.flLetsGo);
    await tapText(tester, l10n.flSkipHandsOn);
    await tapText(tester, l10n.flLetsGo);

    expect((await db.setup()).modules, {AppModule.boxes});
    expect(find.text('Suivi'), findsNothing);
    expect(find.text('Rendez-vous'), findsNothing);

    // Rendez-vous back on: the tab comes back as « Rendez-vous ».
    await db.setModules({AppModule.boxes, AppModule.appointments});
    await tester.pumpAndSettle();
    expect(find.text('Rendez-vous'), findsOneWidget);
    expect(find.text('Suivi'), findsNothing);
  });

  testWidgets('« Autre greffe »: no measurement proposed', (tester) async {
    await launch(tester);
    await toSetup(tester);
    await tester.ensureVisible(find.byKey(const ValueKey('organ-other')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('organ-other')));
    await tester.pumpAndSettle();
    expect(find.text(l10n.organOtherHint), findsOneWidget);
    await tapText(tester, 'Continuer');
    final tracking = await db.tracking();
    expect(tracking.organs, {Organ.other});
    expect(tracking.tracked, isEmpty);
  });

  testWidgets('one button asks both reminder permissions', (tester) async {
    final asking = _AskingReminders();
    reminders = asking;
    await launch(tester);
    await toSetup(tester);
    await chooseOrgan(tester);
    await tapText(tester, 'Continuer');
    await tapText(tester, 'Continuer');
    expect(find.text(l10n.onboardingRemindersTitle), findsOneWidget);
    await tapText(tester, l10n.onboardingEnableReminders);
    expect(asking.notifications, isTrue);
    expect(asking.exact, isTrue);
    expect(find.text(l10n.flT2Title), findsOneWidget);
  });

  testWidgets('« Plus tard » on reminders goes on, back returns', (
    tester,
  ) async {
    reminders = _AskingReminders();
    await launch(tester);
    await toSetup(tester);
    await chooseOrgan(tester);
    await tapText(tester, 'Continuer');
    await tapText(tester, 'Continuer');
    await tapText(tester, 'Plus tard');
    expect(find.text(l10n.flT2Title), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text(l10n.onboardingRemindersTitle), findsOneWidget);
  });

  testWidgets('the first drug, then the day it gives', (tester) async {
    await launch(tester);
    await toSetup(tester);
    await chooseOrgan(tester);
    await tapText(tester, 'Continuer');
    await tapText(tester, 'Continuer');
    await tapText(tester, l10n.flLetsGo);
    await tapText(tester, l10n.flShowHow);
    for (var k = 0; k < 5; k++) {
      await tapText(tester, 'Suivant');
    }
    await tester.tap(find.byKey(const Key('firstDrugManual')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('drugSearch')), 'cell');
    await tester.pumpAndSettle();
    await tester.tap(
      find.text('Cellcept (mycophénolate mofétil)', findRichText: true),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Comprimés de 500\u00a0mg'));
    await tester.pumpAndSettle();
    await tapText(tester, 'Continuer');
    await tapText(tester, 'Enregistrer');
    expect(find.textContaining('Quand prenez-vous'), findsOneWidget);
    await tapText(tester, 'Matin');
    await tester.tap(find.byKey(const Key('saveDrugIntakes')));
    await tester.pumpAndSettle();
    expect(find.text(l10n.flDayTitle), findsOneWidget);
    expect(find.text(l10n.planWeek), findsOneWidget);
    expect(find.textContaining('est ajouté'), findsOneWidget);
    expect(
      find.text(l10n.flDayHidden('Midi, Soir et Coucher')),
      findsOneWidget,
    );
    await tapText(tester, l10n.flTreatmentOk);
    expect(find.text(l10n.flContactsTitle), findsOneWidget);
  });

  testWidgets('the « À compléter » card can be hidden', (tester) async {
    await db.setOnboardingDone();
    await launch(tester, onboarding: false);
    expect(find.byKey(const Key('toComplete')), findsOneWidget);
    await tapText(tester, 'Masquer');
    expect(find.byKey(const Key('toComplete')), findsNothing);
    expect((await db.setup()).todoHidden, isTrue);
  });

  testWidgets('an Android copy to redo stays in « À compléter »', (
    tester,
  ) async {
    await db.setOnboardingDone();
    await db.setTodoHidden(true);
    await db.setEmergencyInfo(
      EmergencyInfo(
        allergies: 'Pénicilline, iode',
        fieldCopies: {
          'allergies': (at: DateTime(2026, 12, 1), text: 'Pénicilline'),
        },
      ),
    );
    await launch(tester, onboarding: false);
    expect(find.byKey(const Key('todo-androidCopy')), findsOneWidget);
    expect(find.text('Masquer'), findsNothing);
  });

  testWidgets('« Relancer le premier lancement » keeps the data', (
    tester,
  ) async {
    await tester.runAsync(() async {
      await db.setOnboardingDone();
      await db.setOrgans({Organ.liver});
      await db.saveIntake(
        IntakesCompanion.insert(label: 'Matin', minutes: 9 * 60),
        const [],
        now: DateTime(2026, 12, 1),
      );
    });
    await launch(tester, onboarding: false);
    await tester.tap(find.text('Réglages'));
    await tester.pumpAndSettle();
    await tapSetting(tester, l10n.replayIntro);
    await toSetup(tester);
    // The organ answer is prefilled.
    await tapText(tester, 'Continuer');
    await tapText(tester, 'Continuer');
    expect(find.byKey(const ValueKey('time-Matin')), findsOneWidget);
    expect(find.byKey(const ValueKey('time-Midi')), findsNothing);
    await tapText(tester, 'Continuer');
    expect(await tester.runAsync(db.activeIntakes), hasLength(1));
    expect((await db.tracking()).organs, {Organ.liver});
  });

  testWidgets('Réglages > Modules turns a module off', (tester) async {
    await db.setOnboardingDone();
    await launch(tester, onboarding: false);
    await tester.tap(find.text('Réglages'));
    await tester.pumpAndSettle();
    await tapSetting(tester, 'Modules');
    await tester.tap(find.byKey(const ValueKey('module-boxes')));
    await tester.pumpAndSettle();
    expect((await db.setup()).has(AppModule.boxes), isFalse);
    expect(find.text(l10n.modulesOffNote), findsOneWidget);
  });

  testWidgets('Boîtes off cancels the renewal reminders', (tester) async {
    await db.setOnboardingDone();
    await launch(tester, onboarding: false);
    reminders.renewalSyncs.clear();
    await db.setModules({AppModule.tracking, AppModule.appointments});
    await tester.pumpAndSettle();
    expect(reminders.renewalSyncs, isNotEmpty);
    expect(reminders.renewalSyncs.last, isEmpty);
  });

  group('emergency sheet', () {
    test('the sentence names the chosen organ, never a guessed one', () {
      String sentence(Tracking? tracking) => androidFieldText(
        l10n,
        AndroidField.conditions,
        EmergencyInfo(
          transplantDate: DateTime(2026, 3, 12),
          centre: 'CHU Exemple',
        ),
        const [],
        null,
        tracking,
      );
      Tracking organs(Set<Organ> organs, {bool chosen = true}) => Tracking(
        organs: organs,
        keys: const [],
        customs: const [],
        organChosen: chosen,
      );
      expect(
        sentence(organs({Organ.kidney})),
        'Greffe de rein le 12/03/2026 (CHU Exemple).',
      );
      expect(
        sentence(organs({Organ.kidney, Organ.liver})),
        startsWith('Greffe de rein et foie le'),
      );
      for (final unknown in [
        null,
        organs({Organ.other}),
        organs({Organ.kidney}, chosen: false),
      ]) {
        expect(sentence(unknown), startsWith('Greffe le 12/03/2026'));
      }
    });

    testWidgets('filled from the « À compléter » card, then copied', (
      tester,
    ) async {
      String? copied;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            copied = (call.arguments as Map)['text'] as String;
          }
          return null;
        },
      );
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('neovie/settings'),
        (call) async {
          if (call.method == 'copySensitive') {
            copied = (call.arguments as Map)['text'] as String;
          }
          return null;
        },
      );
      await db.setOnboardingDone();
      await db.saveContact(
        const Contact(
          id: 1,
          role: ContactRole.pharmacy,
          name: 'Pharmacie',
          phone: '01',
        ),
      );
      await launch(tester, onboarding: false);
      await tester.tap(find.byKey(const ValueKey('todo-emergency')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('emergencyAllergies')),
        'Pénicilline',
      );
      await tester.scrollUntilVisible(
        find.byKey(const Key('emergencyContactPhone')),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.enterText(
        find.byKey(const Key('emergencyContactPhone')),
        '06 00 00 00 00',
      );
      await tapText(tester, 'Enregistrer');
      expect((await db.emergencyInfo()).allergies, 'Pénicilline');
      expect(find.byKey(const ValueKey('todo-emergency')), findsNothing);

      await tester.tap(find.text('Réglages'));
      await tester.pumpAndSettle();
      await tapSetting(tester, l10n.emergencyTitle);
      expect(find.text('Pénicilline'), findsWidgets);
      final copyAllergies = find.byKey(const ValueKey('copy-allergies'));
      await tester.ensureVisible(copyAllergies);
      await tester.pumpAndSettle();
      await tester.tap(copyAllergies);
      await tester.pumpAndSettle();
      expect(copied, 'Pénicilline');
      expect(find.byKey(const ValueKey('copied-allergies')), findsOneWidget);
      expect(find.byKey(const ValueKey('outdated-allergies')), findsNothing);

      await db.setEmergencyInfo(
        (await db.emergencyInfo()).copyWith(allergies: 'Aucune'),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('outdated-allergies')), findsOneWidget);
    });
  });

  // First launch, essentials, modules.
  group('I first launch', () {
    Future<void> addCellcept(WidgetTester tester) async {
      await tester.enterText(find.byKey(const Key('drugSearch')), 'cell');
      await tester.pumpAndSettle();
      await tester.tap(
        find.text('Cellcept (mycophénolate mofétil)', findRichText: true),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Comprimés de 500 mg'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Continuer'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Enregistrer'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('lastVisitDontKnow')));
      await tester.pumpAndSettle();
    }

    testWidgets('I1 a new intake time comes ticked with a proposed dose', (
      tester,
    ) async {
      await db.setOnboardingDone();
      await db.setTransplantStage(TransplantStage.recent);
      await launch(tester, onboarding: false);
      await tester.tap(find.byKey(const ValueKey('todo-treatment')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('firstDrugManual')));
      await tester.pumpAndSettle();
      await addCellcept(tester);
      expect(find.textContaining('Quand prenez-vous'), findsOneWidget);
      expect(find.text(l10n.noIntakeYet), findsOneWidget);
      await tapText(tester, l10n.addIntakeTime);
      await tapText(tester, 'OK');
      final tile = tester.widget<CheckboxListTile>(
        find.byType(CheckboxListTile),
      );
      expect(tile.value, isTrue);
      expect(find.text(l10n.momentMorning), findsOneWidget);
    });

    testWidgets(
      'I2 a drug at fixed times without any intake is still to complete',
      (tester) async {
        await db.setOnboardingDone();
        await db.setTransplantStage(TransplantStage.recent);
        await launch(tester, onboarding: false);
        await tester.tap(
          find.widgetWithText(NavigationDestination, 'Traitement'),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Nouveau médicament'));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('firstDrugManual')));
        await tester.pumpAndSettle();
        await addCellcept(tester);
        expect(find.textContaining('Quand prenez-vous'), findsOneWidget);
        await tapText(tester, l10n.later);
        expect(find.byKey(const ValueKey('noIntakeTag')), findsOneWidget);
        await tester.tap(find.text('Aujourd’hui'));
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('todo-treatment')), findsOneWidget);
        expect(
          find.byKey(const ValueKey('drugs-without-intake')),
          findsOneWidget,
        );
      },
    );

    testWidgets('I2 a new drug joins an existing intake with a proposed dose', (
      tester,
    ) async {
      await db.setOnboardingDone();
      await db.setTransplantStage(TransplantStage.recent);
      final intake = (await tester.runAsync(() async {
        final prograf = await db.addDrug(
          DrugsCompanion.insert(name: 'Prograf'),
        );
        return db.saveIntake(
          IntakesCompanion.insert(label: 'Matin', minutes: 8 * 60),
          [(drugId: prograf, dose: '8 mg', parts: null)],
          now: DateTime(2026, 12, 1),
        );
      }))!;
      await launch(tester, onboarding: false);
      await tester.tap(
        find.widgetWithText(NavigationDestination, 'Traitement'),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Nouveau médicament'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('firstDrugManual')));
      await tester.pumpAndSettle();
      await addCellcept(tester);
      await tapText(tester, 'Matin');
      await tester.tap(find.byKey(const Key('saveDrugIntakes')));
      await tester.pumpAndSettle();
      final lines = (await tester.runAsync(() => db.intake(intake)))!.lines;
      expect(lines, hasLength(2));
      expect(lines.last.line.dose, isNotEmpty);
      expect(lines.last.parts, isNotEmpty);
    });

    testWidgets('I3 back to the modules, answer kept', (tester) async {
      await launch(tester);
      await toSetup(tester);
      await chooseOrgan(tester);
      await tester.tap(find.byKey(const ValueKey('module-tracking')));
      await tester.pumpAndSettle();
      await tapText(tester, 'Continuer');
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<SwitchListTile>(
              find.byKey(const ValueKey('module-tracking')),
            )
            .value,
        isFalse,
      );
    });

    testWidgets('I4 first launch left before the end: asked again', (
      tester,
    ) async {
      await launch(tester);
      await toSetup(tester);
      await chooseOrgan(tester);
      final setup = await db.setup();
      expect(setup.onboardingDone, isFalse);
      expect((await db.tracking()).organs, {Organ.kidney});
    });
  });
}
