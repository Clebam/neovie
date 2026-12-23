import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import '../data/providers.dart';
import '../data/suggestions.dart';
import '../domain/contacts.dart';
import '../domain/lateness.dart';
import '../domain/parameters.dart';
import '../domain/pharmacy.dart';
import '../domain/renewal.dart';
import '../domain/setup.dart';
import '../l10n/app_localizations.dart';
import '../reminders/providers.dart';
import '../reminders/service.dart';
import 'about_screen.dart';
import 'advice_screen.dart';
import 'alarm_sound_tile.dart';
import 'backup_section.dart';
import 'contacts_ui.dart';
import 'emergency_screen.dart';
import 'format.dart';
import 'intake_actions.dart';
import 'large_text.dart';
import 'missed_dose.dart';
import 'pharmacy_visit_ui.dart';
import 'report_problem.dart';
import 'screen_title.dart';
import 'settings_pages.dart';
import 'setup_steps.dart';

enum SettingsCategory {
  reminders,
  missedDose,
  drugs,
  tracking,
  team,
  emergency,
  advice,
  modules,
  display,
  backup,
  reports,
  about,
}

/// Settings home (21-reglages-retenus, D1): rows grouped by theme, with the
/// current value under each title.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final level = ref.watch(globalReminderLevelProvider).value;
    final permissions = ref.watch(permissionsProvider).value;
    final delay = ref.watch(renewalDelayProvider).value;
    final tracking = ref.watch(trackingProvider).value;
    final delays = ref.watch(lateDelaysProvider).value ?? defaultLateDelays;
    final scale = ref.watch(textScaleProvider).value ?? 1;
    final setup = ref.watch(setupProvider).value ?? AppSetup.initial;
    final emergency = ref.watch(emergencyInfoProvider).value;
    final error = theme.colorScheme.error;

    Widget row(
      SettingsCategory c,
      IconData icon,
      String? summary, {
      bool warning = false,
    }) => Card(
      margin: const EdgeInsets.only(bottom: 8),
      color: theme.colorScheme.surfaceContainerHigh,
      child: ListTile(
        key: ValueKey('settings-${c.name}'),
        leading: Icon(icon, color: theme.colorScheme.primary),
        title: Text(
          settingsCategoryTitle(l10n, c),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: summary == null
            ? null
            : Text(summary, style: warning ? TextStyle(color: error) : null),
        trailing: const Icon(Symbols.chevron_right_rounded),
        onTap: () => context.push('/settings/${c.name}'),
      ),
    );

    Widget group(String title) => Padding(
      padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
      child: Text(title, style: theme.textTheme.titleMedium),
    );

    return Scaffold(
      appBar: AppBar(title: ScreenTitle(l10n.navSettings)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        children: [
          group(l10n.settingsGroupIntakes),
          if (permissions != null && !permissions.complete)
            row(
              SettingsCategory.reminders,
              Symbols.notifications_rounded,
              remindersWarning(l10n, permissions),
              warning: true,
            )
          else
            row(
              SettingsCategory.reminders,
              Symbols.notifications_rounded,
              level == null ? null : levelLabel(l10n, level),
            ),
          row(
            SettingsCategory.missedDose,
            Symbols.schedule_rounded,
            l10n.lateDelaysSummary(
              delayLabel(delays.late.inMinutes),
              delayLabel(delays.veryLate.inMinutes),
            ),
          ),
          row(
            SettingsCategory.drugs,
            Symbols.pill_rounded,
            delay == null ? null : l10n.settingsDrugsSummary(delay),
          ),
          group(l10n.settingsGroupTracking),
          if (setup.has(AppModule.tracking))
            row(
              SettingsCategory.tracking,
              Symbols.monitor_heart_rounded,
              tracking == null
                  ? null
                  : [
                      if (tracking.organChosen)
                        organsLabel(l10n, tracking.organs),
                      l10n.trackedParametersCount(tracking.tracked.length),
                    ].join(' · '),
            ),
          row(
            SettingsCategory.team,
            Symbols.call_rounded,
            l10n.teamAndContactsDetail,
          ),
          row(
            SettingsCategory.emergency,
            Symbols.emergency_rounded,
            emergency == null
                ? null
                : emergency.isEmpty
                ? l10n.notSet
                : emergency.updatedAt == null
                ? null
                : l10n.emergencyUpdated(fullDate(emergency.updatedAt!)),
          ),
          row(
            SettingsCategory.advice,
            Symbols.lightbulb_rounded,
            l10n.adviceSummary,
          ),
          group(l10n.settingsGroupApp),
          row(
            SettingsCategory.modules,
            Symbols.dashboard_customize_rounded,
            [
              l10n.moduleIntakes,
              for (final m in AppModule.values)
                if (setup.has(m)) moduleTitle(l10n, m),
            ].join(', '),
          ),
          row(
            SettingsCategory.display,
            Symbols.text_fields_rounded,
            scale > 1 ? l10n.largeTextOn : l10n.largeTextOff,
          ),
          row(
            SettingsCategory.backup,
            Symbols.backup_rounded,
            l10n.settingsBackupSummary,
          ),
          if (ref.watch(devToolsProvider))
            row(
              SettingsCategory.reports,
              Symbols.bug_report_rounded,
              l10n.reportsSummary,
            ),
          row(SettingsCategory.about, Symbols.info_rounded, l10n.slogan),
          Card(
            margin: const EdgeInsets.only(bottom: 8),
            color: theme.colorScheme.surfaceContainerHigh,
            child: ListTile(
              key: const ValueKey('replayIntro'),
              leading: Icon(
                Symbols.slideshow_rounded,
                color: theme.colorScheme.primary,
              ),
              title: Text(
                l10n.replayIntro,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              trailing: const Icon(Symbols.chevron_right_rounded),
              onTap: () => context.push('/welcome?replay=1'),
            ),
          ),
        ],
      ),
    );
  }
}

