import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// Floating « add » button whose label shrinks rather than leave the screen.
class AddButton extends StatelessWidget {
  const AddButton({super.key, required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  // Screen margins, button padding, icon and its gap.
  static const _around = 100.0;

  @override
  Widget build(BuildContext context) => FloatingActionButton.extended(
    heroTag: null,
    icon: const Icon(Symbols.add_rounded),
    label: ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: MediaQuery.sizeOf(context).width - _around,
      ),
      child: FittedBox(fit: BoxFit.scaleDown, child: Text(label)),
    ),
    onPressed: onPressed,
  );
}
