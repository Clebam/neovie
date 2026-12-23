import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import '../data/providers.dart';
import '../domain/day.dart';
import '../l10n/app_localizations.dart';
import 'add_button.dart';
import 'format.dart';
import 'intake_edit_screen.dart';
import 'screen_title.dart';
import 'slot_icons.dart';
import 'treatment_overview.dart';

class IntakesScreen extends ConsumerWidget {
  const IntakesScreen({super.key, this.embedded = false});

  /// Inside « Traitement »: no title bar of its own.
  final bool embedded;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: embedded ? null : AppBar(title: ScreenTitle(l10n.navTreatment)),
      floatingActionButton: AddButton(
        label: l10n.newIntake,
        onPressed: () => context.push('/intakes/new'),
      ),
      body: asyncView(context, ref.watch(intakesProvider), (all) {
        final now = ref.watch(clockProvider)();
        final intakes = [
          for (final p in all)
            if (!endedLongAgo(p, now)) p,
        ];
        final ended = [
          for (final p in all)
            if (endedLongAgo(p, now)) p,
        ];
        if (all.isEmpty) {
          return Center(
            child: Text(l10n.intakesEmpty, textAlign: TextAlign.center),
          );
        }
        return ListView(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 96),
          children: [
            TreatmentOverview(
              onEdit: (id) => context.push('/intakes/$id'),
              typicalDay: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: intakeTimeline(context, ref, intakes),
              ),
            ),
            const SizedBox(height: 12),
            if (ended.isNotEmpty)
              Card(
                key: const Key('endedIntakes'),
                child: ListTile(
                  leading: const Icon(Symbols.history_rounded),
                  title: Text(l10n.endedIntakes),
                  subtitle: Text(l10n.endedIntakesCount(ended.length)),
                  trailing: const Icon(Symbols.chevron_right_rounded),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const _EndedIntakesScreen(),
                    ),
                  ),
                ),
              ),
          ],
        );
      }),
    );
  }
}

/// Intakes ended more than a month ago, still editable.
class _EndedIntakesScreen extends ConsumerWidget {
  const _EndedIntakesScreen();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final now = ref.watch(clockProvider)();
    final ended = [
      for (final p
          in ref.watch(intakesProvider).value ?? const <IntakeWithDrugs>[])
        if (endedLongAgo(p, now)) p,
    ];
    return Scaffold(
      appBar: AppBar(title: ScreenTitle(l10n.endedIntakes)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
        children: intakeTimeline(context, ref, ended),
      ),
    );
  }
}

/// The intakes on the time line (hour, dot, card),
List<Widget> intakeTimeline(
  BuildContext context,
  WidgetRef ref,
  List<IntakeWithDrugs> intakes,
) {
  final scheme = Theme.of(context).colorScheme;
  return [
    for (final (i, p) in intakes.indexed)
      KeyedSubtree(
        key: ValueKey('intake${p.intake.id}'),
        child: Stack(
          children: [
            if (i < intakes.length - 1)
              Positioned(
                left: 29,
                top: 64,
                bottom: 0,
                child: Container(width: 2, color: scheme.outlineVariant),
              ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 60,
                  child: Column(
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          hhmm(p.intake.minutes),
                          style: Theme.of(context).textTheme.labelLarge
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: scheme.surface,
                          border: Border.all(color: scheme.primary, width: 2),
                        ),
                        child: Icon(
                          slotIcon(p.intake.minutes),
                          size: 18,
                          color: scheme.primary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: IntakeTimelineCard(
                      intake: p,
                      onTap: () => context.push('/intakes/${p.intake.id}'),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
  ];
}
