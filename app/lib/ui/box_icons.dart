import 'package:intl/intl.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import '../domain/renewal.dart';
import '../l10n/app_localizations.dart';
import 'format.dart';
import 'large_text.dart';
import 'theme.dart';

/// A box drawn in [color]: full = closed carton (body and lid filled, white
/// label stroke), opened = 4a (outlined body and lid, half filled).
class BoxIcon extends StatelessWidget {
  const BoxIcon({
    super.key,
    required this.full,
    this.color,
    this.size = 20,
    this.crossed = false,
  });

  final bool full;
  final Color? color;

  /// Width; the height follows the 34 × 28 drawing.
  final double size;

  /// Struck through: the box leaves the stock.
  final bool crossed;

  @override
  Widget build(BuildContext context) {
    final c = color ?? IconTheme.of(context).color ?? Colors.black;
    return ExcludeSemantics(
      child: CustomPaint(
        size: Size(size, size * 28 / 34),
        painter: _BoxPainter(full: full, color: c, crossed: crossed),
      ),
    );
  }
}

class _BoxPainter extends CustomPainter {
  _BoxPainter({required this.full, required this.color, required this.crossed});
  final bool full;
  final Color color;
  final bool crossed;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 34;
    canvas.scale(s);
    canvas.translate(1, 0);
    RRect r(double x, double y, double w, double h, double rad) =>
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, y, w, h),
          Radius.circular(rad),
        );
    final fill = Paint()..color = color;
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2;
    if (full) {
      canvas.drawRRect(r(4, 10, 24, 16, 2.5), fill);
      canvas.drawRRect(r(2, 5, 28, 5.5, 1.8), fill);
      canvas.drawLine(
        const Offset(12, 16),
        const Offset(20, 16),
        Paint()
          ..color = Colors.white
          ..strokeWidth = 2.2
          ..strokeCap = StrokeCap.round,
      );
    } else {
      canvas.drawRRect(r(4, 10, 24, 16, 2.5), stroke);
      canvas.drawRRect(r(2, 3, 28, 5.5, 1.8), stroke);
      canvas.drawRRect(
        r(6.5, 19, 19, 5.5, 1),
        Paint()..color = color.withValues(alpha: 0.5),
      );
    }
    if (crossed) {
      canvas.drawLine(
        const Offset(0, 27),
        const Offset(32, 1),
        Paint()
          ..color = color
          ..strokeWidth = 2.6
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(_BoxPainter old) =>
      old.full != full || old.color != color || old.crossed != crossed;
}

/// Opened box, separator, one full box « ×N »: same width from 1 to 9 boxes.
class BoxCountIcons extends StatelessWidget {
  const BoxCountIcons({
    super.key,
    required this.opened,
    required this.full,
    this.color,
  });

  final bool opened;
  final int full;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = color ?? DefaultTextStyle.of(context).style.color;
    final scale = MediaQuery.textScalerOf(context).scale(1);
    final size = 20 * scale.clamp(1.0, 1.5);
    return ExcludeSemantics(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (opened) BoxIcon(full: false, color: c, size: size),
          if (opened && full > 0)
            Container(
              width: 1,
              height: size * 0.7,
              margin: const EdgeInsets.symmetric(horizontal: 5),
              color: Theme.of(context).colorScheme.outlineVariant,
            ),
          if (full > 0) ...[
            BoxIcon(full: true, color: c, size: size),
            if (full > 1)
              Padding(
                padding: const EdgeInsets.only(left: 3),
                child: Text(
                  '×$full',
                  style: TextStyle(color: c, fontWeight: FontWeight.w700),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

enum StockTone { ok, renew, ended }

/// What one format (strength) holds and until when.
typedef StockState = ({bool opened, int full, DateTime? end, StockTone tone});

/// Stock of [box]: opened box, full boxes in reserve, stock end and tone.
StockState stockStateOf(
  DrugBox box,
  BoxEstimate estimate,
  List<BoxToRenew> renew,
  DateTime now,
) {
  final toRenew = renew.where((r) => r.box.id == box.id).firstOrNull;
  final end =
      toRenew?.end ??
      switch (estimate) {
        BoxEnd(:final stockEnd) => stockEnd,
        _ => null,
      };
  return (
    opened: box.size != null && box.openedOn != null,
    full: reserveOf(box).length,
    end: end,
    tone: toRenew == null
        ? StockTone.ok
        : boxEnded(toRenew.end, now)
        ? StockTone.ended
        : StockTone.renew,
  );
}

/// TalkBack text: « 1 boîte entamée et 8 boîtes pleines, stock jusqu'au 14 mai ».
String stockSemantics(AppLocalizations l10n, String label, StockState s) {
  final boxes = [
    if (s.opened) l10n.openedBoxCount,
    if (s.full > 0) l10n.fullBoxCount(s.full),
  ].join(l10n.andWord);
  final date = s.end == null ? null : DateFormat('d MMMM', 'fr').format(s.end!);
  return [
    label,
    if (boxes.isNotEmpty) boxes,
    if (date != null)
      switch (s.tone) {
        StockTone.ok => l10n.stockUntilSpoken(date),
        StockTone.renew => l10n.stockRenewSpoken(date),
        StockTone.ended => l10n.stockEndedSpoken(date),
      },
  ].join(', ');
}

/// One line per format: `dosage | [entamée] | [pleine] ×N | date`.
class StockLine extends StatelessWidget {
  const StockLine({
    super.key,
    required this.label,
    required this.state,
    this.trailing,
  });

  final String label;
  final StockState state;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final status = StatusColors.of(context);
    final (Color fg, Color bg) = switch (state.tone) {
      StockTone.ok => (status.taken, status.taken.withValues(alpha: 0.12)),
      StockTone.renew => (status.late, status.lateContainer),
      StockTone.ended => (scheme.onErrorContainer, scheme.errorContainer),
    };
    final end = state.end;
    final name = ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 52),
      child: Text(
        nbspUnits(label),
        style: theme.textTheme.bodyMedium?.copyWith(
          fontWeight: FontWeight.w700,
        ),
      ),
    );
    final icons = BoxCountIcons(
      opened: state.opened,
      full: state.full,
      color: fg,
    );
    return Semantics(
      container: true,
      label: stockSemantics(l10n, label, state),
      child: ExcludeSemantics(
        child: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Row(
            children: [
              // Large text: the date goes below instead of out of the card.
              Expanded(
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  runSpacing: 4,
                  children: [
                    if (largeText(context)) ...[
                      name,
                      icons,
                    ] else
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(child: name),
                          const SizedBox(width: 8),
                          icons,
                        ],
                      ),
                    if (end != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: bg,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (state.tone != StockTone.ok)
                              Padding(
                                padding: const EdgeInsets.only(right: 4),
                                child: Icon(
                                  Symbols.autorenew_rounded,
                                  size: 16,
                                  color: fg,
                                ),
                              ),
                            Flexible(
                              child: Text(
                                state.tone == StockTone.ok
                                    ? l10n.stockUntilShort(dayMonth(end))
                                    : dayMonth(end),
                                style: TextStyle(
                                  color: fg,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              ?trailing,
            ],
          ),
        ),
      ),
    );
  }
}
