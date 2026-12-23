import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../ocr/document_reader.dart';
import 'theme.dart';

enum BannerTone { info, renew, warning, error }

/// White card with a coloured left stripe;
/// the error tone also tints the background and the title.
class StripeBanner extends StatelessWidget {
  const StripeBanner({
    super.key,
    required this.tone,
    required this.icon,
    required this.title,
    this.lines = const [],
    this.actions = const [],
  });
  final BannerTone tone;
  final IconData icon;
  final String title;
  final List<String> lines;
  final List<(String, VoidCallback)> actions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final error = tone == BannerTone.error;
    final accent = switch (tone) {
      BannerTone.info => scheme.secondary,
      BannerTone.renew => scheme.tertiary,
      BannerTone.warning => StatusColors.of(context).late,
      BannerTone.error => scheme.error,
    };
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: error ? scheme.errorContainer : scheme.surfaceContainerLowest,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(width: 5, color: accent),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 8, 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(icon, color: accent),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: theme.textTheme.titleSmall?.copyWith(
                              color: error ? scheme.onErrorContainer : null,
                            ),
                          ),
                          for (final line in lines)
                            Text(
                              line,
                              style: TextStyle(
                                color: error
                                    ? scheme.onErrorContainer
                                    : scheme.onSurfaceVariant,
                              ),
                            ),
                          if (actions.isNotEmpty)
                            Align(
                              alignment: Alignment.centerRight,
                              child: Wrap(
                                children: [
                                  for (final (label, onPressed) in actions)
                                    TextButton(
                                      onPressed: onPressed,
                                      child: Text(label),
                                    ),
                                ],
                              ),
                            )
                          else
                            const SizedBox(height: 8),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The PDF has pages that were not read.
class MorePagesNotice extends StatelessWidget {
  const MorePagesNotice({super.key});

  @override
  Widget build(BuildContext context) => StripeBanner(
    key: const Key('morePages'),
    tone: BannerTone.warning,
    icon: Symbols.info_rounded,
    title: AppLocalizations.of(context).documentMorePages(maxPdfPages),
  );
}
