import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neovie/app.dart';
import 'package:neovie/data/database.dart';
import 'package:neovie/data/providers.dart';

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

  Future<void> launch(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          clockProvider.overrideWithValue(() => DateTime(2026, 12, 7, 10)),
        ],
        child: const NeovieApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// Android system back; true when the app handled it (did not quit).
  Future<bool> systemBack(WidgetTester tester) async {
    final handled = await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    return handled;
  }

  Future<void> openRow(WidgetTester tester, String row) async {
    await tester.scrollUntilVisible(
      find.text(row),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await Scrollable.ensureVisible(
      tester.element(find.text(row)),
      alignment: 0.5,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text(row));
    await tester.pumpAndSettle();
  }

  testWidgets('back from a settings sub-page returns to the previous page', (
    tester,
  ) async {
    await launch(tester);
    await tester.tap(find.text('Réglages'));
    await tester.pumpAndSettle();
    await openRow(tester, 'Équipe médicale et contacts');
    await tester.tap(find.text('Renseigner le contact principal'));
    await tester.pumpAndSettle();
    expect(find.text('Nom du service'), findsOneWidget);

    expect(await systemBack(tester), isTrue);
    expect(find.text('Nom du service'), findsNothing);
    expect(find.text('Renseigner le contact principal'), findsOneWidget);

    expect(await systemBack(tester), isTrue);
    expect(find.text('Équipe médicale et contacts'), findsOneWidget);
  });

  testWidgets('back on a main tab goes to « Aujourd’hui », then quits', (
    tester,
  ) async {
    await launch(tester);
    await tester.tap(find.widgetWithText(NavigationDestination, 'Traitement'));
    await tester.pumpAndSettle();
    expect(await systemBack(tester), isTrue);
    expect(find.byKey(const Key('dayRelative')), findsOneWidget);
    expect(await systemBack(tester), isFalse);
  });

  testWidgets('back on another day comes back to today first', (tester) async {
    await launch(tester);
    await tester.tap(find.byTooltip('Jour précédent'));
    await tester.pumpAndSettle();
    expect(find.text('Hier'), findsOneWidget);
    expect(await systemBack(tester), isTrue);
    expect(find.text('Hier'), findsNothing);
    expect(await systemBack(tester), isFalse);
  });
}
