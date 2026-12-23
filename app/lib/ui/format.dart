import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import '../domain/appointments.dart';
import '../domain/breakdown.dart';
import '../domain/day.dart';
import '../domain/parameters.dart';
import '../domain/renewal.dart';
import '../l10n/app_localizations.dart';
import 'zone_names.dart';

String hhmm(int minutes) =>
    '${(minutes ~/ 60).toString().padLeft(2, '0')}:${(minutes % 60).toString().padLeft(2, '0')}';

String timeOf(DateTime d) => hhmm(d.hour * 60 + d.minute);

/// Short French weekday name, Monday = 0.
String shortWeekday(int index) =>
    DateFormat.E('fr').format(DateTime(2024, 1, 1 + index)).replaceAll('.', '');

/// Full French weekday name, Monday = 0.
String weekdayName(int index) =>
    DateFormat.EEEE('fr').format(DateTime(2024, 1, 1 + index));

String weekdaysSummary(
  AppLocalizations l10n,
  int weekdays, {
  bool full = false,
}) => weekdays == everyDay
    ? l10n.everyDay
    : [
        for (var i = 0; i < 7; i++)
          if (weekdays & (1 << i) != 0) full ? weekdayName(i) : shortWeekday(i),
      ].join(', ');

/// Rhythm and dates of an intake: "Un jour sur deux à partir du 10/12 · jusqu'au 16/12".
String scheduleSummary(
  AppLocalizations l10n, {
  required int weekdays,
  int? everyDays,
  int? everyMonths,
  DayParity? parity,
  DateTime? startOn,
  DateTime? endOn,
  DateTime? today,
  bool fullNames = false,
}) {
  final now = today == null ? null : dateOf(today);
  final rhythm = switch ((everyDays, everyMonths, startOn)) {
    _ when parity == DayParity.odd => l10n.rhythmOddDays,
    _ when parity == DayParity.even => l10n.rhythmEvenDays,
    (_, final m?, final s?) => l10n.everyNMonths(m, s.day),
    (final d?, _, final s?) => [
      l10n.everyNDays(d),
      if (now == null || s.isAfter(now)) l10n.fromDate(shortDate(s)),
    ].join(' '),
    _ => weekdaysSummary(l10n, weekdays, full: fullNames),
  };
  return [
    rhythm,
    if (startOn != null &&
        (parity != null || (everyDays == null && everyMonths == null)) &&
        (now == null || startOn.isAfter(now)))
      l10n.fromDate(shortDate(startOn)),
    if (endOn != null)
      now != null && endOn.isBefore(now)
          ? l10n.intakeEnded(shortDate(endOn))
          : l10n.untilDate(shortDate(endOn)),
  ].join(' · ');
}

String rhythmSummary(
  AppLocalizations l10n,
  Rhythm r, {
  DateTime? today,
  bool fullNames = false,
}) => scheduleSummary(
  l10n,
  weekdays: r.weekdays,
  everyDays: r.everyDays,
  everyMonths: r.everyMonths,
  parity: r.parity,
  startOn: r.startOn,
  endOn: r.endOn,
  today: today,
  fullNames: fullNames,
);

/// Rhythm of a drug line when it is not every day, null otherwise.
String? lineRhythm(AppLocalizations l10n, IntakeDrug line, {DateTime? today}) {
  final r = Rhythm.of(line);
  return r.isDaily ? null : rhythmSummary(l10n, r, today: today);
}

/// "1 comprimé à 08:00, un jour sur deux"; the rhythm is in brackets when the
/// drug has [several] doses.
String doseWithRhythm(
  AppLocalizations l10n, {
  required String dose,
  required int minutes,
  required IntakeDrug line,
  required DateTime today,
  required bool several,
}) {
  final at = l10n.doseAtTime(dose, hhmm(minutes));
  final r = Rhythm.of(line);
  if (r.isDaily) return at;
  final summary = rhythmSummary(
    l10n,
    r,
    today: today,
    fullNames: true,
  ).replaceAll(' · ', ', ');
  final rhythm = summary[0].toLowerCase() + summary.substring(1);
  return several ? '$at ($rhythm)' : '$at, $rhythm';
}

