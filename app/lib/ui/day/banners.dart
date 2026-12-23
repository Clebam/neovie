import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/database.dart';
import '../../data/providers.dart';
import '../../domain/appointments.dart';
import '../../domain/contacts.dart';
import '../../domain/day.dart';
import '../../domain/renewal.dart';
import '../../domain/setup.dart';
import '../../l10n/app_localizations.dart';
import '../../reminders/providers.dart';
import '../contacts_ui.dart';
import '../format.dart';
import '../intake_actions.dart';
import '../onboarding_screen.dart';
import '../pharmacy_screens.dart';
import '../reminders_root.dart';
import '../renewals.dart';
import '../rescue_kit_screen.dart';
import '../settings_screen.dart';
import '../setup_steps.dart';
import '../stripe_banner.dart';
import '../zone_names.dart';
import '../zone_question.dart';

// Banners of « Aujourd'hui »: null when there is nothing to say. They take the
// context of the screen, which outlives a banner answered by its own action.

List<Widget> resultsBanners(
  BuildContext context,
  WidgetRef ref,
  List<Appointment> appointments,
  DateTime now,
) {
  final l10n = AppLocalizations.of(context);
  return [
    for (final a in resultsPending(appointments, now))
      StripeBanner(
        key: ValueKey('results-${a.id}'),
        tone: BannerTone.info,
        icon: Symbols.biotech_rounded,
        title: l10n.resultsBanner(1),
        lines: ['${appointmentLabel(l10n, a)} · ${appointmentWhen(a.at)}'],
        actions: [
          (
            l10n.enterResults,
            () => context.push('/tracking/panel?appointment=${a.id}'),
          ),
          (
            l10n.dismissResults,
            () => ref.read(databaseProvider).setResultsHandled(a.id),
          ),
        ],
      ),
  ];
}

Widget? stockOutBanner(BuildContext context, WidgetRef ref, DateTime now) {
  final ended = [
    for (final r in watchBoxesToRenew(ref))
      if (boxEnded(r.end, now)) r,
  ];
  if (ended.isEmpty) return null;
  final l10n = AppLocalizations.of(context);
  final drugs = {for (final r in ended) r.drug.id};
  final pharmacy = usualPharmacy(ref.watch(contactsProvider).value ?? const []);
  return StripeBanner(
    key: const ValueKey('stock-out-banner'),
    tone: BannerTone.error,
    icon: Symbols.error_rounded,
    title: l10n.stockOutBanner(ended.length),
    lines: [
      for (final r in ended)
        l10n.renewBannerEndedLine(boxLabel(r.drug, r.box), shortDate(r.end)),
    ],
    actions: [
      (l10n.refillAction, () => openNextVisit(context)),
      (
        drugs.length == 1 ? l10n.seeDrug : l10n.seeDrugs,
        () {
          context.go('/drugs');
          if (drugs.length == 1) context.push('/drugs/${drugs.single}');
        },
      ),
      if (pharmacy != null)
        (l10n.callPharmacy, () => callNumber(context, pharmacy.phone)),
    ],
  );
}

Widget? organBanner(BuildContext context, WidgetRef ref) {
  if (!moduleOn(ref, AppModule.tracking) ||
      ref.watch(trackingProvider).value?.organChosen != false) {
    return null;
  }
  final l10n = AppLocalizations.of(context);
  return StripeBanner(
    key: const ValueKey('organ-banner'),
    tone: BannerTone.warning,
    icon: Symbols.help_rounded,
    title: l10n.organQuestion,
    lines: [l10n.organBannerDetail],
    actions: [(l10n.organChoose, () => askOrgan(context, ref))],
  );
}

/// The reminders Android did not accept, with a way to plan them again.
Widget? notPlannedBanner(BuildContext context, WidgetRef ref) {
  final failures = ref.watch(reminderFailuresProvider);
  if (failures.isEmpty) return null;
  final l10n = AppLocalizations.of(context);
  final intakes = failures.contains(ReminderKind.intakes);
  return StripeBanner(
    key: const ValueKey('not-planned-banner'),
    tone: BannerTone.error,
    icon: Symbols.notifications_off_rounded,
    title: intakes ? l10n.remindersNotPlanned : l10n.otherRemindersNotPlanned,
    lines: [
      intakes
          ? l10n.remindersNotPlannedDetail
          : l10n.otherRemindersNotPlannedDetail,
    ],
    actions: [(l10n.planAgain, () => RemindersRoot.planAgain(context))],
  );
}

