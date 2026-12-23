import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/providers.dart';
import '../domain/renewal.dart';
import '../domain/setup.dart';

/// Settings of the pharmacy visits: reminder delay, usual rhythm, last visit,
/// minimum delay between two visits and boxes on order.
typedef PharmacyRules = ({
  int delay,
  int interval,
  DateTime? lastVisit,
  int minDelay,
  Set<int> ordered,
});

/// [PharmacyRules] once loaded; [watch] false reads them without rebuilding.
PharmacyRules? pharmacyRules(WidgetRef ref, {bool watch = true}) {
  final delay = watch
      ? ref.watch(renewalDelayProvider).value
      : ref.read(renewalDelayProvider).value;
  final interval = watch
      ? ref.watch(pharmacyIntervalProvider).value
      : ref.read(pharmacyIntervalProvider).value;
  final visit = watch
      ? ref.watch(pharmacyVisitProvider).value
      : ref.read(pharmacyVisitProvider).value;
  final orders = watch
      ? ref.watch(ordersProvider).value
      : ref.read(ordersProvider).value;
  if (delay == null || interval == null || visit == null || orders == null) {
    return null;
  }
  return (
    delay: delay,
    interval: interval,
    lastVisit: visit.lastVisit,
    minDelay: visit.lastVisit == null ? 0 : visit.minDelayDays,
    ordered: {for (final o in orders) o.boxId},
  );
}

/// Next pharmacy visits, empty while the data loads or the Boîtes module is off.
List<PharmacyVisit> watchPharmacyVisits(WidgetRef ref) {
  if (!moduleOn(ref, AppModule.boxes)) return const [];
  final drugs = ref.watch(drugsProvider).value;
  final boxes = ref.watch(boxesProvider).value;
  final intakes = ref.watch(intakesProvider).value;
  final rules = pharmacyRules(ref);
  if (drugs == null || boxes == null || intakes == null || rules == null) {
    return const [];
  }
  return pharmacyVisits(
    drugs,
    boxes,
    intakes,
    rules.delay,
    rules.interval,
    doses: ref.watch(asNeededDosesProvider).value ?? const [],
    today: ref.watch(clockProvider)(),
    lastVisit: rules.lastVisit,
    minDelayDays: rules.minDelay,
    ordered: rules.ordered,
  );
}

/// Boxes to renew now, empty while the data loads or the Boîtes module is off.
List<BoxToRenew> watchBoxesToRenew(WidgetRef ref) {
  final next = watchPharmacyVisits(ref).firstOrNull;
  final now = ref.watch(clockProvider)();
  final today = DateTime(now.year, now.month, now.day);
  return next == null || next.on.isAfter(today) ? const [] : next.items;
}
