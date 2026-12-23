import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import '../data/providers.dart';
import '../domain/appointments.dart';
import '../domain/contacts.dart';
import '../domain/day.dart';
import '../domain/lateness.dart';
import '../domain/reminders.dart';
import '../l10n/app_localizations.dart';
import 'contacts_ui.dart';
import 'format.dart';
import 'theme.dart';
import 'zone_names.dart';

/// Marks a whole intake as taken (asking the time when late), confirms it, then offers to settle older unmarked intakes.
/// Marks [item] taken; true once saved. The confirmation offers « Annuler ».
Future<bool> markTaken(
  BuildContext context,
  WidgetRef ref,
  DayIntake item,
) async {
  final takenAt = await askIntakeTime(context, ref, item);
  if (takenAt == null) return false;
  final db = ref.read(databaseProvider);
  final intakeId = item.intake.intake.id;
  await db.markIntake(
    intakeId,
    item.scheduled,
    IntakeStatus.taken,
    takenAt: takenAt,
  );
  if (!context.mounted) return true;
  final l10n = AppLocalizations.of(context);
  await showLatenessAlert(context, ref, item, [
    for (final l in item.intake.lines) (l.drug, takenAt),
  ]);
  if (!context.mounted) return true;
  final confirmation = l10n.savedConfirmation(
    intakeReference(l10n, item.intake, item.scheduled),
    timeOf(takenAt),
  );
  final pending = await settleBefore(
    context,
    ref,
    item.scheduled,
    confirmation: confirmation,
  );
  if (pending == 0 && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(confirmation),
        duration: const Duration(seconds: 6),
        // With an action, Flutter keeps the bar until tapped otherwise.
        persist: false,
        action: SnackBarAction(
          key: const Key('undoTaken'),
          label: l10n.cancel,
          onPressed: () => db.clearIntake(intakeId, item.scheduled),
        ),
      ),
    );
  }
  return true;
}

/// True when a drug taken in several times has a box part not taken ("2 × 1 mg non pris").
bool hasMissedPart(AppLocalizations l10n, String? detail) =>
    detail != null && detail.contains(l10n.partNotTaken('').trim());

/// Status of one drug chosen in the intake detail; [takenAt] null = ask the time;
/// [detail] set when taken in several times ("2 × 1 mg à 20:00 + 1 × 5 mg à 22:40").
typedef DrugEntry = ({IntakeStatus status, DateTime? takenAt, String? detail});

/// Saves the entries chosen in the intake detail: one time question for the drugs
/// taken without their own time, then a single missed-dose alert when one is not.
Future<void> saveIntakeEntry(
  BuildContext context,
  WidgetRef ref,
  DayIntake item,
  Map<int, DrugEntry> changed,
) async {
  final lines = item.intake.lines;
  if (lines.every(
    (l) =>
        changed[l.drug.id] ==
        (status: IntakeStatus.taken, takenAt: null, detail: null),
  )) {
    await markTaken(context, ref, item);
    return;
  }
  DateTime? common;
  if (changed.values.any(
    (e) => e.status == IntakeStatus.taken && e.takenAt == null,
  )) {
    common = await askIntakeTime(context, ref, item);
    if (common == null) return;
  }
  final db = ref.read(databaseProvider);
  await db.transaction(() async {
    for (final IntakeLine(:line, :drug) in lines) {
      if (changed[drug.id] case (
        :final status,
        :final takenAt,
        :final detail,
      )) {
        await db.markDrug(
          line,
          item.scheduled,
          status,
          takenAt: takenAt ?? common,
          detail: detail,
        );
      }
    }
  });
  if (!context.mounted) return;
  final l10n = AppLocalizations.of(context);
  final reference = intakeReference(l10n, item.intake, item.scheduled);
  final taken = [
    for (final IntakeLine(:drug) in lines)
      if (changed[drug.id] case (
        status: IntakeStatus.taken,
        :final takenAt,
        detail: _,
      ))
        (drug, takenAt ?? common!),
  ];
  if (changed.values.any(
    (e) => e.status == IntakeStatus.notTaken || hasMissedPart(l10n, e.detail),
  )) {
    await showMissedDoseAlert(context, ref, reference);
  } else if (await showLatenessAlert(context, ref, item, taken)) {
    return;
  } else if (context.mounted) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(l10n.entrySaved(reference))));
  }
}

