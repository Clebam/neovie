import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import '../data/providers.dart';
import '../domain/appointments.dart';
import '../domain/care_places.dart';
import '../l10n/app_localizations.dart';
import 'appointments_screen.dart';
import 'care_places_screen.dart';
import 'format.dart';
import 'screen_title.dart';

/// Read-only sheet of an appointment; « Modifier » opens the editor.
class AppointmentSheetScreen extends ConsumerWidget {
  const AppointmentSheetScreen({super.key, required this.appointmentId});
  final int appointmentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final list = ref.watch(appointmentsProvider).value;
    final a = list?.where((a) => a.id == appointmentId).firstOrNull;
    final now = ref.watch(clockProvider)();
    if (list != null && a == null) {
      // Deleted from the editor: nothing left to show.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted && context.canPop()) context.pop();
      });
    }
    return Scaffold(
      appBar: AppBar(
        title: ScreenTitle(l10n.appointmentSheet),
        actions: [
          if (a != null)
            TextButton.icon(
              key: const Key('editAppointment'),
              icon: const Icon(Symbols.edit_rounded),
              label: Text(l10n.edit),
              onPressed: () =>
                  context.push('/tracking/appointments/${a.id}/edit'),
            ),
        ],
      ),
      body: a == null
          ? Center(
              child: list == null
                  ? const CircularProgressIndicator()
                  : Text(l10n.appointmentGone),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Row(
                  children: [
                    Icon(appointmentIcon(a.kind), color: scheme.primary),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        appointmentLabel(l10n, a),
                        style: theme.textTheme.headlineSmall,
                      ),
                    ),
                  ],
                ),
                if (a.title?.trim().isNotEmpty ?? false)
                  Padding(
                    padding: const EdgeInsets.only(left: 36, top: 2),
                    child: Text(
                      appointmentKindLabel(l10n, a.kind),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                const SizedBox(height: 12),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Symbols.event_rounded),
                  title: Text(longDate(a.at)),
                  subtitle: Text(timeOf(a.at)),
                ),
                if (a.place?.trim() case final place? when place.isNotEmpty)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Symbols.location_on_rounded),
                    title: Text(place),
                    trailing: a.at.isAfter(now)
                        ? DirectionsButton(placeName: place)
                        : null,
                  ),
                if (a.kind == AppointmentKind.bloodTest && a.beforeIntake)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Symbols.schedule_rounded),
                    title: Text(l10n.beforeIntake),
                  ),
                if (a.notes?.trim() case final notes? when notes.isNotEmpty)
                  Card(
                    key: const Key('appointmentNotes'),
                    margin: const EdgeInsets.only(top: 8),
                    color: scheme.surfaceContainerHigh,
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Symbols.sticky_note_2_rounded,
                                size: 20,
                                color: scheme.onSurfaceVariant,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                l10n.appointmentNote,
                                style: theme.textTheme.titleSmall,
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(notes, style: theme.textTheme.bodyLarge),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 8),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Symbols.notifications_rounded),
                  title: Text(l10n.appointmentReminders),
                  subtitle: Text(switch (parseOffsets(a.reminders)) {
                    final o when o.isEmpty => l10n.noReminder,
                    final o =>
                      o
                          .map((m) => l10n.reminderBefore(offsetLabel(m)))
                          .join(' · '),
                  }),
                ),
              ],
            ),
    );
  }
}

/// Small « note » mark after an appointment that has notes.
class NoteMark extends StatelessWidget {
  const NoteMark({super.key, this.size = 18});
  final double size;

  @override
  Widget build(BuildContext context) => Icon(
    Symbols.sticky_note_2_rounded,
    size: size,
    color: Theme.of(context).colorScheme.onSurfaceVariant,
    semanticLabel: AppLocalizations.of(context).appointmentHasNote,
  );
}

bool hasNotes(String? notes) => notes?.trim().isNotEmpty ?? false;

/// Appointment of today on « Aujourd'hui »: large time, place, the whole note
/// and « Itinéraire » at hand.
class TodayAppointmentCard extends ConsumerWidget {
  const TodayAppointmentCard(this.appointment, {super.key});
  final Appointment appointment;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final a = appointment;
    final fg = scheme.onPrimaryContainer;
    final place = a.place?.trim() ?? '';
    final places = ref.watch(carePlacesProvider).value ?? const [];
    return Card(
      key: ValueKey('todayAppointment${a.id}'),
      margin: const EdgeInsets.only(bottom: 12),
      color: scheme.primaryContainer,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => context.push('/tracking/appointments/${a.id}'),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(appointmentIcon(a.kind), size: 20, color: fg),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l10n.appointmentToday,
                      style: theme.textTheme.labelLarge?.copyWith(color: fg),
                    ),
                  ),
                  Icon(Symbols.chevron_right_rounded, color: fg),
                ],
              ),
              Text(
                timeOf(a.at),
                style: theme.textTheme.headlineMedium?.copyWith(
                  color: fg,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                appointmentLabel(l10n, a),
                style: theme.textTheme.titleMedium?.copyWith(
                  color: fg,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (place.isNotEmpty)
                Text(
                  place,
                  style: theme.textTheme.bodyMedium?.copyWith(color: fg),
                ),
              if (a.notes?.trim() case final notes? when notes.isNotEmpty)
                Container(
                  key: const Key('todayAppointmentNotes'),
                  width: double.infinity,
                  margin: const EdgeInsets.only(top: 8),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: scheme.surface,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Symbols.sticky_note_2_rounded,
                        size: 20,
                        color: scheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 8),
                      Expanded(child: Text(notes)),
                    ],
                  ),
                ),
              if (place.isNotEmpty && a.at.isAfter(ref.watch(clockProvider)()))
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: FilledButton.icon(
                    key: const Key('todayDirections'),
                    icon: const Icon(Symbols.directions_rounded),
                    label: Text(l10n.directions),
                    onPressed: () => openDirections(
                      context,
                      placeNamed(places, place)?.query ?? place,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Next appointment, on a later day: one compact line.
class NextAppointmentLine extends StatelessWidget {
  const NextAppointmentLine(this.appointment, {super.key});
  final Appointment appointment;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final a = appointment;
    return Card(
      key: ValueKey('nextAppointment${a.id}'),
      margin: const EdgeInsets.only(bottom: 12),
      color: scheme.surfaceContainerLow,
      child: ListTile(
        leading: Icon(appointmentIcon(a.kind)),
        title: Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: '${l10n.nextAppointment} · ',
                style: TextStyle(color: scheme.onSurfaceVariant),
              ),
              TextSpan(
                text: shortWeekdayDate(a.at),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              TextSpan(text: ' ${appointmentLabel(l10n, a)}'),
            ],
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (hasNotes(a.notes)) ...[
              const NoteMark(),
              const SizedBox(width: 4),
            ],
            const Icon(Symbols.chevron_right_rounded),
          ],
        ),
        onTap: () => context.push('/tracking/appointments/${a.id}'),
      ),
    );
  }
}
