import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import '../data/providers.dart';
import '../domain/appointments.dart';
import '../domain/rhythm.dart';
import '../l10n/app_localizations.dart';
import 'add_button.dart';
import 'appointment_sheet_screen.dart';
import 'care_places_screen.dart';
import 'clear_button.dart';
import 'delete_actions.dart';
import 'document_review_screen.dart';
import 'format.dart';
import 'large_text.dart';
import 'screen_title.dart';
import 'theme.dart';
import 'tracking_screen.dart';

IconData appointmentIcon(AppointmentKind k) => switch (k) {
  AppointmentKind.followUp => Symbols.stethoscope_rounded,
  AppointmentKind.bloodTest => Symbols.biotech_rounded,
  AppointmentKind.exam => Symbols.clinical_notes_rounded,
};

/// One appointment: what, when, where; opens the editor.
class AppointmentTile extends ConsumerWidget {
  const AppointmentTile(this.appointment, {super.key, this.offerNext = false});
  final Appointment appointment;

  /// Past appointment last of its series: « Planifier le suivant » under it.
  final bool offerNext;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final a = appointment;
    return KeyedSubtree(
      key: ValueKey('appointment${a.id}'),
      child: offerNext
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _tile(context, l10n, a),
                Padding(
                  padding: const EdgeInsets.only(left: 56, bottom: 4),
                  child: TextButton.icon(
                    key: ValueKey('planNext${a.id}'),
                    icon: const Icon(Symbols.event_repeat_rounded),
                    label: Text(l10n.planNext),
                    onPressed: () => planNextAppointment(context, ref, a),
                  ),
                ),
              ],
            )
          : _tile(context, l10n, a),
    );
  }

  Widget _tile(BuildContext context, AppLocalizations l10n, Appointment a) {
    return ListTile(
      leading: Icon(appointmentIcon(a.kind)),
      title: Text(appointmentLabel(l10n, a)),
      subtitle: Text(
        [
          appointmentWhen(a.at),
          if (a.place case final p? when p.trim().isNotEmpty) p.trim(),
        ].join(' · '),
      ),
      trailing: hasNotes(a.notes)
          ? const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                NoteMark(),
                SizedBox(width: 4),
                Icon(Symbols.chevron_right_rounded),
              ],
            )
          : const Icon(Symbols.chevron_right_rounded),
      onTap: () => context.push('/tracking/appointments/${a.id}'),
    );
  }
}

/// Appointments grouped by month, one card per day (rdv-liste/retenu.html):
/// the date in a block, the place once when shared, one line per appointment.
List<Widget> appointmentDays(
  BuildContext context,
  WidgetRef ref,
  List<Appointment> list, {
  required List<Appointment> all,
  required DateTime now,
  bool past = false,
}) {
  final days = <DateTime, List<Appointment>>{};
  for (final a in list) {
    days
        .putIfAbsent(DateTime(a.at.year, a.at.month, a.at.day), () => [])
        .add(a);
  }
  final out = <Widget>[];
  DateTime? month;
  var first = true;
  for (final MapEntry(key: day, value: items) in days.entries) {
    if (month == null || month.year != day.year || month.month != day.month) {
      month = DateTime(day.year, day.month);
      out.add(
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 12, 4, 6),
          child: Text(
            monthYear(month),
            style: Theme.of(context).textTheme.titleSmall,
          ),
        ),
      );
    }
    out.add(
      _DayCard(
        day: day,
        items: items..sort((a, b) => a.at.compareTo(b.at)),
        all: all,
        now: now,
        past: past,
        soonest: !past && first,
      ),
    );
    first = false;
  }
  return out;
}

class _DayCard extends ConsumerWidget {
  const _DayCard({
    required this.day,
    required this.items,
    required this.all,
    required this.now,
    required this.past,
    required this.soonest,
  });
  final DateTime day;
  final List<Appointment> items;
  final List<Appointment> all;
  final DateTime now;
  final bool past;

