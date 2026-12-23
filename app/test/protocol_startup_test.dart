import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neovie/app.dart';
import 'package:neovie/data/database.dart';
import 'package:neovie/data/providers.dart';
import 'package:neovie/l10n/app_localizations.dart';
import 'package:neovie/ui/drugs_screen.dart';
import 'package:neovie/ui/settings_screen.dart';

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

  Future<GoRouter> open(WidgetTester tester) async {
    final router = createRouter();
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          clockProvider.overrideWithValue(() => DateTime(2026, 12, 7, 7)),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('fr'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return router;
  }

  testWidgets('H1 valid routes open their screen', (tester) async {
    final router = await open(tester);
    router.go('/drugs');
    await tester.pumpAndSettle();
    expect(find.byType(DrugsScreen), findsOneWidget);
    router.go('/settings/team');
    await tester.pumpAndSettle();
    expect(find.byType(SettingsCategoryScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('H1 an unknown path opens the day without crashing', (
    tester,
  ) async {
    final router = await open(tester);
    router.go('/nowhere');
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(router.routeInformationProvider.value.uri.path, '/day');
  });

  testWidgets('H1 a new appointment opened with a foreign extra', (
    tester,
  ) async {
    final router = await open(tester);
    router.go('/tracking/appointments/new', extra: 'restored state');
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  for (final (path, parent) in [
    ('/drugs/abc', '/drugs'),
    ('/settings/xyz', '/settings'),
    ('/intakes/1x', '/intakes'),
    ('/tracking/appointments/x', '/tracking/appointments'),
    ('/tracking/daily/xyz', '/tracking'),
  ]) {
    testWidgets('H1 $path goes back to $parent, no exception', (tester) async {
      final router = await open(tester);
      router.go(path);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(router.routeInformationProvider.value.uri.path, parent);
    });
  }
}
