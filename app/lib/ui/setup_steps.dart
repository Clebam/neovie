import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import '../data/providers.dart';
import '../domain/contacts.dart';
import '../domain/setup.dart';
import '../l10n/app_localizations.dart';
import 'add_drug_sheet.dart';
import 'care_places_screen.dart';
import 'contacts_ui.dart';
import 'drug_intakes_screen.dart';
import 'emergency_screen.dart';
import 'theme.dart';

/// What is filled in so far, from the data.
SetupFacts watchSetupFacts(WidgetRef ref) => (
  hasDrug: (ref.watch(drugsProvider).value ?? const []).isNotEmpty,
  drugWithoutIntake: watchDrugsWithoutIntake(ref).isNotEmpty,
  team: ref.watch(teamProvider).value,
  contacts: ref.watch(contactsProvider).value ?? const <Contact>[],
  hasEmergencyInfo: !(ref.watch(emergencyInfoProvider).value?.isEmpty ?? true),
  hasPlaces:
      !moduleOn(ref, AppModule.appointments) ||
      (ref.watch(carePlacesProvider).value ?? const []).isNotEmpty,
);

/// Drugs at fixed times left without any current intake.
List<Drug> watchDrugsWithoutIntake(WidgetRef ref) => drugsWithoutIntake(
  ref.watch(drugsProvider).value ?? const <Drug>[],
  ref.watch(intakesProvider).value ?? const <IntakeWithDrugs>[],
  ref.watch(clockProvider)(),
);

String moduleTitle(AppLocalizations l10n, AppModule m) => switch (m) {
  AppModule.tracking => l10n.moduleTracking,
  AppModule.appointments => l10n.moduleAppointments,
  AppModule.boxes => l10n.moduleBoxes,
};

String moduleDetail(AppLocalizations l10n, AppModule m) => switch (m) {
  AppModule.tracking => l10n.moduleTrackingDetail,
  AppModule.appointments => l10n.moduleAppointmentsDetail,
  AppModule.boxes => l10n.moduleBoxesDetail,
};

String setupStepTitle(AppLocalizations l10n, SetupStep s) => switch (s) {
  SetupStep.treatment => l10n.stepTreatment,
  SetupStep.team => l10n.stepTeam,
  SetupStep.pharmacy => l10n.stepPharmacy,
  SetupStep.emergency => l10n.stepEmergency,
  SetupStep.places => l10n.stepPlaces,
};

String setupStepDetail(AppLocalizations l10n, SetupStep s) => switch (s) {
  SetupStep.treatment => l10n.stepTreatmentDetail,
  SetupStep.team => l10n.stepTeamDetail,
  SetupStep.pharmacy => l10n.stepPharmacyDetail,
  SetupStep.emergency => l10n.stepEmergencyDetail,
  SetupStep.places => l10n.stepPlacesDetail,
};

IconData setupStepIcon(SetupStep s) => switch (s) {
  SetupStep.treatment => Symbols.pill_rounded,
  SetupStep.team => Symbols.call_rounded,
  SetupStep.pharmacy => Symbols.local_pharmacy_rounded,
  SetupStep.emergency => Symbols.emergency_rounded,
  SetupStep.places => Symbols.location_on_rounded,
};

/// Opens the screen that fills [step]; a new drug then offers its intakes.
Future<void> openSetupStep(BuildContext context, SetupStep step) async {
  final navigator = Navigator.of(context);
  switch (step) {
    case SetupStep.treatment:
      await addDrugFlow(context);
    case SetupStep.team:
      await navigator.push<void>(
        MaterialPageRoute(builder: (_) => const TeamScreen()),
      );
    case SetupStep.pharmacy:
      await navigator.push<void>(
        MaterialPageRoute(
          builder: (_) => const ContactEditScreen(role: ContactRole.pharmacy),
        ),
      );
    case SetupStep.emergency:
      await navigator.push<void>(
        MaterialPageRoute(builder: (_) => const EmergencyEditScreen()),
      );
    case SetupStep.places:
      await navigator.push<void>(
        MaterialPageRoute(builder: (_) => const CarePlacesScreen()),
      );
  }
}

