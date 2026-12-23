/// What a drug box DataMatrix (GS1) says: the box identity, and the expiry and
/// batch printed for information. The serial number is not kept.
class BoxCode {
  const BoxCode({required this.cip13, this.expiry, this.batch});

  /// French box code (CIP13), from the GTIN (AI 01) or a plain EAN-13.
  final String cip13;

  /// Last valid day (AI 17); « 00 » as the day means the end of the month.
  final DateTime? expiry;
  final String? batch;
}

const _gs = '\u001d';

/// Variable-length application identifiers end at a GS separator (FNC1) or at
/// the end of the data; fixed ones have a known length.
const _fixedLengths = {'01': 14, '17': 6, '11': 6, '15': 6, '16': 6};
const _variable = {'10', '21', '240', '710', '711', '712', '713', '714'};

/// Reads a scanned code: a GS1 DataMatrix (with or without its « ]d2 » prefix,
/// separators as GS or as written « `<GS>` » / « \x1d ») or a plain 13-digit code.
/// Returns null when no valid French box code is found: never a guess.
BoxCode? parseBoxCode(String raw) {
  var data = raw
      .trim()
      .replaceAll('<GS>', _gs)
      .replaceAll(r'\x1d', _gs)
      .replaceAll(r'\u001d', _gs);
  if (data.startsWith(']d2') || data.startsWith(']C1')) {
    data = data.substring(3);
  }
  if (data.startsWith(_gs)) data = data.substring(1);

  if (RegExp(r'^\d{13}$').hasMatch(data)) {
    return validCip13(data) ? BoxCode(cip13: data) : null;
  }

  String? gtin;
  DateTime? expiry;
  String? batch;
  var i = 0;
  while (i < data.length) {
    if (data[i] == _gs) {
      i++;
      continue;
    }
    final ai = _readAi(data, i);
    if (ai == null) break;
    i += ai.length;
    final fixed = _fixedLengths[ai];
    final String value;
    if (fixed != null) {
      if (i + fixed > data.length) break;
      value = data.substring(i, i + fixed);
      i += fixed;
    } else {
      final end = data.indexOf(_gs, i);
      value = data.substring(i, end < 0 ? data.length : end);
      i = end < 0 ? data.length : end + 1;
    }
    switch (ai) {
      case '01':
        gtin = value;
      case '17':
        expiry = _expiry(value);
      case '10':
        batch = value;
    }
  }
  if (gtin == null || !RegExp(r'^0\d{13}$').hasMatch(gtin)) return null;
  final cip = gtin.substring(1);
  if (!validCip13(cip)) return null;
  return BoxCode(cip13: cip, expiry: expiry, batch: batch);
}

String? _readAi(String data, int i) {
  for (final length in [2, 3]) {
    if (i + length > data.length) return null;
    final ai = data.substring(i, i + length);
    if (_fixedLengths.containsKey(ai) || _variable.contains(ai)) return ai;
  }
  return null;
}

DateTime? _expiry(String yymmdd) {
  if (!RegExp(r'^\d{6}$').hasMatch(yymmdd)) return null;
  final year = 2000 + int.parse(yymmdd.substring(0, 2));
  final month = int.parse(yymmdd.substring(2, 4));
  final day = int.parse(yymmdd.substring(4, 6));
  if (month < 1 || month > 12) return null;
  final last = DateTime(year, month + 1, 0).day;
  if (day > last) return null;
  return DateTime(year, month, day == 0 ? last : day);
}

/// A French CIP13 starts with 34009 and ends with its EAN-13 check digit.
bool validCip13(String code) {
  if (!RegExp(r'^34009\d{8}$').hasMatch(code)) return false;
  var sum = 0;
  for (var k = 0; k < 12; k++) {
    sum += int.parse(code[k]) * (k.isEven ? 1 : 3);
  }
  return (10 - sum % 10) % 10 == int.parse(code[12]);
}
