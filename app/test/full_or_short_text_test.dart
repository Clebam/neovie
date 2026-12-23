import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neovie/ui/contacts_ui.dart';

Widget _host(double width, double scale) => MaterialApp(
  home: MediaQuery(
    data: MediaQueryData(textScaler: TextScaler.linear(scale)),
    child: Scaffold(
      body: SizedBox(
        width: width,
        child: const FullOrShortText(
          full: 'Équipe médicale référente',
          short: 'Équipe médicale',
        ),
      ),
    ),
  ),
);

void main() {
  testWidgets('shows the full text when it fits', (tester) async {
    await tester.pumpWidget(_host(400, 1));
    expect(find.text('Équipe médicale référente'), findsOneWidget);
  });

  testWidgets('falls back to the short text when the full one does not fit', (
    tester,
  ) async {
    await tester.pumpWidget(_host(300, 2));
    expect(find.text('Équipe médicale'), findsOneWidget);
    expect(find.text('Équipe médicale référente'), findsNothing);
  });
}
