/// Lab results and vital signs that can be tracked. No reference ranges (D6, D7).
enum ParameterKind { lab, vital }

/// A display unit: canonical value = entered value × [factor].
/// Negative [decimals]: up to 3 decimals, trailing zeros dropped (free entries).
class MeasureUnit {
  const MeasureUnit(this.symbol, this.factor, this.decimals);
  final String symbol;
  final double factor;
  final int decimals;

  double toCanonical(double value) => value * factor;
  double fromCanonical(double value) => value / factor;
}

class Parameter {
  const Parameter(
    this.key,
    this.kind,
    this.units, {
    this.secondValue = false,
    this.label,
    this.defaultUnit = 0,
  });

  /// Free entry created by the user, stored in the custom_parameters table.
  factory Parameter.custom({
    required int id,
    required String name,
    required String unit,
    required ParameterKind kind,
    required bool twoValues,
  }) => Parameter(
    customKey(id),
    kind,
    [MeasureUnit(unit, 1, -1)],
    secondValue: twoValues,
    label: name,
  );

  /// Stable id stored in the database.
  final String key;
  final ParameterKind kind;

  /// First unit is the canonical (stored) one.
  final List<MeasureUnit> units;

  /// Two values (e.g. blood pressure: systolic in value, diastolic in value2).
  final bool secondValue;

  /// User-given name of a free entry; catalog parameters are translated.
  final String? label;

  /// Index in [units] shown when the user has no preference.
  final int defaultUnit;

  bool get isCustom => label != null;

  MeasureUnit unit(String? symbol) => units.firstWhere(
    (u) => u.symbol == symbol,
    orElse: () => units[defaultUnit],
  );

  static String customKey(int id) => 'custom.$id';

  /// Id of a free entry, null for a catalog parameter.
  int? get customId =>
      key.startsWith('custom.') ? int.tryParse(key.substring(7)) : null;
}

const _ngMl = [MeasureUnit('ng/mL', 1, 1), MeasureUnit('µg/L', 1, 1)];
const _volume = [MeasureUnit('mL', 1, 0), MeasureUnit('L', 1000, -1)];
const _iuL = [MeasureUnit('UI/L', 1, 0)];
const _gigaL = [MeasureUnit('G/L', 1, 1)];
const _lipid = [MeasureUnit('mmol/L', 1, 2), MeasureUnit('g/L', 2.586, 2)];

