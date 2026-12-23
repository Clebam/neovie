import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';

/// Full-name logo (docs/brand/wordmark.svg, exported by scripts/export_logo.py), read as the app name.
class Wordmark extends StatelessWidget {
  const Wordmark({super.key, this.height = 56});

  final double height;

  @override
  Widget build(BuildContext context) => Image.asset(
    'assets/brand/wordmark.png',
    height: height,
    semanticLabel: AppLocalizations.of(context).appTitle,
  );
}
