import 'package:material_ui/material_ui.dart';

import '../domain/renewal.dart';
import '../l10n/app_localizations.dart';
import 'large_text.dart';

/// Number + unit picker; [otherUnit] switches to free text.
/// [value] is read once: change the key to load another value.
/// Reports "5 mg", "2" ([boxUnit]) or the free text through [onChanged].
class AmountField extends StatefulWidget {
  const AmountField({
    super.key,
    required this.value,
    required this.units,
    required this.label,
    required this.onChanged,
    this.hint,
    this.boxUnitLabel,
    this.required = false,
    this.autofocus = false,
  });

  final String value;
  final List<String> units;
  final String label;
  final ValueChanged<String> onChanged;
  final String? hint;

  /// Shown for [boxUnit], e.g. "gélule(s)".
  final String? boxUnitLabel;
  final bool required;
  final bool autofocus;

  @override
  State<AmountField> createState() => _AmountFieldState();
}

class _AmountFieldState extends State<AmountField> {
  final _number = TextEditingController();
  final _free = TextEditingController();
  late String _unit;

  @override
  void initState() {
    super.initState();
    _load(widget.value);
  }

  void _load(String value) {
    final split = splitAmount(value, widget.units);
    if (split != null) {
      _unit = split.unit;
      _number.text = split.number;
      _free.text = '';
    } else if (value.trim().isEmpty) {
      _unit = widget.units.first;
      _number.text = '';
      _free.text = '';
    } else {
      _unit = otherUnit;
      _free.text = value;
      _number.text = '';
    }
  }

  String get _composed {
    if (_unit == otherUnit) return _free.text.trim();
    final n = _number.text.trim();
    return n.isEmpty ? '' : joinAmount(n, _unit);
  }

  void _changed() => widget.onChanged(_composed);

  @override
  void dispose() {
    _number.dispose();
    _free.dispose();
    super.dispose();
  }

  String _unitLabel(AppLocalizations l10n, String u) => switch (u) {
    boxUnit => widget.boxUnitLabel ?? l10n.boxUnits,
    otherUnit => l10n.freeTextUnit,
    _ => u,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final free = _unit == otherUnit;
    final below = largeText(context);
    final amount = free
        ? TextFormField(
            key: const Key('amountFree'),
            controller: _free,
            autofocus: widget.autofocus,
            decoration: InputDecoration(
              labelText: widget.label,
              hintText: widget.hint,
            ),
            onChanged: (_) => _changed(),
            validator: (v) => widget.required && (v == null || v.trim().isEmpty)
                ? l10n.requiredField
                : null,
          )
        : TextFormField(
            key: const Key('amountNumber'),
            controller: _number,
            autofocus: widget.autofocus,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: widget.label,
              hintText: widget.hint,
            ),
            onChanged: (_) => _changed(),
            validator: (v) {
              final t = v?.trim() ?? '';
              if (t.isEmpty) {
                return widget.required ? l10n.requiredField : null;
              }
              final n = leadingNumber(t);
              return n == null || n.rest.isNotEmpty ? l10n.invalidNumber : null;
            },
          );
    final unit = DropdownButton<String>(
      key: const Key('amountUnit'),
      isExpanded: below,
      value: _unit,
      items: [
        for (final u in widget.units)
          DropdownMenuItem(value: u, child: Text(_unitLabel(l10n, u))),
      ],
      onChanged: (u) {
        if (u == null || u == _unit) return;
        setState(() {
          if (u == otherUnit) {
            _free.text = _composed;
          } else if (_unit == otherUnit) {
            _number.text = '';
          }
          _unit = u;
        });
        _changed();
      },
    );
    if (below) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [amount, const SizedBox(height: 8), unit],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: amount),
        const SizedBox(width: 8),
        Padding(padding: const EdgeInsets.only(top: 8), child: unit),
      ],
    );
  }
}
