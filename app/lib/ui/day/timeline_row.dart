import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/database.dart';
import '../../data/providers.dart';
import '../../domain/day.dart';
import '../../domain/lateness.dart';
import '../../l10n/app_localizations.dart';
import '../format.dart';
import '../intake_actions.dart';
import '../large_text.dart';
import '../theme.dart';
import '../whole_word_text.dart';
import '../zone_names.dart';
import 'drug_line_view.dart';
import 'intake_detail.dart';
import 'intake_look.dart';

/// One intake on the day timeline (7-frise.html): time and status dot on a vertical
/// line, then a tinted compact card, or the next intake in front with its full detail.
class TimelineRow extends ConsumerWidget {
  const TimelineRow(
    this.item, {
    super.key,
    required this.isLast,
    required this.focus,
    required this.overdue,
    this.bloodTest,
    this.justTaken = false,
    this.onTaken,
  });

  final DayIntake item;
  final bool isLast;
  final bool focus;

  /// Validated from its card a moment ago: stays open with its stamp until
  /// the screen is opened again, so the tap visibly did something.
  final bool justTaken;
  final VoidCallback? onTaken;

  /// Unmarked, past, and no longer in front: "Non validée".
  final bool overdue;

  /// "Before treatment" blood test planned on this (first) intake's day.
  final Appointment? bloodTest;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final delay = ref.watch(clockProvider)().difference(item.scheduled);
    final tier = focus ? _lateness(ref, delay) : Lateness.onTime;
    final look = _look(AppLocalizations.of(context), tier);
    final keepOpen = justTaken && look == IntakeLook.taken;
    final inFront =
        look == IntakeLook.focus || look == IntakeLook.focusLate || keepOpen;
    final status = IntakeLookLabel(
      look,
      item,
      delay: delay,
      veryLate: tier == Lateness.veryLate,
    );
    return _Rail(
      look,
      item,
      inFront: inFront,
      isLast: isLast,
      child: inFront
          ? _frontCard(context, ref, look, keepOpen ? null : status)
          : _compactCard(context, ref, look, status),
    );
  }

  Lateness _lateness(WidgetRef ref, Duration delay) => lateness(
    delay,
    forgetAfter(
      item.intake,
      item.scheduled,
      ref.watch(intakesProvider).value ?? [item.intake],
    ),
    ref.watch(lateDelaysProvider).value ?? defaultLateDelays,
  );

  IntakeLook _look(AppLocalizations l10n, Lateness tier) =>
      switch (item.state) {
        IntakeState.taken
            when item.details.values.any((d) => hasMissedPart(l10n, d)) =>
          IntakeLook.partial,
        IntakeState.taken => IntakeLook.taken,
        IntakeState.notTaken => IntakeLook.notTaken,
        IntakeState.partial => IntakeLook.partial,
        IntakeState.beforeAdded => IntakeLook.beforeAdded,
        _ when focus && tier == Lateness.missed => IntakeLook.overdue,
        _ when focus && tier != Lateness.onTime => IntakeLook.focusLate,
        _ when focus => IntakeLook.focus,
        _ when overdue => IntakeLook.overdue,
        IntakeState.postponed => IntakeLook.postponed,
        _ => IntakeLook.upcoming,
      };

  Future<void> _openDetail(BuildContext context, WidgetRef ref) async {
    final entries = await showModalBottomSheet<Map<int, DrugEntry>>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => IntakeDetail(item),
    );
    if (entries != null && context.mounted) {
      await saveIntakeEntry(context, ref, item, entries);
    }
  }

  /// [status] is null once validated from this card: the stamp says it.
  Widget _frontCard(
    BuildContext context,
    WidgetRef ref,
    IntakeLook look,
    Widget? status,
  ) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return _IntakeCard(
      color: scheme.surfaceContainerLowest,
      border: status == null ? StatusColors.of(context).taken : scheme.primary,
      padding: 16,
      onTap: () => _openDetail(context, ref),
      label: item.intake.intake.label,
      labelColor: scheme.onSurfaceVariant,
      status: status,
      children: [
        ?_homeTime(context, look),
        const SizedBox(height: 4),
        for (final (k, l) in item.intake.lines.indexed) ...[
          if (k > 0) Divider(height: 1, color: scheme.outlineVariant),
          DrugLineView(l),
        ],
        ?_bloodTestLine(context),
        const SizedBox(height: 16),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          transitionBuilder: (child, animation) => ScaleTransition(
            scale: Tween(begin: 0.8, end: 1.0).animate(animation),
            child: FadeTransition(opacity: animation, child: child),
          ),
          child: status == null
              ? _TakenStamp(item.takenAt)
              : _ValidateButton(() async {
                  if (await markTaken(context, ref, item)) onTaken?.call();
                }),
        ),
      ],
    );
  }

  Widget _compactCard(
    BuildContext context,
    WidgetRef ref,
    IntakeLook look,
    Widget status,
  ) {
    final l10n = AppLocalizations.of(context);
    return _IntakeCard(
      color: Theme.of(context).colorScheme.surfaceContainerHigh,
      padding: 12,
      onTap: () => _openDetail(context, ref),
      label: item.intake.intake.label,
      status: status,
      children: [
        ?_homeTime(context, look),
        const SizedBox(height: 6),
        WholeWordText.rich(_drugs(context)),
        ?_bloodTestLine(context),
        if (look == IntakeLook.overdue)
          Wrap(
            children: [
              TextButton(
                onPressed: () => settle(context, ref, item),
                child: Text(l10n.settle),
              ),
              TextButton(
                onPressed: () => showMissedDoseAlert(
                  context,
                  ref,
                  intakeReference(l10n, item.intake, item.scheduled),
                ),
                child: Text(l10n.ifMissed),
              ),
            ],
          ),
      ],
    );
  }

  /// « Exemplium 2 mg  ·  … » on the compact card.
  TextSpan _drugs(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // Large text: glued to a long name, the dose breaks mid-word.
    final space = largeText(context) ? ' ' : '\u00a0';
    return TextSpan(
      children: [
        for (final (k, IntakeLine(:line, :drug))
            in item.intake.lines.indexed) ...[
          if (k > 0) const TextSpan(text: '  ·  '),
          TextSpan(
            text: drugLabel(drug),
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          TextSpan(text: '$space${doseLabel(l10n, line.dose, drug)}'),
        ],
      ],
    );
  }

  /// The time kept from home, when the status does not already say it.
  Widget? _homeTime(BuildContext context, IntakeLook look) {
    final home = item.intake.home;
    return switch (look) {
      IntakeLook.focus || IntakeLook.upcoming || IntakeLook.beforeAdded => null,
      _ when home.differsAt(item.scheduled) => Text(
        zonedTime(AppLocalizations.of(context), item.scheduled, home),
        style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
      ),
      _ => null,
    };
  }

  Widget? _bloodTestLine(BuildContext context) {
    final test = bloodTest;
    if (test == null) return null;
    final color = Theme.of(context).colorScheme.tertiary;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        children: [
          Icon(Symbols.biotech_rounded, size: 18, color: color),
          const SizedBox(width: 4),
          Expanded(
            child: Text(
              AppLocalizations.of(context).bloodTestBeforeCard(timeOf(test.at)),
              style: TextStyle(color: color),
            ),
          ),
        ],
      ),
    );
  }
}

