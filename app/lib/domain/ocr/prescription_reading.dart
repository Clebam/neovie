import '../../data/suggestions.dart';
import '../renewal.dart';
import '../rhythm.dart';
import 'lab_reading.dart' show normalizeText;
import 'layout.dart';
import 'numbers.dart';

/// Why a drug read on a prescription deserves a second look. Reading checks
/// only, never advice on the treatment.
enum DrugFlag {
  /// No drug of the database has this name.
  notInDatabase,

  /// Name close to a database drug, not identical (one or two letters differ).
  approximateName,

  /// This strength does not exist for the drug.
  unknownStrength,

  /// Form written (gélule) differs from the database (comprimé).
  formMismatch,

  /// Dose far from every known strength of the drug.
  unusualDose,

  /// Dose that is not whole units, or not halves of a scored tablet.
  notWholeUnits,

  /// More than six intakes a day.
  tooManyIntakes,

  /// An hour that does not exist (25 h).
  impossibleTime,

  /// A duration over a year.
  longDuration,

  /// A letter read as a digit in a number.
  confusable,

  /// Taken every day but at no written time: the user picks them.
  timesMissing,

  /// Only some days (3 jours par semaine, un jour sur deux): the user picks them.
  someDaysOnly,

  /// The row says two different things (brand and molecule, two strengths):
  /// [DrugReading.choices] holds what to pick from.
  conflict,

  /// The dose changes over time (« puis 15 mg… »): steps to enter by the user,
  /// never filled from the reading.
  tapering,
}

/// A name and strength the user can pick when a row is contradictory.
typedef DrugChoice = ({String name, String? strength});

/// Box of one strength read on the prescription.
typedef ReadBox = ({
  String strength,

  /// Units per box written on the prescription (« Plq/50 »), else the only
  /// size known in the drug database.
  int? size,

  /// Units taken a day, for the number of boxes to propose.
  double? unitsPerDay,
});

/// Prescription-level reading checks.
enum PrescriptionFlag { futureDate, oldDate }

/// When in the day, and how much: units (tablets…) or a dose in mg.
class IntakeMoment {
  const IntakeMoment(this.minutes, {this.units, this.doseMg});
  final int minutes;
  final double? units;
  final double? doseMg;
}

class DrugReading {
  const DrugReading({
    required this.name,
    required this.drug,
    required this.strength,
    required this.form,
    required this.moments,
    required this.durationDays,
    required this.posology,
    required this.flags,
    this.choices = const [],
    this.boxes = const [],
    this.asNeeded = false,
    this.parity,
  });

  /// Name as written.
  final String name;

  /// Matching database entry, null when none.
  final DrugSuggestion? drug;
  final String? strength;
  final String? form;
  final List<IntakeMoment> moments;
  final int? durationDays;

  /// Posology text as read, always shown.
  final String posology;
  final Set<DrugFlag> flags;
  final List<DrugChoice> choices;

  /// One per strength; several when rows of the same drug were merged.
  final List<ReadBox> boxes;

  /// « si besoin », « si douleurs »: no intake, taken when needed.
  final bool asNeeded;

  /// « les jours impairs » / « les jours pairs ».
  final DayParity? parity;
}

class PrescriptionReport {
  const PrescriptionReport(
    this.drugs,
    this.unread,
    this.date,
    this.flags, {
    this.days,
    this.announced,
    this.drugRows = 0,
  });
  final List<DrugReading> drugs;

  /// Days covered by the prescription (« QSP 1 mois » on its own row).
  final int? days;

  /// Number of drugs printed by the prescribing software
  /// (« Nb médicaments prescrits : 8 »).
  final int? announced;

  /// Drug rows read, before rows of the same drug are merged.
  final int drugRows;

  /// Rows not attached to any drug, shown as read.
  final List<String> unread;
  final DateTime? date;
  final Set<PrescriptionFlag> flags;
}

const momentMinutes = {
  'matin': 8 * 60,
  'midi': 12 * 60,
  'soir': 20 * 60,
  'coucher': 22 * 60,
};

const _momentWords = {
  'matin': 'matin',
  'petit dejeuner': 'matin',
  'petit-dejeuner': 'matin',
  'midi': 'midi',
  'dejeuner': 'midi',
  'soir': 'soir',
  'diner': 'soir',
  'coucher': 'coucher',
};