Widget? permissionsBanner(BuildContext context, WidgetRef ref) {
  final permissions = ref.watch(permissionsProvider).value;
  if (permissions == null || permissions.complete) return null;
  final l10n = AppLocalizations.of(context);
  return StripeBanner(
    key: const ValueKey('permissions-banner'),
    tone: BannerTone.warning,
    icon: Symbols.notifications_off_rounded,
    title: remindersWarning(l10n, permissions),
    actions: [(l10n.allow, () => context.go('/settings/reminders'))],
  );
}

Widget? zoneBanner(BuildContext context, WidgetRef ref, DateTime now) {
  final home = ref.watch(homeTimeProvider).value;
  if (home == null || !home.current.differsAt(now)) return null;
  final l10n = AppLocalizations.of(context);
  return StripeBanner(
    key: const ValueKey('zone-banner'),
    tone: BannerTone.info,
    icon: Symbols.travel_explore_rounded,
    title: l10n.zoneBanner(ofCity(l10n, home.switches.last.city)),
    actions: [(l10n.zoneChange, () => askZone(context, ref))],
  );
}

/// The [unsettled] intakes that have no card on the shown [day].
Widget? settleBanner(
  BuildContext context,
  WidgetRef ref,
  DateTime day,
  List<DayIntake> unsettled,
) {
  if (unsettled.isEmpty) return null;
  final l10n = AppLocalizations.of(context);
  return StripeBanner(
    key: const ValueKey('settle-banner'),
    tone: BannerTone.error,
    icon: Symbols.warning_rounded,
    title: l10n.toSettleBanner(unsettled.length),
    lines: [
      for (final o in unsettled) intakeReference(l10n, o.intake, o.scheduled),
    ],
    actions: [(l10n.settle, () => settleBefore(context, ref, day))],
  );
}

/// Rescue dose on « Aujourd'hui »: only once set up; « à refaire » after a use.
Widget? rescueBanner(BuildContext context, WidgetRef ref) {
  final kit = ref.watch(rescueKitProvider).value;
  if (kit == null) return null;
  final l10n = AppLocalizations.of(context);
  final lines = rescueLines(ref, kit);
  if (kit.usedAt case final used?) {
    return StripeBanner(
      key: const ValueKey('rescue-banner'),
      tone: BannerTone.warning,
      icon: Symbols.medical_services_rounded,
      title: l10n.rescueToMake,
      lines: [l10n.rescueUsedOn(dayMonth(used), timeOf(used))],
      actions: [(l10n.rescueMade, () => markRescueMade(ref))],
    );
  }
  if (lines.isEmpty) return null;
  return StripeBanner(
    key: const ValueKey('rescue-banner'),
    tone: BannerTone.info,
    icon: Symbols.medical_services_rounded,
    title: kit.place.isEmpty
        ? l10n.rescueCardTitle
        : l10n.rescueCardPlace(kit.place),
    lines: [rescueSummary(lines)],
    actions: [
      (l10n.rescueUse, () => markRescueUsed(context, ref)),
      (l10n.rescueSee, () => context.push('/drugs/rescue')),
    ],
  );
}

/// Drugs at fixed times without any intake: cannot be hidden, stays until
/// each has a time.
class DrugsWithoutIntakeBanner extends ConsumerWidget {
  const DrugsWithoutIntakeBanner({super.key, this.oneByOne = false});

  /// Asks the times of each drug in turn instead of opening « Traitement ».
  final bool oneByOne;

  Future<void> _askEach(BuildContext context, List<Drug> drugs) async {
    for (final d in drugs) {
      if (!context.mounted) return;
      await askIntakeFor(context, d.id);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final drugs = watchDrugsWithoutIntake(ref);
    if (drugs.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    return StripeBanner(
      key: const ValueKey('drugs-without-intake'),
      tone: BannerTone.warning,
      icon: Symbols.schedule_rounded,
      title: l10n.drugsWithoutIntakeTitle(drugs.length),
      lines: [for (final d in drugs) d.name, l10n.drugsWithoutIntakeText],
      actions: [
        if (oneByOne || drugs.length == 1)
          (l10n.addIntakeNow, () => unawaited(_askEach(context, drugs)))
        else
          (l10n.seeDrugs, () => context.go('/drugs')),
      ],
    );
  }
}
