import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neovie/data/database.dart';
import 'package:neovie/data/providers.dart';
import 'package:neovie/data/suggestions.dart';
import 'package:neovie/l10n/app_localizations.dart';
import 'package:neovie/ui/about_screen.dart';

/// « À propos », layout A.
void main() {
  late AppDatabase db;
  setUp(
    () => db = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    ),
  );
  tearDown(() => db.close());

  testWidgets('cards, BDPM mention with its date, legal pages, licences '
      'and version at the bottom', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          drugCatalogProvider.overrideWithValue(
            DrugCatalog(const [], updated: '09/12/2026'),
          ),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: Locale('fr'),
          home: AboutScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Néovie en bref'), findsOneWidget);
    expect(find.text('Ne donne jamais de conseil de dose.'), findsOneWidget);
    expect(
      find.textContaining(
        'mise à jour du 09/12/2026. Cette mention ne vaut '
        'pas caution de l’ANSM, de la HAS ou de l’UNCAM.',
      ),
      findsOneWidget,
    );
    await tester.scrollUntilVisible(find.byKey(const Key('aboutVersion')), 200);
    expect(
      tester.getTopLeft(find.byKey(const Key('aboutLicences'))).dy,
      lessThan(tester.getTopLeft(find.byKey(const Key('aboutVersion'))).dy),
    );
    expect(find.textContaining('Version 1.0.0 (build dev)'), findsOneWidget);
    await tester.tap(find.byKey(const Key('aboutPrivacy')));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Néovie ne collecte aucune donnée'),
      findsOneWidget,
    );
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('aboutLegal')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Éditeur\u00a0: Clebam'), findsOneWidget);
    expect(find.textContaining('provisoire'), findsNothing);
  });
}