String settingsCategoryTitle(AppLocalizations l10n, SettingsCategory c) =>
    switch (c) {
      SettingsCategory.reminders => l10n.settingsReminders,
      SettingsCategory.drugs => l10n.settingsDrugs,
      SettingsCategory.missedDose => l10n.settingsMissedDose,
      SettingsCategory.tracking => l10n.settingsTracking,
      SettingsCategory.team => l10n.teamAndContacts,
      SettingsCategory.emergency => l10n.emergencyTitle,
      SettingsCategory.advice => l10n.settingsAdvice,
      SettingsCategory.modules => l10n.settingsModules,
      SettingsCategory.display => l10n.display,
      SettingsCategory.backup => l10n.backupTitle,
      SettingsCategory.reports => l10n.reportProblem,
      SettingsCategory.about => l10n.about,
    };

/// One category: its everyday settings, then the rarely changed ones folded in "Avancé".
class SettingsCategoryScreen extends ConsumerWidget {
  const SettingsCategoryScreen(this.category, {super.key});
  final SettingsCategory category;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    switch (category) {
      case SettingsCategory.team:
        return const TeamScreen();
      case SettingsCategory.reports:
        return const ReportsScreen();
      case SettingsCategory.emergency:
        return const EmergencyScreen();
      case SettingsCategory.advice:
        return const AdviceScreen();
      case SettingsCategory.modules:
        return const ModulesScreen();
      case SettingsCategory.display:
        return const DisplayScreen();
      case SettingsCategory.about:
        return const AboutScreen();
      case SettingsCategory.missedDose:
        return const MissedDoseScreen();
      default:
    }
    final (main, advanced) = switch (category) {
      SettingsCategory.reminders => _reminders(context, ref),
      SettingsCategory.drugs => _drugs(context, ref),
      SettingsCategory.missedDose ||
      SettingsCategory.team ||
      SettingsCategory.emergency ||
      SettingsCategory.advice ||
      SettingsCategory.modules ||
      SettingsCategory.display ||
      SettingsCategory.reports ||
      SettingsCategory.about => (const <Widget>[], const <Widget>[]),
      SettingsCategory.tracking => _tracking(context, ref),
      SettingsCategory.backup => (
        [ListTile(subtitle: Text(l10n.backupDetail)), const BackupSection()],
        const <Widget>[],
      ),
    };
    return Scaffold(
      appBar: AppBar(title: ScreenTitle(settingsCategoryTitle(l10n, category))),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          ...main,
          if (advanced.isNotEmpty) ...[
            const Divider(height: 32),
            ExpansionTile(
              key: const ValueKey('advanced'),
              shape: const Border(),
              collapsedShape: const Border(),
              title: Text(l10n.advanced),
              children: advanced,
            ),
          ],
        ],
      ),
    );
  }

  (List<Widget>, List<Widget>) _reminders(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final level = ref.watch(globalReminderLevelProvider).value;
    final permissions = ref.watch(permissionsProvider).value;
    final reminders = ref.read(remindersProvider);
    final alarmUsed =
        level == ReminderLevel.alarm ||
        (ref.watch(intakesProvider).value ?? const []).any(
          (p) => p.intake.reminderLevel == ReminderLevel.alarm,
        );

    Widget permission(
      String title,
      bool? ok,
      Future<void> Function() request, {
      String? detail,
    }) => EndTile(
      leading: Icon(
        ok == true ? Symbols.check_circle_rounded : Symbols.error_rounded,
        color: ok == true
            ? Theme.of(context).colorScheme.primary
            : Theme.of(context).colorScheme.error,
      ),
      title: Text(title),
      subtitle: detail == null ? null : Text(detail),
      end: ok == true
          ? Text(l10n.allowed)
          : TextButton(
              onPressed: () async {
                await request();
                ref.invalidate(permissionsProvider);
              },
              child: Text(l10n.allow),
            ),
    );

    final missing = permissions != null && !permissions.complete;
    final permissionTiles = [
      permission(
        l10n.permissionNotifications,
        permissions?.notifications,
        reminders.requestNotifications,
      ),
      permission(
        l10n.permissionExactAlarms,
        permissions?.exactAlarms,
        reminders.requestExactAlarms,
      ),
      if (alarmUsed)
        permission(
          l10n.permissionFullScreen,
          permissions?.fullScreen,
          reminders.requestFullScreen,
          detail: l10n.permissionFullScreenDetail,
        ),
    ];
    return (
      [
        if (missing) ...[
          ListTile(
            title: Text(l10n.permissionsTitle, style: text.titleMedium),
            subtitle: Text(remindersWarning(l10n, permissions)),
          ),
          ...permissionTiles,
          const Divider(height: 32),
        ],
        ListTile(
          title: Text(l10n.globalReminderLevel, style: text.titleMedium),
          subtitle: Text(l10n.globalReminderLevelDetail),
        ),
        RadioGroup<ReminderLevel>(
          groupValue: level,
          onChanged: (n) {
            if (n != null) {
              ref.read(databaseProvider).setGlobalReminderLevel(n);
            }
          },
          child: Column(
            children: [
              for (final n in ReminderLevel.values)
                RadioListTile<ReminderLevel>(
                  value: n,
                  title: Text(levelLabel(l10n, n)),
                  subtitle: Text(levelDetail(l10n, n)),
                ),
            ],
          ),
        ),
        if (alarmUsed) const AlarmSoundTile(),
      ],
      [
        if (!missing) ...[
          ListTile(title: Text(l10n.permissionsTitle, style: text.titleSmall)),
          ...permissionTiles,
        ],
      ],
    );
  }

  (List<Widget>, List<Widget>) _drugs(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final pharmacy = usualPharmacy(
      ref.watch(contactsProvider).value ?? const [],
    );
    return (
      [
        ListTile(
          leading: const Icon(Symbols.local_pharmacy_rounded),
          title: Text(l10n.myPharmacy),
          subtitle: Text(
            pharmacy == null
                ? l10n.noPharmacy
                : '${pharmacy.name} · ${pharmacy.phone}',
          ),
          trailing: pharmacy == null
              ? const Icon(Symbols.chevron_right_rounded)
              : const CallPharmacyButton(),
          onTap: () => context.push('/settings/team'),
        ),
        if (moduleOn(ref, AppModule.boxes))
          EndTile(
            title: Text(l10n.renewalDelay),
            subtitle: Text(l10n.renewalDelayDetail),
            end: DropdownButton<int>(
              value: ref.watch(renewalDelayProvider).value,
              items: [
                for (var d = minRenewalDelayDays; d <= maxRenewalDelayDays; d++)
                  DropdownMenuItem(value: d, child: Text(l10n.daysBefore(d))),
              ],
              onChanged: (d) {
                if (d != null) ref.read(databaseProvider).setRenewalDelay(d);
              },
            ),
          ),
        if (moduleOn(ref, AppModule.boxes)) ...[
          ListTile(
            title: Text(
              l10n.pharmacyVisitSection,
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ),
          EndTile(
            key: const Key('lastVisitSetting'),
            title: Text(l10n.lastVisitTitle),
            subtitle: Text(l10n.lastVisitDetail),
            end: Text(switch (ref
                .watch(pharmacyVisitProvider)
                .value
                ?.lastVisit) {
              final d? => fullDate(d),
              null => l10n.lastVisitUnknown,
            }),
            onTap: () => pickLastVisit(context, ref),
          ),
          EndTile(
            title: Text(l10n.minVisitDelayTitle),
            subtitle: Text(l10n.minVisitDelayDetail),
            end: DropdownButton<int>(
              key: const Key('minVisitDelay'),
              value:
                  ref.watch(pharmacyVisitProvider).value?.minDelayDays ??
                  defaultMinVisitDelayDays,
              items: [
                for (final d in {
                  ...minVisitDelayChoices,
                  ref.watch(pharmacyVisitProvider).value?.minDelayDays ??
                      defaultMinVisitDelayDays,
                }.toList()..sort())
                  DropdownMenuItem(value: d, child: Text(l10n.daysCount(d))),
              ],
              onChanged: (d) async {
                if (d == null) return;
                final db = ref.read(databaseProvider);
                await db.setPharmacyVisit(
                  (await db.pharmacyVisit()).copyWith(minDelayDays: d),
                );
              },
            ),
          ),
        ],
        if (moduleOn(ref, AppModule.boxes))
          EndTile(
            title: Text(l10n.pharmacyInterval),
            subtitle: Text(l10n.pharmacyIntervalDetail),
            end: DropdownButton<int>(
              value: ref.watch(pharmacyIntervalProvider).value,
              items: [
                for (final d in pharmacyIntervalChoices)
                  DropdownMenuItem(
                    value: d,
                    child: Text(l10n.pharmacyIntervalValue(d)),
                  ),
              ],
              onChanged: (d) {
                if (d != null) {
                  ref.read(databaseProvider).setPharmacyInterval(d);
                }
              },
            ),
          ),
        if (ref.read(drugCatalogProvider) case DrugCatalog(
          :final source?,
          :final updated?,
        ))
          ListTile(subtitle: Text(l10n.drugDataSource(source, updated))),
      ],
      const <Widget>[],
    );
  }

  (List<Widget>, List<Widget>) _tracking(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final units = ref.watch(unitPreferencesProvider).value ?? const {};
    final tracking = ref.watch(trackingProvider).value;
    final convertible = [
      ...?tracking?.tracked.where((p) => p.units.length > 1),
    ];
    return (
      [
        ListTile(
          title: Text(l10n.organsTitle, style: text.titleMedium),
          subtitle: Text(l10n.organsDetail),
        ),
        if (tracking != null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final o in Organ.values)
                  ChoiceChip(
                    key: ValueKey('organ${o.name}'),
                    label: Text(organLabel(l10n, o)),
                    selected:
                        tracking.organChosen && tracking.organs.contains(o),
                    onSelected: (_) =>
                        ref.read(databaseProvider).setOrgans({o}),
                  ),
              ],
            ),
          ),
        const SizedBox(height: 8),
        ListTile(
          title: Text(l10n.trackedParameters),
          subtitle: Text(
            tracking == null
                ? ''
                : tracking.tracked
                      .map((p) => parameterLabel(l10n, p))
                      .join(', '),
          ),
          trailing: const Icon(Symbols.chevron_right_rounded),
          onTap: () => context.push('/tracking/edit'),
        ),
      ],
      [
        if (convertible.isNotEmpty) ...[
          ListTile(
            title: Text(l10n.units, style: text.titleSmall),
            subtitle: Text(l10n.unitsDetail),
          ),
          for (final p in convertible)
            EndTile(
              title: Text(parameterLabel(l10n, p)),
              end: DropdownButton<String>(
                value: p.unit(units[p.key]).symbol,
                items: [
                  for (final u in p.units)
                    DropdownMenuItem(value: u.symbol, child: Text(u.symbol)),
                ],
                onChanged: (symbol) {
                  if (symbol != null) {
                    ref.read(databaseProvider).setUnitPreference(p.key, symbol);
                  }
                },
              ),
            ),
        ],
      ],
    );
  }
}

/// Banner text for incomplete permissions: blocked notifications or inexact timing.
String remindersWarning(AppLocalizations l10n, Permissions permissions) =>
    permissionsIssue(permissions) == PermissionsIssue.blocked
    ? l10n.remindersBlocked
    : l10n.remindersInexact;

/// Réglages > Modules: on or off, the data is kept.
class ModulesScreen extends ConsumerWidget {
  const ModulesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final setup = ref.watch(setupProvider).value ?? AppSetup.initial;
    return Scaffold(
      appBar: AppBar(title: ScreenTitle(l10n.settingsModules)),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        children: [
          ModuleSwitches(
            modules: setup.modules,
            onChanged: (m) => ref.read(databaseProvider).setModules(m),
          ),
          const SizedBox(height: 16),
          Text(l10n.modulesOffNote),
        ],
      ),
    );
  }
}
