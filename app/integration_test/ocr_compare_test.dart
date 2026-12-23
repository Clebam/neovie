// OCR comparison on a device. Samples are copied
// into the app files dir (`ocr/`) once flutter test has installed the app;
// they are not in git:
//   adb push app/tool/ocr_samples /data/local/tmp/ocr
//   adb shell run-as io.github.clebam.neovie cp -r /data/local/tmp/ocr files/
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:neovie/data/suggestions.dart';
import 'package:neovie/domain/ocr/lab_reading.dart';
import 'package:neovie/domain/ocr/layout.dart';
import 'package:neovie/domain/ocr/prescription_reading.dart';
import 'package:neovie/ocr/document_reader.dart';
import 'package:path_provider/path_provider.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('OCR of every sample', (tester) async {
    final catalog = DrugCatalog.fromJson(
      await rootBundle.loadString('assets/drugs.json'),
    );
    final support = await getApplicationSupportDirectory();
    final dir = Directory('${support.path}/ocr');
    // flutter test reinstalls the app: the samples are copied after install.
    for (var i = 0; i < 120 && !dir.existsSync(); i++) {
      await Future<void>.delayed(const Duration(seconds: 1));
    }
    await Future<void>.delayed(const Duration(seconds: 3));
    expect(dir.existsSync(), isTrue, reason: 'samples not copied');
    final reader = MlKitDocumentReader();
    final now = DateTime.now();
    final files =
        dir
            .listSync()
            .whereType<File>()
            .where((f) => RegExp(r'\.(png|jpe?g|pdf)$').hasMatch(f.path))
            .toList()
          ..sort((a, b) => a.path.compareTo(b.path));
    for (final f in files) {
      final name = f.uri.pathSegments.last;
      final watch = Stopwatch()..start();
      final document = name.endsWith('.pdf')
          ? await reader.readPdf(f)
          : await reader.readImage(f);
      final rows = rowsOf(document.lines);
      final lab = readLabReport(rows, now: now);
      final prescription = readPrescription(rows, catalog, now: now);
      final result = {
        'file': name,
        'ms': watch.elapsedMilliseconds,
        'rows': rows,
        'lab': [
          for (final r in lab.readings)
            {
              'key': r.parameter.key,
              'value': r.value,
              'unit': r.unit?.symbol,
              'flags': [for (final f in r.flags) f.name],
            },
        ],
        'sampledAt': lab.sampledAt?.toIso8601String(),
        'drugs': [
          for (final d in prescription.drugs)
            {
              'name': d.name,
              'match': d.drug?.name,
              'strength': d.strength,
              'form': d.form,
              'moments': [
                for (final m in d.moments) [m.minutes, m.units, m.doseMg],
              ],
              'days': d.durationDays,
              'flags': [for (final f in d.flags) f.name],
            },
        ],
      };
      // One line per sample, picked up from the test output.
      // ignore: avoid_print
      print('OCR_RESULT ${jsonEncode(result)}');
    }
  });
}
