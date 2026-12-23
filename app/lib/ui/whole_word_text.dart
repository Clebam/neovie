import 'dart:math';

import 'package:material_ui/material_ui.dart';

/// Text that only wraps between words: shrinks when its longest word is wider than the place.
/// In a dialog, wrap it in `SizedBox(width: double.maxFinite)`.
class WholeWordText extends StatelessWidget {
  WholeWordText(String text, {super.key, this.style})
    : span = TextSpan(text: text);
  const WholeWordText.rich(this.span, {super.key, this.style});

  final InlineSpan span;
  final TextStyle? style;

  static const _smallest = 16.0;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final base = DefaultTextStyle.of(context).style.merge(style);
      final scaler = MediaQuery.textScalerOf(context);
      final painter = TextPainter(
        text: TextSpan(style: base, children: [span]),
        textScaler: scaler,
        textDirection: Directionality.of(context),
      )..layout();
      final longest = painter.minIntrinsicWidth;
      painter.dispose();
      final size = base.fontSize ?? _smallest;
      final shown = scaler.scale(size);
      final target = shown * constraints.maxWidth / longest * 0.98;
      return Text.rich(
        span,
        style: style,
        textScaler: longest <= constraints.maxWidth
            ? null
            : TextScaler.linear(max(target, min(_smallest, shown)) / size),
      );
    },
  );
}