/// Every predefined parameter, whatever the transplanted organ.
const catalogParameters = <Parameter>[
  Parameter('creatinine', ParameterKind.lab, [
    MeasureUnit('µmol/L', 1, 0),
    MeasureUnit('mg/dL', 88.42, 2),
  ]),
  Parameter('egfr', ParameterKind.lab, [MeasureUnit('mL/min/1,73 m²', 1, 0)]),
  Parameter('tacrolimus', ParameterKind.lab, _ngMl),
  Parameter('ciclosporin', ParameterKind.lab, _ngMl),
  Parameter('everolimus', ParameterKind.lab, _ngMl),
  Parameter('urea', ParameterKind.lab, [
    MeasureUnit('mmol/L', 1, 1),
    MeasureUnit('g/L', 16.65, 2),
  ]),
  Parameter('potassium', ParameterKind.lab, [MeasureUnit('mmol/L', 1, 1)]),
  Parameter('sodium', ParameterKind.lab, [MeasureUnit('mmol/L', 1, 0)]),
  Parameter('bicarbonate', ParameterKind.lab, [MeasureUnit('mmol/L', 1, 0)]),
  Parameter('calcium', ParameterKind.lab, [
    MeasureUnit('mmol/L', 1, 2),
    MeasureUnit('mg/L', 0.02495, 0),
  ]),
  Parameter('phosphorus', ParameterKind.lab, [
    MeasureUnit('mmol/L', 1, 2),
    MeasureUnit('mg/L', 0.03229, 0),
  ]),
  Parameter('magnesium', ParameterKind.lab, [
    MeasureUnit('mmol/L', 1, 2),
    MeasureUnit('mg/L', 0.04114, 0),
  ]),
  Parameter('uricAcid', ParameterKind.lab, [
    MeasureUnit('µmol/L', 1, 0),
    MeasureUnit('mg/L', 5.948, 1),
  ]),
  Parameter('hemoglobin', ParameterKind.lab, [
    MeasureUnit('g/dL', 1, 1),
    MeasureUnit('g/L', 0.1, 0),
  ]),
  Parameter('leukocytes', ParameterKind.lab, _gigaL),
  Parameter('platelets', ParameterKind.lab, [MeasureUnit('G/L', 1, 0)]),
  Parameter('glucose', ParameterKind.lab, [
    MeasureUnit('mmol/L', 1, 1),
    MeasureUnit('g/L', 5.551, 2),
  ]),
  Parameter('hba1c', ParameterKind.lab, [MeasureUnit('%', 1, 1)]),
  Parameter('cPeptide', ParameterKind.lab, [
    MeasureUnit('nmol/L', 1, 2),
    MeasureUnit('ng/mL', 0.331, 2),
  ]),
  Parameter('lipase', ParameterKind.lab, _iuL),
  Parameter('amylase', ParameterKind.lab, _iuL),
  Parameter('proteinuria', ParameterKind.lab, [MeasureUnit('g/24 h', 1, 2)]),
  Parameter('alt', ParameterKind.lab, _iuL),
  Parameter('ast', ParameterKind.lab, _iuL),
  Parameter('ggt', ParameterKind.lab, _iuL),
  Parameter('alp', ParameterKind.lab, _iuL),
  Parameter('bilirubin', ParameterKind.lab, [
    MeasureUnit('µmol/L', 1, 0),
    MeasureUnit('mg/L', 1.71, 1),
  ]),
  Parameter('prothrombin', ParameterKind.lab, [MeasureUnit('%', 1, 0)]),
  Parameter('albumin', ParameterKind.lab, [MeasureUnit('g/L', 1, 0)]),
  Parameter('crp', ParameterKind.lab, [MeasureUnit('mg/L', 1, 1)]),
  Parameter('ntProBnp', ParameterKind.lab, [MeasureUnit('ng/L', 1, 0)]),
  Parameter('cholesterol', ParameterKind.lab, _lipid),
  Parameter('ldl', ParameterKind.lab, _lipid),
  Parameter('hdl', ParameterKind.lab, _lipid),
  Parameter('triglycerides', ParameterKind.lab, [
    MeasureUnit('mmol/L', 1, 2),
    MeasureUnit('g/L', 1.129, 2),
  ]),
  Parameter('vitaminD', ParameterKind.lab, [
    MeasureUnit('ng/mL', 1, 0),
    MeasureUnit('nmol/L', 0.4006, 0),
  ]),
  Parameter('ferritin', ParameterKind.lab, [MeasureUnit('µg/L', 1, 0)]),
  Parameter('pth', ParameterKind.lab, [MeasureUnit('ng/L', 1, 0)]),
  Parameter('cmvLoad', ParameterKind.lab, [MeasureUnit('UI/mL', 1, 0)]),
  Parameter('bkLoad', ParameterKind.lab, [MeasureUnit('copies/mL', 1, 0)]),
  Parameter('bloodPressure', ParameterKind.vital, [
    MeasureUnit('mmHg', 1, 0),
  ], secondValue: true),
  Parameter('heartRate', ParameterKind.vital, [MeasureUnit('bpm', 1, 0)]),
  Parameter('weight', ParameterKind.vital, [MeasureUnit('kg', 1, 1)]),
  Parameter('temperature', ParameterKind.vital, [MeasureUnit('°C', 1, 1)]),
  Parameter('spo2', ParameterKind.vital, [MeasureUnit('%', 1, 0)]),
  Parameter('fev1', ParameterKind.vital, [MeasureUnit('L', 1, 2)]),
  Parameter('fvc', ParameterKind.vital, [MeasureUnit('L', 1, 2)]),
  Parameter('urineOutput', ParameterKind.vital, _volume, defaultUnit: 1),
  Parameter('fluidIntake', ParameterKind.vital, _volume, defaultUnit: 1),
];

