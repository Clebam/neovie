import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import '../data/providers.dart';
import '../l10n/app_localizations.dart';
import 'format.dart';

Future<bool> confirmDelete(
  BuildContext context,
  String title, [
  String? text,
]) async {
  final l10n = AppLocalizations.of(context);
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      icon: const Icon(Symbols.delete_rounded),
      title: Text(title),
      content: text == null ? null : Text(text),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text(l10n.delete),
        ),
      ],
    ),
  );
  return ok ?? false;
}

Future<bool> deleteIntakeFlow(
  BuildContext context,
  WidgetRef ref,
  int intakeId,
) async {
  final l10n = AppLocalizations.of(context);
  if (!await confirmDelete(
    context,
    l10n.deleteIntakeTitle,
    l10n.deleteIntakeText,
  )) {
    return false;
  }
  await ref.read(databaseProvider).deleteIntake(intakeId);
  return true;
}

Future<bool> deleteAppointmentFlow(
  BuildContext context,
  WidgetRef ref,
  int appointmentId,
) async {
  final l10n = AppLocalizations.of(context);
  if (!await confirmDelete(context, l10n.deleteAppointmentTitle)) return false;
  await ref.read(databaseProvider).deleteAppointment(appointmentId);
  return true;
}

/// Refused while an intake uses the drug (offers to stop it); archived when it has history.
Future<bool> deleteDrugFlow(
  BuildContext context,
  WidgetRef ref,
  Drug drug,
) async {
  final l10n = AppLocalizations.of(context);
  final db = ref.read(databaseProvider);
  final usages = await db.intakesUsing(drug.id);
  if (!context.mounted) return false;
  if (usages.isNotEmpty) {
    final stop = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.drugInUseTitle),
        content: Text(l10n.drugInUse(usages.join(', '))),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.stopDrug),
          ),
        ],
      ),
    );
    if (stop == true && context.mounted) {
      return stopDrugFlow(context, ref, drug);
    }
    return false;
  }
  if (!await confirmDelete(
    context,
    l10n.deleteDrugTitle(drugLabel(drug)),
    l10n.deleteDrugText,
  )) {
    return false;
  }
  final result = await db.removeDrug(drug.id);
  if (context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          result == DrugRemoval.deleted ? l10n.drugDeleted : l10n.drugArchived,
        ),
      ),
    );
  }
  return true;
}

/// Deletes a free entry only when it has no value; explains otherwise.
Future<bool> deleteFreeEntryFlow(
  BuildContext context,
  WidgetRef ref,
  int id,
  String name,
) async {
  final l10n = AppLocalizations.of(context);
  final db = ref.read(databaseProvider);
  if (await db.hasMeasurements('custom.$id')) {
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.freeEntryHasValues(name))));
    }
    return false;
  }
  if (!context.mounted ||
      !await confirmDelete(
        context,
        l10n.deleteFreeEntryTitle(name),
        l10n.deleteFreeEntryText,
      )) {
    return false;
  }
  return db.deleteCustomParameter(id);
}

/// Stops a drug after confirmation, then offers to add the new one.
Future<bool> stopDrugFlow(
  BuildContext context,
  WidgetRef ref,
  Drug drug,
) async {
  final l10n = AppLocalizations.of(context);
  final db = ref.read(databaseProvider);
  final usages = await db.intakesUsing(drug.id);
  if (!context.mounted) return false;
  final name = drugLabel(drug);
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      icon: const Icon(Symbols.pill_off_rounded),
      title: Text(l10n.stopDrugTitle(name)),
      content: Text(
        [
          if (usages.isNotEmpty) l10n.stopDrugIntakes(usages.join(', ')),
          l10n.stopDrugText,
        ].join('\n\n'),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text(l10n.stopDrugConfirm),
        ),
      ],
    ),
  );
  if (ok != true) return false;
  final emptied = await db.stopDrug(drug.id);
  if (!context.mounted) return true;
  final add = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(l10n.stopDrugDone(name)),
      content: Text(
        [
          if (emptied.isNotEmpty) l10n.stopDrugEmptied(emptied.join(', ')),
          l10n.stopDrugNext,
        ].join('\n\n'),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(l10n.done),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text(l10n.addNewDrug),
        ),
      ],
    ),
  );
  if (add == true && context.mounted) {
    context.go('/drugs');
    unawaited(context.push('/drugs/new'));
  }
  return true;
}
