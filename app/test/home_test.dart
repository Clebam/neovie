import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neovie/app.dart';
import 'package:neovie/data/database.dart';
import 'package:neovie/data/providers.dart';
import 'package:neovie/ui/wordmark.dart';

void main() {
  testWidgets('first launch shows slogan, empty state and disclaimer', (
    tester,
  ) async {
    final db = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    addTearDown(db.close);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: const NeovieApp(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(Wordmark), findsOneWidget);
    expect(
      find.text('Tant de jours à vivre, chaque jour à suivre'),
      findsOneWidget,
    );
    expect(
      find.textContaining('Aucune prise de médicaments prévue pour l’instant'),
      findsOneWidget,
    );
    expect(
      find.text(
        "Cette application ne remplace pas l’avis de votre équipe médicale référente.",
      ),
      findsOneWidget,
    );
    expect(find.byKey(const Key('dayRelative')), findsOneWidget);
  });
}