const _mass = r'(?:mg|g|µg|microgrammes?|milligrammes?)';
const _countUnit =
    r'(?:cp|cps|comprimes?|gelules?|capsules?|sachets?|pastilles?|unites?)';
final _strength = RegExp(
  r'(\d+(?:[.,]\d+)?)\s*(mg|g|µg|ui)(?:\s*/\s*(\d+(?:[.,]\d+)?)\s*(mg|g|µg))?\b',
);
const _forms = {
  'gelule': 'gélule',
  'comprime': 'comprimé',
  'capsule': 'capsule',
  'sachet': 'sachet',
  'solution buvable': 'solution buvable',
};

/// Reads the drugs and posologies of a prescription from its rows.
PrescriptionReport readPrescription(
  List<String> rows,
  DrugCatalog catalog, {
  required DateTime now,
}) {
  final drugs = <_Draft>[];
  final unread = <String>[];
  DateTime? date;
  int? days;
  int? announced;
  var closed = false;
  for (final raw in rows) {
    final row = raw.replaceAll(cellSeparator, ' ').trim();
    date ??= _prescriptionDate(row);
    final n = normalizeText(row);
    if (_announced.firstMatch(n) case final m?) {
      announced ??= int.parse(m.group(1)!);
    }
    if (_qspRow.firstMatch(n) case final m?) {
      days = _days(int.parse(m.group(1)!), m.group(2)!);
      continue;
    }
    final head = _drugRow(row, catalog) ?? _drugHead(row, catalog);
    final last = drugs.lastOrNull;
    if (head != null &&
        last != null &&
        !closed &&
        head.drug != null &&
        head.drug == last.drug &&
        _taperMarks.hasMatch(n)) {
      // « puis Prednisone 8 mg du 02/03 au 08/03 »: the plan of the drug above.
      last.posology.add(row);
    } else if (head != null) {
      drugs.add(head);
      closed = false;
    } else if (_endsDrugs.hasMatch(normalizeText(row))) {
      // Lab tests, ALD mention, signature: no longer a posology.
      closed = true;
      unread.add(row);
    } else if (drugs.isNotEmpty && !closed && _isPosology(row)) {
      drugs.last.posology.add(row);
    } else {
      unread.add(row);
    }
  }
  final flags = <PrescriptionFlag>{
    if (date != null && date.isAfter(now)) PrescriptionFlag.futureDate,
    if (date != null && now.difference(date).inDays > 366)
      PrescriptionFlag.oldDate,
  };
  return PrescriptionReport(
    _merged([for (final d in drugs) d.finish(catalog)]),
    unread,
    date,
    flags,
    days: days,
    announced: announced,
    drugRows: drugs.length,
  );
}

final _announced = RegExp(
  r'nb\.?\s*(?:de\s*)?medicaments?\s*prescrits?\s*:?\s*(\d{1,2})\b',
);

final _qspRow = RegExp(
  r'^\W*(?:qsp|[gqo0]sp|quantite suffisante pour)\s*:?\s*(\d+)\s*(jours?|j\b|semaines?|mois|ans?)\W*$',
);

int _days(int count, String unit) =>
    count *
    (unit.startsWith('sem')
        ? 7
        : unit.startsWith('mois')
        ? 30
        : unit.startsWith('an')
        ? 365
        : 1);

/// Words of a dose changing over time.
final _taperMarks = RegExp(
  r"\bpuis\b|\bdu \d{1,2}[/.]\d{1,2}|\ba partir du\b|\bjusqu'?\s*au\b",
);

/// Rows of the same drug in several strengths (« Prograf 5 mg » and « Prograf
/// 1 mg ») become one drug with one box per strength and the doses added up.
List<DrugReading> _merged(List<DrugReading> readings) {
  final result = <DrugReading>[];
  final done = <DrugReading>{};
  for (final r in readings) {
    if (done.contains(r)) continue;
    bool mergeable(DrugReading x) =>
        x.drug != null &&
        !x.asNeeded &&
        x.strength != null &&
        x.moments.isNotEmpty &&
        x.moments.every((m) => m.doseMg != null) &&
        !x.flags.contains(DrugFlag.conflict);
    final same = [
      r,
      if (mergeable(r))
        for (final o in readings)
          if (o != r &&
              !done.contains(o) &&
              mergeable(o) &&
              o.drug == r.drug &&
              o.parity == r.parity &&
              o.boxes.every(
                (b) => r.boxes.every((rb) => rb.strength != b.strength),
              ))
            o,
    ];
    done.addAll(same);
    if (same.length == 1) {
      result.add(r);
      continue;
    }
    final mg = <int, double>{};
    for (final x in same) {
      for (final m in x.moments) {
        mg[m.minutes] = (mg[m.minutes] ?? 0) + m.doseMg!;
      }
    }
    result.add(
      DrugReading(
        name: r.name,
        drug: r.drug,
        strength: [for (final x in same) x.strength!].join(' + '),
        form: r.form,
        moments: [
          for (final e
              in mg.entries.toList()..sort((a, b) => a.key.compareTo(b.key)))
            IntakeMoment(e.key, doseMg: e.value),
        ],
        durationDays: r.durationDays,
        posology: [for (final x in same) x.posology].join(' / '),
        flags: {for (final x in same) ...x.flags},
        boxes: [for (final x in same) ...x.boxes],
        parity: r.parity,
      ),
    );
  }
  return result;
}

