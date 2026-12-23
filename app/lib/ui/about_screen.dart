import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

import '../data/providers.dart';
import '../l10n/app_localizations.dart';
import 'report_problem.dart' show buildCommit;
import 'screen_title.dart';
import 'whole_word_text.dart';
import 'wordmark.dart';

/// Version and build number given at build time (`--dart-define`).
const appVersion = String.fromEnvironment('APP_VERSION', defaultValue: '1.0.0');
const buildNumber = String.fromEnvironment('BUILD_NUMBER', defaultValue: 'dev');

/// « À propos »: one card per subject, the legal pages as
/// links, the free software licences and the version small at the bottom.
class AboutScreen extends ConsumerWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final updated = ref.watch(drugCatalogProvider).updated;
    Widget card(Key key, IconData icon, String title, List<Widget> children) =>
        Card(
          key: key,
          margin: const EdgeInsets.only(bottom: 12),
          color: scheme.surfaceContainerHigh,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(icon, color: scheme.primary),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(title, style: theme.textTheme.titleMedium),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ...children,
              ],
            ),
          ),
        );
    Widget link(Key key, IconData icon, String title, VoidCallback onTap) =>
        Card(
          margin: const EdgeInsets.only(bottom: 8),
          color: scheme.surfaceContainerHigh,
          child: ListTile(
            key: key,
            leading: Icon(icon, color: scheme.primary),
            title: WholeWordText(title),
            trailing: const Icon(Symbols.chevron_right_rounded),
            onTap: onTap,
          ),
        );
    return Scaffold(
      appBar: AppBar(title: ScreenTitle(l10n.about)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(0, 8, 0, 4),
            child: Center(child: Wordmark()),
          ),
          Text(
            l10n.slogan,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge,
          ),
          const SizedBox(height: 16),
          card(
            const Key('aboutBrief'),
            Symbols.lightbulb_rounded,
            l10n.aboutBrief,
            [
              Text(l10n.aboutBriefDoes),
              const SizedBox(height: 4),
              Text(l10n.aboutBriefNoDose),
              const SizedBox(height: 4),
              Text(l10n.medicalDisclaimer),
            ],
          ),
          card(const Key('aboutData'), Symbols.lock_rounded, l10n.aboutData, [
            Text(l10n.aboutDataText),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                style: TextButton.styleFrom(padding: EdgeInsets.zero),
                onPressed: () => context.push('/settings/backup'),
                child: Text(l10n.aboutBackup),
              ),
            ),
          ]),
          card(
            const Key('aboutSources'),
            Symbols.menu_book_rounded,
            l10n.aboutSources,
            [Text(l10n.aboutSourcesText(updated ?? '–'))],
          ),
          link(
            const Key('aboutPrivacy'),
            Symbols.shield_rounded,
            l10n.aboutPrivacy,
            () => _page(context, l10n.aboutPrivacy, l10n.aboutPrivacyText),
          ),
          link(
            const Key('aboutLegal'),
            Symbols.gavel_rounded,
            l10n.aboutLegal,
            () => _page(context, l10n.aboutLegal, l10n.aboutLegalText),
          ),
          const SizedBox(height: 16),
          Center(
            child: TextButton(
              key: const Key('aboutLicences'),
              onPressed: () => showLicensePage(
                context: context,
                applicationName: 'Néovie',
                applicationVersion: appVersion,
              ),
              child: Text(l10n.aboutLicences),
            ),
          ),
          Text(
            l10n.aboutVersion(appVersion, buildNumber, buildCommit),
            key: const Key('aboutVersion'),
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  void _page(BuildContext context, String title, String text) =>
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (context) => Scaffold(
            appBar: AppBar(title: ScreenTitle(title)),
            body: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(text, style: Theme.of(context).textTheme.bodyLarge),
              ],
            ),
          ),
        ),
      );
}