/// Time and dot of an intake, joined to the next one by a vertical line.
class _Rail extends StatelessWidget {
  const _Rail(
    this.look,
    this.item, {
    required this.inFront,
    required this.isLast,
    required this.child,
  });
  final IntakeLook look;
  final DayIntake item;
  final bool inFront;
  final bool isLast;
  final Widget child;

  /// Room for any time at this text size.
  static Size _timeSize(BuildContext context, TextStyle? style) {
    final painter = TextPainter(
      text: TextSpan(text: '00:00', style: style),
      textDirection: TextDirection.ltr,
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final size = painter.size;
    painter.dispose();
    return Size(math.max(size.width + 12, 60), math.max(size.height, 26));
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final style = (inFront ? text.titleMedium : text.labelLarge)?.copyWith(
      fontWeight: FontWeight.bold,
    );
    final time = _timeSize(context, style);
    final dot = inFront ? 40.0 : 32.0;
    return Stack(
      children: [
        if (!isLast)
          Positioned(
            left: time.width / 2 - 1,
            top: time.height + 4 + dot,
            bottom: 0,
            child: Container(
              width: 2,
              color: Theme.of(context).colorScheme.outlineVariant,
            ),
          ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: time.width,
              child: Column(
                children: [
                  SizedBox(
                    height: time.height,
                    child: Center(
                      child: Text(
                        timeOf(item.scheduled),
                        style: style,
                        maxLines: 1,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  IntakeDot(
                    look,
                    size: dot,
                    minutes: minutesOn(
                      item.intake.intake,
                      item.intake.dayOf(item.scheduled),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: child,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Card of an intake, touched anywhere to open its detail. The [status] wraps
/// below the [label] when both do not fit.
class _IntakeCard extends StatelessWidget {
  const _IntakeCard({
    required this.color,
    this.border,
    required this.padding,
    required this.onTap,
    required this.label,
    this.labelColor,
    required this.status,
    required this.children,
  });
  final Color color;
  final Color? border;
  final double padding;
  final VoidCallback onTap;
  final String label;
  final Color? labelColor;
  final Widget? status;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Card(
    margin: EdgeInsets.zero,
    color: color,
    clipBehavior: Clip.antiAlias,
    shape: border == null
        ? null
        : RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: border!, width: 2),
          ),
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.all(padding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: double.infinity,
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 6,
                children: [
                  Text(
                    label,
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(color: labelColor),
                  ),
                  ?status,
                ],
              ),
            ),
            ...children,
          ],
        ),
      ),
    ),
  );
}

class _ValidateButton extends StatelessWidget {
  const _ValidateButton(this.onPressed);
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: FilledButton.icon(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        textStyle: Theme.of(context).textTheme.titleMedium,
      ),
      icon: const Icon(Symbols.touch_app_rounded),
      label: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.5,
        child: Text(AppLocalizations.of(context).validateIntake),
      ),
      onPressed: onPressed,
    ),
  );
}

/// « Validée à 08:03 » in place of the button of a card just validated.
class _TakenStamp extends StatelessWidget {
  const _TakenStamp(this.takenAt);
  final DateTime? takenAt;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.onPrimary;
    return Container(
      key: const Key('takenStamp'),
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 52),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: StatusColors.of(context).taken,
        borderRadius: BorderRadius.circular(26),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Symbols.check_circle_rounded, fill: 1, color: color),
          const SizedBox(width: 8),
          Text(
            takenText(AppLocalizations.of(context), takenAt),
            style: theme.textTheme.titleMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
