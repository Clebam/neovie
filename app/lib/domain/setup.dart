import '../data/database.dart';
import 'contacts.dart';
import 'day.dart';

/// Optional parts of the app; the intakes are always on. Turning one off hides
/// its screens and cancels its notifications, its data is kept.
enum AppModule { tracking, appointments, boxes }

/// Former answer to « Où en êtes-vous ? », still read from old settings; unused.
enum TransplantStage { recent, established }

/// Things worth filling in after the first launch, in the « À compléter » card.
enum SetupStep { treatment, team, pharmacy, emergency, places }

/// Steps of the « À compléter » card, in order.
const setupSteps = [
  SetupStep.treatment,
  SetupStep.team,
  SetupStep.pharmacy,
  SetupStep.emergency,
  SetupStep.places,
];

/// What the user filled in so far, read from the data itself.
typedef SetupFacts = ({
  bool hasDrug,
  bool drugWithoutIntake,
  Team? team,
  List<Contact> contacts,
  bool hasEmergencyInfo,

  /// A care place saved, or the appointments module off.
  bool hasPlaces,
});

bool stepDone(SetupStep step, SetupFacts facts) => switch (step) {
  SetupStep.treatment => facts.hasDrug && !facts.drugWithoutIntake,
  SetupStep.team =>
    facts.team != null &&
        (facts.team!.phone.trim().isNotEmpty ||
            afterHoursOf(facts.team!).trim().isNotEmpty),
  SetupStep.pharmacy => facts.contacts.any(
    (c) => c.role == ContactRole.pharmacy,
  ),
  SetupStep.emergency => facts.hasEmergencyInfo,
  SetupStep.places => facts.hasPlaces,
};

/// Drugs taken at fixed times that no current intake mentions: no reminder,
/// no line on the day screen.
List<Drug> drugsWithoutIntake(
  List<Drug> drugs,
  List<IntakeWithDrugs> intakes,
  DateTime today,
) {
  final d = dateOf(today);
  final planned = {
    for (final i in intakes)
      for (final l in i.lines)
        if (lineCurrent(l.line, d)) l.drug.id,
  };
  return [
    for (final m in drugs)
      if (m.active && !m.asNeeded && !planned.contains(m.id)) m,
  ];
}

/// Steps left, in order.
List<SetupStep> stepsLeft(SetupFacts facts) => [
  for (final s in setupSteps)
    if (!stepDone(s, facts)) s,
];

/// App setup kept in the settings table.
class AppSetup {
  const AppSetup({
    required this.onboardingDone,
    required this.stage,
    required this.modules,
    required this.todoHidden,
  });

  final bool onboardingDone;
  final TransplantStage? stage;
  final Set<AppModule> modules;

  /// « À compléter » card dismissed by the user.
  final bool todoHidden;

  bool has(AppModule m) => modules.contains(m);

  static const initial = AppSetup(
    onboardingDone: false,
    stage: null,
    modules: {...AppModule.values},
    todoHidden: false,
  );
}
