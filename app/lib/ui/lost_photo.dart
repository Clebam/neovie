import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import '../data/providers.dart';
import '../domain/photo_use.dart';
import '../l10n/app_localizations.dart';
import '../ocr/document_reader.dart';
import '../ocr/photo.dart';
import 'document_review_screen.dart';
import 'missed_dose.dart';

/// « Votre photo a été retrouvée »: asked at start when Android closed the app
/// during a photo. « Continuer » opens the usual review screen.
Future<void> askLostPhoto(BuildContext context, WidgetRef ref) async {
  final db = ref.read(databaseProvider);
  final use = await db.pendingPhoto();
  if (use == null || !context.mounted) return;
  final picker = ref.read(photoPickerProvider);
  final purge = ref.read(documentCachePurgeProvider);
  await oneReadAtATime(() async {
    try {
      final photo = await picker.lost();
      await db.setPendingPhoto(null);
      if (photo == null || !context.mounted) return;
      if (!await _keep(context, use) || !context.mounted) return;
      await _review(context, ref, use, photo);
    } finally {
      await purge();
    }
  });
}

Future<bool> _keep(BuildContext context, PhotoUse use) async {
  final l10n = AppLocalizations.of(context);
  final keep = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (context) => PopScope(
      canPop: false,
      child: AlertDialog(
        title: Text(l10n.lostPhotoTitle),
        content: Text(l10n.lostPhotoText(use.name)),
        actions: [
          TextButton(
            key: const Key('lostPhotoDelete'),
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.lostPhotoDelete),
          ),
          FilledButton(
            key: const Key('lostPhotoContinue'),
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.entryContinue),
          ),
        ],
      ),
    ),
  );
  return keep ?? false;
}

Future<void> _review(
  BuildContext context,
  WidgetRef ref,
  PhotoUse use,
  File photo,
) => switch (use) {
  PhotoUse.prescription => reviewDocument(
    context,
    DocumentKind.prescription,
    photo,
  ),
  PhotoUse.labReport => reviewDocument(context, DocumentKind.labReport, photo),
  PhotoUse.appointment => reviewDocument(
    context,
    DocumentKind.appointment,
    photo,
  ),
  PhotoUse.instructions => reviewInstructions(context, ref, () async => photo),
};