Parameter? catalogParameter(String key) =>
    catalogParameters.where((p) => p.key == key).firstOrNull;

/// Vital signs tracked by default for every organ; they can be removed.
const commonVitals = ['bloodPressure', 'weight', 'temperature'];

const _immunosuppressants = ['tacrolimus', 'ciclosporin', 'everolimus'];

/// Transplanted organ: its [critical] parameters, the ones patients measure or
/// watch themselves, are always tracked; its [usual] ones, mostly followed by
/// the team, are offered, off by default. Everything else is found by search.
enum Organ {
  kidney(
    ['creatinine', 'egfr'],
    [
      ..._immunosuppressants,
      'urineOutput',
      'fluidIntake',
      'proteinuria',
      'urea',
      'potassium',
      'hemoglobin',
      'glucose',
    ],
  ),
  liver(
    ['alt', 'ast', 'bilirubin'],
    [
      ..._immunosuppressants,
      'ggt',
      'alp',
      'prothrombin',
      'albumin',
      'platelets',
      'creatinine',
      'glucose',
    ],
  ),
  heart(
    ['bloodPressure', 'heartRate', 'weight'],
    [
      ..._immunosuppressants,
      'ntProBnp',
      'creatinine',
      'potassium',
      'hemoglobin',
      'ldl',
      'glucose',
    ],
  ),
  lung(
    ['fev1', 'fvc', 'spo2'],
    [
      ..._immunosuppressants,
      'heartRate',
      'crp',
      'creatinine',
      'hemoglobin',
      'glucose',
    ],
  ),
  pancreas(
    ['glucose', 'hba1c'],
    [
      ..._immunosuppressants,
      'cPeptide',
      'lipase',
      'amylase',
      'creatinine',
      'egfr',
    ],
  ),

  /// « Autre greffe »: nothing tracked by default, the user picks.
  other([], _immunosuppressants);

  const Organ(this.critical, this.usual);
  final List<String> critical;
  final List<String> usual;

  static const initial = {Organ.kidney};
}

/// Chosen parameters of a new profile: the common vital signs, plus urine for
/// a kidney (watched closely in the first months). Drinks are offered, off.
List<String> defaultTrackedKeys(Set<Organ> organs) => [
  if (!organs.contains(Organ.other) || organs.length > 1) ...commonVitals,
  if (organs.contains(Organ.kidney)) 'urineOutput',
];

/// Critical parameters of [organs], in order, without duplicates.
List<String> criticalOf(Set<Organ> organs) => {
  for (final o in Organ.values)
    if (organs.contains(o)) ...o.critical,
}.toList();

/// Usual parameters of [organs] that are not critical for any of them.
List<String> usualOf(Set<Organ> organs) {
  final critical = criticalOf(organs).toSet();
  return {
    for (final o in Organ.values)
      if (organs.contains(o))
        for (final k in o.usual)
          if (!critical.contains(k)) k,
  }.toList();
}

/// Tracked parameters: the critical ones of the organs, then the user's choice.
class Tracking {
  Tracking({
    required this.organs,
    this.organChosen = true,
    required List<String> keys,
    required List<Parameter> customs,
  }) : _known = {
         for (final p in [...catalogParameters, ...customs]) p.key: p,
       },
       critical = criticalOf(organs),
       usual = usualOf(organs),
       keys = List.unmodifiable(keys) {
    final all = {...critical, ...keys};
    tracked = [for (final k in all) ?_known[k]];
    addable = [
      for (final p in _known.values)
        if (!all.contains(p.key)) p,
    ];
  }

  final Set<Organ> organs;

  /// False until the user picked the organ (onboarding skipped, or a profile
  /// from before the organs that was not a kidney template).
  final bool organChosen;