DateTime? _prescriptionDate(String row) {
  // « Le 15/03/2026 », not the birth date « née le 01/01/1970 ».
  final m =
      RegExp(
        r'\b(?:le|ie|1e|fait le)\s+(\d{1,2})[/.](\d{1,2})[/.](\d{4})\b',
        caseSensitive: false,
      ).allMatches(row).where((m) {
        final before = row.substring(0, m.start).toLowerCase();
        return !RegExp(r'n[ée](?:\(e\)|e)?\s*$').hasMatch(before);
      }).firstOrNull;
  if (m == null) return null;
  final month = int.parse(m.group(2)!);
  final day = int.parse(m.group(1)!);
  if (month < 1 || month > 12 || day < 1 || day > 31) return null;
  return DateTime(int.parse(m.group(3)!), month, day);
}

final _endsDrugs = RegExp(
  r'^(bilan|analyses?|examens?|prise de sang|ald\b|renouvel|prescription|'
  r'signature|dr\b|docteur)',
);

bool _isPosology(String row) {
  final n = normalizeText(row);
  return RegExp(r'\d').hasMatch(n) ||
      _momentWords.keys.any(n.contains) ||
      RegExp(r'\b(par jour|qsp|pendant|fois|semaine)\b').hasMatch(n);
}

class _Draft {
  _Draft(
    this.name,
    this.drug,
    this.approximate,
    this.line, {
    this.readStrength,
    this.readForm,
    this.boxSize,
    this.choices = const [],
  });
  final String name;
  final DrugSuggestion? drug;
  final bool approximate;

  /// The drug row after the name: strength, form, sometimes the posology.
  final String line;
  final posology = <String>[];

  /// Read on the whole row by [_drugRow]; else taken from [line].
  final String? readStrength;
  final String? readForm;
  final int? boxSize;
  final List<DrugChoice> choices;

