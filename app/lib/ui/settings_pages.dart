import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import '../data/providers.dart';
import '../l10n/app_localizations.dart';
import 'screen_title.dart';

/// Text sizes on top of the phone's; the switch turns the third one on.
const textScales = [1.0, 1.15, 1.3, 1.5];
const largeTextScale = 1.3;

/// « Affichage »: large text switch, preview and four sizes.
class DisplayScreen extends ConsumerWidget {
  const DisplayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final scale = ref.watch(textScaleProvider).value ?? 1;
    final db = ref.read(databaseProvider);
    return Scaffold(
      appBar: AppBar(title: ScreenTitle(l10n.display)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            margin: EdgeInsets.zero,
            color: scheme.surfaceContainerLowest,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: scheme.primary, width: 2),
            ),
            child: SwitchListTile(
              key: const Key('largeText'),
              title: Text(l10n.largeText, style: theme.textTheme.titleLarge),
              subtitle: Text(l10n.largeTextDetail),
              value: scale > 1,
              onChanged: (on) => db.setTextScale(on ? largeTextScale : 1),
            ),
          ),
          const SizedBox(height: 16),
          Text(l10n.preview, style: theme.textTheme.titleSmall),
          const SizedBox(height: 8),
          Card(
            margin: EdgeInsets.zero,
            color: scheme.surfaceContainerHigh,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.previewIntake,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(l10n.previewDrug, style: theme.textTheme.titleLarge),
                  Text(l10n.previewDetail),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            margin: EdgeInsets.zero,
            color: scheme.surfaceContainerHigh,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.textSize, style: theme.textTheme.titleSmall),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final (i, s) in textScales.indexed)
                        SizedBox(
                          width: 52,
                          height: 52,
                          child: _SizeButton(
                            key: ValueKey('textScale$i'),
                            selected: s == scale,
                            fontSize: 14 + i * 5.0,
                            onPressed: () => db.setTextScale(s),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(l10n.phoneSizeAdds, style: theme.textTheme.bodySmall),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SizeButton extends StatelessWidget {
  const _SizeButton({
    super.key,
    required this.selected,
    required this.fontSize,
    required this.onPressed,
  });
  final bool selected;
  final double fontSize;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final label = Text(
      'A',
      textScaler: TextScaler.noScaling,
      style: TextStyle(fontSize: fontSize, fontWeight: FontWeight.bold),
    );
    final style = ButtonStyle(
      padding: WidgetStateProperty.all(EdgeInsets.zero),
    );
    return selected
        ? FilledButton.tonal(style: style, onPressed: onPressed, child: label)
        : OutlinedButton(style: style, onPressed: onPressed, child: label);
  }
}

/// Applies the app text size on top of the phone's.
class AppTextScale extends ConsumerWidget {
  const AppTextScale({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scale = ref.watch(textScaleProvider).value ?? 1;
    final system = MediaQuery.textScalerOf(context);
    if (system.scale(1) * scale <= 1) return child;
    return MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(textScaler: AppTextScaler(system, scale)),
      child: child,
    );
  }
}

/// Large titles gain as many points as the running text, so their words still fit the width.
@immutable
class AppTextScaler extends TextScaler {
  const AppTextScaler(this.system, this.factor);
  final TextScaler system;
  final double factor;

  static const _running = 16.0;

  @override
  double scale(double fontSize) {
    final grown = system.scale(fontSize) * factor;
    if (fontSize <= _running) return grown;
    return min(grown, fontSize + system.scale(_running) * factor - _running);
  }

  @override
  double get textScaleFactor => scale(1);

  @override
  bool operator ==(Object other) =>
      other is AppTextScaler &&
      other.system == system &&
      other.factor == factor;

  @override
  int get hashCode => Object.hash(system, factor);
}

/// Asked once, at first launch, when the phone text is already enlarged.
Future<void> askLargeText(BuildContext context, WidgetRef ref) async {
  if (MediaQuery.textScalerOf(context).scale(1) < 1.15) return;
  final db = ref.read(databaseProvider);
  if (await db.textScaleAsked() || !context.mounted) return;
  final l10n = AppLocalizations.of(context);
  final yes = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(l10n.largeTextAskTitle),
      content: Text(l10n.largeTextAskText),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(l10n.no),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text(l10n.yes),
        ),
      ],
    ),
  );
  if (yes == true) {
    await db.setTextScale(largeTextScale);
  } else {
    await db.setTextScaleAsked();
  }
}
