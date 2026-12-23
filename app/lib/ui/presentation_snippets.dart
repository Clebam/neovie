import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import 'stripe_banner.dart';
import 'theme.dart';
import 'unit_glyphs.dart';

/// Real pieces of the app shown on the presentation pages (presentation.html,
/// option A), with the fictional drug « Exemplium ». Pictures only: no
/// semantics, nothing to tap.
class PresentationSnippet extends StatelessWidget {
  const PresentationSnippet(this.page, {super.key});

  /// Presentation page index, 1 to 6.
  final int page;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: IgnorePointer(
      child: SizedBox(
        width: 300,
        child: switch (page) {
          1 => const _Notification(),
          2 => const _IntakeCard(),
          3 => const _Scan(),
          4 => const _Stock(),
          5 => const _Results(),
          _ => const _Privacy(),
        },
      ),
    ),
  );
}

class _Frame extends StatelessWidget {
  const _Frame({required this.child, this.color});
  final Widget child;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color ?? scheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: child,
    );
  }
}

/// Android notification as it really looks: neutral title and text, with its
/// « Voir », « Pris » and « Reporter » actions.
class _Notification extends StatelessWidget {
  const _Notification({
    this.time = '08:00',
    this.title,
    this.body,
    this.actions = true,
  });
  final String time;
  final String? title;
  final String? body;
  final bool actions;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return _Frame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Symbols.notifications_rounded,
                size: 16,
                color: scheme.primary,
              ),
              const SizedBox(width: 6),
              Text('Néovie · $time', style: theme.textTheme.labelMedium),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            title ?? l10n.notifTitle(time),
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(body ?? l10n.notifBody, style: theme.textTheme.bodyMedium),
          if (actions) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 24,
              children: [
                for (final action in [l10n.notifView, l10n.takenButton])
                  Text(
                    action,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: scheme.primary,
                    ),
                  ),
                Text(
                  l10n.notifPostpone,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: scheme.primary,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// The intake in front on « Aujourd'hui », as it really looks.
class _IntakeCard extends StatelessWidget {
  const _IntakeCard();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: scheme.primary, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.labelMorning,
            style: theme.textTheme.titleMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Exemplium',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Text(
                '12 mg',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              const UnitGlyphs(shape: UnitShape.capsule, units: 2, shade: 1),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.flSnipBox5,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          Row(
            children: [
              const UnitGlyphs(shape: UnitShape.capsule, units: 2, shade: 0),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.flSnipBox1,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () {},
              icon: const Icon(Symbols.touch_app_rounded),
              label: Text(l10n.validateIntake),
            ),
          ),
        ],
      ),
    );
  }
}

/// Camera frame on a box, and what was read from it.
class _Scan extends StatelessWidget {
  const _Scan();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Column(
      children: [
        Container(
          height: 120,
          decoration: BoxDecoration(
            color: scheme.inverseSurface,
            borderRadius: BorderRadius.circular(16),
          ),
          alignment: Alignment.center,
          child: Container(
            width: 170,
            height: 80,
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: scheme.primary, width: 3),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'EXEMPLIUM',
                        style: theme.textTheme.labelMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text('5 mg', style: theme.textTheme.labelSmall),
                    ],
                  ),
                ),
                Icon(
                  Symbols.qr_code_2_rounded,
                  size: 40,
                  color: scheme.onSurface,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        _Frame(
          child: Row(
            children: [
              Icon(
                Symbols.check_circle_rounded,
                color: StatusColors.of(context).taken,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.flSnipScanned,
                  style: theme.textTheme.bodyMedium,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// The stock notification (no button), then the drug sheet it opens, where
/// the pharmacy can be called.
class _Stock extends StatelessWidget {
  const _Stock();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Column(
      children: [
        _Notification(
          time: '18:00',
          title: l10n.renewalTitle,
          body: l10n.flSnipRenewNotif,
          actions: false,
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Icon(
            Symbols.arrow_downward_rounded,
            color: scheme.onSurfaceVariant,
          ),
        ),
        StripeBanner(
          tone: BannerTone.renew,
          icon: Symbols.inventory_2_rounded,
          title: l10n.flSnipRenewTitle,
          lines: [l10n.flSnipRenewLine],
        ),
      ],
    );
  }
}

/// A creatinine curve and the next appointment.
class _Results extends StatelessWidget {
  const _Results();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return _Frame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.flSnipCreatinine,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          SizedBox(
            height: 60,
            width: double.infinity,
            child: CustomPaint(
              painter: _Curve(scheme.primary, scheme.outlineVariant),
            ),
          ),
          const Divider(height: 18),
          Row(
            children: [
              Icon(Symbols.event_rounded, size: 18, color: scheme.primary),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  l10n.flSnipAppointment,
                  style: theme.textTheme.bodyMedium,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Curve extends CustomPainter {
  _Curve(this.line, this.grid);
  final Color line;
  final Color grid;

  static const _values = [160.0, 150, 138, 131, 126, 128, 122];

  @override
  void paint(Canvas canvas, Size size) {
    final g = Paint()
      ..color = grid
      ..strokeWidth = 1;
    for (final y in [0.0, 0.5, 1.0]) {
      canvas.drawLine(
        Offset(0, y * size.height),
        Offset(size.width, y * size.height),
        g,
      );
    }
    const lo = 110.0, hi = 170.0;
    final pts = [
      for (final (i, v) in _values.indexed)
        Offset(
          i * size.width / (_values.length - 1),
          size.height * (1 - (v - lo) / (hi - lo)),
        ),
    ];
    final p = Paint()
      ..color = line
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;
    canvas.drawPath(Path()..addPolygon(pts, false), p);
    for (final o in pts) {
      canvas.drawCircle(o, 3.5, Paint()..color = line);
    }
  }

  @override
  bool shouldRepaint(_Curve old) => old.line != line || old.grid != grid;
}

/// Encrypted on this phone, nothing sent.
class _Privacy extends StatelessWidget {
  const _Privacy();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    Widget line(IconData icon, String text) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 20, color: scheme.onSecondaryContainer),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSecondaryContainer,
              ),
            ),
          ),
        ],
      ),
    );
    return _Frame(
      color: scheme.secondaryContainer,
      child: Column(
        children: [
          line(Symbols.lock_rounded, l10n.flSnipEncrypted),
          line(Symbols.cloud_off_rounded, l10n.flSnipNothingSent),
          line(Symbols.key_rounded, l10n.flSnipBackupPassword),
        ],
      ),
    );
  }
}
