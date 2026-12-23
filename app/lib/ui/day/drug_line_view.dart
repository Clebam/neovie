import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/database.dart';
import '../../data/providers.dart';
import '../../domain/breakdown.dart';
import '../../l10n/app_localizations.dart';
import '../format.dart';
import '../unit_glyphs.dart';
import '../whole_word_text.dart';

/// One drug of the intake in front (aujourdhui-v2.html): name in bold, dose on
/// the right, then one row per box with a shape per unit to take out.
class DrugLineView extends ConsumerWidget {
  const DrugLineView(this.l, {super.key});
  final IntakeLine l;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final IntakeLine(:line, :drug) = l;
    final dose = doseLabel(l10n, line.dose, drug);
    const bold = TextStyle(fontWeight: FontWeight.bold);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            label: '${drugLabel(drug)} $dose',
            excludeSemantics: true,
            child: SizedBox(
              width: double.infinity,
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.end,
                spacing: 8,
                children: [
                  WholeWordText(
                    drugLabel(drug),
                    style: text.titleLarge?.merge(bold),
                  ),
                  Text(dose, style: text.titleMedium?.merge(bold)),
                ],
              ),
            ),
          ),
          for (final row in _units(context))
            Padding(padding: const EdgeInsets.only(top: 4), child: row),
          if (lineRhythm(l10n, line, today: ref.watch(clockProvider)())
              case final r?)
            Text(r, style: text.bodySmall),
          if (drug.instruction case final i? when i.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: _instruction(context, i),
            ),
        ],
      ),
    );
  }

  /// The units to take out: with their strength when it is not just a count.
  List<Widget> _units(BuildContext context) {
    final IntakeLine(:line, :drug, :parts) = l;
    final shape = unitShape(drug.form);
    if (shape == UnitShape.liquid) {
      return [UnitGlyphs(shape: shape, units: 1, shade: 0.6)];
    }
    final active = [
      for (final p in parts)
        if (p.units > 0) p,
    ];
    final count = countDose(line.dose);
    if (active.length > 1 || (active.length == 1 && count == null)) {
      final shades = partShades(active);
      return [
        for (final (k, p) in active.indexed) _boxRow(context, p, shades[k]),
      ];
    }
    final units = active.singleOrNull?.units ?? count;
    return [
      if (units != null && UnitGlyphs.drawable(units))
        UnitGlyphs(shape: shape, units: units, shade: 0.6),
    ];
  }

  Widget _boxRow(BuildContext context, BoxPart p, double shade) {
    final theme = Theme.of(context);
    final form = l.drug.form;
    return Row(
      children: [
        if (UnitGlyphs.drawable(p.units)) ...[
          UnitGlyphs(
            shape: unitShape(form),
            units: p.units,
            shade: shade,
            scored: showsScore(form, p.box.splittable),
          ),
          const SizedBox(width: 8),
        ],
        Expanded(
          child: Text(
            unitsDetailLabel(AppLocalizations.of(context), form, [p]),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }

  Widget _instruction(BuildContext context, String instruction) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Icon(
          Symbols.info_rounded,
          size: 16,
          color: theme.colorScheme.onSurfaceVariant,
        ),
        const SizedBox(width: 4),
        Expanded(child: Text(instruction, style: theme.textTheme.bodyMedium)),
      ],
    );
  }
}
