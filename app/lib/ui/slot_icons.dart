import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// Moment of the day of an intake at [minutes]: dawn, day, evening, bedtime.
IconData slotIcon(int minutes) => switch (minutes) {
  < 11 * 60 => Symbols.wb_twilight_rounded,
  < 17 * 60 => Symbols.light_mode_rounded,
  < 21 * 60 => Symbols.dark_mode_rounded,
  _ => Symbols.bed_rounded,
};