  DrugReading finish(DrugCatalog catalog) {
    final n = normalizeText(line);
    final m = _strength.firstMatch(n);
    final strength = readStrength ?? (m == null ? null : _strengthText(m));
    final writtenForm =
        readForm ??
        _forms.entries
            .where((e) => n.contains(e.key))
            .map((e) => e.value)
            .firstOrNull;
    final variant = strength == null ? null : _variantOf(drug, strength);
    final flags = <DrugFlag>{
      if (choices.isNotEmpty) DrugFlag.conflict,
      if (drug == null) DrugFlag.notInDatabase,
      if (approximate) DrugFlag.approximateName,
      if (drug != null && strength != null && variant == null)
        DrugFlag.unknownStrength,
      if (variant != null && writtenForm != null && variant.form != writtenForm)
        DrugFlag.formMismatch,
    };
    // Posology on the drug row itself, after the form or the strength.
    final rest = readStrength != null
        ? n
        : m == null
        ? ''
        : n.substring(m.end);
    final restPosology = writtenForm == null
        ? rest
        : rest.replaceFirst(
            RegExp(r'^[^,;]*?' + normalizeText(writtenForm)),
            '',
          );
    final text = [
      if (_isPosology(restPosology) && restPosology.trim().length > 3)
        restPosology.replaceAll(RegExp(r'^[\s(,;-]+'), ''),
      ...posology,
    ].join(' ').trim();
    final parsed = _posology(normalizeText(text));
    flags.addAll(parsed.flags);
    final strengthMg = massInMg(strength);
    final scored = variant?.scored;
    final moments = [
      for (final mo in parsed.moments)
        IntakeMoment(
          mo.minutes,
          units:
              mo.units ??
              (mo.doseMg != null && strengthMg != null
                  ? mo.doseMg! / strengthMg
                  : null),
          doseMg:
              mo.doseMg ??
              (mo.units != null && strengthMg != null
                  ? mo.units! * strengthMg
                  : null),
        ),
    ];
    for (final mo in moments) {
      if (mo.units case final u?) {
        final halves = u * 2;
        final whole = (u - u.round()).abs() < 1e-6;
        final half = (halves - halves.round()).abs() < 1e-6;
        if (!whole && (!half || scored == false)) {
          flags.add(DrugFlag.notWholeUnits);
        }
      }
      if (mo.doseMg case final mg?) {
        final usual = drug == null
            ? const <double>[]
            : catalog.usualStrengthsMg(drug!.name);
        if (usual.isNotEmpty &&
            usual.every((r) => mg / r < 0.25 || mg / r > 20)) {
          flags.add(DrugFlag.unusualDose);
        }
      }
    }
    final finalStrength = variant?.strength ?? strength;
    final sizes = variant?.boxSizes ?? const <int>[];
    final perDay = moments.every((mo) => mo.units != null)
        ? moments.fold<double>(0, (sum, mo) => sum + mo.units!)
        : null;
    return DrugReading(
      name: name,
      drug: drug,
      strength: finalStrength,
      form: variant?.form ?? writtenForm ?? drug?.form,
      moments: parsed.asNeeded ? const [] : moments,
      durationDays: parsed.days,
      posology: text,
      flags: flags,
      choices: choices,
      boxes: [
        if (finalStrength != null)
          (
            strength: finalStrength,
            size: boxSize ?? (sizes.length == 1 ? sizes.single : null),
            unitsPerDay: parsed.asNeeded || perDay == 0 ? null : perDay,
          ),
      ],
      asNeeded: parsed.asNeeded,
      parity: parsed.parity,
    );
  }
}

/// « NON SUBSTITUABLE (MTE) - », numbering, bullets before the drug.
final _rowPrefix = RegExp(
  r'^\s*(?:\d{1,2}\s*[).°-]|[-•*])?\s*'
  r'(?:non[\s-]*substituable\s*(?:\((?:mte|efg|cif)\))?\s*[-–:]?\s*)?',
  caseSensitive: false,
);

final _word = RegExp(r"[A-Za-zÀ-ÿ][A-Za-zÀ-ÿ'\-]*");

/// « Plq/50 », « Plq/5x10 (50) », « Film/8 », « boîte de 30 ».
final _boxSize = RegExp(
  r'\b(?:plq|plaq\w*|bte|boite|fl|flacon|film|tube|etui|pot)\s*(?:/|de)\s*'
  r'(\d{1,3})(?:\s*x\s*(\d{1,3}))?(?:\s*\(\s*(\d{1,3})\s*\))?',
);

/// Abbreviated forms of the prescribing software (« gél », « cpr pell »).
const _formWords = {
  r'\bgel(?:ules?)?\b': 'gélule',
  r'\b(?:cpr?s?|comprimes?)\b': 'comprimé',
  r'\bcapsules?\b': 'capsule',
  r'\bsachets?\b': 'sachet',
  r'\bsolution buvable\b': 'solution buvable',
};

