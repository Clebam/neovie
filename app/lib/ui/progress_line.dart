import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'wordmark.dart';

const _blue = Color(0xFF005EB8);
const _green = Color(0xFF126C49);
const _grey = Color(0xFFB9BEC7);
const _pale = Color(0xFFD5D8DE);

/// The three phases of the first launch, each with its own line.
enum LinePhase {
  /// The N of the logo → the flower, blue.
  presentation,

  /// The flower → the ticked gear, green.
  setup,

  /// The ticked gear → the Néovie logo, blue; the logo takes its colours at the end.
  handsOn,
}

/// Progress line at the bottom of a first-launch page: [index] of [count] points,
/// from the start symbol of [phase] to its end symbol. [large] for the
/// transition screens. Read as « Étape N sur M » by screen readers.
class ProgressLine extends StatelessWidget {
  const ProgressLine({
    super.key,
    required this.phase,
    required this.index,
    required this.count,
    this.large = false,
    this.label,
    this.lineScale,
  });

  final LinePhase phase;
  final int index;
  final int count;
  final bool large;
  final String? label;

  /// Line and points against the logo and flower; large lines keep them
  /// close to the small line's.
  final double? lineScale;

  bool get _last => index >= count - 1;

  @override
  Widget build(BuildContext context) {
    final height = large ? 96.0 : 48.0;
    final line = CustomPaint(
      size: Size.fromHeight(height),
      // Transition screens (large): the phase is over, no « you are here ».
      painter: _LinePainter(
        phase,
        index,
        count,
        _last,
        complete: large && _last,
        lineScale: lineScale ?? (large ? 0.6 : 1),
      ),
    );
    final Widget child = phase == LinePhase.handsOn
        ? Row(
            children: [
              Expanded(child: line),
              ColorFiltered(
                colorFilter: _last
                    ? const ColorFilter.mode(Colors.transparent, BlendMode.dst)
                    : const ColorFilter.mode(_pale, BlendMode.srcIn),
                child: Wordmark(height: height * 0.5),
              ),
            ],
          )
        : line;
    return Semantics(
      label: label,
      excludeSemantics: true,
      child: SizedBox(height: height, child: child),
    );
  }
}

class _LinePainter extends CustomPainter {
  _LinePainter(
    this.phase,
    this.index,
    this.count,
    this.last, {
    this.complete = false,
    this.lineScale = 1,
  });
  final LinePhase phase;
  final int index;
  final int count;
  final bool last;

  /// Every point reached, none marked as the current one.
  final bool complete;
  final double lineScale;

  Color get _color => phase == LinePhase.setup ? _green : _blue;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.height / 48;
    final y = size.height / 2;
    final start = 26 * s;
    final hasEnd = phase != LinePhase.handsOn;
    final endX = hasEnd ? size.width - 22 * s : size.width;
    final x0 = start + 26 * s;
    final xLast = hasEnd ? endX - 22 * s : endX - 6 * s;
    final step = count > 1 ? (xLast - x0) / (count - 1) : 0.0;
    final dots = [for (var k = 0; k < count; k++) x0 + k * step];
    final current = dots[min(index, count - 1)];

