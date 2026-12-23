import '../appointments.dart';
import 'lab_reading.dart' show normalizeText;
import 'layout.dart';

/// Points the user must look at before saving a read appointment.
enum AppointmentFlag { timeMissing, farFuture, relativeDate }

/// One appointment found on a convocation: date and time, kind guessed from
/// the words around it, title and place when printed.
class AppointmentReading {
  AppointmentReading({
    required this.at,
    required this.kind,
    required this.row,
    this.title,
    this.place,
    this.fasting = false,
    this.note,
    this.flags = const {},
  });

  /// Time at 00:00 when [AppointmentFlag.timeMissing].
  final DateTime at;
  final AppointmentKind kind;
  final String? title;
  final String? place;

  /// « À jeun » printed on the sheet.
  final bool fasting;

  /// Instruction printed with the appointment (« merci d'apporter… »).
  final String? note;

  /// Row the date was read on, shown to compare.
  final String row;
  final Set<AppointmentFlag> flags;
}

class AppointmentSheet {
  const AppointmentSheet(this.appointments, this.unread);
  final List<AppointmentReading> appointments;

  /// Rows not used, shown as read.
  final List<String> unread;
}

const _months = {
  'janv': 1,
  'fev': 2,
  'mars': 3,
  'avr': 4,
  'mai': 5,
  'juin': 6,
  'juil': 7,
  'aout': 8,
  'sept': 9,
  'oct': 10,
  'nov': 11,
  'dec': 12,
};

final _numericDate = RegExp(
  r'\b(\d{1,2})\s?[/.-]\s?(\d{1,2})\s?[/.-]\s?(\d{4}|\d{2})\b',
);
final _textDate = RegExp(
  r'\b(\d{1,2})(?:er)?\s+(janv(?:ier)?|fev(?:rier)?|mars|avr(?:il)?|mai|juin|juil(?:let)?|aout|sept(?:embre)?|oct(?:obre)?|nov(?:embre)?|dec(?:embre)?)\.?\s+(\d{4})\b',
);
final _time = RegExp(r'\b([01]?\d|2[0-3])\s*(?:heures?|h|:)\s*([0-5]\d)?\b');

/// « demain à 14h15 » (Doctolib reminders): days after the reading.
final _relativeDay = RegExp(r"\b(apres-demain|demain|aujourd.hui)\b");

int _relativeOffset(String word) => word.startsWith('apres')
    ? 2
    : word.startsWith('demain')
    ? 1
    : 0;

/// Dates that are not the appointment: birth, edition, letter.
const _notAppointment = [
  'naissance',
  'ne le',
  'nee le',
  'ne(e) le',
  'ddn',
  'edite le',
  'imprime le',
  'fait le',
  'edition',
  'emis le',
  'courrier du',
  'redige le',
];

const _bloodWords = [
  'prise de sang',
  'bilan sanguin',
  'bilan biologique',
  'prelevement',
  'laboratoire',
  'analyses',
  'tacrolemie',
];

const _examWords = [
  'echographie',
  'echo-doppler',
  'doppler',
  'scanner',
  'irm',
  'radiographie',
  'radio',
  'biopsie',
  'scintigraphie',
  'endoscopie',
  'coloscopie',
  'fibroscopie',
  'electrocardiogramme',
  'ecg',
  'mammographie',
  'densitometrie',
  'imagerie',
  'examen',
];

const _titleWords = [
  'consultation',
  'rendez-vous de',
  'rendez-vous avec',
  'hopital de jour',
  'nephrologie',
  'transplantation',
  'greffe',
  'cardiologie',
  'dermatologie',
  'urologie',
  'ophtalmologie',
  'gynecologie',
  'endocrinologie',
  'infectiologie',
  'dentaire',
  'dr',
  'docteur',
  'nephrologue',
  'cardiologue',
  'dermatologue',
  'urologue',
  'medecin',
  ..._bloodWords,
  ..._examWords,
];

