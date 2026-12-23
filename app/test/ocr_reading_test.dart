import 'package:flutter_test/flutter_test.dart';
import 'package:neovie/domain/ocr/lab_reading.dart';
import 'package:neovie/domain/ocr/layout.dart';
import 'package:neovie/domain/ocr/numbers.dart';
import 'package:neovie/domain/ocr/prescription_reading.dart';
import 'package:neovie/domain/rhythm.dart';

import 'bdpm.dart';

/// Invented documents (same layout as app/tool/ocr_samples synthetic ones).
const _prescription = '''
Dr Alice EXEMPLE - Néphrologie - Transplantation rénale
Patient : Mme Jeanne MODELE, née le 01/01/1970      Le 15/03/2026
ORDONNANCE DE SORTIE - Transplantation rénale (J7)
1) PROGRAF 1 mg gélule (tacrolimus)
3 mg le matin et 3 mg le soir, à 12 heures d'intervalle - QSP 1 mois
2) CELLCEPT 500 mg comprimé (mycophénolate mofétil)
3 comprimés matin et soir - QSP 1 mois
3) PREDNISONE 5 mg comprimé
10 mg le matin au cours du repas, puis diminution selon schéma - QSP 1 mois
4) BACTRIM FORTE 800 mg/160 mg comprimé (sulfaméthoxazole-triméthoprime)
1 comprimé par jour, 3 jours par semaine - QSP 6 mois
5) VALGANCICLOVIR 450 mg comprimé
2 comprimés par jour au cours d'un repas - QSP 3 mois
6) OMEPRAZOLE 20 mg gélule
1 gélule le matin à jeun - QSP 3 mois
Bilan sanguin (créatinine, DFG, urée, potassium, NFS, tacrolémie résiduelle)
à réaliser le lundi et le jeudi avant la prise du matin - 3 mois.
ALD 100 % - Prescription hospitalière initiale - Renouvelable 3 fois
''';

/// Invented hospital prescription, laid out like a prescribing software's:
/// molecule first, brand and box in brackets, posology on the next row.
const _hospital = '''
CHU Exemple Cerfa Exempleville, Ie 15/03/2026
Dr MODELE Alice DUPONT JEAN
Né(e) le 02/02/1960 (66 ans)
Nb médicaments prescrits : 7
NON SUBSTITUABLE (MTE) - TACROLIMUS 0,5 mg gél [ADOPORT 0,5 mg Gél Plq/50]
1 gélule(s) à 9H, 1 à 21H (par voie orale)
NON SUBSTITUABLE (MTE) - TACROLIMUS 2 mg gél [ADOPORT 2 mg Gél Plq/50]
1 gélule(s) à 9H, 1à 21H (par voie orale)
NON SUBSTITUABLE (MTE) - MYCOPHENOLATE MOFETIL 250 mg gél [CELLCEPT 250 mg Gél Plq/10x10 (100)]
3 gélule(s) à 9H, 3 à 21H (par voie orale)
PREDNISONE 5 mg cp [PREDNISONE ARROW 5 mg Cpr séc Plq/30]
2 comprimé(s) le matin (par voie orale) - puis 7,5 mg jusqu'au 20/03/26 puis 5mg à maintenir
PANTOPRAZOLE (sel de Na) 40 mg cp gastrorésis [PANTOPRAZOLE BIOGARAN 40 mg Cpr gastro-rés Plq/28]
40 milligramme(s) le soir (par voie orale)
SULFAMETHOXAZOLE 800 mg + TRIMETHOPRIME 160 mg cp [BACTRIM FORTE Cpr Plq/10]
1 comprimé(s) le matin - les jours pairs (par voie orale)
PARACETAMOL 500 mg cp [DOLIPRANE 500 mg Cpr Plq/16]
1 comprimé(s) toutes les 6 heures si besoin (par voie orale) - si fièvre
QSP 3 mois
Prescriptions SANS RAPPORT avec l'affection de longue durée
''';