/// "12/03/2026".
String fullDate(DateTime day) => DateFormat('dd/MM/y', 'fr').format(day);

/// "03/03/2027": dates are always written in digits, with the zeros.
String shortDate(DateTime day) => fullDate(day);

/// "Décembre 2026".
String monthYear(DateTime month) {
  final s = DateFormat('MMMM y', 'fr').format(month);
  return s[0].toUpperCase() + s.substring(1);
}

String longDate(DateTime day) {
  final s = midSentenceDate(day);
  return s[0].toUpperCase() + s.substring(1);
}

/// "vendredi 18/12/2026", lower case for use inside a sentence.
String midSentenceDate(DateTime day) =>
    DateFormat('EEEE dd/MM/y', 'fr').format(day);

/// Names an occurrence everywhere it is mentioned: "Matin, lundi 07/12/2026 08:00".
String intakeReference(
  AppLocalizations l10n,
  IntakeWithDrugs intake,
  DateTime scheduled,
) => l10n.intakeReference(
  intake.intake.label,
  midSentenceDate(scheduled),
  zonedTime(l10n, scheduled, intake.home),
);

String levelLabel(AppLocalizations l10n, ReminderLevel level) =>
    switch (level) {
      ReminderLevel.simple => l10n.levelSimple,
      ReminderLevel.repeat => l10n.levelRepeat,
      ReminderLevel.alarm => l10n.levelAlarm,
    };

String levelDetail(AppLocalizations l10n, ReminderLevel level) =>
    switch (level) {
      ReminderLevel.simple => l10n.levelSimpleDetail,
      ReminderLevel.repeat => l10n.levelRepeatDetail,
      ReminderLevel.alarm => l10n.levelAlarmDetail,
    };

String drugLabel(Drug m) => m.name;

/// "Prograf 5 mg": the drug and the strength of one of its boxes.
String boxLabel(Drug drug, DrugBox box) => [
  drug.name,
  if (box.strength case final s? when s.isNotEmpty) nbspUnits(s),
].join(' ');

final _numberSpaceUnit = RegExp(r'(\d) +(?=[\p{L}%])', unicode: true);

/// Display form of a typed amount: non-breaking space between number and unit ("8 mg").
String nbspUnits(String text) =>
    text.replaceAllMapped(_numberSpaceUnit, (m) => '${m[1]}\u00a0');

/// Select key of the ARB form messages for a countable form stored in the database.
const _formKeys = {
  'comprimé': 'tablet',
  'gélule': 'gelcap',
  'capsule': 'capsule',
  'sachet': 'sachet',
};

/// ARB select key of [form]: tablet, gelcap, capsule, sachet or other.
String formKey(String? form) => _formKeys[form] ?? 'other';

/// "gélule" / "gélules" for countable forms, else "unité" / "unités".
String unitsWord(AppLocalizations l10n, String? form, num count) {
  final key = _formKeys[form] ?? 'other';
  return count >= 2 ? l10n.formUnits(key) : l10n.formUnit(key);
}

/// What is written on the box: "Gélules de 5 mg", "Gélules", or the strength alone.
String boxContentLabel(AppLocalizations l10n, String? form, String strength) {
  final s = strength.trim();
  if (_formKeys[form] case final key?) {
    final plural = l10n.formUnits(key);
    final title = '${plural[0].toUpperCase()}${plural.substring(1)}';
    return s.isEmpty ? title : l10n.boxContent(title, nbspUnits(s));
  }
  return s.isEmpty ? (form ?? '–') : nbspUnits(s);
}

/// Unit picker label for a bare number: "gélule(s)", or "unité(s)".
String boxUnitLabel(AppLocalizations l10n, String? form) =>
    l10n.formUnitMaybePlural(_formKeys[form] ?? 'other');

