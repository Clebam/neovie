import 'package:material_ui/material_ui.dart';

/// Logo blue (docs/brand/logo.svg).
const seedColor = Color(0xFF005EB8);

ThemeData buildTheme() {
  // tonalSpot dulls the seed: keep its soft containers but use the logo blue itself.
  final scheme = ColorScheme.fromSeed(
    seedColor: seedColor,
  ).copyWith(primary: seedColor, onPrimaryContainer: const Color(0xFF00468C));
  return ThemeData(
    colorScheme: scheme,
    extensions: const [StatusColors.light],
    cardTheme: const CardThemeData(elevation: 0),
  );
}

/// Status colours missing from the Material scheme: "taken" green and "late" orange.
/// Red (not taken, delete) is `error`, info is `secondaryContainer`.
@immutable
class StatusColors extends ThemeExtension<StatusColors> {
  const StatusColors({
    required this.taken,
    required this.late,
    required this.lateContainer,
  });

  static const light = StatusColors(
    taken: Color(0xFF126C49), // logo leaf hue, tone 40
    late: Color(0xFF693C00),
    lateContainer: Color(0xFFFFDCBD),
  );

  final Color taken;

  /// Text and icon on [lateContainer], or alone on a light surface.
  final Color late;
  final Color lateContainer;

  static StatusColors of(BuildContext context) =>
      Theme.of(context).extension<StatusColors>() ?? light;

  @override
  StatusColors copyWith({Color? taken, Color? late, Color? lateContainer}) =>
      StatusColors(
        taken: taken ?? this.taken,
        late: late ?? this.late,
        lateContainer: lateContainer ?? this.lateContainer,
      );

  @override
  StatusColors lerp(StatusColors? other, double t) => other == null
      ? this
      : StatusColors(
          taken: Color.lerp(taken, other.taken, t)!,
          late: Color.lerp(late, other.late, t)!,
          lateContainer: Color.lerp(lateContainer, other.lateContainer, t)!,
        );
}
