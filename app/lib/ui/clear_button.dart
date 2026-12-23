import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';

/// « Effacer » cross at the end of a text field, shown once it holds text.
class ClearButton extends StatelessWidget {
  const ClearButton({super.key, required this.controller, this.onCleared});
  final TextEditingController controller;
  final VoidCallback? onCleared;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: controller,
    builder: (context, _) => controller.text.isEmpty
        ? const SizedBox.shrink()
        : IconButton(
            tooltip: AppLocalizations.of(context).clear,
            icon: const Icon(Symbols.close_rounded),
            onPressed: () {
              controller.clear();
              onCleared?.call();
            },
          ),
  );
}