/// "2" → "2 gélules" with the drug's form; any other dose is shown as typed.
String doseLabel(AppLocalizations l10n, String dose, Drug drug) {
  final n = leadingNumber(dose);
  if (n == null || n.rest.isNotEmpty) return nbspUnits(dose);
  return '${dose.trim()}\u00a0${unitsWord(l10n, drug.form, n.value)}';
}

/// "1 gélule de 5 mg + 2 gélules de 1 mg" when the form is countable,
/// else "1 × 5 mg + 2 × 1 mg".
String unitsDetailLabel(
  AppLocalizations l10n,
  String? form,
  Iterable<BoxPart> parts,
) {
  if (!_formKeys.containsKey(form)) return nbspUnits(detailLabel(parts));
  // "1 comprimé et demi", "2 comprimés et demi"; "½ comprimé" stays.
  String units(double n) {
    final whole = n.floor();
    if (whole >= 1 && n - whole == 0.5) {
      return '$whole\u00a0${unitsWord(l10n, form, whole)} ${l10n.andAHalf}';
    }
    return '${formatUnits(n)}\u00a0${unitsWord(l10n, form, n)}';
  }

  return [
    for (final p in parts)
      if (p.units > 0)
        switch (p.box.strength?.trim()) {
          final s? when s.isNotEmpty => l10n.unitsOfStrength(
            units(p.units),
            nbspUnits(s),
          ),
          _ => units(p.units),
        },
  ].join(' + ');
}

/// Dose of an intake line with its breakdown when it adds something:
/// "8 mg (1 gélule de 5 mg + 3 gélules de 1 mg)", "2 gélules".
String lineDoseLabel(
  AppLocalizations l10n,
  String dose,
  Drug drug,
  List<BoxPart> parts,
) {
  final base = doseLabel(l10n, dose, drug);
  return switch (breakdownLabel(l10n, dose, drug.form, parts)) {
    final detail? => '$base ($detail)',
    null => base,
  };
}

/// Box breakdown of a dose when it adds something
/// ("1 gélule de 5 mg + 2 gélules de 1 mg"), else null.
String? breakdownLabel(
  AppLocalizations l10n,
  String dose,
  String? form,
  List<BoxPart> parts,
) => parts.isEmpty || (parts.length == 1 && countDose(dose) != null)
    ? null
    : unitsDetailLabel(l10n, form, parts);

/// Builds [builder] with the data, or a spinner / error text.
Widget asyncView<T extends Object>(
  BuildContext context,
  AsyncValue<T> value,
  Widget Function(T data) builder,
) => switch (value) {
  AsyncValue<T>(:final value?) => builder(value),
  AsyncValue(:final error?) => Center(
    child: Text(AppLocalizations.of(context).error('$error')),
  ),
  _ => const Center(child: CircularProgressIndicator()),
};