  /// Parameters chosen by the user, on top of [critical].
  final List<String> keys;
  final List<String> critical;
  final List<String> usual;
  final Map<String, Parameter> _known;
  late final List<Parameter> tracked;
  late final List<Parameter> addable;

  /// Catalog or free entry, tracked or not (old values stay reachable).
  Parameter? byKey(String key) => _known[key];

  bool isCritical(String key) => critical.contains(key);

  List<Parameter> trackedOf(ParameterKind kind) =>
      tracked.where((p) => p.kind == kind).toList();
}

/// Physiologically possible values in the canonical unit, wide on purpose: they only
/// catch typos (368 for 36,8 °C) and are not reference ranges.
const plausibleRanges = <String, ({double min, double max})>{
  'creatinine': (min: 5, max: 3000),
  'everolimus': (min: 0, max: 100),
  'sodium': (min: 90, max: 200),
  'bicarbonate': (min: 2, max: 60),
  'calcium': (min: 0.5, max: 6),
  'phosphorus': (min: 0.05, max: 10),
  'magnesium': (min: 0.05, max: 10),
  'uricAcid': (min: 10, max: 3000),
  'leukocytes': (min: 0, max: 500),
  'platelets': (min: 0, max: 3000),
  'hba1c': (min: 2, max: 25),
  'cPeptide': (min: 0, max: 30),
  'lipase': (min: 0, max: 50000),
  'amylase': (min: 0, max: 50000),
  'alt': (min: 0, max: 20000),
  'ast': (min: 0, max: 20000),
  'ggt': (min: 0, max: 10000),
  'alp': (min: 0, max: 10000),
  'bilirubin': (min: 0, max: 1500),
  'prothrombin': (min: 1, max: 150),
  'albumin': (min: 5, max: 80),
  'crp': (min: 0, max: 1000),
  'ntProBnp': (min: 0, max: 200000),
  'cholesterol': (min: 0.3, max: 50),
  'ldl': (min: 0.05, max: 40),
  'hdl': (min: 0.05, max: 10),
  'triglycerides': (min: 0.05, max: 100),
  'vitaminD': (min: 1, max: 400),
  'ferritin': (min: 0, max: 100000),
  'pth': (min: 0, max: 10000),
  'cmvLoad': (min: 0, max: 1e10),
  'bkLoad': (min: 0, max: 1e12),
  'heartRate': (min: 20, max: 250),
  'spo2': (min: 40, max: 100),
  'fev1': (min: 0.1, max: 10),
  'fvc': (min: 0.1, max: 12),
  'egfr': (min: 1, max: 200),
  'tacrolimus': (min: 0, max: 100),
  'ciclosporin': (min: 0, max: 3000),
  'urea': (min: 0.5, max: 100),
  'potassium': (min: 1, max: 10),
  'hemoglobin': (min: 2, max: 25),
  'glucose': (min: 0.5, max: 60),
  'proteinuria': (min: 0, max: 50),
  'bloodPressure': (min: 20, max: 300),
  'weight': (min: 1, max: 400),
  'temperature': (min: 30, max: 45),
  'urineOutput': (min: 0, max: 10000),
  'fluidIntake': (min: 0, max: 10000),
};

/// False when [canonical] is outside the plausible range of [key]; free entries
/// only reject negative values.
bool isPlausible(String key, double canonical) {
  if (!canonical.isFinite) return false;
  final r = plausibleRanges[key];
  if (r == null) return canonical >= 0;
  return canonical >= r.min && canonical <= r.max;
}

final _plainDecimal = RegExp(r'^-?(\d+(\.\d*)?|\.\d+)$');

/// Accepts a French decimal comma and spaces between thousands; null when the
/// text is not a plain decimal number (no exponent, NaN or infinity).
double? parseDecimal(String input) {
  final text = input.replaceAll(RegExp(r'\s'), '').replaceAll(',', '.');
  if (!_plainDecimal.hasMatch(text)) return null;
  final value = double.parse(text.endsWith('.') ? '${text}0' : text);
  // Over 308 digits.
  return value.isFinite ? value : null;
}