  /// Nearest upcoming day: « Dans 4 jours ».
  final bool soonest;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    String? placeOf(Appointment a) =>
        a.place?.trim().isEmpty ?? true ? null : a.place!.trim();
    final places = {for (final a in items) placeOf(a)};
    final shared = places.length == 1 ? places.single : null;
    final today = DateTime(now.year, now.month, now.day);
    final inDays = daysBetween(today, day);
    final muted = past ? scheme.onSurfaceVariant : null;
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      color: scheme.surfaceContainerHigh,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 4, 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 50,
              padding: const EdgeInsets.symmetric(vertical: 6),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  Text(
                    DateFormat('E', 'fr').format(day),
                    style: theme.textTheme.labelSmall,
                  ),
                  Text(
                    '${day.day}',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: muted,
                    ),
                  ),
                  Text(
                    DateFormat('MMM', 'fr').format(day),
                    style: theme.textTheme.labelSmall,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (shared != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 2),
                      child: Row(
                        children: [
                          Icon(
                            Symbols.location_on_rounded,
                            size: 16,
                            color: scheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              shared,
                              style: theme.textTheme.bodySmall,
                            ),
                          ),
                          if (!past) DirectionsButton(placeName: shared),
                        ],
                      ),
                    ),
                  for (final (i, a) in items.indexed) ...[
                    if (i > 0) const Divider(height: 1),
                    KeyedSubtree(
                      key: ValueKey('appointment${a.id}'),
                      child: InkWell(
                        onTap: () =>
                            context.push('/tracking/appointments/${a.id}'),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Row(
                            children: [
                              Icon(
                                appointmentIcon(a.kind),
                                size: 20,
                                color: scheme.onSurfaceVariant,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      appointmentLabel(l10n, a),
                                      style: theme.textTheme.titleMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.bold,
                                            color: muted,
                                          ),
                                    ),
                                    Text(
                                      [
                                        timeOf(a.at),
                                        if (shared == null) ?placeOf(a),
                                      ].join(' · '),
                                      style: theme.textTheme.bodyMedium
                                          ?.copyWith(
                                            color: scheme.onSurfaceVariant,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                              if (hasNotes(a.notes)) ...[
                                const NoteMark(),
                                const SizedBox(width: 4),
                              ],
                              Icon(
                                Symbols.chevron_right_rounded,
                                color: scheme.onSurfaceVariant,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    if (a.kind == AppointmentKind.bloodTest &&
                        (a.resultsHandled ||
                            resultsPending([a], now).isNotEmpty))
                      _ResultsState(a),
                    if (past && needsNext(a, all, now))
                      TextButton.icon(
                        key: ValueKey('planNext${a.id}'),
                        icon: const Icon(Symbols.event_repeat_rounded),
                        label: Text(l10n.planNext),
                        onPressed: () => planNextAppointment(context, ref, a),
                      ),
                  ],
                  if (soonest)
                    Padding(
                      padding: const EdgeInsets.only(top: 4, bottom: 4),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: scheme.primaryContainer,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          l10n.appointmentInDays(inDays),
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: scheme.onPrimaryContainer,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Past blood test: results handled (green check), or a link to enter them.
class _ResultsState extends ConsumerWidget {
  const _ResultsState(this.a);
  final Appointment a;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    if (a.resultsHandled) {
      final ok = StatusColors.of(context).taken;
      return Padding(
        key: ValueKey('resultsDone${a.id}'),
        padding: const EdgeInsets.only(left: 28, bottom: 4),
        child: Row(
          children: [
            Icon(Symbols.check_rounded, size: 16, color: ok),
            const SizedBox(width: 4),
            Text(
              l10n.resultsDone,
              style: theme.textTheme.bodySmall?.copyWith(color: ok),
            ),
          ],
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.only(left: 20),
      child: TextButton.icon(
        key: ValueKey('resultsTodo${a.id}'),
        icon: const Icon(Symbols.biotech_rounded, size: 18),
        label: Text(l10n.resultsToEnter),
        onPressed: () => context.push('/tracking/panel?appointment=${a.id}'),
      ),
    );
  }
}

/// Upcoming appointments by month, past ones folded at the bottom.
class AppointmentList extends ConsumerStatefulWidget {
  const AppointmentList({super.key, this.pastOpen = false});
  final bool pastOpen;

  @override
  ConsumerState<AppointmentList> createState() => _AppointmentListState();
}

class _AppointmentListState extends ConsumerState<AppointmentList> {
  late bool _open = widget.pastOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final now = ref.watch(clockProvider)();
    final all = ref.watch(appointmentsProvider).value ?? const <Appointment>[];
    final next = upcoming(all, now);
    final past = [
      for (final a in all.reversed)
        if (!a.at.isAfter(now)) a,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (next.isEmpty)
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(l10n.noAppointment),
          )
        else
          ...appointmentDays(context, ref, next, all: all, now: now),
        if (past.isNotEmpty) ...[
          const SizedBox(height: 4),
          Card(
            margin: const EdgeInsets.only(bottom: 8),
            color: theme.colorScheme.surfaceContainerHigh,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: ListTile(
              key: const Key('pastAppointments'),
              leading: const Icon(Symbols.history_rounded),
              title: Text(
                l10n.pastAppointmentsCount(past.length),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              trailing: Icon(
                _open
                    ? Symbols.expand_less_rounded
                    : Symbols.expand_more_rounded,
              ),
              onTap: () => setState(() => _open = !_open),
            ),
          ),
          if (_open)
            ...appointmentDays(
              context,
              ref,
              past,
              all: all,
              now: now,
              past: true,
            ),
        ],
      ],
    );
  }
}

/// Opens a new appointment like [a], on the proposed date, to be checked.
void planNextAppointment(BuildContext context, WidgetRef ref, Appointment a) {
  final all = ref.read(appointmentsProvider).value ?? const <Appointment>[];
  final at = suggestNextDate(a, all, ref.read(clockProvider)());
  context.push(
    '/tracking/appointments/new',
    extra: AppointmentTemplate(a, at, next: true),
  );
}

/// Prefill of a new appointment: a duplicate, or the next one of a series.
class AppointmentTemplate {
  const AppointmentTemplate(this.source, this.at, {this.next = false});
  final Appointment source;
  final DateTime at;
  final bool next;
}

/// Every appointment: upcoming first (soonest on top), then past ones (latest on top).
class AppointmentsScreen extends ConsumerWidget {
  const AppointmentsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: ScreenTitle(l10n.appointments),
        actions: [
          IconButton(
            key: const Key('readAppointment'),
            tooltip: l10n.readAppointment,
            icon: const Icon(Symbols.document_scanner_rounded),
            onPressed: () => readDocument(context, DocumentKind.appointment),
          ),
        ],
      ),
      floatingActionButton: AddButton(
        label: l10n.newAppointment,
        onPressed: () => newAppointment(context),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(12, 0, 12, 96),
        children: const [AppointmentList(pastOpen: true)],
      ),
    );
  }
}

/// Creates ([appointmentId] null) or edits an appointment; [template] prefills a duplicate.
class AppointmentEditScreen extends ConsumerStatefulWidget {
  const AppointmentEditScreen({super.key, this.appointmentId, this.template});
  final int? appointmentId;
  final AppointmentTemplate? template;

  @override
  ConsumerState<AppointmentEditScreen> createState() =>
      _AppointmentEditScreenState();
}

class _AppointmentEditScreenState extends ConsumerState<AppointmentEditScreen> {
  final _title = TextEditingController();
  final _place = TextEditingController();
  final _notes = TextEditingController();
  AppointmentKind _kind = AppointmentKind.followUp;
  late DateTime _at;
  List<int> _offsets = [...defaultReminderOffsets];
  bool _beforeIntake = false;
  Appointment? _existing;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    final now = ref.read(clockProvider)();
    _at = DateTime(now.year, now.month, now.day + 1, 9);
    if (widget.template case final t?) {
      _fill(t.source);
      _at = t.at;
    }
    final id = widget.appointmentId;
    if (id == null) {
      _loading = false;
      return;
    }
    ref.read(databaseProvider).appointment(id).then((a) {
      if (!mounted) return;
      setState(() {
        _existing = a;
        if (a != null) {
          _fill(a);
          _at = a.at;
        }
        _loading = false;
      });
    });
  }

  void _fill(Appointment a) {
    _kind = a.kind;
    _title.text = a.title ?? '';
    _place.text = a.place ?? '';
    _notes.text = a.notes ?? '';
    _offsets = parseOffsets(a.reminders);
    _beforeIntake = a.beforeIntake;
  }

  @override
  void dispose() {
    _title.dispose();
    _place.dispose();
    _notes.dispose();
    super.dispose();
  }

  String? _clean(TextEditingController c) =>
      c.text.trim().isEmpty ? null : c.text.trim();

  /// Warns when a "before treatment" blood test comes after the day's first intake; true to save.
  Future<bool> _scheduleOk() async {
    final conflict = conflictingIntake(
      _at,
      await ref.read(databaseProvider).activeIntakes(),
    );
    if (conflict == null || !mounted) return conflict == null;
    final l10n = AppLocalizations.of(context);
    final intake = conflict.intake;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: Icon(
          Symbols.warning_rounded,
          color: Theme.of(context).colorScheme.error,
        ),
        title: Text(l10n.scheduleConflictTitle),
        content: Text(
          l10n.scheduleConflictMessage(
            intake.label,
            timeOf(firstIntakeTime([conflict], _at)!),
            timeOf(_at),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.changeTime),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.saveAnyway),
          ),
        ],
      ),
    );
    return ok ?? false;
  }

  Future<void> _save() async {
    final beforeIntake = _kind == AppointmentKind.bloodTest && _beforeIntake;
    if (beforeIntake && !await _scheduleOk()) return;
    final db = ref.read(databaseProvider);
    await db.rememberPlace(_clean(_place));
    final existing = _existing;
    if (existing == null) {
      await db.addAppointment(
        AppointmentsCompanion.insert(
          kind: _kind,
          title: Value(_clean(_title)),
          at: _at,
          place: Value(_clean(_place)),
          notes: Value(_clean(_notes)),
          reminders: encodeOffsets(_offsets),
          beforeIntake: Value(beforeIntake),
        ),
      );
    } else {
      await db.updateAppointment(
        existing.copyWith(
          kind: _kind,
          title: Value(_clean(_title)),
          at: _at,
          place: Value(_clean(_place)),
          notes: Value(_clean(_notes)),
          reminders: encodeOffsets(_offsets),
          beforeIntake: beforeIntake,
          // Moved to the future: results are expected again.
          resultsHandled: _at.isAfter(ref.read(clockProvider)())
              ? false
              : existing.resultsHandled,
        ),
      );
    }
    if (mounted) context.pop();
  }

  Future<void> _delete() async {
    if (await deleteAppointmentFlow(context, ref, _existing!.id) && mounted) {
      context.pop();
    }
  }

  Future<void> _addReminder() async {
    final minutes = await showDialog<int>(
      context: context,
      builder: (_) => const _ReminderDialog(),
    );
    if (minutes != null && minutes > 0) {
      setState(
        () => _offsets = parseOffsets(encodeOffsets([..._offsets, minutes])),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final existing = _existing;
    return Scaffold(
      appBar: AppBar(
        title: ScreenTitle(
          widget.appointmentId == null
              ? l10n.newAppointment
              : l10n.editAppointment,
        ),
        actions: [
          if (existing != null) ...[
            IconButton(
              tooltip: l10n.duplicate,
              icon: const Icon(Symbols.content_copy_rounded),
              // A duplicate is usually the same appointment one week later.
              onPressed: () => context.pushReplacement(
                '/tracking/appointments/new',
                extra: AppointmentTemplate(
                  existing,
                  DateTime(
                    existing.at.year,
                    existing.at.month,
                    existing.at.day + 7,
                    existing.at.hour,
                    existing.at.minute,
                  ),
                ),
              ),
            ),
            IconButton(
              tooltip: l10n.delete,
              icon: const Icon(Symbols.delete_rounded),
              onPressed: _delete,
            ),
          ],
          TextButton(onPressed: _save, child: Text(l10n.save)),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(l10n.appointmentKind),
                const SizedBox(height: 8),
                SegmentedButton<AppointmentKind>(
                  direction: choicesAxis(context),
                  style: choicesStyle(context),
                  showSelectedIcon: false,
                  segments: [
                    for (final k in AppointmentKind.values)
                      ButtonSegment(
                        value: k,
                        label: Text(appointmentKindLabel(l10n, k)),
                      ),
                  ],
                  selected: {_kind},
                  onSelectionChanged: (s) => setState(() => _kind = s.first),
                ),
                if (_kind == AppointmentKind.bloodTest)
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    value: _beforeIntake,
                    title: Text(l10n.beforeIntake),
                    subtitle: Text(l10n.beforeIntakeDetail),
                    onChanged: (v) =>
                        setState(() => _beforeIntake = v ?? false),
                  ),
                const SizedBox(height: 8),
                TextField(
                  controller: _title,
                  maxLength: 100,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    suffixIcon: ClearButton(controller: _title),
                    labelText: l10n.appointmentTitle,
                    hintText: l10n.appointmentTitleHint,
                    hintMaxLines: 2,
                  ),
                ),
                EndTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Symbols.event_rounded),
                  title: Text(l10n.appointmentAt),
                  end: Text(
                    appointmentWhen(_at),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  onTap: () async {
                    final d = await pickDateTime(context, _at, future: true);
                    if (d != null) setState(() => _at = d);
                  },
                ),
                if (widget.template?.next ?? false)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      l10n.planNextDateHint,
                      key: const ValueKey('planNextHint'),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                TextField(
                  controller: _place,
                  maxLength: 200,
                  textCapitalization: TextCapitalization.sentences,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    suffixIcon: ClearButton(controller: _place),
                    labelText: l10n.appointmentPlace,
                  ),
                ),
                PlaceChips(
                  selected: _place.text,
                  onPick: (name) => setState(() => _place.text = name),
                ),
                TextField(
                  controller: _notes,
                  maxLines: 3,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    suffixIcon: ClearButton(controller: _notes),
                    labelText: l10n.appointmentNotes,
                  ),
                ),
                const SizedBox(height: 16),
                Text(l10n.appointmentReminders),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (_offsets.isEmpty) Chip(label: Text(l10n.noReminder)),
                    for (final m in _offsets)
                      InputChip(
                        label: Text(l10n.reminderBefore(offsetLabel(m))),
                        onDeleted: () =>
                            setState(() => _offsets = [..._offsets]..remove(m)),
                      ),
                    if (_offsets.length < maxRemindersPerAppointment)
                      ActionChip(
                        avatar: const Icon(Symbols.add_rounded),
                        label: Text(l10n.addReminder),
                        onPressed: _addReminder,
                      ),
                  ],
                ),
                if (existing != null &&
                    !existing.at.isAfter(ref.read(clockProvider)())) ...[
                  const SizedBox(height: 24),
                  FilledButton.tonalIcon(
                    key: const ValueKey('planNextEdit'),
                    icon: const Icon(Symbols.event_repeat_rounded),
                    label: Text(l10n.planNext),
                    onPressed: () {
                      final all =
                          ref.read(appointmentsProvider).value ??
                          const <Appointment>[];
                      context.pushReplacement(
                        '/tracking/appointments/new',
                        extra: AppointmentTemplate(
                          existing,
                          suggestNextDate(
                            existing,
                            all,
                            ref.read(clockProvider)(),
                          ),
                          next: true,
                        ),
                      );
                    },
                  ),
                ],
              ],
            ),
    );
  }
}

