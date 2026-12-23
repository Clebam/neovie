import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import '../data/providers.dart';
import '../domain/day.dart';
import '../l10n/app_localizations.dart';
import '../reminders/providers.dart';
import 'format.dart';
import 'zone_names.dart';

/// Asks whether the intakes keep the home time or follow the phone's zone;
/// closed without an answer, they keep it.
Future<void> askZone(BuildContext context, WidgetRef ref) async {
  final reminders = ref.read(remindersProvider);
  final db = ref.read(databaseProvider);
  final phone = await reminders.phoneZone();
  final home = await db.homeTime();
  final intakes = await db.activeIntakes();
  final city = home.zone == null ? null : home.switches.last.city;
  if (phone == null || city == null || !context.mounted) return;
  final now = ref.read(clockProvider)();
  final local = await showModalBottomSheet<bool>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => ZoneSheet(
      city: city,
      kept: {
        for (final p in intakes)
          timeOf(home.current.at(home.current.dayOf(now), p.intake.minutes)),
      },
      local: {for (final p in intakes) hhmm(p.intake.minutes)},
      past: {
        for (final at in passedBySwitch(
          intakes,
          home.switchedTo(phone.id, phone.city, now),
          now,
        ))
          timeOf(at),
      },
    ),
  );
  if (local == null) return;
  if (local) {
    await db.setHomeTime(
      home.switchedTo(phone.id, phone.city, ref.read(clockProvider)()),
    );
  } else {
    await reminders.zoneAnswered();
  }
}

/// « À quelle heure voulez-vous vos rappels ? »: pops true for the local time.
class ZoneSheet extends StatelessWidget {
  const ZoneSheet({
    super.key,
    required this.city,
    required this.kept,
    required this.local,
    required this.past,
  });

  /// City of the home time.
  final String city;

  /// Times shown by the phone for each choice.
  final Set<String> kept;
  final Set<String> local;

  /// Local times already past if the local time is chosen now.
  final Set<String> past;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    String list(Set<String> times) => joinAnd(l10n, times.toList()..sort());
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.zoneQuestion, style: theme.textTheme.titleLarge),
            const SizedBox(height: 12),
            _Choice(
              key: const Key('zoneKeep'),
              icon: Symbols.home_rounded,
              title: l10n.zoneKeep(ofCity(l10n, city)),
              detail: l10n.zoneTimesHere(list(kept)),
              onTap: () => Navigator.of(context).pop(false),
            ),
            _Choice(
              key: const Key('zoneLocal'),
              icon: Symbols.location_on_rounded,
              title: l10n.zoneLocal,
              detail: l10n.zoneTimesHere(list(local)),
              note: past.isEmpty
                  ? null
                  : l10n.zoneAlreadyPast(past.length, list(past)),
              onTap: () => Navigator.of(context).pop(true),
            ),
            const SizedBox(height: 4),
            Text(l10n.zoneFollowTeam, style: theme.textTheme.bodyLarge),
          ],
        ),
      ),
    );
  }
}

class _Choice extends StatelessWidget {
  const _Choice({
    super.key,
    required this.icon,
    required this.title,
    required this.detail,
    this.note,
    required this.onTap,
  });
  final IconData icon;
  final String title;
  final String detail;
  final String? note;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      clipBehavior: Clip.antiAlias,
      color: scheme.surfaceContainerHigh,
      child: ListTile(
        minVerticalPadding: 16,
        leading: Icon(icon, color: scheme.primary, size: 32),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text([detail, ?note].join('\n')),
        onTap: onTap,
      ),
    );
  }
}