/// A drug row read for its key facts wherever they are: brand, molecule,
/// strength, form, box size. The brand in brackets (« [PROGRAF 5 mg Gél
/// Plq/50] ») wins; a brand of another molecule, or two different strengths,
/// are offered as choices. Null when no brand or molecule of the database is
/// written with a strength.
_Draft? _drugRow(String row, DrugCatalog catalog) {
  final text = row
      .replaceFirst(_rowPrefix, '')
      .replaceAllMapped(
        RegExp(r'(?<=[A-Za-zÀ-ÿ])[015](?=[A-Za-zÀ-ÿ])'),
        (m) => const {'0': 'O', '1': 'I', '5': 'S'}[m[0]]!,
      );
  final open = text.indexOf('[');
  final close = open < 0 ? -1 : text.indexOf(']', open);
  final bracketEnd = open < 0 ? -1 : (close < 0 ? text.length : close);
  bool inBracket(int at) => open >= 0 && at > open && at < bracketEnd;

  final words = _word.allMatches(text).toList();
  final brands = <(DrugSuggestion, bool, String)>[];
  final molecules = <(DrugSuggestion, bool, String)>[];
  for (var i = 0; i < words.length; i++) {
    for (var k = 4; k >= 1; k--) {
      if (i + k > words.length) continue;
      final span = words.sublist(i, i + k);
      var adjacent = true;
      for (var j = 1; j < span.length; j++) {
        final gap = text.substring(span[j - 1].end, span[j].start);
        if (gap.trim().isNotEmpty) adjacent = false;
      }
      if (!adjacent) continue;
      final name = span.map((w) => w[0]).join(' ');
      if (name.length < 4) continue;
      final inside = inBracket(span.first.start);
      if (catalog.brandNamed(name) case final b?) {
        brands.add((b, inside, name));
        i += k - 1;
        break;
      }
      if (catalog.moleculeNamed(name) case final m?) {
        molecules.add((m, inside, name));
        i += k - 1;
        break;
      }
    }
  }
  final brandRead = brands.where((b) => b.$2).firstOrNull ?? brands.firstOrNull;
  final moleculeRead =
      molecules.where((m) => !m.$2).firstOrNull ?? molecules.firstOrNull;
  final brand = brandRead?.$1;
  final molecule = moleculeRead?.$1;
  final drug = brand ?? molecule;
  if (drug == null) return null;

  final n = normalizeText(text);
  final strengths = [
    for (final m in _strength.allMatches(n))
      (text: _strengthText(m), at: m.start, mass: m.group(2) != 'ui'),
  ];
  if (strengths.isEmpty && open < 0) return null;
  final inside = strengths.where((s) => inBracket(s.at)).toList();
  final outside = strengths.where((s) => !inBracket(s.at)).toList();
  // « SULFAMETHOXAZOLE 400 mg + TRIMETHOPRIME 80 mg »: one combined strength.
  String? combined;
  if (outside.length >= 2 &&
      n.substring(outside[0].at, outside[1].at).contains('+')) {
    combined = '${outside[0].text}/${outside[1].text}';
  }
  final written = combined ?? outside.firstOrNull?.text;
  final strength = inside.firstOrNull?.text ?? written;

  final choices = <DrugChoice>[];
  String label(DrugSuggestion d) => d.name;
  if (brand != null &&
      molecule != null &&
      brand != molecule &&
      !normalizeText(brand.inn).contains(normalizeText(molecule.inn))) {
    choices.addAll([
      (name: label(brand), strength: strength),
      (name: label(molecule), strength: written ?? strength),
    ]);
  } else if (inside.isNotEmpty &&
      written != null &&
      _variantOf(drug, written)?.strength !=
          _variantOf(drug, inside.first.text)?.strength &&
      written.replaceAll(' ', '') != inside.first.text.replaceAll(' ', '')) {
    choices.addAll([
      (name: label(drug), strength: inside.first.text),
      (name: label(drug), strength: written),
    ]);
  }

  final form = [
    for (final MapEntry(:key, :value) in _formWords.entries)
      if (RegExp(key).firstMatch(n) case final m?) (at: m.start, form: value),
  ]..sort((a, b) => a.at.compareTo(b.at));
  final box = _boxSize.firstMatch(n);
  final size = box == null
      ? null
      : int.tryParse(box.group(3) ?? '') ??
            (box.group(2) == null
                ? int.parse(box.group(1)!)
                : int.parse(box.group(1)!) * int.parse(box.group(2)!));
  final after = close >= 0
      ? text.substring(close + 1)
      : strengths.isEmpty
      ? ''
      : text.substring(
          // The posology starts after the last strength of the row.
          _posAfter(text, n, strengths.last.at),
        );
  return _Draft(
    (brandRead ?? moleculeRead)!.$3,
    drug,
    false,
    after,
    readStrength: strength,
    readForm: form.firstOrNull?.form,
    boxSize: size,
    choices: choices,
  );
}

/// Index in [text] just after the strength starting at [at] in its
/// normalized copy [n] (same length: accents are replaced one for one).
int _posAfter(String text, String n, int at) {
  final m = _strength.matchAsPrefix(n, at);
  return m == null ? text.length : m.end.clamp(0, text.length);
}

String _strengthText(RegExpMatch m) {
  String unit(String u) => u == 'ui' ? 'UI' : u;
  final first = '${m.group(1)!.replaceAll('.', ',')} ${unit(m.group(2)!)}';
  if (m.group(3) == null) return first;
  return '$first/${m.group(3)!.replaceAll('.', ',')} ${unit(m.group(4)!)}';
}

