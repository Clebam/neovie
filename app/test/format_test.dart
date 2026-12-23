import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neovie/data/database.dart';
import 'package:neovie/domain/breakdown.dart';
import 'package:neovie/l10n/app_localizations.dart';
import 'package:neovie/ui/format.dart';

void main() {
  final l10n = lookupAppLocalizations(const Locale('fr'));
  final five = const DrugBox(id: 1, drugId: 1, strength: '5 mg');
  final one = const DrugBox(id: 2, drugId: 1, strength: '1 mg');
  final noStrength = const DrugBox(id: 3, drugId: 1);
  final List<BoxPart> prograf = [(box: five, units: 1), (box: one, units: 3)];
  Drug drug(String? form) => Drug(
    id: 1,
    name: 'Prograf',
    active: true,
    cleared: false,
    asNeeded: false,
    form: form,
  );

  group('breakdown with the unit form', () {
    test('a known form reads as units of each box', () {
      expect(
        unitsDetailLabel(l10n, 'gélule', prograf),
        '1\u00a0gélule de 5\u00a0mg + 3\u00a0gélules de 1\u00a0mg',
      );
      expect(
        unitsDetailLabel(l10n, 'comprimé', [(box: five, units: 0.5)]),
        '½\u00a0comprimé de 5\u00a0mg',
      );
    });

    test('an unknown form falls back to the × form', () {
      expect(
        unitsDetailLabel(l10n, null, prograf),
        '1 × 5\u00a0mg + 3 × 1\u00a0mg',
      );
      expect(
        unitsDetailLabel(l10n, 'solution buvable', prograf),
        '1 × 5\u00a0mg + 3 × 1\u00a0mg',
      );
    });

    test('a box without strength gives the units only', () {
      expect(
        unitsDetailLabel(l10n, 'gélule', [(box: noStrength, units: 2)]),
        '2\u00a0gélules',
      );
    });

    test('units left at zero are not listed', () {
      expect(
        unitsDetailLabel(l10n, 'gélule', [
          (box: five, units: 0),
          (box: one, units: 1),
        ]),
        '1\u00a0gélule de 1\u00a0mg',
      );
    });

    test('the intake line adds the breakdown to a mass dose', () {
      expect(
        lineDoseLabel(l10n, '8 mg', drug('gélule'), prograf),
        '8\u00a0mg (1\u00a0gélule de 5\u00a0mg + 3\u00a0gélules de 1\u00a0mg)',
      );
      expect(
        breakdownLabel(l10n, '2', 'gélule', [(box: one, units: 2)]),
        isNull,
      );
      expect(
        lineDoseLabel(l10n, '2', drug('gélule'), const []),
        '2\u00a0gélules',
      );
      expect(lineDoseLabel(l10n, '1', drug(null), const []), '1\u00a0unité');
    });
  });

  group('box wording', () {
    test('the box reads as on the package', () {
      expect(boxContentLabel(l10n, 'gélule', '5 mg'), 'Gélules de 5\u00a0mg');
      expect(boxContentLabel(l10n, 'comprimé', ''), 'Comprimés');
      expect(boxContentLabel(l10n, null, '5 mg'), '5\u00a0mg');
    });

    test('unit words follow the French plural', () {
      expect(unitsWord(l10n, 'sachet', 1.5), 'sachet');
      expect(unitsWord(l10n, 'sachet', 2), 'sachets');
      expect(boxUnitLabel(l10n, 'capsule'), 'capsule(s)');
      expect(boxUnitLabel(l10n, null), 'unité(s)');
    });
  });
}
