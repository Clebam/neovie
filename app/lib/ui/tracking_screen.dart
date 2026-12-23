import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import '../data/providers.dart';
import '../domain/appointments.dart';
import '../domain/parameters.dart';
import '../l10n/app_localizations.dart';
import 'add_button.dart';
import 'format.dart';
import 'lab_history_screen.dart';
import 'large_text.dart';
import 'measurement_chart.dart';
import 'screen_title.dart';
import 'tracking_widgets.dart';

enum _TrackingTab { labs, vitals }

/// Suivi (18-suivi-retenu): lab results and vital signs in tabs,
/// one card per tracked parameter, « Ajouter » asks what to note.
class TrackingScreen extends ConsumerStatefulWidget {
  const TrackingScreen({super.key});

  @override
  ConsumerState<TrackingScreen> createState() => _TrackingScreenState();
}

class _TrackingScreenState extends ConsumerState<TrackingScreen> {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return DefaultTabController(
      length: _TrackingTab.values.length,
      child: Scaffold(
        appBar: AppBar(
          title: ScreenTitle(l10n.navTracking),
          actions: [
            IconButton(
              tooltip: l10n.editTrackedList,
              icon: const Icon(Symbols.settings_rounded),
              onPressed: () => context.push('/tracking/edit'),
            ),
          ],
          // Same tab bar as « Traitement ».
          bottom: TabBar(
            tabs: [
              Tab(
                icon: const Icon(Symbols.biotech_rounded),
                text: l10n.trackingLabs,
              ),
              Tab(
                icon: const Icon(Symbols.cardiology_rounded),
                text: l10n.trackingVitals,
              ),
            ],
          ),
        ),
        // One add button for both tabs, always at the same place.
        floatingActionButton: AddButton(
          label: l10n.addMeasurement,
          onPressed: () => showAddSheet(context, ref),
        ),
        body: asyncView(context, ref.watch(trackingProvider), (tracking) {
          final labs = tracking.trackedOf(ParameterKind.lab);
          final vitals = tracking.trackedOf(ParameterKind.vital);
          ListView list(List<Widget> children) => ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
            children: children,
          );
          return TabBarView(
            children: [
              list([
                const _NextAppointmentCard(),
                if (labs.isEmpty)
                  _empty(l10n.noTrackedLab)
                else
                  for (final p in labs) ParameterCard(parameter: p),
                Card(
                  margin: EdgeInsets.zero,
                  color: theme.colorScheme.surfaceContainerHigh,
                  child: ListTile(
                    leading: const Icon(Symbols.history_rounded),
                    title: Text(
                      l10n.labHistory,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(labHistorySummary(l10n, panelsOf(ref))),
                    trailing: const Icon(Symbols.chevron_right_rounded),
                    onTap: () => context.push('/tracking/history'),
                  ),
                ),
              ]),
              list([
                if (vitals.isEmpty)
                  _empty(l10n.noTrackedParameter)
                else
                  for (final p in vitals) ParameterCard(parameter: p),
              ]),
            ],
          );
        }),
      ),
    );
  }

  Widget _empty(String text) => Padding(
    padding: const EdgeInsets.all(24),
    child: Text(text, textAlign: TextAlign.center),
  );
}

/// Blue card with the next appointment, above the lab results.
class _NextAppointmentCard extends ConsumerWidget {
  const _NextAppointmentCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final next = upcoming(
      ref.watch(appointmentsProvider).value ?? const [],
      ref.watch(clockProvider)(),
    ).firstOrNull;
    if (next == null) return const SizedBox.shrink();
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: scheme.primaryContainer,
      child: ListTile(
        title: Text(l10n.nextAppointment),
        subtitle: Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: appointmentWhen(next.at),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              TextSpan(text: ' ${appointmentLabel(l10n, next)}'),
            ],
          ),
        ),
        trailing: const Icon(Symbols.calendar_month_rounded),
        onTap: () => context.push('/tracking/appointments/${next.id}'),
      ),
    );
  }
}

