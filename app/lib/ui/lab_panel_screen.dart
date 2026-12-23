import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import '../data/providers.dart';
import '../domain/parameters.dart';
import '../l10n/app_localizations.dart';
import 'format.dart';
import 'large_text.dart';
import 'screen_title.dart';
import 'tracked_list_screen.dart';
import 'tracking_screen.dart';
import 'tracking_widgets.dart';

/// Every tracked lab result of one blood test, entered at once with a shared date.
class LabPanelScreen extends ConsumerStatefulWidget {
  const LabPanelScreen({super.key, this.appointmentId});

  /// Blood test these results come from: its date by default, marked done on save.
  final int? appointmentId;

  @override
  ConsumerState<LabPanelScreen> createState() => _LabPanelScreenState();
}

class _LabPanelScreenState extends ConsumerState<LabPanelScreen> {
  final _form = GlobalKey<FormState>();
  final _fields = <String, TextEditingController>{};
  final _fields2 = <String, TextEditingController>{};
  final _note = TextEditingController();
  late DateTime _measuredAt = ref.read(clockProvider)();
  String? _error;

  @override
  void initState() {
    super.initState();
    if (widget.appointmentId case final id?) {
      ref.read(databaseProvider).appointment(id).then((a) {
        if (a != null && mounted) setState(() => _measuredAt = a.at);
      });
    }
  }

  TextEditingController _field(String key, {bool second = false}) =>
      (second ? _fields2 : _fields).putIfAbsent(key, TextEditingController.new);

  @override
  void dispose() {
    for (final c in [..._fields.values, ..._fields2.values]) {
      c.dispose();
    }
    _note.dispose();
    super.dispose();
  }

  Future<void> _save(List<Parameter> labs, Map<String, String> units) async {
    final l10n = AppLocalizations.of(context);
    if (!_form.currentState!.validate()) return;
    double? read(Parameter p, {bool second = false}) =>
        switch (parseDecimal(_field(p.key, second: second).text)) {
          final v? => p.unit(units[p.key]).toCanonical(v),
          null => null,
        };
    final values = {for (final p in labs) p.key: ?read(p)};
    final second = {
      for (final p in labs.where((p) => p.secondValue))
        p.key: ?read(p, second: true),
    };
    setState(() => _error = values.isEmpty ? l10n.atLeastOneValue : null);
    if (values.isEmpty) return;
    if (!await confirmUnusualValues(context, [
      for (final p in labs)
        for (final v in [?values[p.key], ?second[p.key]])
          (parameter: p, unit: p.unit(units[p.key]), canonical: v),
    ])) {
      return;
    }
    final note = _note.text.trim();
    final db = ref.read(databaseProvider);
    await db.transaction(() async {
      await db.addLabPanel(
        _measuredAt,
        values,
        second: second,
        note: note.isEmpty ? null : note,
      );
      if (widget.appointmentId case final id?) await db.setResultsHandled(id);
    });
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final units = ref.watch(unitPreferencesProvider).value ?? const {};
    final labs =
        ref.watch(trackingProvider).value?.trackedOf(ParameterKind.lab) ??
        const <Parameter>[];

    String? validate(String? v) => v == null || v.trim().isEmpty
        ? null
        : parseDecimal(v) == null
        ? l10n.invalidNumber
        : null;

    final theme = Theme.of(context);

    Widget number(Parameter p, {bool second = false}) {
      final symbol = p.unit(units[p.key]).symbol;
      return SizedBox(
        width: largeText(context) ? 130 : 120,
        child: TextFormField(
          key: ValueKey('panel${p.key}${second ? '2' : ''}'),
          controller: _field(p.key, second: second),
          textAlign: TextAlign.end,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
          decoration: InputDecoration(
            border: const OutlineInputBorder(),
            hintText: '—',
            semanticCounterText: '${parameterLabel(l10n, p)} $symbol',
          ),
          validator: validate,
          onChanged: (_) => setState(() {}),
        ),
      );
    }

    Widget line(Parameter p) {
      final unit = p.unit(units[p.key]);
      final name = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            parameterLabel(l10n, p),
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          if (unit.symbol.isNotEmpty) Text(unit.symbol),
        ],
      );
      final numbers = [
        number(p),
        if (p.secondValue) ...[
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 4),
            child: Text('/'),
          ),
          number(p, second: true),
        ],
      ];
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: largeText(context)
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  name,
                  const SizedBox(height: 4),
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: numbers,
                  ),
                ],
              )
            : Row(
                children: [
                  Expanded(child: name),
                  ...numbers,
                ],
              ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: ScreenTitle(l10n.newLabPanel)),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: FilledButton(
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
            ),
            onPressed: () => _save(labs, units),
            child: Text(l10n.save),
          ),
        ),
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              margin: EdgeInsets.zero,
              color: theme.colorScheme.surfaceContainerHigh,
              child: ListTile(
                title: Text(l10n.bloodTest),
                subtitle: Text(
                  appointmentWhen(_measuredAt),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                trailing: Icon(
                  Symbols.edit_rounded,
                  color: theme.colorScheme.primary,
                ),
                onTap: () async {
                  final d = await pickDateTime(context, _measuredAt);
                  if (d != null) setState(() => _measuredAt = d);
                },
              ),
            ),
            const SizedBox(height: 12),
            Text(labs.isEmpty ? l10n.noTrackedLab : l10n.labPanelHint),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(
                  _error!,
                  style: TextStyle(color: theme.colorScheme.error),
                ),
              ),
            for (final p in labs) line(p),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                icon: const Icon(Symbols.add_rounded),
                label: Text(l10n.otherLab),
                onPressed: () =>
                    showAddLine(context, ref, kind: ParameterKind.lab),
              ),
            ),
            Text(l10n.otherLabHint, style: theme.textTheme.bodySmall),
            const SizedBox(height: 12),
            TextField(
              controller: _note,
              maxLines: 2,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(labelText: l10n.noteOptional),
            ),
          ],
        ),
      ),
    );
  }
}
