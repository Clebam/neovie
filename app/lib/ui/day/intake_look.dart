import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/day.dart';
import '../../l10n/app_localizations.dart';
import '../format.dart';
import '../intake_actions.dart' show delayLabel;
import '../slot_icons.dart';
import '../theme.dart';
import '../zone_names.dart';

/// How one occurrence looks on the timeline: dot, chip and card.
enum IntakeLook {
  taken(Symbols.check_rounded),
  focus(Symbols.schedule_rounded),
  focusLate(Symbols.warning_rounded),
  upcoming(Symbols.schedule_rounded),
  postponed(Symbols.snooze_rounded),
  overdue(Symbols.do_not_disturb_on_rounded),
  notTaken(Symbols.close_rounded),
  partial(Symbols.running_with_errors_rounded),
  beforeAdded(Symbols.history_rounded);

  const IntakeLook(this.icon);
  final IconData icon;

  bool get isError => this == overdue || this == notTaken || this == partial;
}

class IntakeDot extends StatelessWidget {
  const IntakeDot(
    this.look, {
    super.key,
    required this.size,
    required this.minutes,
  });
  final IntakeLook look;
  final double size;

  /// Time of the intake: its moment icon (dawn, day, evening, bedtime) until done.
  final int minutes;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final status = StatusColors.of(context);
    final (fill, ring, color) = switch (look) {
      IntakeLook.taken => (status.taken, null, scheme.onPrimary),
      IntakeLook.focus => (scheme.primary, null, scheme.onPrimary),
      IntakeLook.focusLate => (status.lateContainer, status.late, status.late),
      IntakeLook.overdue ||
      IntakeLook.notTaken ||
      IntakeLook.partial => (scheme.errorContainer, scheme.error, scheme.error),
      IntakeLook.postponed ||
      IntakeLook.upcoming => (scheme.surface, scheme.outline, scheme.outline),
      IntakeLook.beforeAdded => (
        scheme.surface,
        scheme.outlineVariant,
        scheme.outlineVariant,
      ),
    };
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: fill,
        shape: BoxShape.circle,
        border: ring == null ? null : Border.all(color: ring, width: 2),
      ),
      child: Icon(
        look == IntakeLook.focus || look == IntakeLook.upcoming
            ? slotIcon(minutes)
            : look.icon,
        size: size * 0.55,
        color: color,
      ),
    );
  }
}

/// Icon + text, never the colour alone.
class IntakeLookLabel extends StatelessWidget {
  const IntakeLookLabel(
    this.look,
    this.item, {
    super.key,
    required this.delay,
    required this.veryLate,
  });
  final IntakeLook look;
  final DayIntake item;
  final Duration delay;
  final bool veryLate;

  String _text(AppLocalizations l10n) {
    final time = zonedTime(l10n, item.scheduled, item.intake.home);
    final late = delayLabel(delay.inMinutes);
    return switch (look) {
      IntakeLook.taken => takenText(l10n, item.takenAt),
      IntakeLook.focus || IntakeLook.upcoming => l10n.toTakeAt(time),
      IntakeLook.focusLate =>
        veryLate ? l10n.veryLateBy(late) : l10n.lateBy(late),
      IntakeLook.postponed => l10n.statePostponed,
      IntakeLook.beforeAdded => l10n.addedAfter(time),
      IntakeLook.notTaken => l10n.stateNotTaken,
      IntakeLook.partial => l10n.statePartial,
      IntakeLook.overdue => l10n.notValidated,
    };
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final colors = StatusColors.of(context);
    final (Color color, Color? background, Color? border) = switch (look) {
      IntakeLook.taken => (colors.taken, null, null),
      IntakeLook.focus => (scheme.onPrimary, scheme.primary, null),
      IntakeLook.focusLate => (colors.late, colors.lateContainer, null),
      IntakeLook.upcoming ||
      IntakeLook.postponed => (scheme.onSurface, null, scheme.outline),
      IntakeLook.beforeAdded => (
        scheme.onSurfaceVariant,
        null,
        scheme.outlineVariant,
      ),
      IntakeLook.overdue || IntakeLook.notTaken || IntakeLook.partial => (
        scheme.onErrorContainer,
        scheme.errorContainer,
        null,
      ),
    };
    final style = look == IntakeLook.taken
        ? TextStyle(color: color)
        : Theme.of(context).textTheme.labelLarge?.copyWith(color: color);
    final content = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(look.icon, size: 18, color: look.isError ? scheme.error : color),
        const SizedBox(width: 6),
        Flexible(
          child: Text(_text(AppLocalizations.of(context)), style: style),
        ),
      ],
    );
    if (look == IntakeLook.taken) return content;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(8),
        border: border == null ? null : Border.all(color: border),
      ),
      child: content,
    );
  }
}

String takenText(AppLocalizations l10n, DateTime? takenAt) =>
    takenAt == null ? l10n.stateTaken : l10n.takenAtState(timeOf(takenAt));
