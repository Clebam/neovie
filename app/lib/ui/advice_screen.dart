import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

import '../data/providers.dart';
import '../domain/setup.dart';
import '../l10n/app_localizations.dart';
import '../reminders/providers.dart';
import 'emergency_screen.dart';
import 'format.dart';
import 'large_text.dart';
import 'screen_title.dart';
import 'settings_screen.dart';
import 'setup_steps.dart';
import 'theme.dart';

/// A backup older than this is no longer « fait ».
const _backupFresh = Duration(days: 30);

/// « Conseils pratiques » (conseils.html, option B): general habits, never
/// dose advice, in folding sections; what Néovie can do itself is a button
/// with its state, and « Être prêt » comes first while something is left.
class AdviceScreen extends ConsumerWidget {
  const AdviceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final facts = watchSetupFacts(ref);
    final permissions = ref.watch(permissionsProvider).value;
    final lastBackup = ref.watch(lastBackupProvider).value;
    final now = ref.watch(clockProvider)();

    void openSettings(SettingsCategory c) => Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => SettingsCategoryScreen(c)));

    final numbersDone =
        stepDone(SetupStep.team, facts) && stepDone(SetupStep.pharmacy, facts);
    final toCopy = watchOutdatedAndroidFields(ref, l10n).isNotEmpty;
    final actions = [
      _Action(
        key: 'adviceEmergency',
        text: toCopy ? l10n.emergencyToCopyAgain : l10n.adviceReadyEmergency,
        done: stepDone(SetupStep.emergency, facts) && !toCopy,
        button: toCopy ? l10n.emergencyCopyAgain : l10n.adviceFill,
        onTap: toCopy
            ? () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const EmergencyScreen(),
                ),
              )
            : () => openSetupStep(context, SetupStep.emergency),
      ),
      _Action(
        key: 'adviceNumbers',
        text: l10n.adviceReadyNumbers,
        done: numbersDone,
        button: l10n.adviceAdd,
        onTap: () => openSetupStep(
          context,
          stepDone(SetupStep.team, facts) ? SetupStep.pharmacy : SetupStep.team,
        ),
      ),
      _Action(
        key: 'adviceReminders',
        text: l10n.adviceReadyReminders,
        done: permissions?.complete ?? false,
        button: l10n.adviceCheck,
        onTap: () => openSettings(SettingsCategory.reminders),
      ),
      _Action(
        key: 'adviceBackup',
        text: switch (lastBackup) {
          final d? => l10n.adviceReadyBackupOn(shortDate(d)),
          null => l10n.adviceReadyBackup,
        },
        done: lastBackup != null && now.difference(lastBackup) < _backupFresh,
        button: l10n.adviceBackup,
        onTap: () => openSettings(SettingsCategory.backup),
      ),
    ];
    final left = actions.where((a) => !a.done).length;
    final ready = _Section(
      key: const Key('adviceReady'),
      icon: Symbols.emergency_rounded,
      title: l10n.adviceReadyTitle,
      summary: l10n.adviceReadyDone(actions.length - left, actions.length),
      initiallyExpanded: left > 0,
      children: [
        for (final a in actions) _ActionRow(a),
        _Tip(l10n.adviceReadyRelative),
      ],
    );
    final others = [
      _Section(
        icon: Symbols.today_rounded,
        title: l10n.adviceDailyTitle,
        summary: l10n.adviceDailySummary,
        children: [for (final t in l10n.adviceDailyTips.split('\n')) _Tip(t)],
      ),
      _Section(
        icon: Symbols.local_pharmacy_rounded,
        title: l10n.advicePharmacyTitle,
        summary: l10n.advicePharmacySummary,
        children: [
          for (final t in l10n.advicePharmacyTips.split('\n')) _Tip(t),
        ],
      ),
      _Section(
        icon: Symbols.luggage_rounded,
        title: l10n.adviceTravelTitle,
        summary: l10n.adviceTravelSummary,
        children: [for (final t in l10n.adviceTravelTips.split('\n')) _Tip(t)],
      ),
    ];
    return Scaffold(
      appBar: AppBar(title: ScreenTitle(l10n.settingsAdvice)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(l10n.adviceIntro, style: theme.textTheme.bodyLarge),
          const SizedBox(height: 16),
          if (left > 0) ready,
          ...others,
          if (left == 0) ready,
          const SizedBox(height: 4),
          Text(l10n.adviceFooter, style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}

class _Action {
  const _Action({
    required this.key,
    required this.text,
    required this.done,
    required this.button,
    required this.onTap,
  });
  final String key;
  final String text;
  final bool done;
  final String button;
  final VoidCallback onTap;
}

class _Section extends StatelessWidget {
  const _Section({
    super.key,
    required this.icon,
    required this.title,
    required this.summary,
    required this.children,
    this.initiallyExpanded = false,
  });
  final IconData icon;
  final String title;
  final String summary;
  final List<Widget> children;
  final bool initiallyExpanded;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
    );
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      color: scheme.surfaceContainerHigh,
      clipBehavior: Clip.antiAlias,
      shape: shape,
      child: ExpansionTile(
        shape: shape,
        collapsedShape: shape,
        initiallyExpanded: initiallyExpanded,
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: scheme.secondaryContainer,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: scheme.onSecondaryContainer),
        ),
        title: Text(title, style: theme.textTheme.titleMedium),
        subtitle: Text(summary),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }
}

class _ActionRow extends StatelessWidget {
  const _ActionRow(this.a);
  final _Action a;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final status = StatusColors.of(context);
    return Container(
      key: ValueKey(a.key),
      margin: const EdgeInsets.only(top: 6),
      padding: const EdgeInsets.fromLTRB(12, 6, 6, 6),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: NameAndAction(
        gap: 8,
        name: Text(a.text, style: theme.textTheme.bodyLarge),
        action: a.done
            ? Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 10,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Symbols.check_rounded, size: 18, color: status.taken),
                    const SizedBox(width: 4),
                    Text(
                      l10n.adviceDone,
                      style: TextStyle(
                        color: status.taken,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              )
            : OutlinedButton(onPressed: a.onTap, child: Text(a.button)),
      ),
    );
  }
}

class _Tip extends StatelessWidget {
  const _Tip(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodyLarge;
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ExcludeSemantics(child: Text('•  ', style: style)),
          Expanded(child: Text(text, style: style)),
        ],
      ),
    );
  }
}