/// Reminds that a blood test is planned before this intake; true to go on.
Future<bool> confirmBeforeBloodTest(
  BuildContext context,
  Appointment bloodTest,
) async {
  final l10n = AppLocalizations.of(context);
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      icon: const Icon(Symbols.biotech_rounded),
      title: Text(l10n.bloodTestPendingTitle),
      content: Text(l10n.bloodTestPendingMessage(timeOf(bloodTest.at))),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text(l10n.earlyIntakeConfirm),
        ),
      ],
    ),
  );
  return ok ?? false;
}

/// "35 min", "2 h 40"; non-breaking spaces keep it on one line.
String delayLabel(int minutes) => minutes < 60
    ? '$minutes\u00a0min'
    : '${minutes ~/ 60}\u00a0h${minutes % 60 == 0 ? '' : '\u00a0${(minutes % 60).toString().padLeft(2, '0')}'}';

/// Drugs taken more than [late] after [scheduled]: "Prograf : 22:40 (2 h 40 de retard)".
List<String> lateLines(
  AppLocalizations l10n,
  DateTime scheduled,
  Iterable<(Drug, DateTime)> taken,
  Duration late,
) => [
  for (final (drug, at) in taken)
    if (isLate(scheduled, at, late))
      l10n.lateLine(
        drugLabel(drug),
        timeOf(at),
        delayLabel(at.difference(scheduled).inMinutes),
      ),
];

/// Warns that the intake is validated well before its time; true to go on.
Future<bool> confirmEarlyIntake(
  BuildContext context,
  DayIntake item,
  DateTime now,
) async {
  final l10n = AppLocalizations.of(context);
  final delay = delayLabel(item.scheduled.difference(now).inMinutes);
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      icon: Icon(
        Symbols.warning_rounded,
        color: Theme.of(context).colorScheme.error,
      ),
      title: Text(l10n.earlyIntakeTitle),
      content: Text(
        l10n.earlyIntakeMessage(
          zonedTime(l10n, item.scheduled, item.intake.home),
          delay,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text(l10n.earlyIntakeConfirm),
        ),
      ],
    ),
  );
  return ok ?? false;
}

/// Asks for confirmation when early, the intake time when late or [alwaysAsk]
/// (after a warning once it is considered forgotten); null when the user cancels.
Future<DateTime?> askIntakeTime(
  BuildContext context,
  WidgetRef ref,
  DayIntake item, {
  bool alwaysAsk = false,
}) async {
  final scheduled = item.scheduled;
  final now = ref.read(clockProvider)();
  final bloodTest = bloodTestBefore(
    scheduled,
    ref.read(intakesProvider).value ?? const [],
    ref.read(appointmentsProvider).value ?? const [],
  );
  if (bloodTest != null &&
      bloodTest.at.isAfter(now) &&
      !await confirmBeforeBloodTest(context, bloodTest)) {
    return null;
  }
  if (!context.mounted) return null;
  if (isEarly(scheduled, now)) {
    return await confirmEarlyIntake(context, item, now) ? now : null;
  }
  final delays = await _delays(ref);
  if (!alwaysAsk && !isLate(scheduled, now, delays.late)) return now;
  final limit = scheduled.add(await _forgetAfter(ref, item));
  if (!context.mounted) return null;
  if (now.isAfter(limit) && !await _confirmForgotten(context, ref, limit)) {
    return null;
  }
  if (!context.mounted) return null;
  final l10n = AppLocalizations.of(context);
  final choice = await showDialog<DateTime>(
    context: context,
    builder: (context) => SimpleDialog(
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            intakeReference(l10n, item.intake, scheduled),
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 8),
          Text(l10n.intakeTimeTitle),
        ],
      ),
      children: [
        SimpleDialogOption(
          onPressed: () => Navigator.pop(context, scheduled),
          child: Text(l10n.scheduledTime(timeOf(scheduled))),
        ),
        SimpleDialogOption(
          onPressed: () => Navigator.pop(context, now),
          child: Text(l10n.nowTime(timeOf(now))),
        ),
        SimpleDialogOption(
          onPressed: () async {
            final picked = await pickIntakeTime(context, scheduled, now);
            if (picked == null || !context.mounted) return;
            Navigator.pop(context, picked);
          },
          child: Text(l10n.otherTime),
        ),
      ],
    ),
  );
  return choice;
}