/// A drug row: optional numbering, a name, then a strength. The name must be in
/// the database, or be followed by a mass strength (then flagged unknown).
_Draft? _drugHead(String row, DrugCatalog catalog) {
  final numbered = row.replaceFirst(
    RegExp(r'^\s*(?:\d{1,2}\s*[).°-]|[-•*])\s*'),
    '',
  );
  // Digits inside a word are OCR mistakes for letters (PR0GRAF).
  final stripped = numbered.replaceAllMapped(
    RegExp(r'(?<=[A-Za-zÀ-ÿ])[015](?=[A-Za-zÀ-ÿ])'),
    (m) => const {'0': 'O', '1': 'I', '5': 'S'}[m[0]]!,
  );
  final fixed = stripped != numbered;
  final m = RegExp(
    r"^([A-Za-zÀ-ÿ][A-Za-zÀ-ÿ'\-]*(?:\s+[A-Za-zÀ-ÿ][A-Za-zÀ-ÿ'\-]*){0,3})",
  ).firstMatch(stripped);
  if (m == null) return null;
  final words = m.group(1)!.split(RegExp(r'\s+'));
  final after = stripped.substring(m.end);
  final hasStrength = RegExp(r'^\s*\d+(?:[.,]\d+)?\s*' + _mass + r'\b')
      .hasMatch(normalizeText(after));
  for (var k = words.length; k >= 1; k--) {
    final name = words.take(k).join(' ');
    if (name.length < 4) continue;
    final rest = '${words.skip(k).join(' ')} $after';
    final exact = catalog.find(name);
    if (exact != null) return _Draft(name, exact, fixed, rest);
  }
  if (!hasStrength) return null;
  final name = words.join(' ');
  final close = _closest(name, catalog);
  return _Draft(name, close, close != null, after);
}

/// A database drug whose name differs by one or two letters (OCR errors).
DrugSuggestion? _closest(String name, DrugCatalog catalog) {
  final n = normalizeText(name);
  if (n.length < 5) return null;
  DrugSuggestion? best;
  var bestDistance = n.length >= 8 ? 3 : 2;
  for (final s in catalog.search(n.substring(0, 3))) {
    for (final candidate in {normalizeText(s.name), normalizeText(s.inn)}) {
      final d = _distance(n, candidate);
      if (d < bestDistance) {
        bestDistance = d;
        best = s;
      }
    }
  }
  return best;
}

int _distance(String a, String b) {
  var previous = List<int>.generate(b.length + 1, (i) => i);
  for (var i = 1; i <= a.length; i++) {
    final current = [i, ...List.filled(b.length, 0)];
    for (var j = 1; j <= b.length; j++) {
      final cost = a[i - 1] == b[j - 1] ? 0 : 1;
      current[j] = [
        previous[j] + 1,
        current[j - 1] + 1,
        previous[j - 1] + cost,
      ].reduce((x, y) => x < y ? x : y);
    }
    previous = current;
  }
  return previous[b.length];
}

typedef _Quantity = ({int at, double? units, double? doseMg, bool fixed});

const _numberWords = {
  'un': 1.0,
  'une': 1.0,
  'deux': 2.0,
  'trois': 3.0,
  'demi': 0.5,
};

List<_Quantity> _quantities(String n) {
  final result = <_Quantity>[];
  var skipUntil = -1;
  for (final m in RegExp(
    r'(\d+(?:[.,]\d+)?|½|\bune?\b|\bdeux\b|\btrois\b|\bdemi\b)\s*((?:' +
        _mass +
        r'|' +
        _countUnit +
        r')\b)?(?![\d/])',
  ).allMatches(n)) {
    if (m.start < skipUntil) continue;
    var q = _quantity(m);
    if (q == null) continue;
    // « 1 comprimé et demi », « 1 et demi »: one half more.
    final half = RegExp(r'^\s*(?:(?:' + _countUnit + r')\b\s*)?et\s+demie?\b')
        .firstMatch(n.substring(m.end));
    if (half != null && q.units != null) {
      q = (at: q.at, units: q.units! + 0.5, doseMg: null, fixed: q.fixed);
      skipUntil = m.end + half.end;
    }
    result.add(q);
  }
  return result;
}