/// « Quand prenez-vous … ? » after a new drug at fixed times; true when saved
/// (« Plus tard » leaves the drug without time).
Future<bool> askIntakeFor(BuildContext context, int drugId) async {
  final container = ProviderScope.containerOf(context, listen: false);
  final drug = await container.read(databaseProvider).drug(drugId);
  if (drug == null || drug.asNeeded || !context.mounted) return false;
  final saved = await Navigator.of(context, rootNavigator: true).push<bool>(
    MaterialPageRoute(builder: (_) => DrugIntakesScreen(drugId: drugId)),
  );
  return saved ?? false;
}

/// One essential step: done (tick and « Fait », never the colour alone) or to open.
class SetupStepTile extends StatelessWidget {
  const SetupStepTile({super.key, required this.step, required this.done});
  final SetupStep step;
  final bool done;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Card(
      key: ValueKey('setup-${step.name}'),
      margin: const EdgeInsets.only(bottom: 8),
      color: scheme.surfaceContainerHigh,
      child: ListTile(
        minVerticalPadding: 12,
        leading: Icon(
          done ? Symbols.check_circle_rounded : setupStepIcon(step),
          color: scheme.primary,
        ),
        title: Text(
          setupStepTitle(l10n, step),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(done ? l10n.stepDone : setupStepDetail(l10n, step)),
        trailing: const Icon(Symbols.chevron_right_rounded),
        onTap: () => openSetupStep(context, step),
      ),
    );
  }
}

/// Module switches: Prises always on, the others with one sentence each.
class ModuleSwitches extends StatelessWidget {
  const ModuleSwitches({
    super.key,
    required this.modules,
    required this.onChanged,
  });
  final Set<AppModule> modules;
  final ValueChanged<Set<AppModule>> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      children: [
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          value: true,
          onChanged: null,
          title: Text(l10n.moduleIntakes),
          subtitle: Text(l10n.moduleIntakesDetail),
        ),
        for (final m in AppModule.values)
          SwitchListTile(
            key: ValueKey('module-${m.name}'),
            contentPadding: EdgeInsets.zero,
            value: modules.contains(m),
            onChanged: (on) =>
                onChanged(on ? {...modules, m} : ({...modules}..remove(m))),
            title: Text(moduleTitle(l10n, m)),
            subtitle: Text(moduleDetail(l10n, m)),
          ),
      ],
    );
  }
}

/// « À compléter » card of the day screen: at most three steps left, until
/// everything is done or the user hides it.
class ToCompleteCard extends ConsumerWidget {
  const ToCompleteCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final setup = ref.watch(setupProvider).value;
    if (setup == null || !setup.onboardingDone) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    // An Android copy to redo stays shown even when the steps are hidden.
    final toCopy = watchOutdatedAndroidFields(ref, l10n).isNotEmpty;
    final left = setup.todoHidden
        ? const <SetupStep>[]
        : stepsLeft(watchSetupFacts(ref));
    if (left.isEmpty && !toCopy) return const SizedBox.shrink();
    final theme = Theme.of(context);
    return Card(
      key: const Key('toComplete'),
      margin: const EdgeInsets.only(bottom: 12),
      color: theme.colorScheme.surfaceContainerHigh,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(0, 8, 0, 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                l10n.toCompleteTitle,
                style: theme.textTheme.titleMedium,
              ),
            ),
            if (toCopy)
              ListTile(
                key: const Key('todo-androidCopy'),
                leading: Icon(
                  Symbols.content_copy_rounded,
                  color: StatusColors.of(context).late,
                ),
                title: Text(l10n.emergencyToCopyAgain),
                trailing: const Icon(Symbols.chevron_right_rounded),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const EmergencyScreen(),
                  ),
                ),
              ),
            for (final s in left.take(3))
              ListTile(
                key: ValueKey('todo-${s.name}'),
                leading: Icon(
                  setupStepIcon(s),
                  color: theme.colorScheme.primary,
                ),
                title: Text(setupStepTitle(l10n, s)),
                trailing: const Icon(Symbols.chevron_right_rounded),
                onTap: () => openSetupStep(context, s),
              ),
            if (left.isNotEmpty)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () =>
                      ref.read(databaseProvider).setTodoHidden(true),
                  child: Text(l10n.hide),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
