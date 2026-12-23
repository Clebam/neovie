/// A number read in OCR text, and whether characters had to be fixed for it.
typedef ReadNumber = ({double value, String text, bool fixed});

/// Letters the OCR often returns for digits: O/o → 0, l/I/| → 1, S → 5, B → 8.
const _confusables = {
  'O': '0',
  'o': '0',
  'l': '1',
  'I': '1',
  '|': '1',
  'S': '5',
  'B': '8',
};

/// Reads the number at the start of [token] ("5,3*", "1O,5", "128 H"); null
/// when it holds no digit. [ReadNumber.fixed] is true when a letter was read as
/// a digit or when both « , » and « . » were found: the user must check it.
ReadNumber? readNumber(String token) {
  final t = token.trim();
  final m = RegExp(r'^[<>≤≥]?\s*([0-9OolIS|B]+(?:[.,][0-9OolIS|B]+)?)')
      .firstMatch(t);
  if (m == null) return null;
  final raw = m.group(1)!;
  if (!RegExp(r'\d').hasMatch(raw)) return null;
  // A word starting with a confusable letter is a word, not a number ("Sodium").
  final next = m.end < t.length ? t[m.end] : '';
  if (RegExp(r'[A-Za-zÀ-ÿ]').hasMatch(next) &&
      RegExp(r'[OolISB]').hasMatch(raw)) {
    return null;
  }
  var fixed = false;
  final digits = raw.split('').map((c) {
    final d = _confusables[c];
    if (d != null) fixed = true;
    return d ?? c;
  }).join();
  final value = double.tryParse(digits.replaceAll(',', '.'));
  if (value == null || !value.isFinite) return null;
  if (t.contains(',') && t.contains('.')) fixed = true;
  return (value: value, text: raw, fixed: fixed);
}