/// Route /tracking/:key: catalog or free entry, even if no longer tracked.
class ParameterRoute extends ConsumerWidget {
  const ParameterRoute({super.key, required this.parameterKey});
  final String parameterKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) => asyncView(
    context,
    ref.watch(trackingProvider),
    (tracking) => switch (tracking.byKey(parameterKey)) {
      final p? => ParameterScreen(parameter: p),
      null => Scaffold(
        appBar: AppBar(),
        body: Center(child: Text(AppLocalizations.of(context).noValue)),
      ),
    },
  );
}

/// History of one parameter, newest first.
class ParameterScreen extends ConsumerWidget {
  const ParameterScreen({super.key, required this.parameter});
  final Parameter parameter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final unit = parameter.unit(
      ref.watch(unitPreferencesProvider).value?[parameter.key],
    );
    return Scaffold(
      appBar: AppBar(title: ScreenTitle(parameterLabel(l10n, parameter))),
      floatingActionButton: AddButton(
        label: l10n.addMeasurement,
        onPressed: () => showMeasurementEditor(context, ref, parameter, unit),
      ),
      body: asyncView(
        context,
        ref.watch(measurementsProvider(parameter.key)),
        (rows) => rows.isEmpty
            ? Center(child: Text(l10n.noValue))
            : ListView(
                padding: const EdgeInsets.only(bottom: 96),
                children: [
                  MeasurementChart(
                    parameter: parameter,
                    unit: unit,
                    rows: rows,
                    now: ref.read(clockProvider)(),
                  ),
                  const Divider(),
                  for (final m in rows)
                    ListTile(
                      title: Text(measurementText(parameter, unit, m)),
                      subtitle: Text(
                        [
                          shortDateTime(m.measuredAt),
                          if (m.note case final n? when n.isNotEmpty) n,
                        ].join('\n'),
                      ),
                      onTap: () => showMeasurementEditor(
                        context,
                        ref,
                        parameter,
                        unit,
                        existing: m,
                      ),
                    ),
                ],
              ),
      ),
    );
  }
}

/// Date then time pickers; null when cancelled.
Future<DateTime?> pickDateTime(
  BuildContext context,
  DateTime initial, {
  bool future = false,
}) async {
  final last = DateTime.now().add(Duration(days: future ? 5 * 365 : 1));
  final first = DateTime(2000);
  final date = await showDatePicker(
    context: context,
    initialDate: initial.isAfter(last)
        ? last
        : initial.isBefore(first)
        ? first
        : initial,
    firstDate: first,
    lastDate: last,
  );
  if (date == null || !context.mounted) return null;
  final time = await showTimePicker(
    context: context,
    initialTime: TimeOfDay.fromDateTime(initial),
  );
  if (time == null) return null;
  return DateTime(date.year, date.month, date.day, time.hour, time.minute);
}

Future<void> showMeasurementEditor(
  BuildContext context,
  WidgetRef ref,
  Parameter parameter,
  MeasureUnit unit, {
  Measurement? existing,
}) => showDialog<void>(
  context: context,
  builder: (_) => _MeasurementEditor(
    parameter: parameter,
    unit: unit,
    existing: existing,
    now: ref.read(clockProvider)(),
  ),
);

class _MeasurementEditor extends ConsumerStatefulWidget {
  const _MeasurementEditor({
    required this.parameter,
    required this.unit,
    required this.existing,
    required this.now,
  });

  final Parameter parameter;
  final MeasureUnit unit;
  final Measurement? existing;
  final DateTime now;

  @override
  ConsumerState<_MeasurementEditor> createState() => _MeasurementEditorState();
}

class _MeasurementEditorState extends ConsumerState<_MeasurementEditor> {
  final _form = GlobalKey<FormState>();
  late final _value = TextEditingController(
    text: _initial(widget.existing?.value),
  );
  late final _value2 = TextEditingController(
    text: _initial(widget.existing?.value2),
  );
  late final _note = TextEditingController(text: widget.existing?.note ?? '');
  final _pulse = TextEditingController();
  late DateTime _measuredAt = widget.existing?.measuredAt ?? widget.now;