/// Time picker for an occurrence scheduled at [scheduled]; a time more than 12 h
/// before it means the next day (23:00 intake taken at 00:30).
Future<DateTime?> pickIntakeTime(
  BuildContext context,
  DateTime scheduled,
  DateTime initial,
) async {
  final t = await showTimePicker(
    context: context,
    initialTime: TimeOfDay.fromDateTime(initial),
  );
  if (t == null) return null;
  final picked = DateTime(
    scheduled.year,
    scheduled.month,
    scheduled.day,
    t.hour,
    t.minute,
  );
  return picked.isBefore(scheduled.subtract(const Duration(hours: 12)))
      ? DateTime(picked.year, picked.month, picked.day + 1, t.hour, t.minute)
      : picked;
}

/// Settles every unresolved intake scheduled before [before]; false if the user backs out.
Future<int> settleBefore(
  BuildContext context,
  WidgetRef ref,
  DateTime? before, {
  String? confirmation,
}) async {
  final db = ref.read(databaseProvider);
  final now = ref.read(clockProvider)();
  final intakes = await db.activeIntakes();
  final start = DateTime(now.year, now.month, now.day - 1);
  final history = await db.historyBetween(
    start,
    DateTime(start.year, start.month, start.day + 3),
  );
  final entries = toSettle(
    intakes,
    history,
    now,
  ).where((o) => before == null || o.scheduled.isBefore(before)).toList();
  for (final (i, o) in entries.indexed) {
    if (!context.mounted) break;
    final settled = await settle(
      context,
      ref,
      o,
      confirmation: i == 0 ? confirmation : null,
    );
    if (!settled) break;
  }
  return entries.length;
}

/// "Finally taken?" for one occurrence; false if dismissed.
Future<bool> settle(
  BuildContext context,
  WidgetRef ref,
  DayIntake o, {
  String? confirmation,
}) async {
  final l10n = AppLocalizations.of(context);
  final intake = o.intake.intake;
  final now = ref.read(clockProvider)();
  final missed = now.difference(o.scheduled) > await _forgetAfter(ref, o);
  if (!context.mounted) return false;
  final answer = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(missed ? l10n.missedDoseTitle : l10n.settleTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (confirmation != null) ...[
            Row(
              children: [
                Icon(
                  Symbols.check_circle_rounded,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Expanded(child: Text(confirmation)),
              ],
            ),
            const Divider(height: 32),
          ],
          Text(
            intakeReference(l10n, o.intake, o.scheduled),
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Text(l10n.settleQuestion),
        ],
      ),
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
  if (answer == null || !context.mounted) return false;
  final takenAt = answer
      ? await askIntakeTime(context, ref, o, alwaysAsk: true)
      : null;
  if (answer && takenAt == null) return false;
  if (!context.mounted) return false;
  final note = await _confirmSettlement(context, o, takenAt, now);
  if (note == null) return false;
  final db = ref.read(databaseProvider);
  await db.markIntake(
    intake.id,
    o.scheduled,
    answer ? IntakeStatus.taken : IntakeStatus.notTaken,
    takenAt: takenAt,
    note: note.isEmpty ? null : note,
    onlyUnmarked: true,
  );
  if (!context.mounted) return true;
  if (answer) {
    await showLatenessAlert(context, ref, o, [
      for (final l in o.intake.lines) (l.drug, takenAt!),
    ]);
  } else {
    await showMissedDoseAlert(
      context,
      ref,
      intakeReference(AppLocalizations.of(context), o.intake, o.scheduled),
    );
  }
  return true;
}

/// Summary the patient confirms before saving; returns the note ('' when none), null if cancelled.
Future<String?> _confirmSettlement(
  BuildContext context,
  DayIntake o,
  DateTime? takenAt,
  DateTime now,
) => showDialog<String>(
  context: context,
  builder: (_) => _SettlementConfirmation(o: o, takenAt: takenAt, now: now),
);

class _SettlementConfirmation extends StatefulWidget {
  const _SettlementConfirmation({
    required this.o,
    required this.takenAt,
    required this.now,
  });

  final DayIntake o;
  final DateTime? takenAt;
  final DateTime now;

  @override
  State<_SettlementConfirmation> createState() =>
      _SettlementConfirmationState();
}

class _SettlementConfirmationState extends State<_SettlementConfirmation> {
  final _note = TextEditingController();

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final o = widget.o;
    final takenAt = widget.takenAt;
    return AlertDialog(
      title: Text(l10n.confirmSettlementTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              intakeReference(l10n, o.intake, o.scheduled),
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            Text(
              takenAt == null
                  ? l10n.resultNotTaken
                  : l10n.resultTaken(timeOf(takenAt)),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _note,
              maxLines: 3,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: l10n.noteOptional,
                hintText: l10n.noteHint,
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _note.text.trim()),
          child: Text(l10n.confirm),
        ),
      ],
    );
  }
}

