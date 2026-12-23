import '../parameters.dart';
import 'layout.dart';
import 'numbers.dart';

/// Why a value read on a lab report deserves a second look. Reading checks
/// only: never a judgement on the result itself.
enum LabFlag {
  /// Unit missing or not one of the parameter's units.
  unknownUnit,

  /// Outside what the body can produce: a misread (lost comma, extra digit).
  impossible,

  /// A letter was read as a digit, or « , » and « . » mixed.
  confusable,

  /// The sample date is in the future.
  futureDate,
}

/// One result found on the page, in the unit printed on it.
class LabReading {
  const LabReading({
    required this.parameter,
    required this.value,
    required this.unit,
    required this.row,
    this.flags = const {},
    this.hint,
  });

  final Parameter parameter;
  final double value;

  /// Matching unit of [parameter]; null when unread or unknown.
  final MeasureUnit? unit;

  /// The row as read, shown next to the value.
  final String row;
  final Set<LabFlag> flags;

  /// A plausible reading when [LabFlag.impossible] (comma moved), for the user.
  final double? hint;

  double? get canonical => unit?.toCanonical(value);
}

class LabReport {
  const LabReport(this.readings, this.sampledAt, this.unread);
  final List<LabReading> readings;

  /// Sample date (« Prélèvement du … »), null when not found.
  final DateTime? sampledAt;

  /// Rows naming a tracked parameter whose value could not be read.
  final List<String> unread;
}

/// Names printed on French lab reports, normalized (see [normalizeText]).
const _aliases = <String, List<String>>{
  'creatinine': ['creatinine', 'creatininemie'],
  'egfr': [
    'dfg',
    'debit de filtration',
    'ckd-epi',
    'ckd epi',
    'mdrd',
    'egfr',
    'filtration glomerulaire',
  ],
  'tacrolimus': ['tacrolimus', 'tacrolemie', 'fk506', 'fk 506'],
  'ciclosporin': ['ciclosporine', 'cyclosporine', 'ciclosporinemie'],
  'urea': ['uree', 'azotemie'],
  'potassium': ['potassium', 'kaliemie'],
  'hemoglobin': ['hemoglobine'],
  'glucose': ['glucose', 'glycemie'],
  'proteinuria': ['proteinurie', 'proteines urinaires'],
};

String normalizeText(String s) => s
    .toLowerCase()
    .replaceAll(RegExp('[éèêë]'), 'e')
    .replaceAll(RegExp('[àâä]'), 'a')
    .replaceAll(RegExp('[îï]'), 'i')
    .replaceAll(RegExp('[ôö]'), 'o')
    .replaceAll(RegExp('[ùûü]'), 'u')
    .replaceAll('ç', 'c')
    .replaceAll('œ', 'oe');

String _unitKey(String s) =>
    normalizeText(s)
        .replaceAll(RegExp(r'\s'), '')
        .replaceAll('u', 'µ')
        .replaceAll('μ', 'µ')
        .replaceAll('²', '2')
        .replaceAll('.', ',');

/// The unit of [p] written in [text], if any.
MeasureUnit? _unitIn(Parameter p, String text) {
  final key = _unitKey(text);
  if (key.isEmpty) return null;
  // Longest symbol first: "mg/dl" must not match inside another unit.
  final units = [...p.units]
    ..sort((a, b) => b.symbol.length.compareTo(a.symbol.length));
  for (final u in units) {
    final s = _unitKey(u.symbol);
    if (key.startsWith(s) || key == s) return u;
  }
  // Slash lost by the OCR: « umolL », « GL ».
  final bare = key.replaceAll('/', '');
  for (final u in units) {
    if (bare.startsWith(_unitKey(u.symbol).replaceAll('/', ''))) return u;
  }
  // eGFR is printed in many ways: mL/min/1,73m², ml/min/1.73 m2, mL/min.
  if (p.key == 'egfr' && key.startsWith('ml/min')) return p.units.first;
  return null;
}

bool _looksLikeUnit(String cell) =>
    RegExp(r'^[µμu]?[a-zA-Z%]{1,4}(/|\s|$)').hasMatch(cell.trim()) &&
    readNumber(cell) == null;

final _date = RegExp(r'(\d{1,2})[/.-](\d{1,2})[/.-](\d{2,4})');

DateTime? _dateIn(String text) {
  final m = _date.firstMatch(text);
  if (m == null) return null;
  var year = int.parse(m.group(3)!);
  if (year < 100) year += 2000;
  final month = int.parse(m.group(2)!);
  final day = int.parse(m.group(1)!);
  if (month < 1 || month > 12 || day < 1 || day > 31) return null;
  final time = RegExp(r'(\d{1,2})\s*[h:]\s*(\d{2})')
      .firstMatch(text.substring(m.end));
  return DateTime(
    year,
    month,
    day,
    time == null ? 0 : int.parse(time.group(1)!) % 24,
    time == null ? 0 : int.parse(time.group(2)!) % 60,
  );
}

