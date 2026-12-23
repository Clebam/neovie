import 'dart:math';

import 'package:material_ui/material_ui.dart';

/// App bar title, never cut: one line when it fits, else two lines, shrunk if needed.
class ScreenTitle extends StatelessWidget {
  const ScreenTitle(this.text, {super.key, this.subtitle});

  final String text;

  /// Small line below: which question, which drug.
  final String? subtitle;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final painter = TextPainter(
        text: TextSpan(text: text, style: DefaultTextStyle.of(context).style),
        textScaler: MediaQuery.textScalerOf(context),
        textDirection: Directionality.of(context),
        maxLines: 2,
      )..layout();
      final oneLine = painter.width <= constraints.maxWidth;
      // Narrowest place, from the one there is, where two lines are enough.
      var width = max(constraints.maxWidth, painter.minIntrinsicWidth);
      while (!oneLine && (painter..layout(maxWidth: width)).didExceedMaxLines) {
        width *= 1.1;
      }
      painter.dispose();
      final title = oneLine
          ? Text(text, maxLines: 1)
          : SizedBox(
              width: width,
              child: Text(text, maxLines: 2, softWrap: true),
            );
      return ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: kToolbarHeight),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: subtitle == null
              ? title
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    title,
                    Text(
                      subtitle!,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
        ),
      );
    },
  );
}
