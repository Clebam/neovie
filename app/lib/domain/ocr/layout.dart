/// One line of text found by the OCR, with its box on the page (pixels).
class OcrLine {
  const OcrLine(this.text, this.left, this.top, this.right, this.bottom);
  final String text;
  final double left;
  final double top;
  final double right;
  final double bottom;

  double get height => bottom - top;
  double get middle => (top + bottom) / 2;
}

/// Separator between the cells of a rebuilt row (table columns).
const cellSeparator = '\t';

/// Rebuilds the visual rows of a page: the OCR returns a table column by
/// column, so lines whose vertical middles are within half a line height are
/// put back side by side, left to right, cells separated by [cellSeparator].
List<String> rowsOf(List<OcrLine> lines) {
  final sorted = [
    for (final l in lines)
      if (l.text.trim().isNotEmpty) l,
  ]..sort((a, b) => a.middle.compareTo(b.middle));
  final rows = <List<OcrLine>>[];
  for (final line in sorted) {
    final row = rows.lastOrNull;
    if (row != null) {
      final middle =
          row.map((l) => l.middle).reduce((a, b) => a + b) / row.length;
      final height = row.map((l) => l.height).reduce((a, b) => a > b ? a : b);
      final tolerance = (height < line.height ? height : line.height) / 2;
      if ((line.middle - middle).abs() <= tolerance) {
        row.add(line);
        continue;
      }
    }
    rows.add([line]);
  }
  return [
    for (final row in rows)
      (row..sort((a, b) => a.left.compareTo(b.left)))
          .map((l) => l.text.trim())
          .join(cellSeparator),
  ];
}

/// Plain text (digital PDF, tests): one row per line, cells split on tabs or
/// runs of 3 spaces and more.
List<String> rowsOfText(String text) => [
  for (final line in text.split('\n'))
    if (line.trim().isNotEmpty)
      line.trim().replaceAll(RegExp(r'\t+| {3,}'), cellSeparator),
];
