import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import '../data/providers.dart';
import '../domain/parameters.dart';
import '../l10n/app_localizations.dart';
import 'add_button.dart';
import 'clear_button.dart';
import 'delete_actions.dart';
import 'format.dart';
import 'large_text.dart';
import 'screen_title.dart';
import 'tracking_widgets.dart';

/// Tracked parameters in three parts: always tracked for the organ, usual ones
/// switched on or off, and the others added by search or free entry.
class TrackedListScreen extends ConsumerWidget {
  const TrackedListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    Widget section(String title, String? detail) => ListTile(
      title: Text(title, style: theme.textTheme.titleMedium),
      subtitle: detail == null ? null : Text(detail),
    );
    return Scaffold(
      appBar: AppBar(title: ScreenTitle(l10n.trackedParameters)),
      floatingActionButton: AddButton(
        label: l10n.addLine,
        onPressed: () => showAddLine(context, ref),
      ),
      body: asyncView(context, ref.watch(trackingProvider), (tracking) {
        final db = ref.read(databaseProvider);
        final others = [
          for (final p in tracking.tracked)
            if (!tracking.isCritical(p.key) && !tracking.usual.contains(p.key))
              p,
        ];
        return ListView(
          padding: const EdgeInsets.only(bottom: 96),
          children: [
            section(l10n.trackedCritical, l10n.trackedCriticalDetail),
            for (final k in tracking.critical)
              if (tracking.byKey(k) case final p?)
                ListTile(
                  leading: Icon(parameterIcon(p)),
                  title: Text(parameterLabel(l10n, p)),
                  trailing: const Icon(Symbols.lock_rounded),
                ),
            const Divider(height: 24),
            section(l10n.trackedUsual, l10n.trackedUsualDetail),
            for (final k in tracking.usual)
              if (tracking.byKey(k) case final p?)
                SwitchListTile(
                  key: ValueKey('usual$k'),
                  secondary: Icon(parameterIcon(p)),
                  title: Text(parameterLabel(l10n, p)),
                  value: tracking.keys.contains(k),
                  onChanged: (on) =>
                      on ? db.addTracked(k) : db.removeTracked(k),
                ),
            const Divider(height: 24),
            section(l10n.trackedOthers, l10n.removeKeepsValues),
            for (final p in others)
              ListTile(
                leading: Icon(parameterIcon(p)),
                title: Text(parameterLabel(l10n, p)),
                subtitle: Text(kindLabel(l10n, p.kind)),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (p.customId case final id?)
                      IconButton(
                        tooltip: l10n.delete,
                        icon: const Icon(Symbols.delete_rounded),
                        onPressed: () => deleteFreeEntryFlow(
                          context,
                          ref,
                          id,
                          parameterLabel(l10n, p),
                        ),
                      ),
                    IconButton(
                      tooltip: l10n.removeLine,
                      icon: const Icon(Symbols.remove_circle_rounded),
                      onPressed: () => db.removeTracked(p.key),
                    ),
                  ],
                ),
              ),
          ],
        );
      }),
    );
  }
}

String kindLabel(AppLocalizations l10n, ParameterKind kind) => switch (kind) {
  ParameterKind.lab => l10n.kindLab,
  ParameterKind.vital => l10n.kindVital,
};

/// Picks a catalog parameter or a free entry not yet tracked, or creates one.
/// [kind] restricts the choice (lab panel); returns the added key.
Future<String?> showAddLine(
  BuildContext context,
  WidgetRef ref, {
  ParameterKind? kind,
}) async {
  final tracking = await ref.read(trackingProvider.future);
  if (!context.mounted) return null;
  final addable = tracking.addable
      .where((p) => kind == null || p.kind == kind)
      .toList();
  final picked = await showModalBottomSheet<(String?, String)>(
    context: context,
    isScrollControlled: true,
    builder: (_) => _AddSheet(
      catalog: addable.where((p) => !p.isCustom).toList(),
      customs: addable.where((p) => p.isCustom).toList(),
    ),
  );
  if (picked == null || !context.mounted) return null;
  final (key, name) = picked;
  if (key == null) {
    return showDialog<String>(
      context: context,
      builder: (_) => _FreeEntryDialog(kind: kind, name: name),
    );
  }
  await ref.read(databaseProvider).addTracked(key);
  return key;
}

