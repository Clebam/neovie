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
import 'package:neovie/domain/home_time.dart';
import 'package:neovie/l10n/app_localizations_fr.dart';
import 'package:neovie/reminders/providers.dart';
import 'package:neovie/reminders/service.dart';
import 'package:neovie/ui/zone_question.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;

/// Someone living in Montréal arrives in Paris (22/12/2026, 10:00 there).
void main() {
  setUpAll(() async {
    tzdata.initializeTimeZones();
    await initializeDateFormatting('fr');
  });

  final l10n = AppLocalizationsFr();
  final now = DateTime(2026, 12, 22, 10);
  final skip = now.timeZoneOffset != const Duration(hours: 1);
  final montreal = HomeTime.of('America/Toronto', 'Montréal');
  final banner = find.byKey(const ValueKey('zone-banner'));
  late AppDatabase db;
  late NoopReminders reminders;

  setUp(() {
    reminders = NoopReminders()..zone = (id: 'Europe/Paris', city: 'Paris');
    db = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
  });
  tearDown(() => db.close());

  Future<void> addIntakes() async {
    final drug = await db.addDrug(DrugsCompanion.insert(name: 'Exemplium'));
    for (final (label, minutes) in [('Matin', 480), ('Soir', 1200)]) {
      await db.saveIntake(
        IntakesCompanion.insert(label: label, minutes: minutes),
        [(drugId: drug, dose: '1 comprimé', parts: null)],
        now: DateTime(2026, 12, 20, 9),
      );
    }
  }

  Future<void> open(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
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

  testWidgets('the first zone seen becomes the home, without a question', (
    tester,
  ) async {
    await addIntakes();
    await open(tester);
    expect((await db.homeTime()).zone, 'Europe/Paris');
    expect(banner, findsNothing);
    expect(find.byType(ZoneSheet), findsNothing);
    final notice = reminders.zoneNotices.last!;
    expect(notice.zone, 'Europe/Paris');
    expect(notice.title, 'Vous avez changé de fuseau horaire');
    expect(
      notice.text,
      'Vos rappels restent à l’heure de Paris. Touchez pour choisir.',
    );
  }, skip: skip);

  testWidgets('without an intake the home follows the phone', (tester) async {
    await db.setHomeTime(montreal);
    await open(tester);
    expect((await db.homeTime()).zone, 'Europe/Paris');
    expect(reminders.zoneNotices.last, isNull);
  }, skip: skip);

  group('away from home', () {
    setUp(() async {
      await addIntakes();
      await db.setHomeTime(montreal);
    });

    testWidgets('the home time stays until the answer', (tester) async {
      await open(tester);
      expect(banner, findsOneWidget);
      expect(find.text('Rappels à l’heure de Montréal.'), findsOneWidget);
      expect(find.text('14:00'), findsWidgets);
      expect(
        find.textContaining('08:00\u00a0à Montréal', findRichText: true),
        findsWidgets,
      );
      expect((await db.homeTime()).zone, 'America/Toronto');
    }, skip: skip);

    testWidgets('« Garder » keeps it and is not asked again', (tester) async {
      await open(tester);
      await tester.tap(find.text(l10n.zoneChange));
      await tester.pumpAndSettle();
      expect(find.text('Garder l’heure de Montréal'), findsOneWidget);
      expect(find.text('02:00 et 14:00 ici'), findsOneWidget);
      expect(find.textContaining('08:00 et 20:00 ici'), findsOneWidget);
      expect(
        find.textContaining(
          'La prise de médicaments de 08:00 est déjà passée.',
        ),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const Key('zoneKeep')));
      await tester.pumpAndSettle();
      expect((await db.homeTime()).zone, 'America/Toronto');
      expect(reminders.zoneAnswers, 1);
      expect(banner, findsOneWidget);
    }, skip: skip);

    testWidgets('« heure locale » moves every time', (tester) async {
      await open(tester);
      await tester.tap(find.text(l10n.zoneChange));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('zoneLocal')));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();
      final home = await db.homeTime();
      expect(home.zone, 'Europe/Paris');
      expect(home.switches, hasLength(2));
      expect(banner, findsNothing);
      expect(find.text('08:00'), findsWidgets);
      expect(reminders.zoneNotices.last!.zone, 'Europe/Paris');
    }, skip: skip);

    testWidgets('its notification opens the question', (tester) async {
      reminders.zoneTapped = true;
      await open(tester);
      expect(find.byType(ZoneSheet), findsOneWidget);
    }, skip: skip);

    testWidgets('can be answered with the largest text', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      reminders.zoneTapped = true;
      await open(tester);
      final local = find.byKey(const Key('zoneLocal'));
      await tester.ensureVisible(local);
      await tester.tap(local);
      await tester.pumpAndSettle();
      expect((await db.homeTime()).zone, 'Europe/Paris');
    }, skip: skip);

    testWidgets('closed without an answer, nothing changes', (tester) async {
      reminders.zoneTapped = true;
      await open(tester);
      await tester.tapAt(const Offset(20, 40));
      await tester.pumpAndSettle();
      expect(find.byType(ZoneSheet), findsNothing);
      expect((await db.homeTime()).zone, 'America/Toronto');
      expect(reminders.zoneAnswers, 0);
    }, skip: skip);
  });
}
