import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import '../data/providers.dart';
import '../domain/appointments.dart';
import '../domain/parameters.dart';
import '../domain/tracking_summary.dart';
import '../l10n/app_localizations.dart';
import 'format.dart';
import 'screen_title.dart';
import 'tracking_screen.dart';
import 'tracking_widgets.dart';

/// Lab results of tracked or past lab parameters, grouped by blood test.
List<LabPanel> panelsOf(WidgetRef ref) {
  final tracking = ref.watch(trackingProvider).value;
  return labPanels([
    for (final m
        in ref.watch(allMeasurementsProvider).value ?? const <Measurement>[])
      if (tracking?.byKey(m.parameter)?.kind == ParameterKind.lab) m,
  ]);
}

/// « Historique des bilans »: upcoming blood tests, then each panel, newest first.
class LabHistoryScreen extends ConsumerWidget {
  const LabHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final tracking = ref.watch(trackingProvider).value;
    final units = ref.watch(unitPreferencesProvider).value ?? const {};
    final now = ref.watch(clockProvider)();
    final coming = [
      for (final a in upcoming(
        ref.watch(appointmentsProvider).value ?? const [],
        now,
      ))
        if (a.kind == AppointmentKind.bloodTest) a,
    ].take(1);
    final panels = panelsOf(ref);

    Widget row({
      required Widget dot,
      required Widget card,
      required bool last,
    }) => Stack(
      children: [
        if (!last)
          Positioned(
            left: 14,
            top: 30,
            bottom: 0,
            child: Container(width: 2, color: scheme.outlineVariant),
          ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            dot,
            const SizedBox(width: 12),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: card,
              ),
            ),
          ],
        ),
      ],
    );

    Widget dot(IconData icon, {bool dashed = false}) => Container(
      width: 30,
      height: 30,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: scheme.surface,
        border: Border.all(
          color: dashed ? scheme.outline : scheme.primary,
          width: 2,
        ),
      ),
      child: Icon(icon, size: 16, color: scheme.primary),
    );

    final items = [
      for (final a in coming)
        (
          dot: dot(Symbols.event_rounded, dashed: true),
          card: Card(
            margin: EdgeInsets.zero,
            color: scheme.primaryContainer,
            child: ListTile(
              title: Text(
                '${appointmentLabel(l10n, a)} · ${timeOf(a.at)}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text('${l10n.upcomingShort} · ${shortDate(a.at)}'),
              onTap: () => context.push('/tracking/appointments/${a.id}'),
            ),
          ),
        ),
      for (final panel in panels)
        (
          dot: dot(Symbols.biotech_rounded),
          card: Card(
            margin: EdgeInsets.zero,
            color: scheme.surfaceContainerHigh,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
                    child: Text(
                      l10n.panelOf(shortDate(panel.at)),
                      style: theme.textTheme.titleSmall,
                    ),
                  ),
                  for (final m in panel.results)
                    if (tracking?.byKey(m.parameter) case final p?)
                      InkWell(
                        onTap: () => showMeasurementEditor(
                          context,
                          ref,
                          p,
                          p.unit(units[p.key]),
                          existing: m,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 4,
                          ),
                          child: Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(text: '${parameterLabel(l10n, p)} '),
                                TextSpan(
                                  text: valueText(p, p.unit(units[p.key]), m),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                TextSpan(
                                  text: '\u00a0${p.unit(units[p.key]).symbol}',
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                ],
              ),
            ),
          ),
        ),
    ];

    return Scaffold(
      appBar: AppBar(title: ScreenTitle(l10n.labHistory)),
      body: items.isEmpty
          ? Center(child: Text(l10n.noValue))
          : ListView(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
              children: [
                for (final (i, it) in items.indexed)
                  row(dot: it.dot, card: it.card, last: i == items.length - 1),
              ],
            ),
    );
  }
}

/// « 7 bilans depuis le 3/9 » for the Analyses tab.
String labHistorySummary(AppLocalizations l10n, List<LabPanel> panels) =>
    panels.isEmpty
    ? l10n.noLabPanelYet
    : l10n.labPanelsSince(panels.length, shortDate(panels.last.at));
