import 'dart:io';

import 'package:neovie/data/suggestions.dart';

/// The generated BDPM asset, as loaded by the app.
final bdpm = DrugCatalog.fromJson(File('assets/drugs.json').readAsStringSync());