/// Waits for the intakes: before they are loaded (cold start from a
/// notification) the half-interval would be computed on this intake alone.
Future<Duration> _forgetAfter(WidgetRef ref, DayIntake item) async =>
    forgetAfter(item.intake, item.scheduled, await _intakes(ref));

/// Loaded value, else read from the database (a provider nobody listens to
/// would be disposed before it emits).
Future<List<IntakeWithDrugs>> _intakes(WidgetRef ref) async =>
    ref.read(intakesProvider).value ??
    await ref.read(databaseProvider).watchIntakes().first;

Future<LateDelays> _delays(WidgetRef ref) async =>
    ref.read(lateDelaysProvider).value ??
    await ref.read(databaseProvider).watchLateDelays().first;

/// Shown before asking the time of an intake considered forgotten; true when already taken.
Future<bool> _confirmForgotten(
  BuildContext context,
  WidgetRef ref,
  DateTime limit,
) async {
  final l10n = AppLocalizations.of(context);
  return _showDoseAlert(
    context,
    ref,
    null,
    l10n.forgottenTitle,
    dateOf(limit) == dateOf(ref.read(clockProvider)())
        ? l10n.forgottenBefore(timeOf(limit))
        : l10n.forgottenSince(dayMonth(limit), timeOf(limit)),
    confirm: l10n.alreadyTaken,
  );
}

/// Popup matching the latest intake time among [taken] (late, very late, forgotten);
/// false when on time and nothing was shown. Each level has its role:
/// « En retard » is noted, « Retard important » and « Oubliée » recall the team's
/// instructions.
Future<bool> showLatenessAlert(
  BuildContext context,
  WidgetRef ref,
  DayIntake item,
  List<(Drug, DateTime)> taken,
) async {
  if (taken.isEmpty) return false;
  final l10n = AppLocalizations.of(context);
  final latest = taken.map((t) => t.$2).reduce((a, b) => a.isAfter(b) ? a : b);
  final forget = await _forgetAfter(ref, item);
  final delays = await _delays(ref);
  final tier = lateness(latest.difference(item.scheduled), forget, delays);
  if (tier == Lateness.onTime) return false;
  final reference = intakeReference(l10n, item.intake, item.scheduled);
  final lines = lateLines(l10n, item.scheduled, taken, delays.late).join('\n');
  final db = ref.read(databaseProvider);
  final now = ref.read(clockProvider)();
  // The count only adds a line: a failed read never blocks the alert.
  var recent = (late: 0, veryLate: 0);
  try {
    recent = recentLateness(
      await db.historyBetween(
        now.subtract(const Duration(days: 8)),
        now.add(const Duration(days: 1)),
      ),
      await _intakes(ref),
      now,
      delays,
      exclude: (item.intake.intake.id, item.scheduled),
    );
  } catch (error) {
    debugPrint('Recent lateness not counted: ${error.runtimeType}');
  }
  if (!context.mounted) return false;
  switch (tier) {
    case Lateness.late:
      await _showLateNote(
        context,
        reference,
        '$lines\n\n${l10n.lateNoted}',
        recent.late + 1,
      );
    case Lateness.veryLate:
      final next = _nextFollowUp(ref, now);
      await _showDoseAlert(
        context,
        ref,
        reference,
        l10n.veryLateAlertTitle,
        lines,
        after: [
          next == null
              ? l10n.veryLateReport
              : l10n.veryLateReportOn(dayMonth(next)),
          if (recent.veryLate + 1 >= 2)
            l10n.veryLateRepeated(recent.veryLate + 1),
        ],
      );
    default:
      await _showDoseAlert(
        context,
        ref,
        reference,
        l10n.forgottenTitle,
        '$lines\n\n${l10n.forgottenAfterValidated(timeOf(item.scheduled.add(forget)))}',
        after: [l10n.missedAdvice],
      );
  }
  return true;
}