/// Place words that win over a kind word (« Clinique… – Imagerie »).
const _establishments = [
  'hopital',
  'chu',
  'centre hospitalier',
  'clinique',
  'cabinet',
];

const _placeWords = [
  'hopital',
  'chu',
  'centre hospitalier',
  'clinique',
  'batiment',
  'bat.',
  'etage',
  'porte',
  'service de',
  'dans le service',
  'salle',
  'niveau',
  'hall',
  'aile',
  'pavillon',
  'cabinet',
];

final _address = RegExp(
  r'^\d{1,4}\s*(bis|ter)?,?\s*(rue|avenue|av\.|boulevard|bd|place|allee|chemin|route|quai|impasse|cours)\b',
);
final _postcode = RegExp(r'\b\d{5}\s+[a-z]');
final _phone = RegExp(r'\d{2}[ .]?\d{2}[ .]?\d{2}[ .]?\d{2}[ .]?\d{2}');

bool _has(String norm, List<String> words) => words.any(norm.contains);

/// Names the kind of appointment.
bool _says(String t) =>
    _has(t, _bloodWords) ||
    _hasWord(t, _examWords) ||
    t.contains('consultation');

/// [words] as whole words: « ne le » is not in « semaine le ».
bool _hasWord(String norm, List<String> words) => words.any(
  (w) => RegExp('(^|[^a-z])${RegExp.escape(w)}(\$|[^a-z])').hasMatch(norm),
);

typedef _Found = ({DateTime day, int start, int end});

/// The date, or null when [day] does not exist in that month (« 31/04 »).
DateTime? _date(int year, int month, int day) {
  if (month < 1 || month > 12 || day < 1) return null;
  final d = DateTime(year, month, day);
  return d.month == month && d.day == day ? d : null;
}

List<_Found> _datesIn(String norm, DateTime now) {
  final found = <_Found>[];
  for (final m in _numericDate.allMatches(norm)) {
    // « 02.12.27.33.44 »: a phone number, not a date. A date with slashes
    // stays a date even right after a phone number (« …67.11 18/12/2026 »).
    final slashes = norm.substring(m.start, m.end).contains('/');
    if (!slashes &&
        (RegExp(r'^\s?[ .]\d{2}').hasMatch(norm.substring(m.end)) ||
            RegExp(r'\d{2}[ .]\s?$').hasMatch(norm.substring(0, m.start)))) {
      continue;
    }
    var year = int.parse(m.group(3)!);
    // « 12/03/52 »: 1952 rather than a date 26 years ahead.
    if (year < 100) year += 2000 + year > now.year + 2 ? 1900 : 2000;
    final day = _date(year, int.parse(m.group(2)!), int.parse(m.group(1)!));
    if (day == null) continue;
    found.add((day: day, start: m.start, end: m.end));
  }
  for (final m in _textDate.allMatches(norm)) {
    final month = _months.entries
        .firstWhere((e) => m.group(2)!.startsWith(e.key))
        .value;
    final day = _date(int.parse(m.group(3)!), month, int.parse(m.group(1)!));
    if (day == null) continue;
    found.add((day: day, start: m.start, end: m.end));
  }
  if (found.isEmpty) {
    for (final m in _relativeDay.allMatches(norm)) {
      final day = DateTime(
        now.year,
        now.month,
        now.day + _relativeOffset(m.group(1)!),
      );
      found.add((day: day, start: m.start, end: m.end));
    }
  }
  return found;
}

/// First time in [text] outside the date spans; « 14h » reads 14:00.
(int, int)? _timeIn(String text, [List<_Found> dates = const []]) {
  for (final m in _time.allMatches(text)) {
    if (dates.any((d) => m.start < d.end && m.end > d.start)) continue;
    final colon = text.substring(m.start, m.end).contains(':');
    if (colon && m.group(2) == null) continue;
    // « à jeun depuis 6 heures », « dans 2 h »: a duration, not a time.
    if (RegExp(r'(depuis|pendant|dans|avant|apres)\s*$')
        .hasMatch(text.substring(0, m.start))) {
      continue;
    }
    return (int.parse(m.group(1)!), int.parse(m.group(2) ?? '0'));
  }
  return null;
}