enum ReminderUnit { minutes, hours, days }

/// Minutes before the appointment, null when [amount] is not a number from one
/// minute to one year.
int? reminderMinutes(String amount, ReminderUnit unit) {
  const year = 365 * 24 * 60;
  final n = int.tryParse(amount.trim());
  if (n == null || n <= 0 || n > year) return null;
  final minutes = switch (unit) {
    ReminderUnit.minutes => n,
    ReminderUnit.hours => n * 60,
    ReminderUnit.days => n * 24 * 60,
  };
  return minutes > year ? null : minutes;
}

class _ReminderDialog extends StatefulWidget {
  const _ReminderDialog();

  @override
  State<_ReminderDialog> createState() => _ReminderDialogState();
}

class _ReminderDialogState extends State<_ReminderDialog> {
  final _amount = TextEditingController(text: '2');
  ReminderUnit _unit = ReminderUnit.hours;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.reminderAmount),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _amount,
            keyboardType: TextInputType.number,
            autofocus: true,
          ),
          const SizedBox(height: 12),
          SegmentedButton<ReminderUnit>(
            direction: choicesAxis(context),
            style: choicesStyle(context),
            showSelectedIcon: false,
            segments: [
              ButtonSegment(
                value: ReminderUnit.minutes,
                label: Text(l10n.unitMinutes),
              ),
              ButtonSegment(
                value: ReminderUnit.hours,
                label: Text(l10n.unitHours),
              ),
              ButtonSegment(
                value: ReminderUnit.days,
                label: Text(l10n.unitDays),
              ),
            ],
            selected: {_unit},
            onSelectionChanged: (s) => setState(() => _unit = s.first),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () {
            final minutes = reminderMinutes(_amount.text, _unit);
            if (minutes != null) Navigator.pop(context, minutes);
          },
          child: Text(l10n.save),
        ),
      ],
    );
  }
}
