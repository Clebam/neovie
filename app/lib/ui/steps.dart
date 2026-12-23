import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/parameters.dart';
import '../l10n/app_localizations.dart';

enum FlowStepState { done, current, todo }

/// One step of a question flow on a vertical line: numbered dot, then the open
/// question, a done summary with « Modifier », or the title of a step to come.
class StepRow extends StatelessWidget {
  const StepRow({
    super.key,
    required this.number,
    required this.state,
    required this.child,
    this.isLast = false,
  });

  final int number;
  final FlowStepState state;
  final Widget child;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (fill, ring, content) = switch (state) {
      FlowStepState.done => (
        scheme.primary,
        null,
        Icon(Symbols.check_rounded, size: 20, color: scheme.onPrimary),
      ),
      FlowStepState.current => (
        scheme.primary,
        null,
        Text(
          '$number',
          style: TextStyle(
            color: scheme.onPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      FlowStepState.todo => (
        scheme.surface,
        scheme.outline,
        Text('$number', style: TextStyle(color: scheme.onSurfaceVariant)),
      ),
    };
    return Stack(
      children: [
        if (!isLast)
          Positioned(
            left: 21,
            top: 42,
            bottom: 0,
            child: Container(width: 2, color: scheme.outlineVariant),
          ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 44,
              child: Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Center(
                  child: Container(
                    width: 34,
                    height: 34,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: fill,
                      shape: BoxShape.circle,
                      border: ring == null
                          ? null
                          : Border.all(color: ring, width: 2),
                    ),
                    child: content,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: child,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// The open step: white card with a primary outline and the question as title.
class CurrentStepCard extends StatelessWidget {
  const CurrentStepCard({
    super.key,
    required this.title,
    required this.children,
  });
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      color: theme.colorScheme.surfaceContainerLowest,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: theme.colorScheme.primary, width: 2),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: theme.textTheme.titleLarge),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }
}

/// A done step: its answer and « Modifier »; or a step to come, title only.
class StepSummaryCard extends StatelessWidget {
  const StepSummaryCard({
    super.key,
    required this.title,
    this.subtitle,
    this.onEdit,
    this.editLabel,
  });
  final String title;
  final String? subtitle;
  final VoidCallback? onEdit;
  final String? editLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      color: theme.colorScheme.surfaceContainerHigh,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 4, 10),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: theme.textTheme.titleSmall),
                  if (subtitle case final s?)
                    Text(s, style: theme.textTheme.bodyMedium),
                ],
              ),
            ),
            if (onEdit != null)
              TextButton(onPressed: onEdit, child: Text(editLabel ?? '')),
          ],
        ),
      ),
    );
  }
}

/// − value + with a large number, for unit counts.
class CountStepper extends StatelessWidget {
  const CountStepper({
    super.key,
    required this.value,
    required this.unit,
    required this.onChanged,
    this.min = 1,
    this.step = 1,
    this.decimals = false,
  });
  final num? value;
  final String unit;
  final ValueChanged<num> onChanged;
  final num min;
  final num step;
  final bool decimals;

  String _format(num v) => decimals && v != v.roundToDouble()
      ? v.toString().replaceAll('.', ',')
      : v.round().toString();

  /// Touching the number types it on the keyboard.
  Future<void> _type(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final text = TextEditingController(
      text: value == null ? '' : _format(value!),
    );
    num? parse(String t) {
      final n = parseDecimal(t);
      if (n == null || n < min || (!decimals && n != n.roundToDouble())) {
        return null;
      }
      return n == n.roundToDouble() ? n.round() : n;
    }

    final typed = await showDialog<num>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          final n = parse(text.text);
          return AlertDialog(
            title: Text(unit),
            content: TextField(
              key: const Key('stepperField'),
              controller: text,
              autofocus: true,
              keyboardType: TextInputType.numberWithOptions(decimal: decimals),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineMedium,
              onChanged: (_) => setState(() {}),
              onSubmitted: (_) {
                if (n != null) Navigator.pop(context, n);
              },
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(l10n.cancel),
              ),
              FilledButton(
                key: const Key('stepperOk'),
                onPressed: n == null ? null : () => Navigator.pop(context, n),
                child: Text(l10n.validate),
              ),
            ],
          );
        },
      ),
    );
    if (typed != null) onChanged(typed);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final v = value;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton.filledTonal(
          key: const Key('stepperMinus'),
          tooltip: l10n.decrease,
          iconSize: 28,
          onPressed: v == null || v - step < min
              ? null
              : () => onChanged(v - step),
          icon: const Icon(Symbols.remove_rounded),
        ),
        SizedBox(
          width: 120,
          child: Semantics(
            button: true,
            label: l10n.typeNumber,
            child: InkWell(
              key: const Key('stepperValue'),
              borderRadius: BorderRadius.circular(12),
              onTap: () => _type(context),
              child: Column(
                children: [
                  Text(
                    v == null ? '–' : _format(v),
                    style: theme.textTheme.displaySmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      decoration: TextDecoration.underline,
                      decorationStyle: TextDecorationStyle.dotted,
                      decorationColor: theme.colorScheme.outline,
                    ),
                  ),
                  Text(unit),
                ],
              ),
            ),
          ),
        ),
        IconButton.filledTonal(
          key: const Key('stepperPlus'),
          tooltip: l10n.increase,
          iconSize: 28,
          onPressed: () => onChanged((v ?? min - step) + step),
          icon: const Icon(Symbols.add_rounded),
        ),
      ],
    );
  }
}
