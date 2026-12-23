import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neovie/domain/parameters.dart';
import 'package:neovie/l10n/app_localizations.dart';
import 'package:neovie/ui/tracking_widgets.dart';

void main() {
  final totals = [
    for (var i = 0; i < 7; i++)
      (day: DateTime(2026, 12, 3 + i), total: i == 2 ? null : 1500.0 + i),
  ];

  Future<void> pump(WidgetTester tester, double width, bool compact) =>
      tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('fr'),
          home: Center(
            child: SizedBox(
              width: width,
              child: DailyBars(
                totals: totals,
                unit: const MeasureUnit('mL', 1, 0),
                height: compact ? 50 : 110,
                compact: compact,
              ),
            ),
          ),
        ),
      );

  testWidgets('the mini chart of a card draws no day labels', (tester) async {
    await pump(tester, 110, true);
    expect(find.byType(Text), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the full chart labels each day with its short name', (
    tester,
  ) async {
    await pump(tester, 360, false);
    for (final name in ['jeu', 'ven', 'sam', 'dim', 'lun', 'mar', 'mer']) {
      expect(find.text(name), findsOneWidget);
    }
  });

  testWidgets('a narrow full chart falls back to initials', (tester) async {
    await pump(tester, 150, false);
    expect(find.text('jeu'), findsNothing);
    expect(find.text('J'), findsOneWidget);
    expect(find.text('M'), findsNWidgets(2));
  });

  testWidgets('screen readers get every day and total', (tester) async {
    final handle = tester.ensureSemantics();
    await pump(tester, 110, true);
    expect(
      find.bySemanticsLabel(
        RegExp(
          '^7 derniers jours\u00a0: jeudi 1500\u00a0mL, vendredi 1501\u00a0mL, '
          'samedi Aucune valeur, ',
        ),
      ),
      findsOneWidget,
    );
    handle.dispose();
  });
}
