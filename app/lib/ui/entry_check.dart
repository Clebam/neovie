import 'package:material_ui/material_ui.dart';

import '../domain/breakdown.dart';
import '../l10n/app_localizations.dart';

/// What was typed for [drug], what to check, and the strengths of its known
/// boxes ([strengthsMg]) when there are some.
String entryCheckMessage(
  AppLocalizations l10n, {
  required String drug,
  required String typed,
  required Iterable<double> strengthsMg,
}) {
  final known = {...strengthsMg}.toList()..sort();
  return [
    l10n.entryCheckTyped(drug, typed.trim()),
    l10n.entryCheckHint,
    if (known.isNotEmpty) l10n.entryCheckBoxes(known.map(massLabel).join(', ')),
  ].join('\n');
}

/// « Vérifiez votre saisie »: true to save what was typed anyway.
Future<bool> confirmEntry(
  BuildContext context,
  String message, {
  String? title,
}) async {
  final l10n = AppLocalizations.of(context);
  final save = await showDialog<bool>(
    context: context,
    builder: (dialog) => AlertDialog(
      title: Text(title ?? l10n.entryCheckTitle),
      content: SingleChildScrollView(child: Text(message)),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialog, false),
          child: Text(l10n.fixEntry),
        ),
        TextButton(
          onPressed: () => Navigator.pop(dialog, true),
          child: Text(l10n.saveAnyway),
        ),
      ],
    ),
  );
  return save == true;
}
