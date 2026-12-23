import 'package:flutter_test/flutter_test.dart';
import 'package:neovie/data/database.dart';
import 'package:neovie/data/suggestions.dart';
import 'package:neovie/domain/renewal.dart';

import 'bdpm.dart';

const sample = '''
{"source":"BDPM","updated":"30/11/2026","drugs":[
 ["Prograf","tacrolimus",[["0,5 mg","gélule",[50]],["1 mg","gélule",[50]],["5 mg","gélule",[50]]]],
 ["Tacrolimus Sandoz","tacrolimus",[["1 mg","gélule",[60]]]],
 ["Cellcept","mycophénolate mofétil",[["250 mg","gélule",[100]],["500 mg","comprimé",[50]]]],
 ["Bactrim Forte","triméthoprime + sulfaméthoxazole",[["160 mg/800 mg","comprimé",[10,50]]]]
]}
''';

Drug drug(String name) =>
    Drug(id: 1, name: name, active: true, cleared: false, asNeeded: false);

void main() {
  final catalog = DrugCatalog.fromJson(sample);

  test('reads the asset format', () {
    expect(catalog.updated, '30/11/2026');
    final prograf = catalog.drugs.first;
    expect(prograf.strengths, ['0,5 mg', '1 mg', '5 mg']);
    expect(prograf.form, 'gélule');
    expect(prograf.variant('1 mg')?.boxSizes, [50]);
  });

  test('16/12: a form only when the variants agree (Doliprane, Cellcept)', () {
    final cellcept = catalog.find('Cellcept')!;
    expect(cellcept.form, isNull);
    expect(cellcept.formFor('500 mg'), 'comprimé');
    expect(cellcept.formFor('1 g'), isNull);
  });

  test('search: molecule, name prefix, then name, then substance', () {
    expect(catalog.search('tacro').map((s) => s.name), [
      'Tacrolimus',
      'Tacrolimus Sandoz',
      'Prograf',
    ]);
    expect(catalog.search('cellc').single.name, 'Cellcept');
    expect(catalog.search(''), isEmpty);
  });

  test('find by brand, usual strengths by brand or substance', () {
    expect(catalog.find('Prograf (tacrolimus)')?.name, 'Prograf');
    expect(catalog.find('Progr'), isNull);
    expect(catalog.usualStrengthsMg('Prograf'), containsAll([0.5, 1.0, 5.0]));
    expect(catalog.usualStrengthsMg('Tacrolimus Arrow'), contains(5.0));
    expect(
      implausibleDose('700000 mg', drug('Tacrolimus Arrow'), const [], catalog),
      isTrue,
    );
  });

  test('the generated BDPM asset holds the transplant drugs', () {
    expect(bdpm.drugs.length, greaterThan(1000));
    expect(bdpm.updated, isNotNull);
    final prograf = bdpm.find('Prograf (tacrolimus)')!;
    expect(prograf.strengths, containsAll(['0,5 mg', '1 mg', '5 mg']));
    expect(prograf.variant('1 mg')!.boxSizes, isNotEmpty);
    expect(bdpm.search('cellcept'), isNotEmpty);
    expect(implausibleDose('1 mg', drug('Cellcept'), const [], bdpm), isTrue);
    expect(implausibleDose('1 g', drug('Cellcept'), const [], bdpm), isFalse);
  });

  test('BDPM strengths: printed text only, flavour and noise dropped', () {
    List<String> strengths(String name) => bdpm.find(name)!.strengths;
    expect(strengths('Acetylcysteine Eg Labo Conseil'), ['200 mg']);
    expect(strengths('Macrogol 4000 Arrow'), containsAll(['4 g', '10 g']));
    expect(strengths('Mag 2'), ['100 mg']);
    expect(strengths('Letrozole Sandoz'), ['2,5 mg']);
    expect(strengths('Rovamycine'), contains('3000000 UI'));
    expect(strengths('Aerius'), contains('0,5 mg/mL'));
    expect(strengths('Modopar 125'), ['100 mg/25 mg']);
    expect(bdpm.search('teinture mere'), isEmpty);
  });

  test('a molecule name finds every brand of that molecule', () {
    final prednisone = bdpm.find('Prednisone')!;
    expect(prednisone.label, 'Prednisone');
    expect(prednisone.strengths, ['1 mg', '5 mg', '20 mg']);
    expect(prednisone.variant('5 mg')!.boxSizes, isNotEmpty);
    expect(bdpm.search('predniso').take(2).map((s) => s.name), [
      'Prednisone',
      'Prednisolone',
    ]);
    expect(bdpm.search('prednison').first.label, 'Prednisone');
    expect(bdpm.find('Cortancyl')!.name, 'Cortancyl');
    expect(bdpm.find('Inconnu'), isNull);
  });
}
