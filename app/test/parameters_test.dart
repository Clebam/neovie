import 'package:flutter_test/flutter_test.dart';
import 'package:neovie/data/database.dart';
import 'package:neovie/domain/parameters.dart';
import 'package:neovie/ui/format.dart';

Measurement _m(double value, [double? value2]) => Measurement(
  id: 1,
  parameter: 'x',
  value: value,
  value2: value2,
  measuredAt: DateTime(2026, 12, 8, 9),
  recordedAt: DateTime(2026, 12, 8, 9),
);

void main() {
  test('plausible ranges catch typos, not unusual but possible values', () {
    expect(isPlausible('temperature', 36.8), isTrue);
    expect(isPlausible('temperature', 41.5), isTrue);
    for (final typo in [-5.0, 0.0, 368.0, 400.0]) {
      expect(isPlausible('temperature', typo), isFalse, reason: '$typo');
    }
    expect(isPlausible('weight', 72), isTrue);
    expect(isPlausible('weight', 720), isFalse);
    expect(isPlausible('bloodPressure', 128), isTrue);
    expect(isPlausible('bloodPressure', 1280), isFalse);
    expect(isPlausible('creatinine', 120), isTrue);
    expect(isPlausible('custom.1', 12345), isTrue);
    expect(isPlausible('custom.1', -1), isFalse);
    for (final p in catalogParameters) {
      expect(plausibleRanges.containsKey(p.key), isTrue, reason: p.key);
    }
  });

  test('every catalog key is unique and resolvable', () {
    final keys = catalogParameters.map((p) => p.key).toList();
    expect(keys.toSet(), hasLength(keys.length));
    for (final k in keys) {
      expect(catalogParameter(k)?.key, k);
    }
    expect(catalogParameter('unknown'), isNull);
    for (final o in Organ.values) {
      expect([...o.critical, ...o.usual].every(keys.contains), isTrue);
    }
    expect(commonVitals.every(keys.contains), isTrue);
  });

  test('organs: critical always tracked, usual offered, others addable', () {
    final kidney = Tracking(
      organs: Organ.initial,
      keys: defaultTrackedKeys(Organ.initial),
      customs: const [],
    );
    expect(kidney.trackedOf(ParameterKind.lab).map((p) => p.key), [
      'creatinine',
      'egfr',
    ]);
    expect(kidney.trackedOf(ParameterKind.vital), hasLength(4));
    expect(kidney.usual, contains('tacrolimus'));
    expect(kidney.addable.map((p) => p.key), contains('tacrolimus'));
    expect(kidney.addable.map((p) => p.key), contains('ldl'));
    expect(defaultTrackedKeys({Organ.liver}), commonVitals);

    final both = Tracking(
      organs: {Organ.kidney, Organ.pancreas},
      keys: const ['creatinine'],
      customs: const [],
    );
    expect(both.critical, ['creatinine', 'egfr', 'glucose', 'hba1c']);
    expect(both.usual, isNot(contains('egfr')));
    expect(both.usual, isNot(contains('glucose')));
    expect(both.usual.toSet(), hasLength(both.usual.length));
    expect(both.tracked, hasLength(4));
    for (final o in Organ.values.where((o) => o != Organ.other)) {
      expect(o.critical, isNotEmpty, reason: o.name);
    }
  });

  test('a free entry keeps its name and shows values as typed', () {
    final p = Parameter.custom(
      id: 3,
      name: 'Vitamine D',
      unit: 'ng/mL',
      kind: ParameterKind.lab,
      twoValues: false,
    );
    expect(p.key, 'custom.3');
    expect(p.isCustom, isTrue);
    expect(measurementText(p, p.unit(null), _m(32.5)), '32,5\u00a0ng/mL');
    expect(measurementText(p, p.unit(null), _m(30)), '30\u00a0ng/mL');
    final noUnit = Parameter.custom(
      id: 4,
      name: 'Score',
      unit: '',
      kind: ParameterKind.vital,
      twoValues: true,
    );
    expect(measurementText(noUnit, noUnit.unit(null), _m(3, 4.25)), '3/4,25');
  });

  test(
    'values are stored in the canonical unit and shown in the chosen one',
    () {
      final creat = catalogParameter('creatinine')!;
      final mgDl = creat.unit('mg/dL');
      expect(mgDl.toCanonical(1.5), closeTo(132.63, 0.01));
      expect(measurementText(creat, mgDl, _m(132.63)), '1,50\u00a0mg/dL');
      expect(
        measurementText(creat, creat.unit(null), _m(132.63)),
        '133\u00a0µmol/L',
      );
      expect(creat.unit('nope').symbol, 'µmol/L');
    },
  );

  test('blood pressure shows both values', () {
    final bp = catalogParameter('bloodPressure')!;
    expect(measurementText(bp, bp.unit(null), _m(128, 79)), '128/79\u00a0mmHg');
  });

  test('decimal comma and dot are both accepted', () {
    expect(parseDecimal(' 8,5 '), 8.5);
    expect(parseDecimal('8.5'), 8.5);
    expect(parseDecimal('1 250'), 1250);
    expect(parseDecimal('abc'), isNull);
    expect(parseDecimal(''), isNull);
  });

  test('only plain decimal numbers are accepted', () {
    expect(parseDecimal('1\u00a0250'), 1250);
    expect(parseDecimal(',5'), 0.5);
    expect(parseDecimal('12,'), 12);
    for (final typed in [
      'NaN',
      'Infinity',
      '-Infinity',
      '1e5',
      '0x10',
      '1,2,3',
      '1.250,5',
      '.',
      '-',
      '9' * 400,
    ]) {
      expect(parseDecimal(typed), isNull, reason: typed);
    }
  });

  test('an infinite value is never plausible', () {
    expect(isPlausible('unknown_key', double.infinity), isFalse);
    expect(isPlausible('unknown_key', double.nan), isFalse);
  });
}