    final ls = s * lineScale;
    final done = Paint()
      ..color = _color
      ..strokeWidth = 3 * ls
      ..strokeCap = StrokeCap.round;
    final rest = Paint()
      ..color = _pale
      ..strokeWidth = 3 * ls
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(start + 14 * s, y), Offset(current, y), done);
    if (!last) {
      canvas.drawLine(Offset(current, y), Offset(endX - 12 * s, y), rest);
    } else {
      canvas.drawLine(Offset(current, y), Offset(endX - 12 * s, y), done);
    }
    for (var k = 0; k < count; k++) {
      final reached = k <= index;
      canvas.drawCircle(
        Offset(dots[k], y),
        (k == index && !complete ? 6 : 4) * ls,
        Paint()..color = reached ? _color : _grey,
      );
      if (k == index && !complete) {
        canvas.drawCircle(
          Offset(dots[k], y),
          2.5 * ls,
          Paint()..color = Colors.white,
        );
      }
    }

    switch (phase) {
      case LinePhase.presentation:
        _pulse(canvas, Offset(start, y), s, stroke: 3 * ls);
        _flower(canvas, Offset(endX, y), 1.5 * s, last ? _green : _grey);
      case LinePhase.setup:
        _flower(canvas, Offset(start, y), 1.5 * s, _green);
        _gear(canvas, Offset(endX, y), s, last);
      case LinePhase.handsOn:
        _gear(canvas, Offset(start, y), s, true);
    }
  }

  /// The N of the logo: its pulse line and the sprout.
  void _pulse(
    Canvas canvas,
    Offset c,
    double s, {
    bool onLine = true,
    double? stroke,
  }) {
    const pts = [
      Offset(12, 60),
      Offset(30, 60),
      Offset(37, 28),
      Offset(51, 72),
      Offset(58, 44),
      Offset(88, 44),
    ];
    final k = 0.42 * s;
    // On the line, the final bar of the N (y = 44) sits on it; alone, centred.
    final dy = onLine ? 44 : 50;
    Offset at(Offset p) => c + Offset((p.dx - 50) * k, (p.dy - dy) * k);
    final path = Path()..moveTo(at(pts.first).dx, at(pts.first).dy);
    for (final p in pts.skip(1)) {
      path.lineTo(at(p).dx, at(p).dy);
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = _blue
        ..style = PaintingStyle.stroke
        // On the line, as thick as the line it leads into.
        ..strokeWidth = stroke ?? (onLine ? 3 * s : 6 * k)
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    final stem = Path()
      ..moveTo(at(const Offset(62, 44)).dx, at(const Offset(62, 44)).dy)
      ..quadraticBezierTo(
        at(const Offset(72, 44)).dx,
        at(const Offset(72, 44)).dy,
        at(const Offset(72, 31)).dx,
        at(const Offset(72, 31)).dy,
      );
    canvas.drawPath(
      stem,
      Paint()
        ..color = _blue
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.5 * k
        ..strokeCap = StrokeCap.round,
    );
    for (final (angle, scale) in [(-38.0, 0.82), (-150.0, 0.6)]) {
      canvas.save();
      final o = at(const Offset(72, 28));
      canvas.translate(o.dx, o.dy);
      canvas.rotate(angle * pi / 180);
      canvas.scale(scale * k);
      canvas.drawPath(
        Path()
          ..moveTo(0, 0)
          ..cubicTo(8, -9, 18, -9, 26, 0)
          ..cubicTo(18, 9, 8, 9, 0, 0),
        Paint()..color = _green,
      );
      canvas.restore();
    }
  }

  /// Five petals around a white heart, as on the i of the logo.
  void _flower(Canvas canvas, Offset c, double s, Color color) {
    for (var i = 0; i < 5; i++) {
      final a = (-90 + 72 * i) * pi / 180;
      canvas.save();
      canvas.translate(c.dx + cos(a) * 3.6 * s, c.dy + sin(a) * 3.6 * s);
      canvas.rotate(a + pi / 2);
      canvas.drawOval(
        Rect.fromCenter(center: Offset.zero, width: 5.2 * s, height: 7.6 * s),
        Paint()..color = color,
      );
      canvas.restore();
    }
    canvas.drawCircle(c, 1.9 * s, Paint()..color = Colors.white);
  }

  /// A gear, ticked when the setup is done.
  void _gear(Canvas canvas, Offset c, double s, bool done) {
    final color = done ? _green : _grey;
    // A cog: round body, 8 square teeth with rounded corners.
    final paint = Paint()..color = color;
    canvas.drawCircle(c, 8.6 * s, paint);
    for (var k = 0; k < 8; k++) {
      canvas.save();
      canvas.translate(c.dx, c.dy);
      canvas.rotate(k * pi / 4);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(0, -9.6 * s),
            width: 4 * s,
            height: 4 * s,
          ),
          Radius.circular(s),
        ),
        paint,
      );
      canvas.restore();
    }
    canvas.drawCircle(c, 5.6 * s, Paint()..color = Colors.white);
    if (done) {
      canvas.drawPath(
        Path()
          ..moveTo(c.dx - 3 * s, c.dy)
          ..lineTo(c.dx - 0.8 * s, c.dy + 2.4 * s)
          ..lineTo(c.dx + 3.4 * s, c.dy - 2.4 * s),
        Paint()
          ..color = _green
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8 * s
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(_LinePainter old) =>
      old.phase != phase ||
      old.index != index ||
      old.count != count ||
      old.last != last ||
      old.complete != complete ||
      old.lineScale != lineScale;
}

/// The sprout of the logo alone, for the final screen.
class Sprout extends StatelessWidget {
  const Sprout({super.key, this.size = 64});
  final double size;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: _SproutPainter());
}

class _SproutPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final k = size.width / 40;
    canvas.save();
    canvas.scale(k);
    canvas.drawPath(
      Path()
        ..moveTo(20, 38)
        ..quadraticBezierTo(20, 26, 20, 18),
      Paint()
        ..color = _green
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round,
    );
    for (final (angle, scale) in [(-38.0, 0.82), (-150.0, 0.6)]) {
      canvas.save();
      canvas.translate(20, 18);
      canvas.rotate(angle * pi / 180);
      canvas.scale(scale);
      canvas.drawPath(
        Path()
          ..moveTo(0, 0)
          ..cubicTo(8, -9, 18, -9, 26, 0)
          ..cubicTo(18, 9, 8, 9, 0, 0),
        Paint()..color = _green,
      );
      canvas.restore();
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_SproutPainter old) => false;
}

/// The small flower of the logo, for the final screen.
class SmallFlower extends StatelessWidget {
  const SmallFlower({super.key, this.size = 24, this.color = _green});
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: _FlowerPainter(color));
}

class _FlowerPainter extends CustomPainter {
  _FlowerPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) => _LinePainter(
    LinePhase.setup,
    0,
    1,
    false,
  )._flower(canvas, size.center(Offset.zero), size.width / 12, color);

  @override
  bool shouldRepaint(_FlowerPainter old) => old.color != color;
}

/// The N of the logo alone, for the first presentation page.
class ProgressLineMark extends StatelessWidget {
  const ProgressLineMark({super.key, this.size = 120});
  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(size: Size.square(size), painter: _MarkPainter()),
  );
}

class _MarkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) => _LinePainter(
    LinePhase.presentation,
    0,
    1,
    false,
  )._pulse(canvas, size.center(Offset.zero), size.width / 40, onLine: false);

  @override
  bool shouldRepaint(_MarkPainter old) => false;
}