void main() {
  final now = DateTime(2026, 3, 20);

  group('layout', () {
    test('a table read column by column is put back in rows', () {
      final rows = rowsOf(const [
        OcrLine('Potassium', 10, 100, 120, 120),
        OcrLine('Créatinine', 10, 130, 130, 150),
        OcrLine('5,3 *', 300, 102, 340, 121),
        OcrLine('128 *', 300, 131, 340, 151),
        OcrLine('mmol/L', 400, 101, 470, 120),
        OcrLine('µmol/L', 400, 130, 470, 149),
      ]);
      expect(rows, ['Potassium\t5,3 *\tmmol/L', 'Créatinine\t128 *\tµmol/L']);
    });
  });

  group('numbers', () {
    test('letters read as digits are fixed and flagged', () {
      expect(readNumber('1O,5')?.value, 10.5);
      expect(readNumber('1O,5')?.fixed, isTrue);
      expect(readNumber('5,3 *')?.value, 5.3);
      expect(readNumber('5,3 *')?.fixed, isFalse);
      expect(readNumber('9' * 400), isNull);
      expect(readNumber('Sodium'), isNull);
      expect(readNumber('mmol/L'), isNull);
    });
  });

  group('lab report', () {
    final rows = [
      'Prélèvement du 18/03/2026 à 08:05 - Édité le 18/03/2026',
      'Analyse\tRésultat\tUnités\tValeurs de référence\tAntériorités',
      'Sodium\t139\tmmol/L\t136 - 145\t140',
      'Potassium\t5,3 *\tmmol/L\t3,5 - 5,1\t4,8',
      'Urée\t9,8 *\tmmol/L\t2,8 - 7,2\t8,9',
      'Créatinine\t128 *\tµmol/L\t45 - 84\t121',
      'DFG estimé (CKD-EPI 2009)\t42 *\tmL/min/1,73m²\t> 90\t45',
      'Hémoglobine\t11,9 *\tg/dL\t12,0 - 16,0\t12,3',
      'Hémoglobine glyquée (HbA1c)\t6,1\t%',
      'Tacrolimus (taux résiduel)\t7,4\tng/mL\tCible : 5,0 - 8,0\t6,8',
    ];

    test('tracked results with their unit and the sample date', () {
      final report = readLabReport(rows, now: now);
      expect(report.sampledAt, DateTime(2026, 3, 18, 8, 5));
      final byKey = {for (final r in report.readings) r.parameter.key: r};
      expect(byKey.keys.toSet(), {
        'potassium',
        'urea',
        'creatinine',
        'egfr',
        'hemoglobin',
        'tacrolimus',
      });
      expect(byKey['creatinine']!.value, 128);
      expect(byKey['creatinine']!.unit?.symbol, 'µmol/L');
      expect(byKey['egfr']!.value, 42, reason: 'not 2009 nor 1,73');
      expect(byKey['egfr']!.unit, isNotNull);
      expect(byKey['hemoglobin']!.value, 11.9, reason: 'HbA1c left out');
      expect(byKey['tacrolimus']!.value, 7.4);
      expect(report.readings.every((r) => r.flags.isEmpty), isTrue);
    });

    test('a lost comma and an unknown unit are flagged with a hint', () {
      final report = readLabReport([
        'Potassium\t53\tmmol/L',
        'Créatinine\t1,45\tmg/L',
        'Créatinine\t15\tmg/dL',
      ], now: now);
      final k = report.readings.first;
      expect(k.flags, contains(LabFlag.impossible));
      expect(k.hint, 5.3);
      final creat = report.readings[1];
      expect(creat.flags, contains(LabFlag.unknownUnit));
      expect(report.readings.length, 2, reason: 'first creatinine kept');
    });

    test('one line of text (digital PDF) and a future date', () {
      final report = readLabReport([
        'Prélevé le 18/03/2027',
        'Créatinine : 1,45 mg/dL',
        'DFG (CKD-EPI) : 42 mL/min/1,73 m²',
      ], now: now);
      expect(report.readings[0].value, 1.45);
      expect(report.readings[0].unit?.symbol, 'mg/dL');
      expect(report.readings[0].flags, contains(LabFlag.futureDate));
      expect(report.readings[1].value, 42);
    });
  });

  group('prescription', () {
    final report = readPrescription(rowsOfText(_prescription), bdpm, now: now);
    DrugReading drug(String name) =>
        report.drugs.firstWhere((d) => d.name.toLowerCase().contains(name));

    test('every drug is found, headers stay unread', () {
      expect(report.drugs.map((d) => d.name.toLowerCase()), [
        'prograf',
        'cellcept',
        'prednisone',
        'bactrim forte',
        'valganciclovir',
        'omeprazole',
      ]);
      expect(report.date, DateTime(2026, 3, 15));
      expect(report.unread, contains(startsWith('Dr Alice')));
      expect(report.unread.any((r) => r.startsWith('Bilan sanguin')), isTrue);
    });

    test('doses in mg per moment become units of the strength', () {
      final p = drug('prograf');
      expect(p.strength, '1 mg');
      expect(p.form, 'gélule');
      expect(p.moments.map((m) => m.minutes), [8 * 60, 20 * 60]);
      expect(p.moments.map((m) => m.units), [3, 3]);
      expect(p.durationDays, 30);
      expect(p.flags, isEmpty);
    });

    test('a shared quantity before « matin et soir »', () {
      final c = drug('cellcept');
      expect(c.moments.map((m) => m.units), [3, 3]);
      expect(c.moments.map((m) => m.doseMg), [1500, 1500]);
    });

    test('per day without time, some days only: flagged for the user', () {
      expect(
        drug('bactrim').flags,
        containsAll([DrugFlag.timesMissing, DrugFlag.someDaysOnly]),
      );
      expect(drug('valganciclovir').flags, contains(DrugFlag.timesMissing));
      expect(drug('omeprazole').moments.single.units, 1);
    });

    test('decimal doses: comma, dot, « et demi », « /j »', () {
      for (final posology in [
        '7,5 mg le matin',
        '7.5 mg le matin',
        '1 comprimé et demi le matin',
        '1,5 comprimé le matin',
        '7,5 mg/j le matin',
      ]) {
        final d = readPrescription(
          rowsOfText('PREDNISONE 5 mg comprimé\n$posology'),
          bdpm,
          now: now,
        ).drugs.single;
        expect(d.moments.map((m) => (m.minutes, m.units, m.doseMg)), [
          (480, 1.5, 7.5),
        ], reason: posology);
        expect(d.flags, isNot(contains(DrugFlag.notWholeUnits)));
      }
    });

    test('reading checks', () {
      PrescriptionReport read(String text) =>
          readPrescription(rowsOfText(text), bdpm, now: now);
      expect(
        read('PROGRAF 3 mg gélule\n1 matin').drugs.single.flags,
        contains(DrugFlag.unknownStrength),
      );
      expect(
        read('PROGRAF 1 mg comprimé\n1 matin').drugs.single.flags,
        contains(DrugFlag.formMismatch),
      );
      expect(
        read('PROGRAF 1 mg gélule\n0,3 mg le matin').drugs.single.flags,
        contains(DrugFlag.notWholeUnits),
      );
      expect(
        read('PROGRAF 1 mg gélule\n1-1-1-1 à 25 h').drugs.single.moments.length,
        4,
      );
      expect(
        read('PROGRAF 1 mg gélule\n1 gélule à 25 h').drugs.single.flags,
        contains(DrugFlag.impossibleTime),
      );
      expect(
        read('PROGRAF 1 mg gélule\n1 gélule 8 fois par jour')
            .drugs
            .single
            .flags,
        contains(DrugFlag.tooManyIntakes),
      );
      expect(
        read('PROGRAF 1 mg gélule\n1 matin pendant 2 ans').drugs.single.flags,
        contains(DrugFlag.longDuration),
      );
      expect(
        read('PROGRAF 1 mg gélule\n200 mg le matin').drugs.single.flags,
        contains(DrugFlag.unusualDose),
      );
      final misread = read('PR0GRAFF 1 mg gélule\n1-0-1').drugs.single;
      expect(misread.drug?.name, 'Prograf');
      expect(misread.flags, contains(DrugFlag.approximateName));
      final unknown = read('ZORGLUBINE 10 mg comprimé\n1-0-1').drugs.single;
      expect(unknown.drug, isNull);
      expect(unknown.flags, contains(DrugFlag.notInDatabase));
      expect(unknown.moments.map((m) => m.units), [1, 1]);
      expect(
        readPrescription(['Le 15/03/2028'], bdpm, now: now).flags,
        contains(PrescriptionFlag.futureDate),
      );
    });
  });

  group('hospital prescription (molecule, then brand in brackets)', () {
    final report = readPrescription(rowsOfText(_hospital), bdpm, now: now);
    DrugReading drug(String name) =>
        report.drugs.firstWhere((d) => d.drug?.name == name);

    test('every drug, by its brand; date, announced count and QSP', () {
      expect(report.drugs.map((d) => d.drug?.name), [
        'Adoport',
        'Cellcept',
        'Prednisone Arrow',
        'Pantoprazole Biogaran',
        'Bactrim Forte',
        'Doliprane',
      ]);
      expect(report.date, DateTime(2026, 3, 15));
      expect(report.flags, isEmpty);
      expect(report.announced, 7);
      expect(report.days, 90);
    });

    test('two strengths of one drug: one drug, two boxes, doses added', () {
      final a = drug('Adoport');
      expect(a.strength, '0,5 mg + 2 mg');
      expect(a.moments.map((m) => (m.minutes, m.doseMg)), [
        (9 * 60, 2.5),
        (21 * 60, 2.5),
      ]);
      expect(a.boxes.map((b) => (b.strength, b.size, b.unitsPerDay)), [
        ('0,5 mg', 50, 2.0),
        ('2 mg', 50, 2.0),
      ]);
      expect(a.flags, isEmpty);
    });

    test('box sizes read on the prescription', () {
      expect(drug('Cellcept').boxes.single.size, 100);
      expect(drug('Cellcept').moments.map((m) => m.units), [3, 3]);
      expect(drug('Pantoprazole Biogaran').boxes.single.size, 28);
      expect(drug('Pantoprazole Biogaran').moments.single.units, 1);
    });

    test('tapering, even days, as needed', () {
      final p = drug('Prednisone Arrow');
      expect(p.flags, contains(DrugFlag.tapering));
      expect(p.moments.single.units, 2);
      final b = drug('Bactrim Forte');
      expect(b.strength, '160 mg/800 mg');
      expect(b.parity, DayParity.even);
      expect(b.flags, isNot(contains(DrugFlag.someDaysOnly)));
      expect(b.moments.single.minutes, 8 * 60);
      final d = drug('Doliprane');
      expect(d.asNeeded, isTrue);
      expect(d.moments, isEmpty);
      expect(d.flags, isNot(contains(DrugFlag.timesMissing)));
    });

    test('a contradictory row: the choices are offered', () {
      PrescriptionReport read(String text) =>
          readPrescription(rowsOfText(text), bdpm, now: now);
      final other = read(
        'TACROLIMUS 1 mg gél [CELLCEPT 500 mg Cpr Plq/50]\n1 à 9H',
      ).drugs.single;
      expect(other.flags, contains(DrugFlag.conflict));
      expect(other.choices.map((c) => c.name), ['Cellcept', 'Tacrolimus']);
      final strength = read(
        'TACROLIMUS 1 mg gél [PROGRAF 5 mg Gél Plq/50]\n1 à 9H',
      ).drugs.single;
      expect(strength.choices.map((c) => c.strength), ['5 mg', '1 mg']);
    });
  });

  group('found on the emulator', () {
    test('skewed scan: values on the row above the name', () {
      final report = readLabReport(
        rowsOfText('''
5,3*	mmol/L	3,5 -5,1	4,8
Potassium
128*	umolL	45- 84	121
Créatinine
mL/min/1,73m² > 90	45
DFG estimé (CKD-EPI 2009)	42*
'''),
        now: now,
      );
      expect(
        {
          for (final r in report.readings)
            r.parameter.key: (r.value, r.unit?.symbol),
        },
        {
          'potassium': (5.3, 'mmol/L'),
          'creatinine': (128.0, 'µmol/L'),
          'egfr': (42.0, 'mL/min/1,73 m²'),
        },
      );
    });

    test('lab tests after the last drug are not its posology', () {
      final report = readPrescription(
        rowsOfText(_prescription),
        bdpm,
        now: now,
      );
      final omeprazole = report.drugs.last;
      expect(omeprazole.flags, isNot(contains(DrugFlag.someDaysOnly)));
      expect(omeprazole.moments.single.minutes, 480);
    });

    test('« GSP » read for QSP, combination strength in another order', () {
      final report = readPrescription(
        rowsOfText('''
PREDNISONE 5 mg comprimé
10 mg le matin au cours du repas GSP 1 mois
BACTRIM FORTE 800 mg/160 mg comprimé
1 comprimé par jour, 3 jours par semaine - QSP 6 mois
'''),
        bdpm,
        now: now,
      );
      expect(report.drugs.first.durationDays, 30);
      expect(
        report.drugs.last.flags,
        isNot(contains(DrugFlag.unknownStrength)),
      );
      expect(report.drugs.last.strength, '160 mg/800 mg');
    });
  });
}