_Quantity? _quantity(RegExpMatch m) {
  final token = m.group(1)!;
  final unit = m.group(2);
  final after = m.end < m.input.length ? m.input.substring(m.end) : '';
  // « 12 heures », « 3 jours par semaine », « QSP 1 mois », « 8 h »: not a quantity.
  if (RegExp(r'^\s*(h\b|heures?|jours?|semaines?|mois|ans?|fois|%)')
      .hasMatch(after)) {
    return null;
  }
  final before = m.input.substring(0, m.start);
  if (RegExp(r'(qsp|pendant|a|tous les|toutes les)\s*$').hasMatch(before)) {
    return null;
  }
  final read = token == '½'
      ? (value: 0.5, text: token, fixed: false)
      : _numberWords.containsKey(token)
      ? (value: _numberWords[token]!, text: token, fixed: false)
      : readNumber(token);
  if (read == null) return null;
  if (unit == null && !_numberWords.containsKey(token) && read.value > 20) {
    return null;
  }
  final isMass = unit != null && RegExp('^$_mass\$').hasMatch(unit);
  final factor = switch (unit) {
    'g' => 1000.0,
    'µg' || 'microgramme' || 'microgrammes' => 0.001,
    _ => 1.0,
  };
  return (
    at: m.start,
    units: isMass ? null : read.value,
    doseMg: isMass ? read.value * factor : null,
    fixed: read.fixed,
  );
}

typedef _Parsed = ({
  List<IntakeMoment> moments,
  int? days,
  Set<DrugFlag> flags,
  bool asNeeded,
  DayParity? parity,
});

final _asNeeded = RegExp(
  r'\b(?:si besoin|si necessaire|si douleurs?|si fievre|en cas de (?:douleurs?|fievre|besoin)|a la demande)\b',
);

final _tapering = RegExp(
  r'\bpuis\b[^.]{0,60}?\d+(?:[.,]\d+)?\s*(?:mg|g\b|cp|comprimes?|gelules?)|'
  r'\b(?:diminu\w*|decroissan\w*|degressi\w*|paliers?|schema)\b',
);

/// The variant of [strength], combinations in any order (« 800 mg/160 mg »).
DrugVariant? _variantOf(DrugSuggestion? drug, String strength) {
  if (drug == null) return null;
  final exact = drug.variant(strength);
  if (exact != null) return exact;
  Set<String> parts(String s) =>
      s.split('/').map((p) => p.replaceAll(' ', '').toLowerCase()).toSet();
  final wanted = parts(strength);
  if (wanted.length < 2) return null;
  return drug.variants
      .where((v) => parts(v.strength).containsAll(wanted))
      .firstOrNull;
}

