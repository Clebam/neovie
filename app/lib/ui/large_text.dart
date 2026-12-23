import 'package:material_ui/material_ui.dart';

/// Text big enough for side-by-side content to go one below the other.
bool largeText(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(1) > 1.3;

/// Choices side by side, one below the other at large size.
Axis choicesAxis(BuildContext context) =>
    largeText(context) ? Axis.vertical : Axis.horizontal;

/// Corners small enough not to cut the first and last stacked choices.
ButtonStyle? choicesStyle(BuildContext context) => largeText(context)
    ? SegmentedButton.styleFrom(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      )
    : null;

/// List row with a value or a button at its end, moved below the text at large size.
class EndTile extends StatelessWidget {
  const EndTile({
    super.key,
    required this.title,
    this.end,
    this.leading,
    this.subtitle,
    this.onTap,
    this.contentPadding,
    this.minVerticalPadding,
  });

  final Widget title;
  final Widget? end;
  final Widget? leading;
  final Widget? subtitle;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry? contentPadding;
  final double? minVerticalPadding;

  @override
  Widget build(BuildContext context) {
    final below = end != null && largeText(context);
    return ListTile(
      contentPadding: contentPadding,
      minVerticalPadding: minVerticalPadding,
      leading: leading,
      title: title,
      subtitle: !below
          ? subtitle
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [?subtitle, end!],
            ),
      trailing: below ? null : end,
      onTap: onTap,
    );
  }
}

/// Text and its button on one row, the button below at large size.
class NameAndAction extends StatelessWidget {
  const NameAndAction({
    super.key,
    required this.name,
    required this.action,
    this.gap = 0,
  });

  final Widget name;
  final Widget action;

  /// Space between them on one row.
  final double gap;

  @override
  Widget build(BuildContext context) => largeText(context)
      ? Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(width: double.infinity, child: name),
            const SizedBox(height: 4),
            action,
          ],
        )
      : Row(
          children: [
            Expanded(child: name),
            SizedBox(width: gap),
            action,
          ],
        );
}
