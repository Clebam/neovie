import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show PlatformException;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../data/database.dart';
import '../domain/photo_use.dart';

/// Camera and gallery; replaced in tests.
class PhotoPicker {
  const PhotoPicker();

  Future<File?> pick(ImageSource source) async {
    final picked = await ImagePicker().pickImage(
      source: source,
      // Enough for small print, far below a 50 MP photo.
      maxWidth: 3000,
      maxHeight: 3000,
    );
    return picked == null ? null : File(picked.path);
  }

  /// Photo of a [pick] cut short because Android closed the app. The plugin
  /// gives it once, a moment after the start.
  Future<File?> lost() async {
    await Future<void>.delayed(const Duration(seconds: 1));
    try {
      final lost = await ImagePicker().retrieveLostData();
      if (lost.exception case final error?) throw error;
      final photo = lost.files?.lastOrNull;
      return photo == null ? null : File(photo.path);
    } on PlatformException catch (error) {
      debugPrint('Lost photo: ${error.code}');
      return null;
    }
  }
}

final photoPickerProvider = Provider<PhotoPicker>((_) => const PhotoPicker());

/// Photo from [source]; [use] is remembered meanwhile, for `askLostPhoto`.
Future<File?> pickPhoto(
  PhotoPicker picker,
  AppDatabase db,
  PhotoUse use,
  ImageSource source,
) async {
  await db.setPendingPhoto(use);
  try {
    return await picker.pick(source);
  } finally {
    await db.setPendingPhoto(null);
  }
}

bool _reading = false;

/// Runs [read] unless another read is running: the purge after a read deletes
/// every picked file.
Future<void> oneReadAtATime(Future<void> Function() read) async {
  if (_reading) return;
  _reading = true;
  try {
    await read();
  } finally {
    _reading = false;
  }
}
