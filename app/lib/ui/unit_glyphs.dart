import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/breakdown.dart';
import '../domain/renewal.dart';

/// Shape drawn for one unit taken out of a box.
enum UnitShape {
  capsule,
  softCapsule,
  tablet,
  sachet,
  liquid,
  injection,
  other,
}

UnitShape unitShape(String? form) => switch (form) {
  'gélule' => UnitShape.capsule,
  'capsule' => UnitShape.softCapsule,
  'comprimé' => UnitShape.tablet,
  'sachet' => UnitShape.sachet,
  'solution buvable' => UnitShape.liquid,
  'injection' => UnitShape.injection,
  _ => UnitShape.other,
};

/// Icon of a drug in lists and cards: a syringe for an injection, a vial for a
/// liquid, a pill otherwise.
IconData drugIcon(String? form) => switch (unitShape(form)) {
  UnitShape.injection => Symbols.vaccines_rounded,
  UnitShape.liquid => Symbols.medication_liquid_rounded,
  _ => Symbols.pill_rounded,
};

/// Above this count the glyphs say less than the text: none drawn.
const _maxGlyphs = 12;

/// Width of each drawing, on a 19 px high grid.
double _width(UnitShape shape, double part) => switch (shape) {
  UnitShape.softCapsule => 11,
  UnitShape.injection => 19,
  UnitShape.tablet when part == 0.25 || part == 0.5 => 10,
  _ => 17,
};

/// One filled shape per unit to take, the tablet piece (¼, ½, ¾) drawn last.
/// Grey only, so it never clashes with the real colours of the drugs;
/// [shade] goes from 0 (lightest) to 1 (darkest).
class UnitGlyphs extends StatelessWidget {
  const UnitGlyphs({
    super.key,
    required this.shape,
    required this.units,
    required this.shade,
    this.scored = true,
  });

  final UnitShape shape;
  final double units;
  final double shade;

  /// Tablet with its score line.
  final bool scored;

  /// Whole units, plus a quarter, half or three quarters of a tablet.
  static bool drawable(double units) =>
      units > 0 &&
      units.ceil() <= _maxGlyphs &&
      (units * 4).round() == units * 4;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = Color.lerp(
      scheme.onSurface.withValues(alpha: 0.28),
      scheme.onSurface.withValues(alpha: 0.82),
      shade,
    )!;
    // A liquid is measured in ml: one drawing, whatever the dose.
    final count = shape == UnitShape.liquid ? 1.0 : units;
    final whole = count.floor();
    final part = count - whole;
    final widths = [
      for (var i = 0; i < whole; i++) _width(shape, 0),
      if (part > 0) _width(shape, part),
    ];
    return ExcludeSemantics(
      child: CustomPaint(
        size: Size(widths.fold(0, (a, b) => a + b), 19),
        painter: _GlyphPainter(
          shape: shape,
          whole: whole,
          part: part,
          color: color,
          cut: scheme.surfaceContainerLowest,
          scored: scored,
        ),
      ),
    );
  }
}

class _GlyphPainter extends CustomPainter {
  _GlyphPainter({
    required this.shape,
    required this.whole,
    required this.part,
    required this.color,
    required this.cut,
    required this.scored,
  });

  final UnitShape shape;
  final int whole;
  final double part;
  final Color color;

  /// Colour of the lines cut into a shape (score, seams, powder).
  final Color cut;
  final bool scored;

  @override
  void paint(Canvas canvas, Size size) {
    var x = 0.0;
    for (var i = 0; i < whole; i++) {
      _unit(canvas, x, 1);
      x += _width(shape, 0);
    }
    if (part > 0) _unit(canvas, x, part);
  }