// Whole words: « infirmière » is not an « IRM ».
AppointmentKind _kindIn(String norm) => _has(norm, _bloodWords)
    ? AppointmentKind.bloodTest
    : _hasWord(norm, _examWords)
    ? AppointmentKind.exam
    : AppointmentKind.followUp;

final _cleanDate = RegExp(
  r'(\b(lundi|mardi|mercredi|jeudi|vendredi|samedi|dimanche)\b\s*)?'
  r'(\b\d{1,2}\s?[/.-]\s?\d{1,2}\s?[/.-]\s?\d{2,4}\b'
  r'|\b\d{1,2}(er)?\s+[a-zéû]+\.?\s+\d{4}\b)'
  r'(\s*(à|a)?\s*\d{1,2}\s*[h:]\s*\d{0,2})?',
  caseSensitive: false,
);

/// [text] without its dates, times and filler words; null when nothing is left.
String? _cleanTitle(String text) {
  var t = text
      .replaceAll(cellSeparator, ' ')
      .replaceAll(_cleanDate, ' ')
      .replaceAll(
        RegExp(
          r'\b\d{1,2}\s*(?:h|:|heures?)\s*\d{0,2}\b',
          caseSensitive: false,
        ),
        ' ',
      )
      .replaceAll(_relativeDay, ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
  // Filler words at the start only: « Rendez-vous : échographie… ».
  final filler = RegExp(
    r'^(convocation|vous avez|rendez-vous|rdv|rappel|puis|le|la|du|à|a|pour|votre|demain)(?=[\s:,.\-–]|$)',
    caseSensitive: false,
  );
  final trailing = RegExp(
    r'(?<=[\s,])(le|du|à|a|pour|au)$',
    caseSensitive: false,
  );
  for (var before = ''; before != t;) {
    before = t;
    t = t
        .replaceAll(RegExp(r'^[\s:,.\-–]+|[\s:,.\-–]+$'), '')
        .replaceFirst(filler, '')
        .replaceFirst(trailing, '');
  }
  if (t.length < 4) return null;
  t = t[0].toUpperCase() + t.substring(1);
  return t.length > 100 ? t.substring(0, 100) : t;
}

bool _isPlace(String norm) =>
    !_phone.hasMatch(norm) &&
    !norm.contains('@') &&
    !norm.contains('www') &&
    !RegExp(r'\b(tel|fax)\b').hasMatch(norm) &&
    (_hasWord(norm, _placeWords) ||
        _address.hasMatch(norm) ||
        _postcode.hasMatch(norm));

/// A cell holding only a date (« - 18/12/2026 », « Vendredi 18 décembre 2026 : »).
final _dateHeading = RegExp(
  r'^[\s\-–•*]*(?:(?:lundi|mardi|mercredi|jeudi|vendredi|samedi|dimanche)\s+)?'
  r'(?:le\s+)?([\d/.\- ]{6,12}|\d{1,2}(?:er)?\s+[a-z]+\.?\s+\d{4})\s*:?\s*$',
);

/// « A 7h15 pour bilan sanguin… », « à 11h00 : rdv médical » (« Zh15 »: 7h15).
final _timeLine = RegExp(
  r'^[\s\-–•*]*(?:a\s*)?([01]?\d|2[0-3])\s*(?:h\s*([0-5]\d)?|:\s*([0-5]\d))\s*(?:pour|:|-|–)?\s*(.*)$',
);

/// Sheets listing dates, each followed by its times: « 18/12/2026 » then « A
/// 7h15 pour bilan sanguin » and « A 9h00 pour le rdv avec… ». One appointment
/// per time line, its reason as title, a bracketed instruction as note. Read
/// cell by cell: a side column (phone numbers, names) is never mixed in. Null
/// when the sheet is not laid out that way.
AppointmentSheet? _readByHeadings(List<String> rows, DateTime now) {
  final cells = [
    for (final r in rows)
      [
        for (final c in r.split(cellSeparator))
          if (c.trim().isNotEmpty) c.trim(),
      ],
  ];
  final today = DateTime(now.year, now.month, now.day);
  final used = <int>{};
  final found = <(int, AppointmentReading)>[];
  DateTime? day;
  for (final (i, row) in cells.indexed) {
    for (final cell in row) {
      final norm = normalizeText(cell)
          .replaceAll(RegExp(r'\bz(?=h\d{2})'), '7');
      if (_dateHeading.hasMatch(norm) || _headingBeforeTimes(cells, i, norm)) {
        final dates = _datesIn(norm, now);
        if (dates.length == 1) {
          day = dates.single.day;
          used.add(i);
        }
        continue;
      }
      final m = _timeLine.firstMatch(norm);
      // A time alone (« 08:30 » in a table cell) is not a time line.
      if (m == null ||
          day == null ||
          day.isBefore(today) ||
          m.group(4)!.trim().isEmpty) {
        continue;
      }
      used.add(i);
      // The reason as printed (accents kept), after the time.
      final start = cell.length - m.group(4)!.length;
      var reason = cell.substring(start.clamp(0, cell.length)).trim();
      // « (merci d'apporter un échantillon » ends on the next row: « d'urine) ».
      if (reason.contains('(') &&
          !reason.contains(')') &&
          i + 1 < cells.length) {
        final end = cells[i + 1].lastOrNull;
        if (end != null && end.endsWith(')') && !end.contains('(')) {
          reason = '$reason $end';
          used.add(i + 1);
        }
      }
      final bracket = RegExp(r'\(([^()]*)\)?\s*$').firstMatch(reason);
      final note = bracket?.group(1)?.trim();
      final title = _reasonTitle(
        bracket == null ? reason : reason.substring(0, bracket.start),
      );
      final at = DateTime(
        day.year,
        day.month,
        day.day,
        int.parse(m.group(1)!),
        int.parse(m.group(2) ?? m.group(3) ?? '0'),
      );
      final reasonNorm = normalizeText(reason);
      found.add((
        i,
        AppointmentReading(
          at: at,
          kind: _kindIn(reasonNorm),
          title: title,
          fasting: reasonNorm.contains('a jeun'),
          note: note == null || note.isEmpty
              ? null
              : note[0].toUpperCase() + note.substring(1),
          row: cell,
          flags: {
            if (at.isAfter(DateTime(now.year + 2, now.month, now.day)))
              AppointmentFlag.farFuture,
          },
        ),
      ));
    }
  }
  if (found.isEmpty) return null;

  // The place printed after the appointments (« Dans le service NEPH »), else
  // the sheet header.
  final norms = [
    for (final r in rows) normalizeText(r.replaceAll(cellSeparator, ' ')),
  ];
  final last = found.last.$1;
  bool placeRow(int j) =>
      !used.contains(j) &&
      _isPlace(norms[j]) &&
      _datesIn(norms[j], now).isEmpty &&
      !norms[j].contains('annulation');
  var placeRows = [
    for (var j = last + 1; j < rows.length; j++)
      if (placeRow(j)) j,
  ];
  if (placeRows.isEmpty) {
    placeRows = [
      for (var j = 0; j < found.first.$1; j++)
        if (placeRow(j)) j,
    ].take(3).toList();
  }
  used.addAll(placeRows);
  var place = [
    for (final j in placeRows) rows[j].replaceAll(cellSeparator, ' ').trim(),
  ].join(', ');
  if (place.length > 200) place = place.substring(0, 200).trimRight();

  return AppointmentSheet(
    [
      for (final (_, a) in found)
        AppointmentReading(
          at: a.at,
          kind: a.kind,
          title: a.title,
          place: place.isEmpty ? null : place,
          fasting: a.fasting,
          note: a.note,
          row: a.row,
          flags: a.flags,
        ),
    ]..sort((a, b) => a.at.compareTo(b.at)),
    [
      for (final (i, r) in rows.indexed)
        if (!used.contains(i) && r.trim().isNotEmpty)
          r.replaceAll(cellSeparator, ' ').trim(),
    ],
  );
}

/// A cell with one date and no time (« Programme du jeudi 4 février 2027 »)
/// followed by a time line.
bool _headingBeforeTimes(List<List<String>> cells, int i, String norm) {
  if (i + 1 >= cells.length || cells[i + 1].isEmpty) return false;
  if (_numericDate.allMatches(norm).length +
          _textDate.allMatches(norm).length !=
      1) {
    return false;
  }
  final dates = _numericDate.firstMatch(norm) ?? _textDate.firstMatch(norm)!;
  if (_timeIn(norm.substring(dates.end)) != null) return false;
  final next = normalizeText(cells[i + 1].first);
  return _timeLine.hasMatch(next) && _datesIn(next, DateTime(0)).isEmpty;
}

/// « le rdv médical » → « Rendez-vous médical ».
String? _reasonTitle(String reason) {
  var t = reason
      .replaceFirst(
        RegExp(r"^(le|la|les|un|une|l')\s*", caseSensitive: false),
        '',
      )
      .replaceAll(RegExp(r'\brdv\b', caseSensitive: false), 'rendez-vous')
      .replaceAll(RegExp(r'[\s:,.\-–]+$'), '')
      .trim();
  if (t.length < 3) return null;
  t = t[0].toUpperCase() + t.substring(1);
  return t.length > 100 ? t.substring(0, 100) : t;
}

/// Reads the appointments of a convocation from its rows ([rowsOf]). Only
/// dates from today on are kept: the others are the letter's own dates.
AppointmentSheet readAppointmentSheet(
  List<String> rows, {
  required DateTime now,
}) {
  final byHeadings = _readByHeadings(rows, now);
  if (byHeadings == null) return _readBySentences(rows, now);
  // A sheet mixing both: « … une échographie le 10/03/2027 à 14h00 ».
  final rest = _readBySentences(byHeadings.unread, now);
  final extra = [
    for (final a in rest.appointments)
      if (!a.flags.contains(AppointmentFlag.timeMissing) &&
          !byHeadings.appointments.any((b) => b.at == a.at))
        a,
  ];
  if (extra.isEmpty) return byHeadings;
  return AppointmentSheet(
    [...byHeadings.appointments, ...extra]
      ..sort((a, b) => a.at.compareTo(b.at)),
    [
      for (final r in byHeadings.unread)
        if (!extra.any((a) => a.row == r)) r,
    ],
  );
}

AppointmentSheet _readBySentences(List<String> rows, DateTime now) {
  final texts = [for (final r in rows) r.replaceAll(cellSeparator, ' ').trim()];
  final norms = [for (final t in texts) normalizeText(t)];
  final whole = norms.join('\n');
  final today = DateTime(now.year, now.month, now.day);
  final used = <int>{};
  final placeRows = [
    for (final (i, n) in norms.indexed)
      if (_isPlace(n) &&
          (!_says(n) || _hasWord(n, _establishments)) &&
          _datesIn(n, now).isEmpty)
        i,
  ];

  // A table « Date | Heure | Motif | Lieu »: title and place from their column.
  final header = norms.indexWhere(
    (n) =>
        RegExp(r'^date\b').hasMatch(n) &&
        RegExp(r'\b(motif|lieu)\b').hasMatch(n),
  );
  final columns = header < 0
      ? const <String>[]
      : [
          for (final c in rows[header].split(cellSeparator))
            normalizeText(c).trim(),
        ];
  if (header >= 0) used.add(header);
  String? column(int row, String name) {
    final at = columns.indexOf(name);
    final cells = rows[row].split(cellSeparator);
    if (row <= header || at < 0 || cells.length != columns.length) return null;
    final c = cells[at].trim();
    return c.isEmpty ? null : c;
  }

  final readings = <AppointmentReading>[];
  for (final (i, norm) in norms.indexed) {
    if (_hasWord(norm, _notAppointment)) continue;
    final dates = _datesIn(norm, now)..sort((a, b) => a.start - b.start);
    for (final (k, d) in dates.indexed) {
      if (d.day.isBefore(today)) continue;
      // The part of the row that belongs to this date only.
      final localEnd = k + 1 < dates.length ? dates[k + 1].start : norm.length;
      final local = norm.substring(k == 0 ? 0 : dates[k - 1].end, localEnd);
      var time = _timeIn(norm.substring(d.end, localEnd));
      time ??= dates.length == 1 ? _timeIn(norm, dates) : null;
      // The time on the next row, or after a « Heure » label row.
      for (var j = i + 1; time == null && j <= i + 2 && j < norms.length; j++) {
        final next = norms[j];
        if (RegExp(r'^\s*heure\s*:?\s*$').hasMatch(next)) {
          used.add(j);
          continue;
        }
        if (next.contains('heure') ||
            RegExp(r'^\s*(a\s*)?\d{1,2}\s*[h:]').hasMatch(next)) {
          time = _timeIn(next, _datesIn(next, now));
          if (time != null) used.add(j);
        }
        break;
      }
      final at = DateTime(
        d.day.year,
        d.day.month,
        d.day.day,
        time?.$1 ?? 0,
        time?.$2 ?? 0,
      );
      if (readings.any((r) => r.at == at)) continue;
      used.add(i);

      final near = [
        for (var j = i - 3; j <= i + 3; j++)
          if (j >= 0 && j < norms.length) j,
      ]..sort((a, b) => (a - i).abs().compareTo((b - i).abs()));
      final nearText = [for (final j in near) norms[j]].join('\n');

      // Nearest row naming the appointment; another dated row belongs to its own date.
      String? title;
      int? titleRow;
      for (final j in near) {
        if (!_hasWord(norms[j], _titleWords) || placeRows.contains(j)) {
          continue;
        }
        if (j != i && _datesIn(norms[j], now).isNotEmpty) continue;
        title = _cleanTitle(texts[j]);
        if (title != null) {
          titleRow = j;
          used.add(j);
          break;
        }
      }
      if (column(i, 'motif') case final motif?) {
        title = _cleanTitle(motif);
        titleRow = i;
      }
      final named = titleRow == null ? '' : norms[titleRow];
      final kind = _says(local)
          ? _kindIn(local)
          : _says(named)
          ? _kindIn(named)
          : _says(nearText)
          ? _kindIn(nearText)
          : _kindIn(whole);
      final fasting =
          '$local\n$named'.contains('a jeun') ||
          (!_has(whole, ['consultation']) && whole.contains('a jeun'));

      // The sheet header: hospital, service, building, address.
      final places = placeRows.take(3);
      used.addAll(places);
      var place = column(i, 'lieu') ?? places.map((j) => texts[j]).join(', ');
      if (place.length > 200) place = place.substring(0, 200).trimRight();

      readings.add(
        AppointmentReading(
          at: at,
          kind: kind,
          title: title,
          place: place.isEmpty
              ? null
              : place.length > 200
              ? place.substring(0, 200)
              : place,
          fasting: fasting,
          row: texts[i],
          flags: {
            if (time == null) AppointmentFlag.timeMissing,
            if (!_numericDate.hasMatch(norm) &&
                !_textDate.hasMatch(norm) &&
                _relativeDay.hasMatch(norm))
              AppointmentFlag.relativeDate,
            if (at.isAfter(DateTime(now.year + 2, now.month, now.day)))
              AppointmentFlag.farFuture,
          },
        ),
      );
    }
  }
  readings.sort((a, b) => a.at.compareTo(b.at));
  return AppointmentSheet(readings, [
    for (final (i, t) in texts.indexed)
      if (!used.contains(i) && t.isNotEmpty) t,
  ]);
}