  String _initial(double? canonical) => canonical == null
      ? ''
      : formatDecimal(
          widget.unit.fromCanonical(canonical),
          widget.unit.decimals,
        );

  @override
  void dispose() {
    _value.dispose();
    _value2.dispose();
    _note.dispose();
    _pulse.dispose();
    super.dispose();
  }

  String? _validate(String? v) {
    final l10n = AppLocalizations.of(context);
    if (v == null || v.trim().isEmpty) return l10n.requiredField;
    return parseDecimal(v) == null ? l10n.invalidNumber : null;
  }

  /// A new blood pressure may come with the pulse, saved as its own measure.
  bool get _offersPulse =>
      widget.existing == null && widget.parameter.key == 'bloodPressure';

  String? _validatePulse(String? v) {
    if (v == null || v.trim().isEmpty) return null;
    return parseDecimal(v) == null
        ? AppLocalizations.of(context).invalidNumber
        : null;
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final db = ref.read(databaseProvider);
    final value = widget.unit.toCanonical(parseDecimal(_value.text)!);
    final value2 = widget.parameter.secondValue
        ? widget.unit.toCanonical(parseDecimal(_value2.text)!)
        : null;
    final pulse = _offersPulse ? parseDecimal(_pulse.text) : null;
    if (!await confirmUnusualValues(context, [
      (parameter: widget.parameter, unit: widget.unit, canonical: value),
      if (value2 != null)
        (parameter: widget.parameter, unit: widget.unit, canonical: value2),
      ?pulseCheck(pulse),
    ])) {
      return;
    }
    final note = _note.text.trim().isEmpty ? null : _note.text.trim();
    final existing = widget.existing;
    if (existing == null) {
      await db.addMeasurement(
        MeasurementsCompanion.insert(
          parameter: widget.parameter.key,
          value: value,
          value2: Value(value2),
          measuredAt: _measuredAt,
          note: Value(note),
          recordedAt: DateTime.now(),
        ),
      );
      if (pulse != null) await savePulse(db, pulse, _measuredAt);
    } else {
      await db.updateMeasurement(
        existing.copyWith(
          value: value,
          value2: Value(value2),
          measuredAt: _measuredAt,
          note: Value(note),
        ),
      );
    }
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final l10n = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteMeasurementTitle),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await ref.read(databaseProvider).deleteMeasurement(widget.existing!.id);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = widget.parameter;
    TextFormField number(TextEditingController c, String label) =>
        TextFormField(
          controller: c,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: label,
            suffixText: widget.unit.symbol.isEmpty ? null : widget.unit.symbol,
          ),
          validator: _validate,
        );

    return AlertDialog(
      title: Text(
        '${parameterLabel(l10n, p)} — ${widget.existing == null ? l10n.newMeasurement : l10n.editMeasurement}',
      ),
      content: Form(
        key: _form,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (p.secondValue) ...[
                number(_value, p.isCustom ? l10n.value1 : l10n.systolic),
                number(_value2, p.isCustom ? l10n.value2 : l10n.diastolic),
                if (_offersPulse)
                  TextFormField(
                    key: const Key('pulse'),
                    controller: _pulse,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: l10n.pulseOptional,
                      suffixText: catalogParameter('heartRate')!
                          .unit(null)
                          .symbol,
                    ),
                    validator: _validatePulse,
                  ),
              ] else
                number(_value, l10n.value),
              EndTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Symbols.event_rounded),
                title: Text(l10n.measuredAt),
                end: Text(shortDateTime(_measuredAt)),
                onTap: () async {
                  final d = await pickDateTime(context, _measuredAt);
                  if (d != null) setState(() => _measuredAt = d);
                },
              ),
              TextField(
                controller: _note,
                maxLines: 2,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(labelText: l10n.noteOptional),
              ),
            ],
          ),
        ),
      ),
      actions: [
        if (widget.existing != null)
          TextButton(onPressed: _delete, child: Text(l10n.delete)),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(onPressed: _save, child: Text(l10n.save)),
      ],
    );
  }
}