_Parsed _posology(String text) {
  // QSP misread on photos: « GSP », « OSP ».
  // « 7,5 mg/j », « 5 mg/24 h »: a daily dose, not a ratio.
  final n = text
      .replaceAll(RegExp(r'\b[gqo0]sp\b'), 'qsp')
      .replaceAll(RegExp(r'\s*/\s*(?:j|jour|24\s*h)\b'), ' par jour');
  final flags = <DrugFlag>{};
  int? days;
  final duration = RegExp(
    r'(?:qsp|pendant|durant|quantite suffisante pour)\s*(\d+)\s*(jours?|j\b|semaines?|mois|ans?)',
  ).firstMatch(n);
  if (duration != null) {
    days = _days(int.parse(duration.group(1)!), duration.group(2)!);
    if (days > 366) flags.add(DrugFlag.longDuration);
  }
  final parity = RegExp(r'\bjours? impairs?\b').hasMatch(n)
      ? DayParity.odd
      : RegExp(r'\bjours? pairs?\b').hasMatch(n)
      ? DayParity.even
      : null;
  final asNeeded = _asNeeded.hasMatch(n);
  if (_tapering.hasMatch(n)) flags.add(DrugFlag.tapering);
  if (parity == null &&
      RegExp(
        r'jours? par semaine|jour sur deux|tous les \d+ jours|lundi|mardi|mercredi|jeudi|vendredi|samedi|dimanche|/\s*sem',
      ).hasMatch(n)) {
    flags.add(DrugFlag.someDaysOnly);
  }
  final quantities = _quantities(n);
  if (quantities.any((q) => q.fixed)) flags.add(DrugFlag.confusable);

  var moments = <IntakeMoment>[];
  // « 1-0-1 », « 1 - 1/2 - 1 », « 1-0-0-1 » (matin, midi, soir, coucher).
  final grid = RegExp(
    r'(?<![\d/])(\d(?:[.,]5)?|½)\s*-\s*(\d(?:[.,]5)?|½)\s*-\s*(\d(?:[.,]5)?|½)(?:\s*-\s*(\d(?:[.,]5)?|½))?(?![\d/])',
  ).firstMatch(n);
  if (grid != null) {
    final slots = grid.group(4) == null
        ? ['matin', 'midi', 'soir']
        : ['matin', 'midi', 'soir', 'coucher'];
    for (final (i, slot) in slots.indexed) {
      final t = grid.group(i + 1)!;
      final v = t == '½' ? 0.5 : double.parse(t.replaceAll(',', '.'));
      if (v > 0) moments.add(IntakeMoment(momentMinutes[slot]!, units: v));
    }
  }

  // Explicit hours: « à 8 h et 20 h », « 8h30 ».
  if (moments.isEmpty) {
    final hours = [
      for (final m in RegExp(r'\b(\d{1,2})\s*h\s*(\d{2})?\b').allMatches(n))
        (
          h: int.parse(m.group(1)!),
          min: int.parse(m.group(2) ?? '0'),
          at: m.start,
        ),
    ];
    if (hours.any((h) => h.h > 23 || h.min > 59)) {
      flags.add(DrugFlag.impossibleTime);
    }
    final valid = [
      for (final h in hours)
        if (h.h <= 23 && h.min <= 59) h,
    ];
    if (valid.isNotEmpty) {
      moments = _assign([
        for (final h in valid) (at: h.at, minutes: h.h * 60 + h.min),
      ], quantities);
    }
  }

  // Moment words: « 3 mg le matin et 3 mg le soir », « 2 comprimés matin et soir ».
  if (moments.isEmpty) {
    final found = <({int at, int minutes})>[];
    for (final MapEntry(:key, :value) in _momentWords.entries) {
      for (final m in RegExp('\\b$key\\b').allMatches(n)) {
        if (found.any((f) => (f.at - m.start).abs() < 4)) continue;
        found.add((at: m.start, minutes: momentMinutes[value]!));
      }
    }
    found.sort((a, b) => a.at.compareTo(b.at));
    final distinct = <({int at, int minutes})>[];
    for (final f in found) {
      if (!distinct.any((d) => d.minutes == f.minutes)) distinct.add(f);
    }
    if (distinct.isNotEmpty) moments = _assign(distinct, quantities);
  }

  final timesPerDay = RegExp(r'(\d+)\s*fois\s*par\s*jour').firstMatch(n);
  final perDay = RegExp(
    r'(\d+(?:[.,]\d+)?)\s*(?:' +
        _countUnit +
        r'|' +
        _mass +
        r')?\s*(?:par jour|/\s*j(?:our)?\b|par 24)',
  ).hasMatch(n);
  if (moments.length > 6 ||
      (timesPerDay != null && int.parse(timesPerDay.group(1)!) > 6)) {
    flags.add(DrugFlag.tooManyIntakes);
  }
  if (!asNeeded &&
      moments.isEmpty &&
      (perDay || timesPerDay != null || quantities.isNotEmpty)) {
    flags.add(DrugFlag.timesMissing);
  }
  if (asNeeded) flags.remove(DrugFlag.tooManyIntakes);
  return (
    moments: moments,
    days: days,
    flags: flags,
    asNeeded: asNeeded,
    parity: parity,
  );
}

/// Gives each time the quantity written just before it (« 3 mg le matin »), or
/// the shared one written before the first (« 2 comprimés matin et soir »).
List<IntakeMoment> _assign(
  List<({int at, int minutes})> times,
  List<_Quantity> quantities,
) {
  final result = <IntakeMoment>[];
  _Quantity? shared;
  var previous = -1;
  for (final t in times) {
    final own = quantities
        .where((q) => q.at > previous && q.at < t.at)
        .lastOrNull;
    if (own != null) shared = own;
    final q = own ?? shared;
    result.add(IntakeMoment(t.minutes, units: q?.units, doseMg: q?.doseMg));
    previous = t.at;
  }
  // A quantity written after the only time (« le matin : 1 comprimé »).
  if (result.length == 1 &&
      result.single.units == null &&
      result.single.doseMg == null) {
    final after = quantities.where((q) => q.at > times.single.at).firstOrNull;
    if (after != null) {
      return [
        IntakeMoment(
          times.single.minutes,
          units: after.units,
          doseMg: after.doseMg,
        ),
      ];
    }
  }
  return result;
}
