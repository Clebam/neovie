import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdfx/pdfx.dart';

import '../domain/ocr/layout.dart';

/// A document to read: its pages as images (shown next to the values) and the
/// lines found on them, pages stacked top to bottom.
class ReadDocument {
  const ReadDocument(this.pages, this.lines, {this.morePages = false});
  final List<File> pages;
  final List<OcrLine> lines;

  /// Pages after the first [maxPdfPages] were not read.
  final bool morePages;
}

/// Pages read in a PDF.
const maxPdfPages = 6;

/// Reads photos and PDF files on the phone (ML Kit, latin model bundled in the
/// app): nothing is sent anywhere. Pages rendered from a PDF are temporary files.
/// Render size of a PDF page: 3 × 72 dpi, enough for small print, capped so
/// a huge page (poster, high-resolution scan) cannot exhaust the memory.
({double width, double height}) pdfRenderSize(double width, double height) {
  const scale = 3.0;
  const maxSide = 4000.0;
  final longest = max(width, height) * scale;
  final s = longest > maxSide ? scale * maxSide / longest : scale;
  return (width: width * s, height: height * s);
}

/// A PDF that cannot be opened: damaged, or protected by a password.
class UnreadablePdf implements Exception {
  const UnreadablePdf();
}

abstract class DocumentReader {
  Future<ReadDocument> readImage(File image);

  /// Throws [UnreadablePdf].
  Future<ReadDocument> readPdf(File pdf);
}

class MlKitDocumentReader implements DocumentReader {
  @override
  Future<ReadDocument> readImage(File image) async =>
      ReadDocument([image], await _lines(image, 0));

  @override
  Future<ReadDocument> readPdf(File pdf) async {
    // Own folder: purged when the user leaves during the read, the next page
    // then fails to be written and the read stops.
    final dir = await (await getTemporaryDirectory()).createTemp(_pagesDir);
    final document = await _open(pdf);
    final pages = <File>[];
    final lines = <OcrLine>[];
    var offset = 0.0;
    var morePages = false;
    try {
      morePages = document.pagesCount > maxPdfPages;
      final count = document.pagesCount.clamp(0, maxPdfPages);
      for (var n = 1; n <= count; n++) {
        final page = await document.getPage(n);
        try {
          final size = pdfRenderSize(page.width, page.height);
          final image = await page.render(
            width: size.width,
            height: size.height,
            format: PdfPageImageFormat.png,
            backgroundColor: '#ffffff',
          );
          if (image == null) continue;
          final file = File('${dir.path}/neovie_page_$n.png');
          await file.writeAsBytes(image.bytes, flush: true);
          pages.add(file);
          lines.addAll(await _lines(file, offset));
          offset += size.height + 100;
        } finally {
          await page.close();
        }
      }
    } finally {
      await document.close();
    }
    return ReadDocument(pages, lines, morePages: morePages);
  }

  Future<PdfDocument> _open(File pdf) async {
    try {
      return await PdfDocument.openFile(pdf.path);
    } catch (error) {
      debugPrint('PDF not opened: ${error.runtimeType}');
      throw const UnreadablePdf();
    }
  }

  Future<List<OcrLine>> _lines(File image, double offset) async {
    final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
    try {
      final text = await recognizer.processImage(
        InputImage.fromFilePath(image.path),
      );
      return [
        for (final block in text.blocks)
          for (final line in block.lines)
            OcrLine(
              line.text,
              line.boundingBox.left,
              line.boundingBox.top + offset,
              line.boundingBox.right,
              line.boundingBox.bottom + offset,
            ),
      ];
    } finally {
      await recognizer.close();
    }
  }
}

const _pagesDir = 'neovie_pages_';
final _uuidDir = RegExp(
  r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$',
);
final _ownFile = RegExp(
  r'^(neovie_document\.pdf|neovie_instructions\.pdf|neovie_page_\d+\.png)$',
);
final _pickerFile = RegExp(
  r'^(image_picker.*|scaled_.*|'
  r'[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}\d*)'
  r'\.(jpe?g|png|heic|webp)$',
);

/// Deletes the photos and PDF read by the OCR from [cache]: our PDF copy and
/// rendered pages, image_picker photos (`<uuid>/` folders, camera `<uuid>N.jpg`
/// files), file_picker copies and pdfx pages left by a kill.
Future<void> purgeDocumentFiles(Directory cache) async {
  if (!await cache.exists()) return;
  await for (final e in cache.list(followLinks: false)) {
    final name = e.uri.pathSegments.where((s) => s.isNotEmpty).last;
    try {
      if (e is File &&
          (_ownFile.hasMatch(name) || _pickerFile.hasMatch(name))) {
        await e.delete();
      } else if (e is Directory &&
          (_uuidDir.hasMatch(name) ||
              name.startsWith(_pagesDir) ||
              name == 'file_picker' ||
              name == 'pdf_renderer_cache')) {
        await e.delete(recursive: true);
      }
    } on FileSystemException {
      // Deleted meanwhile or locked: the next purge retries.
    }
  }
}

/// [purgeDocumentFiles] on the app cache.
Future<void> purgeDocumentCache() async =>
    purgeDocumentFiles(await getTemporaryDirectory());

/// Cache purge after a read; tests replace it (no path_provider on the host).
final documentCachePurgeProvider = Provider<Future<void> Function()>(
  (ref) => purgeDocumentCache,
);

/// Overridden in tests (no ML Kit on the host).
final documentReaderProvider = Provider<DocumentReader>(
  (ref) => MlKitDocumentReader(),
);
