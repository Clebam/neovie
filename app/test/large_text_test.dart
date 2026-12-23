import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neovie/ui/large_text.dart';
import 'package:neovie/ui/settings_pages.dart';
import 'package:neovie/ui/whole_word_text.dart';

import 'a11y_test.dart' show wordsCut;

Future<void> pumpAt(
  WidgetTester tester,
  Widget child, {
  double scale = 2,
  double width = 160,
}) => tester.pumpWidget(
  MaterialApp(
    home: MediaQuery(
      data: MediaQueryData(textScaler: TextScaler.linear(scale)),
      child: Material(
        child: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(width: width, child: child),
        ),
      ),
    ),
  ),
);

void main() {
  group('AppTextScaler', () {
    const scaler = AppTextScaler(TextScaler.linear(2), 1);

    test('doubles body text and grows titles less', () {
      expect(scaler.scale(14), 28);
      expect(scaler.scale(16), 32);
      expect(scaler.scale(24), 40);
    });

    test('a larger style is never shown smaller', () {
      for (var size = 8.0; size < 60; size++) {
        expect(scaler.scale(size + 1), greaterThan(scaler.scale(size)));
      }
    });
  });

  testWidgets('a long word shrinks instead of being cut', (tester) async {
    await pumpAt(
      tester,
      WholeWordText('Mycophénolate', style: const TextStyle(fontSize: 24)),
      width: 240,
    );
    final text = tester.renderObject<RenderParagraph>(find.byType(RichText));
    expect(wordsCut(text), isEmpty);
    expect(text.textScaler.scale(24), inInclusiveRange(16, 47));
  });

  testWidgets('a text that fits keeps its size', (tester) async {
    await pumpAt(tester, WholeWordText('Un mot'), width: 400);
    final text = tester.renderObject<RenderParagraph>(find.byType(RichText));
    expect(text.textScaler.scale(14), 28);
  });

  testWidgets('the end of a row goes below its title at large size', (
    tester,
  ) async {
    const row = EndTile(title: Text('Titre'), end: Text('Valeur'));
    await pumpAt(tester, row, scale: 1, width: 400);
    expect(
      tester.getTopLeft(find.text('Valeur')).dx,
      greaterThan(tester.getTopRight(find.text('Titre')).dx - 1),
    );
    await pumpAt(tester, row, width: 400);
    expect(
      tester.getTopLeft(find.text('Valeur')).dy,
      greaterThanOrEqualTo(tester.getBottomLeft(find.text('Titre')).dy),
    );
  });
}
