import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';

/// « Quitter sans enregistrer ? »: true when the user leaves.
Future<bool> confirmDiscard(BuildContext context) async {
  final l10n = AppLocalizations.of(context);
  final leave = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(l10n.discardTitle),
      content: Text(l10n.discardText),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text(l10n.discardLeave),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(l10n.discardStay),
        ),
      ],
    ),
  );
  return leave ?? false;
}