String parameterLabel(AppLocalizations l10n, Parameter p) =>
    p.label ??
    switch (p.key) {
      'creatinine' => l10n.paramCreatinine,
      'egfr' => l10n.paramEgfr,
      'tacrolimus' => l10n.paramTacrolimus,
      'ciclosporin' => l10n.paramCiclosporin,
      'urea' => l10n.paramUrea,
      'potassium' => l10n.paramPotassium,
      'hemoglobin' => l10n.paramHemoglobin,
      'glucose' => l10n.paramGlucose,
      'proteinuria' => l10n.paramProteinuria,
      'bloodPressure' => l10n.paramBloodPressure,
      'weight' => l10n.paramWeight,
      'temperature' => l10n.paramTemperature,
      'urineOutput' => l10n.paramUrineOutput,
      'fluidIntake' => l10n.paramFluidIntake,
      'everolimus' => l10n.paramEverolimus,
      'sodium' => l10n.paramSodium,
      'bicarbonate' => l10n.paramBicarbonate,
      'calcium' => l10n.paramCalcium,
      'phosphorus' => l10n.paramPhosphorus,
      'magnesium' => l10n.paramMagnesium,
      'uricAcid' => l10n.paramUricAcid,
      'leukocytes' => l10n.paramLeukocytes,
      'platelets' => l10n.paramPlatelets,
      'hba1c' => l10n.paramHba1c,
      'cPeptide' => l10n.paramCPeptide,
      'lipase' => l10n.paramLipase,
      'amylase' => l10n.paramAmylase,
      'alt' => l10n.paramAlt,
      'ast' => l10n.paramAst,
      'ggt' => l10n.paramGgt,
      'alp' => l10n.paramAlp,
      'bilirubin' => l10n.paramBilirubin,
      'prothrombin' => l10n.paramProthrombin,
      'albumin' => l10n.paramAlbumin,
      'crp' => l10n.paramCrp,
      'ntProBnp' => l10n.paramNtProBnp,
      'cholesterol' => l10n.paramCholesterol,
      'ldl' => l10n.paramLdl,
      'hdl' => l10n.paramHdl,
      'triglycerides' => l10n.paramTriglycerides,
      'vitaminD' => l10n.paramVitaminD,
      'ferritin' => l10n.paramFerritin,
      'pth' => l10n.paramPth,
      'cmvLoad' => l10n.paramCmvLoad,
      'bkLoad' => l10n.paramBkLoad,
      'heartRate' => l10n.paramHeartRate,
      'spo2' => l10n.paramSpo2,
      'fev1' => l10n.paramFev1,
      'fvc' => l10n.paramFvc,
      _ => p.key,
    };

/// « A, B et C ».
String joinAnd(AppLocalizations l10n, List<String> names) => names.length < 2
    ? names.join()
    : '${names.sublist(0, names.length - 1).join(', ')}'
          '${l10n.listAnd}${names.last}';

String organLabel(AppLocalizations l10n, Organ o) => switch (o) {
  Organ.kidney => l10n.organKidney,
  Organ.liver => l10n.organLiver,
  Organ.heart => l10n.organHeart,
  Organ.lung => l10n.organLung,
  Organ.pancreas => l10n.organPancreas,
  Organ.other => l10n.organOther,
};

String organsLabel(AppLocalizations l10n, Set<Organ> organs) => [
  for (final o in Organ.values)
    if (organs.contains(o)) organLabel(l10n, o),
].join(' + ');

/// Other names people search for, on top of the displayed one.
const _searchAliases = <String, String>{
  'egfr': 'débit filtration glomérulaire clairance',
  'glucose': 'glucose sucre',
  'hba1c': 'hémoglobine glyquée',
  'spo2': 'oxygène oxymètre',
  'fev1': 'souffle',
  'fvc': 'souffle capacité vitale',
  'heartRate': 'pouls',
  'bloodPressure': 'pression',
  'leukocytes': 'globules blancs',
  'platelets': 'thrombocytes',
  'hemoglobin': 'globules rouges',
  'crp': 'protéine c réactive inflammation',
  'ggt': 'ggt gamma glutamyl',
  'alt': 'transaminases',
  'ast': 'transaminases',
  'pth': 'parathyroïde',
  'cmvLoad': 'cytomégalovirus pcr',
  'bkLoad': 'polyomavirus pcr',
  'urineOutput': 'urines',
  'fluidIntake': 'boire eau',
};

String _fold(String s) => s
    .toLowerCase()
    .replaceAll(RegExp('[éèêë]'), 'e')
    .replaceAll(RegExp('[àâä]'), 'a')
    .replaceAll(RegExp('[îï]'), 'i')
    .replaceAll(RegExp('[ôö]'), 'o')
    .replaceAll(RegExp('[ûüù]'), 'u')
    .replaceAll('ç', 'c')
    .replaceAll('œ', 'oe');

/// True when every word of [query] is in the name or another name of [p].
bool parameterMatches(AppLocalizations l10n, Parameter p, String query) {
  final text = _fold(
    '${parameterLabel(l10n, p)} ${_searchAliases[p.key] ?? ''}',
  );
  return _fold(query).split(RegExp(r'\s+')).every(text.contains);
}

