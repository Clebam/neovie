import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import '../data/providers.dart';
import '../domain/renewal.dart';
import '../domain/rhythm.dart';
import '../domain/setup.dart';
import '../l10n/app_localizations.dart';
import 'box_edit_screens.dart';
import 'box_icons.dart';
import 'format.dart';
import 'pharmacy_screens.dart';
import 'renewals.dart';
import 'theme.dart';

/// Days before the advised days when « Pharmacie possible dès le … » shows.
const possibleCardDays = 7;

/// Today's pharmacy card: blue « Pharmacie possible dès le … » shortly
/// before the advised days, orange « Pharmacie avant le … » during them. A tap
/// anywhere unfolds one line per strength and « Préparer mon passage ».
class PharmacyTodayCard extends ConsumerStatefulWidget {
  const PharmacyTodayCard({super.key});

  @override
  ConsumerState<PharmacyTodayCard> createState() => _PharmacyTodayCardState();
}

class _PharmacyTodayCardState extends ConsumerState<PharmacyTodayCard> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    if (!moduleOn(ref, AppModule.boxes)) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final status = StatusColors.of(context);
    final now = ref.watch(clockProvider)();
    final today = DateTime(now.year, now.month, now.day);
    final next = watchPharmacyVisits(ref).firstOrNull;
    if (next == null || next.items.isEmpty) return const SizedBox.shrink();
    final lastDay = firstEndOf(next);
    // Past the last day of stock: the « Stock épuisé » banner takes over.
    if (lastDay.isBefore(today)) return const SizedBox.shrink();
    // The minimum delay ends after the stock: orange now, with the reason.
    final conflict = visitConflict(next);
    final during = conflict || !next.on.isAfter(today);
    if (!during && daysBetween(today, next.on) > possibleCardDays) {
      return const SizedBox.shrink();
    }
    final (Color bg, Color fg) = during
        ? (status.lateContainer, status.late)
        : (scheme.secondaryContainer, scheme.onSecondaryContainer);
    final title = during
        ? l10n.pharmacyBeforeCard(dayMonth(lastDay))
        : l10n.pharmacyPossibleCard(dayMonth(next.on));
    final names = {for (final r in next.items) r.drug.name}.join(', ');
    return Card(
      key: ValueKey(during ? 'pharmacyBeforeCard' : 'pharmacyPossibleCard'),
      margin: const EdgeInsets.only(bottom: 12),
      color: bg,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => setState(() => _open = !_open),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 8, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(Symbols.local_pharmacy_rounded, color: fg),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: fg,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Icon(
                    _open
                        ? Symbols.expand_less_rounded
                        : Symbols.expand_more_rounded,
                    color: fg,
                    semanticLabel: _open ? l10n.hideDetail : l10n.showDetail,
                  ),
                ],
              ),
              if (conflict)
                Padding(
                  key: const Key('visitConflictToday'),
                  padding: const EdgeInsets.only(left: 34, top: 2),
                  child: Text(
                    l10n.visitConflictShort,
                    style: TextStyle(color: fg, fontWeight: FontWeight.w600),
                  ),
                ),
              if (!_open)
                Padding(
                  padding: const EdgeInsets.only(left: 34, top: 2),
                  child: Text(names, style: TextStyle(color: fg)),
                )
              else ...[
                for (final r in next.items)
                  Padding(
                    padding: const EdgeInsets.only(left: 34, top: 6),
                    child: Row(
                      children: [
                        if (r.box.openedOn != null)
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: BoxIcon(full: false, color: fg, size: 18),
                          ),
                        Expanded(
                          child: Text(
                            itemLabel(l10n, r.drug, r.box),
                            style: TextStyle(color: fg),
                          ),
                        ),
                        Text(
                          dayMonth(r.end),
                          style: TextStyle(
                            color: fg,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Wrap(
                    alignment: WrapAlignment.end,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      TextButton.icon(
                        key: const Key('seeCalendarToday'),
                        style: TextButton.styleFrom(foregroundColor: fg),
                        icon: const Icon(Symbols.calendar_month_rounded),
                        label: Text(l10n.seePharmacyCalendar),
                        onPressed: () => openPharmacyCalendar(context),
                      ),
                      FilledButton.tonalIcon(
                        key: const Key('prepareVisitToday'),
                        icon: const Icon(Symbols.local_pharmacy_rounded),
                        label: Text(l10n.prepareVisit),
                        onPressed: () => openNextVisit(context),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// « Commande à récupérer : Prograf 5 mg » with « Commande récupérée »: blue,
/// orange once the stock of that drug comes close to its end.
class OrderTodayCards extends ConsumerWidget {
  const OrderTodayCards({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!moduleOn(ref, AppModule.boxes)) return const SizedBox.shrink();
    final orders = ref.watch(ordersProvider).value ?? const <PharmacyOrder>[];
    if (orders.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final status = StatusColors.of(context);
    final drugs = ref.watch(drugsProvider).value ?? const <Drug>[];
    final boxes = ref.watch(boxesProvider).value ?? const <DrugBox>[];
    final now = ref.watch(clockProvider)();
    final today = DateTime(now.year, now.month, now.day);
    final delay = pharmacyRules(ref)?.delay ?? defaultRenewalDelayDays;
    return Column(
      children: [
        for (final o in orders)
          if ((
                drugs.where((d) => d.id == o.drugId).firstOrNull,
                boxes.where((b) => b.id == o.boxId).firstOrNull,
              )
              case (final drug?, final box?))
            Builder(
              builder: (context) {
                final end = stockEndOf(ref, box);
                final urgent = end != null && daysBetween(today, end) <= delay;
                final (Color bg, Color fg) = urgent
                    ? (status.lateContainer, status.late)
                    : (scheme.secondaryContainer, scheme.onSecondaryContainer);
                return Card(
                  key: ValueKey('orderToday${o.id}'),
                  margin: const EdgeInsets.only(bottom: 12),
                  color: bg,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(14, 12, 8, 6),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Icon(Symbols.receipt_long_rounded, color: fg),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                l10n.orderToPickUp(itemLabel(l10n, drug, box)),
                                style: theme.textTheme.titleMedium?.copyWith(
                                  color: fg,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (end != null)
                          Padding(
                            padding: const EdgeInsets.only(left: 34, top: 2),
                            child: Text(
                              l10n.currentStockUntil(dayMonth(end)),
                              style: TextStyle(color: fg),
                            ),
                          ),
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton.icon(
                            key: ValueKey('pickUpToday${o.id}'),
                            style: TextButton.styleFrom(foregroundColor: fg),
                            icon: const Icon(Symbols.check_rounded),
                            label: Text(l10n.orderPickedUp),
                            onPressed: () => pickUpOrder(context, ref, o, box),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      ],
    );
  }
}