/// Search among the parameters not tracked yet; the search text can become a
/// free entry. Pops (key, '') for a parameter, (null, name) to create one.
class _AddSheet extends ConsumerStatefulWidget {
  const _AddSheet({required this.catalog, required this.customs});
  final List<Parameter> catalog;
  final List<Parameter> customs;

  @override
  ConsumerState<_AddSheet> createState() => _AddSheetState();
}

class _AddSheetState extends ConsumerState<_AddSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final query = _query.trim();
    bool keep(Parameter p) => query.isEmpty || parameterMatches(l10n, p, query);
    Widget tile(Parameter p) => ListTile(
      leading: Icon(parameterIcon(p)),
      title: Text(parameterLabel(l10n, p)),
      subtitle: Text(kindLabel(l10n, p.kind)),
      trailing: p.customId == null
          ? null
          : IconButton(
              tooltip: l10n.delete,
              icon: const Icon(Symbols.delete_rounded),
              onPressed: () async {
                if (await deleteFreeEntryFlow(
                      context,
                      ref,
                      p.customId!,
                      parameterLabel(l10n, p),
                    ) &&
                    context.mounted) {
                  Navigator.pop(context);
                }
              },
            ),
      onTap: () => Navigator.pop(context, (p.key, '')),
    );
    final catalog = widget.catalog.where(keep).toList()
      ..sort(
        (a, b) => parameterLabel(l10n, a).compareTo(parameterLabel(l10n, b)),
      );
    final customs = widget.customs.where(keep).toList();
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.85,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: TextField(
                  key: const Key('parameterSearch'),
                  autofocus: true,
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Symbols.search_rounded),
                    hintText: l10n.searchParameter,
                  ),
                  onChanged: (v) => setState(() => _query = v),
                ),
              ),
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    ListTile(
                      key: const Key('createFreeEntry'),
                      leading: const Icon(Symbols.add_rounded),
                      title: Text(
                        query.isEmpty
                            ? l10n.newFreeEntry
                            : l10n.createFreeEntry(query),
                      ),
                      onTap: () => Navigator.pop(context, (null, query)),
                    ),
                    const Divider(),
                    ...catalog.map(tile),
                    if (customs.isNotEmpty) ...[
                      ListTile(
                        title: Text(
                          l10n.myEntries,
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                      ),
                      ...customs.map(tile),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FreeEntryDialog extends ConsumerStatefulWidget {
  const _FreeEntryDialog({required this.kind, this.name = ''});

  /// Prefilled from the search text.
  final String name;

  /// Fixed kind (lab panel), or chosen by the user.
  final ParameterKind? kind;

  @override
  ConsumerState<_FreeEntryDialog> createState() => _FreeEntryDialogState();
}

class _FreeEntryDialogState extends ConsumerState<_FreeEntryDialog> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.name);
  final _unit = TextEditingController();
  late ParameterKind _kind = widget.kind ?? ParameterKind.lab;
  bool _twoValues = false;

  @override
  void dispose() {
    _name.dispose();
    _unit.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final key = await ref
        .read(databaseProvider)
        .addCustomParameter(
          name: _name.text,
          unit: _unit.text,
          kind: _kind,
          twoValues: _twoValues,
        );
    if (mounted) Navigator.of(context).pop(key);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.newFreeEntry),
      content: Form(
        key: _form,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _name,
                maxLength: 60,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  suffixIcon: ClearButton(controller: _name),
                  labelText: l10n.freeEntryName,
                ),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? l10n.requiredField : null,
              ),
              TextFormField(
                controller: _unit,
                maxLength: 20,
                decoration: InputDecoration(
                  suffixIcon: ClearButton(controller: _unit),
                  labelText: l10n.freeEntryUnit,
                ),
              ),
              if (widget.kind == null)
                SegmentedButton<ParameterKind>(
                  direction: choicesAxis(context),
                  style: choicesStyle(context),
                  segments: [
                    for (final k in ParameterKind.values)
                      ButtonSegment(value: k, label: Text(kindLabel(l10n, k))),
                  ],
                  selected: {_kind},
                  onSelectionChanged: (s) => setState(() => _kind = s.first),
                ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.twoValues),
                value: _twoValues,
                onChanged: (v) => setState(() => _twoValues = v),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(onPressed: _save, child: Text(l10n.save)),
      ],
    );
  }
}