/// French decimal comma; negative [decimals]: up to 3, trailing zeros dropped.
String formatDecimal(double value, int decimals) {
  var s = value.toStringAsFixed(decimals < 0 ? 3 : decimals);
  if (decimals < 0 && s.contains('.')) {
    s = s.replaceFirst(RegExp(r'\.?0+$'), '');
  }
  return s.replaceAll('.', ',');
}

/// "120/80 mmHg", "1,25 mg/dL": canonical values shown in [unit].
String measurementText(Parameter p, MeasureUnit unit, Measurement m) {
  String v(double x) => formatDecimal(unit.fromCanonical(x), unit.decimals);
  final value = p.secondValue && m.value2 != null
      ? '${v(m.value)}/${v(m.value2!)}'
      : v(m.value);
  return unit.symbol.isEmpty ? value : '$value\u00a0${unit.symbol}';
}

/// "07/12/2026 08:00".
String shortDateTime(DateTime d) => '${fullDate(d)} ${timeOf(d)}';

String appointmentKindLabel(AppLocalizations l10n, AppointmentKind k) =>
    switch (k) {
      AppointmentKind.followUp => l10n.kindFollowUp,
      AppointmentKind.bloodTest => l10n.kindBloodTest,
      AppointmentKind.exam => l10n.kindExam,
    };

/// Title when given, otherwise the kind.
String appointmentLabel(AppLocalizations l10n, Appointment a) =>
    switch (a.title?.trim()) {
      final t? when t.isNotEmpty => t,
      _ => appointmentKindLabel(l10n, a.kind),
    };

/// "mer. 09/12/2026 08:15".
String appointmentWhen(DateTime d) =>
    '${DateFormat('EEE dd/MM/y', 'fr').format(d)} ${timeOf(d)}';

/// "7 j", "24 h" (a single day reads better in hours), "30 min".
String offsetLabel(int minutes) => minutes % (24 * 60) == 0 && minutes > 24 * 60
    ? '${minutes ~/ (24 * 60)}\u00a0j'
    : minutes % 60 == 0
    ? '${minutes ~/ 60}\u00a0h'
    : '$minutes\u00a0min';

final _elidingStart = RegExp(
  r'^[aeiouhàâäéèêëîïôöùûüœæ]',
  caseSensitive: false,
);

/// Select value of the ARB "elision" placeholders: 'yes' when "de" becomes "d'"
/// before [word] (vowel or h: "d'Advagraf", "d'unités"), else 'other'.
String elision(String word) =>
    _elidingStart.hasMatch(word.trimLeft()) ? 'yes' : 'other';

/// "V 11": weekday initial and day of month, for a week grid header.
String weekdayDay(DateTime d) =>
    '${DateFormat('EEEEE', 'fr').format(d).toUpperCase()} ${d.day}';

/// "14/12".
String dayMonth(DateTime d) => DateFormat('dd/MM', 'fr').format(d);

/// Day relative to today: « Aujourd'hui », « Hier », « Dans 3 jours »…
String relativeDay(AppLocalizations l10n, int offset) => switch (offset) {
  0 => l10n.today,
  -1 => l10n.yesterday,
  -2 => l10n.dayBeforeYesterday,
  1 => l10n.tomorrow,
  2 => l10n.dayAfterTomorrow,
  < 0 => l10n.daysAgo(-offset),
  _ => l10n.relativeInDays(offset),
};

/// « Prise de médicaments d'hier, mardi 22/12 »; null when [day] is today.
String? intakeDayLabel(AppLocalizations l10n, DateTime day, DateTime now) {
  final name = DateFormat('EEEE dd/MM', 'fr').format(day);
  return switch (daysBetween(now, day)) {
    0 => null,
    -1 => l10n.intakeOfYesterday(name),
    1 => l10n.intakeOfTomorrow(name),
    _ => l10n.intakeOfDay(name),
  };
}

/// "ven. 18/12 08:15".
String shortWeekdayDate(DateTime d) =>
    '${DateFormat('EEE dd/MM', 'fr').format(d)} ${timeOf(d)}';