  void _unit(Canvas canvas, double x, double amount) {
    canvas.save();
    canvas.translate(x, 0);
    final fill = Paint()..color = color;
    final light = Paint()..color = color.withValues(alpha: color.a * 0.45);
    final line = Paint()
      ..color = cut
      ..strokeWidth = 1.4;
    switch (shape) {
      case UnitShape.capsule:
        // Pill on a slant, two tones.
        canvas.save();
        canvas.translate(8.5, 9.5);
        canvas.rotate(-0.7854);
        canvas.scale(1.2);
        canvas.translate(-8.5, -9.5);
        canvas.drawPath(
          Path()
            ..moveTo(4.5, 9.5)
            ..lineTo(4.5, 6)
            ..arcToPoint(
              const Offset(12.5, 6),
              radius: const Radius.circular(4),
            )
            ..lineTo(12.5, 9.5)
            ..close(),
          fill,
        );
        canvas.drawPath(
          Path()
            ..moveTo(4.5, 9.5)
            ..lineTo(12.5, 9.5)
            ..lineTo(12.5, 13)
            ..arcToPoint(
              const Offset(4.5, 13),
              radius: const Radius.circular(4),
            )
            ..close(),
          light,
        );
        canvas.restore();
      case UnitShape.softCapsule:
        canvas.drawRRect(
          RRect.fromLTRBR(1, 1, 9, 18, const Radius.circular(4)),
          fill,
        );
      case UnitShape.tablet:
        _tablet(canvas, amount, fill, line);
      case UnitShape.sachet:
        final zig = Path()..moveTo(2, 2.5);
        for (var k = 0; k < 4; k++) {
          zig
            ..lineTo(3.5 + 3 * k, 1.2)
            ..lineTo(5.0 + 3 * k, 2.5);
        }
        zig
          ..lineTo(14, 17.5)
          ..lineTo(2, 17.5)
          ..close();
        canvas.drawPath(zig, fill);
        final dot = Paint()..color = cut;
        canvas.drawCircle(const Offset(6, 12.5), 1, dot);
        canvas.drawCircle(const Offset(9.5, 10), 1, dot);
        canvas.drawCircle(const Offset(10.5, 14), 1, dot);
        canvas.drawCircle(const Offset(5.5, 8.5), 0.8, dot);
      case UnitShape.liquid:
        canvas.drawRRect(
          RRect.fromLTRBR(2, 2, 14, 17, const Radius.circular(2.5)),
          Paint()
            ..color = color
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5,
        );
        canvas.drawPath(
          Path()
            ..moveTo(2.8, 9)
            ..quadraticBezierTo(5.4, 7.5, 8, 9)
            ..quadraticBezierTo(10.6, 10.5, 13.2, 9)
            ..lineTo(13.2, 14.5)
            ..arcToPoint(
              const Offset(11.2, 16.5),
              radius: const Radius.circular(2),
            )
            ..lineTo(4.8, 16.5)
            ..arcToPoint(
              const Offset(2.8, 14.5),
              radius: const Radius.circular(2),
            )
            ..close(),
          fill,
        );
      case UnitShape.injection:
        // Syringe on a slant.
        canvas.save();
        canvas.translate(9, 9.5);
        canvas.rotate(0.7854);
        canvas.translate(-9, -9.5);
        canvas.drawRRect(
          RRect.fromLTRBR(6, 3, 12, 13, const Radius.circular(1)),
          fill,
        );
        canvas.drawRect(const Rect.fromLTWH(8.4, 13, 1.2, 5), fill);
        canvas.drawRect(const Rect.fromLTWH(5, 1, 8, 1.5), fill);
        canvas.restore();
      case UnitShape.other:
        canvas.drawRRect(
          RRect.fromLTRBR(2, 4, 14, 16, const Radius.circular(2)),
          fill,
        );
    }
    canvas.restore();
  }

  /// Whole tablet with its score, or the piece to take (¼, ½, ¾).
  void _tablet(Canvas canvas, double amount, Paint fill, Paint line) {
    const c = Offset(8, 9.5);
    final circle = Rect.fromCircle(center: c, radius: 6.5);
    const quarter = 1.5708;
    if (amount >= 1) {
      canvas.drawCircle(c, 6.5, fill);
      if (scored) {
        canvas.drawLine(const Offset(2, 9.5), const Offset(14, 9.5), line);
      }
    } else if (amount == 0.5) {
      canvas.drawArc(circle, quarter, 2 * quarter, true, fill);
    } else if (amount == 0.25) {
      canvas.drawArc(circle, 2 * quarter, quarter, true, fill);
    } else {
      // Three quarters: all but the top right one, score kept.
      canvas.drawArc(circle, 0, 3 * quarter, true, fill);
      if (scored) canvas.drawLine(c, const Offset(14.5, 9.5), line);
    }
  }

  @override
  bool shouldRepaint(_GlyphPainter old) =>
      old.shape != shape ||
      old.whole != whole ||
      old.part != part ||
      old.color != color ||
      old.cut != cut ||
      old.scored != scored;
}

/// Shade of each part of a line: darker for a stronger box, middle grey when
/// the line uses a single box.
List<double> partShades(List<BoxPart> parts) {
  if (parts.length < 2) return [for (final _ in parts) 0.6];
  final values = [
    for (final p in parts) quantityOf(p.box.strength)?.value ?? 0,
  ];
  final sorted = values.toSet().toList()..sort();
  if (sorted.length < 2) return [for (final _ in parts) 0.6];
  return [for (final v in values) sorted.indexOf(v) / (sorted.length - 1)];
}

/// Tablets always show their score line.
bool showsScore(String? form, bool? splittable) =>
    unitShape(form) == UnitShape.tablet;