/// Next follow-up appointment, for « signalez-le lors de votre prochain rendez-vous ».
DateTime? _nextFollowUp(WidgetRef ref, DateTime now) {
  DateTime? best;
  for (final a
      in ref.read(appointmentsProvider).value ?? const <Appointment>[]) {
    if (a.kind != AppointmentKind.followUp || !a.at.isAfter(now)) continue;
    if (best == null || a.at.isBefore(best)) best = a.at;
  }
  return best;
}

/// « En retard »: noted in history, no protocol.
Future<void> _showLateNote(
  BuildContext context,
  String reference,
  String text,
  int count,
) {
  final l10n = AppLocalizations.of(context);
  return showDialog<void>(
    context: context,
    builder: (dialogContext) {
      final theme = Theme.of(dialogContext);
      return AlertDialog(
        icon: Icon(
          Symbols.schedule_rounded,
          color: StatusColors.of(dialogContext).late,
        ),
        title: Text(l10n.lateAlertTitle),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(reference, style: theme.textTheme.titleSmall),
              const SizedBox(height: 12),
              Text(text),
              const SizedBox(height: 12),
              Text(l10n.lateRepeat),
              const SizedBox(height: 12),
              Text(l10n.lateCount(count), style: theme.textTheme.titleSmall),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(l10n.close),
          ),
        ],
      );
    },
  );
}

/// Neutral missed-dose message: no dose advice, points to the leaflet and the team.
Future<void> showMissedDoseAlert(
  BuildContext context,
  WidgetRef ref,
  String intakeRef,
) async {
  final l10n = AppLocalizations.of(context);
  await _showDoseAlert(
    context,
    ref,
    intakeRef,
    l10n.missedAlertTitle,
    null,
    after: [l10n.missedAdvice],
  );
}

/// Dose popup: [text], then the team's instructions (or where to enter them),
/// then [after], with « Appeler l'équipe »; with [confirm], a second action
/// that returns true.
Future<bool> _showDoseAlert(
  BuildContext context,
  WidgetRef ref,
  String? intakeRef,
  String title,
  String? text, {
  String? confirm,
  List<String> after = const [],
}) async {
  final l10n = AppLocalizations.of(context);
  final db = ref.read(databaseProvider);
  final team = await db.team();
  final protocol = await db.missedDoseProtocol();
  if (!context.mounted) return false;
  final number = teamNumberAt(team, ref.read(clockProvider)());
  final phone = number?.phone ?? '';
  final name = team.name.isEmpty ? l10n.defaultTeam : team.name;
  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      final theme = Theme.of(dialogContext);
      return AlertDialog(
        icon: Icon(Symbols.warning_rounded, color: theme.colorScheme.error),
        title: Text(title),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (intakeRef != null) ...[
                Text(intakeRef, style: theme.textTheme.titleSmall),
                const SizedBox(height: 12),
              ],
              if (text != null && text.trim().isNotEmpty) ...[
                Text(text.trim()),
                const SizedBox(height: 16),
              ],
              Text(l10n.followProtocol),
              const SizedBox(height: 8),
              Card(
                key: const Key('alertProtocol'),
                margin: EdgeInsets.zero,
                color: theme.colorScheme.surfaceContainerHigh,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: protocol.isNotEmpty
                      ? Text(protocol)
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(l10n.protocolNotYet),
                            TextButton(
                              style: TextButton.styleFrom(
                                padding: EdgeInsets.zero,
                              ),
                              onPressed: () {
                                Navigator.pop(dialogContext);
                                context.push('/settings/missedDose');
                              },
                              child: Text(l10n.protocolEnter),
                            ),
                          ],
                        ),
                ),
              ),
              for (final a in after) ...[const SizedBox(height: 12), Text(a)],
              const SizedBox(height: 16),
              if (phone.isEmpty)
                Text(l10n.teamMissing, style: theme.textTheme.bodySmall)
              else ...[
                Text(name, style: theme.textTheme.bodyMedium),
                Text(
                  phone,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  number!.afterHours
                      ? l10n.afterHoursShort
                      : l10n.openingHoursShort,
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ],
          ),
        ),
        actions: [
          if (phone.isNotEmpty)
            FilledButton.icon(
              key: const Key('callTeam'),
              icon: const Icon(Symbols.call_rounded),
              label: Text(l10n.callTeam),
              onPressed: () => callNumber(context, phone),
            ),
          if (phone.isEmpty)
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                context.go('/settings/team');
              },
              child: Text(l10n.openSettings),
            ),
          if (confirm != null)
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(confirm),
            ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(l10n.close),
          ),
        ],
      );
    },
  );
  return result ?? false;
}
