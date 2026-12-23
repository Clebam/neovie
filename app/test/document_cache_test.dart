import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:neovie/ocr/document_reader.dart';

// ANO-29: photos and PDF read by the OCR do not stay in the cache.
void main() {
  late Directory cache;

  setUp(() => cache = Directory.systemTemp.createTempSync('neovie_cache'));
  tearDown(() => cache.deleteSync(recursive: true));

  File touch(String path) => File('${cache.path}/$path')
    ..createSync(recursive: true)
    ..writeAsStringSync('x');

  test('read documents are deleted, other cache files are kept', () async {
    final photo = touch('3f2a9c1e-7b4d-4e8a-9f01-23456789abcd/24.jpg');
    final loose = touch('image_picker123.jpg');
    final camera = touch('3f2a9c1e-7b4d-4e8a-9f01-23456789abcd8812345.jpg');
    final rendered = touch('pdf_renderer_cache/1a2b.png');
    final pdf = touch('neovie_document.pdf');
    final page = touch('neovie_page_2.png');
    final picked = touch('file_picker/ordonnance.pdf');
    final kept = touch('flutter_engine/shader.bin');
    final other = touch('notes.png');

    await purgeDocumentFiles(cache);

    for (final f in [photo, loose, camera, rendered, pdf, page, picked]) {
      expect(f.existsSync(), isFalse, reason: f.path);
    }
    expect(photo.parent.existsSync(), isFalse);
    expect(kept.existsSync(), isTrue);
    expect(other.existsSync(), isTrue);
  });

  test('the page folder of a read left midway is deleted', () async {
    final page = touch('neovie_pages_aB3dE/neovie_page_1.png');

    await purgeDocumentFiles(cache);

    expect(page.parent.existsSync(), isFalse);
    expect(
      () => page.writeAsBytesSync([0]),
      throwsA(isA<FileSystemException>()),
    );
  });

  test('a missing cache folder is not an error', () async {
    await purgeDocumentFiles(Directory('${cache.path}/absent'));
  });

  test('an A4 page renders at 3 × 72 dpi, a poster is capped', () {
    final a4 = pdfRenderSize(595, 842);
    expect((a4.width, a4.height), (1785, 2526));
    final poster = pdfRenderSize(5000, 2500);
    expect((poster.width, poster.height), (4000, 2000));
  });
}
