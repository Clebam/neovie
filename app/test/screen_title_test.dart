import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neovie/ui/screen_title.dart';

import 'a11y_test.dart' show wordsCut;

const _title = 'Modifier le rendez-vous';

/// App bar with two actions, like the appointment screen; the test font draws every glyph as a square.
Future<RenderParagraph> _pump(
  WidgetTester tester, {
  required double width,
  double scale = 1,
}) async {
  tester.view.physicalSize = Size(width, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(scale)),
        child: child!,
      ),
      home: Scaffold(
        appBar: AppBar(
          title: const ScreenTitle(_title),
          actions: [
            IconButton(icon: const Icon(Icons.copy), onPressed: () {}),
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: () {},
            ),
          ],
        ),
      ),
    ),
  );
  return tester.renderObject<RenderParagraph>(find.text(_title));
}

int _lines(RenderParagraph p) => p
    .getBoxesForSelection(
      const TextSelection(baseOffset: 0, extentOffset: _title.length),
    )
    .map((b) => b.top)
    .toSet()
    .length;

void main() {
  testWidgets('a title that fits stays on one line', (tester) async {
    final p = await _pump(tester, width: 700);
    expect(p.didExceedMaxLines, isFalse);
    expect(_lines(p), 1);
  });

  testWidgets('a long title in large text wraps instead of being cut', (
    tester,
  ) async {
    final p = await _pump(tester, width: 700, scale: 2);
    expect(p.didExceedMaxLines, isFalse);
    expect(_lines(p), 2);
  });

  testWidgets('a title too long for two lines shrinks, no word cut', (
    tester,
  ) async {
    final p = await _pump(tester, width: 300);
    expect(p.didExceedMaxLines, isFalse);
    expect(_lines(p), 2);
    expect(wordsCut(p), isEmpty);
    expect(find.byType(FittedBox), findsOneWidget);
  });
}