/// Reads the tracked results of a lab report from its rows ([rowsOf]). Values
/// stay in the printed unit; nothing is converted or completed silently.
LabReport readLabReport(List<String> rows, {required DateTime now}) {
  DateTime? sampled;
  for (final r in rows) {
    final n = normalizeText(r);
    if (n.contains('prelev') || n.contains('preleve')) {
      sampled = _dateIn(r);
      if (sampled != null) break;
    }
  }
  final readings = <LabReading>[];
  final unread = <String>[];
  final seen = <String>{};
  List<String>? previous;
  for (final row in rows) {
    final cells = row.split(cellSeparator);
    final above = previous;
    final match = _match(cells);
    previous = match == null ? cells : null;
    if (match == null) continue;
    final (parameter, index) = match;
    if (seen.contains(parameter.key)) continue;
    var reading = _readValue(parameter, cells, index, row);
    // Skewed scan: the values of the name sit on the row just above.
    if ((reading == null || reading.unit == null) && above != null) {
      final first = above.first.trim();
      if (readNumber(first.split(' ').first) != null || _looksLikeUnit(first)) {
        final joined = [...cells, ...above];
        reading =
            _readValue(parameter, joined, index, joined.join(cellSeparator)) ??
            reading;
      }
    }
    if (reading == null) {
      unread.add(row.replaceAll(cellSeparator, '  '));
      continue;
    }
    seen.add(parameter.key);
    readings.add(
      sampled != null && sampled.isAfter(now)
          ? LabReading(
              parameter: reading.parameter,
              value: reading.value,
              unit: reading.unit,
              row: reading.row,
              flags: {...reading.flags, LabFlag.futureDate},
              hint: reading.hint,
            )
          : reading,
    );
  }
  return LabReport(readings, sampled, unread);
}

/// Same names, other results (HbA1c, urine creatinine…): never mixed up.
const _otherTests = [
  'glyq',
  'hba1c',
  'urinaire',
  'clairance',
  'ratio',
  'rapport',
];

/// The parameter named at the start of the row (first cell), with its index.
(Parameter, int)? _match(List<String> cells) {
  final n = normalizeText(cells.first);
  for (final MapEntry(:key, :value) in _aliases.entries) {
    for (final alias in value) {
      final at = n.indexOf(alias);
      // The name opens the row: a title or a comment may mention it later.
      if (at < 0 || at > 2) continue;
      if (key != 'proteinuria' && _otherTests.any(n.contains)) return null;
      return (catalogParameter(key)!, 0);
    }
  }
  return null;
}

LabReading? _readValue(
  Parameter p,
  List<String> cells,
  int labelIndex,
  String row,
) {
  ReadNumber? number;
  var unitText = '';
  if (cells.length > labelIndex + 1) {
    // Table: the first numeric cell after the name, then the unit cell.
    for (var i = labelIndex + 1; i < cells.length; i++) {
      final n = readNumber(cells[i]);
      if (n == null) continue;
      number = n;
      final rest = cells[i]
          .trim()
          .substring(cells[i].trim().indexOf(n.text) + n.text.length)
          .replaceAll(RegExp(r'^[\s*HLhB]+(?=\s|$)'), '')
          .trim();
      unitText = rest.isNotEmpty && _looksLikeUnit(rest)
          ? rest
          : (i + 1 < cells.length && _looksLikeUnit(cells[i + 1])
                ? cells[i + 1]
                : '');
      break;
    }
  } else {
    // One line of text: drop the brackets of the name (« CKD-EPI 2009 »).
    final label = cells[labelIndex].replaceAll(RegExp(r'\([^)]*\)'), ' ');
    final m = RegExp(
      r'[:\s]\s*([<>]?\s*[0-9][0-9OolIS]*(?:[.,][0-9OolIS]+)?)\s*\*?\s*([^\s\d][^\s]*)?',
    ).firstMatch(label);
    if (m != null) {
      number = readNumber(m.group(1)!);
      unitText = m.group(2) ?? '';
    }
  }
  if (number == null) return null;
  final unit = _unitIn(p, unitText);
  final flags = <LabFlag>{
    if (unit == null) LabFlag.unknownUnit,
    if (number.fixed) LabFlag.confusable,
  };
  double? hint;
  final canonical = (unit ?? p.units[p.defaultUnit]).toCanonical(number.value);
  if (!isPlausible(p.key, canonical)) {
    flags.add(LabFlag.impossible);
    for (final f in [10, 100, 1000]) {
      if (isPlausible(p.key, canonical / f)) {
        hint = number.value / f;
        break;
      }
    }
  }
  return LabReading(
    parameter: p,
    value: number.value,
    unit: unit,
    row: row.replaceAll(cellSeparator, '  '),
    flags: flags,
    hint: hint,
  );
}
