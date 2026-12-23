import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Name and dose of a drug on « Aujourd'hui » ("Prograf 4 mg"): the semantics
/// label of the intake in front, or the whole text of a compact card.
Finder drugDose(String text) {
  String norm(String s) => s.replaceAll(' ', ' ');
  return find.byWidgetPredicate(
    (w) =>
        (w is Semantics && norm(w.properties.label ?? '') == norm(text)) ||
        (w is RichText && norm(w.text.toPlainText()) == norm(text)),
  );
}
