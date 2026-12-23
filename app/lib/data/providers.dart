import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/care_places.dart';
import '../domain/contacts.dart';
import '../domain/emergency.dart';
import '../domain/home_time.dart';
import '../domain/lateness.dart';
import '../domain/parameters.dart';
import '../domain/pharmacy.dart';
import '../domain/pill_box.dart';
import '../domain/reminders.dart';
import '../domain/rescue_kit.dart';
import '../domain/setup.dart';
import 'database.dart';
import 'suggestions.dart';

/// Overridden in main() with the opened encrypted database.
final databaseProvider = Provider<AppDatabase>(
  (ref) => throw UnimplementedError('databaseProvider must be overridden'),
);

/// Overridable clock for tests.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

final drugsProvider = StreamProvider<List<Drug>>(
  (ref) => ref.watch(databaseProvider).watchDrugs(),
);

final stoppedDrugsProvider = StreamProvider<List<Drug>>(
  (ref) => ref.watch(databaseProvider).watchStoppedDrugs(),
);

/// Boxes of every drug, by drug.
final boxesProvider = StreamProvider<List<DrugBox>>(
  (ref) => ref.watch(databaseProvider).watchBoxes(),
);

final intakesProvider = StreamProvider<List<IntakeWithDrugs>>(
  (ref) => ref.watch(databaseProvider).watchIntakes(),
);

/// Time zones the intake times follow.
final homeTimeProvider = StreamProvider<HomeTime>(
  (ref) => ref.watch(databaseProvider).watchHomeTime(),
);

final asNeededDosesProvider = StreamProvider<List<AsNeededDose>>(
  (ref) => ref.watch(databaseProvider).watchAsNeededDoses(),
);

final dayHistoryProvider = StreamProvider.family<List<HistoryEntry>, DateTime>(
  (ref, day) => ref.watch(databaseProvider).watchDayHistory(day),
);

final globalReminderLevelProvider = StreamProvider<ReminderLevel>(
  (ref) => ref.watch(databaseProvider).watchGlobalReminderLevel(),
);

final alarmSoundProvider = StreamProvider<AlarmSound>(
  (ref) => ref.watch(databaseProvider).watchAlarmSound(),
);

final rescueKitProvider = StreamProvider<RescueKit?>(
  (ref) => ref.watch(databaseProvider).watchRescueKit(),
);

final teamProvider = StreamProvider<Team>(
  (ref) => ref.watch(databaseProvider).watchTeam(),
);

/// History from yesterday to next week: enough for reminders and regularisation.
final recentHistoryProvider = StreamProvider<List<HistoryEntry>>((ref) {
  final now = ref.watch(clockProvider)();
  final start = DateTime(now.year, now.month, now.day - 1);
  return ref
      .watch(databaseProvider)
      .watchHistoryBetween(
        start,
        DateTime(start.year, start.month, start.day + 9),
      );
});

/// Whole history, for the history screen.
final allHistoryProvider = StreamProvider<List<HistoryEntry>>(
  (ref) => ref
      .watch(databaseProvider)
      .watchHistoryBetween(DateTime(2000), DateTime(2100)),
);

final missedDoseProtocolProvider = StreamProvider<String>(
  (ref) => ref.watch(databaseProvider).watchMissedDoseProtocol(),
);

final unitPreferencesProvider = StreamProvider<Map<String, String>>(
  (ref) => ref.watch(databaseProvider).watchUnitPreferences(),
);

final measurementsProvider = StreamProvider.family<List<Measurement>, String>(
  (ref, parameter) => ref.watch(databaseProvider).watchMeasurements(parameter),
);

/// Every measurement, newest first.
final allMeasurementsProvider = StreamProvider<List<Measurement>>(
  (ref) => ref.watch(databaseProvider).watchAllMeasurements(),
);

final fluidGoalProvider = StreamProvider<double?>(
  (ref) => ref.watch(databaseProvider).watchFluidGoal(),
);

final carePlacesProvider = StreamProvider<List<CarePlace>>(
  (ref) => ref.watch(databaseProvider).watchCarePlaces(),
);

final contactsProvider = StreamProvider<List<Contact>>(
  (ref) => ref.watch(databaseProvider).watchContacts(),
);

final lateDelaysProvider = StreamProvider<LateDelays>(
  (ref) => ref.watch(databaseProvider).watchLateDelays(),
);

final lateDelaysConfirmedProvider = StreamProvider<DateTime?>(
  (ref) => ref.watch(databaseProvider).watchLateDelaysConfirmed(),
);

final lastBackupProvider = StreamProvider<DateTime?>(
  (ref) => ref.watch(databaseProvider).watchLastBackup(),
);

final reportButtonProvider = StreamProvider<bool>(
  (ref) => ref.watch(databaseProvider).watchReportButton(),
);

final textScaleProvider = StreamProvider<double>(
  (ref) => ref.watch(databaseProvider).watchTextScale(),
);

final trackingProvider = StreamProvider<Tracking>(
  (ref) => ref.watch(databaseProvider).watchTracking(),
);

/// Empty while the Rendez-vous module is off: screens, banners and
/// notifications follow; the appointments stay in the database.
final appointmentsProvider = StreamProvider<List<Appointment>>((ref) {
  final on = ref.watch(
    setupProvider.select((s) => s.value?.has(AppModule.appointments) ?? true),
  );
  return on
      ? ref.watch(databaseProvider).watchAppointments()
      : Stream.value(const []);
});

final renewalDelayProvider = StreamProvider<int>(
  (ref) => ref.watch(databaseProvider).watchRenewalDelay(),
);

final pharmacyIntervalProvider = StreamProvider<int>(
  (ref) => ref.watch(databaseProvider).watchPharmacyInterval(),
);

/// All drugs, archived included: the drug sheet needs its box fields.
final drugProvider = StreamProvider.family<Drug?, int>(
  (ref, id) => ref.watch(databaseProvider).watchDrug(id),
);

/// Overridden in main() with the BDPM asset.
final drugCatalogProvider = Provider<DrugCatalog>((ref) => DrugCatalog.empty);

final setupProvider = StreamProvider<AppSetup>(
  (ref) => ref.watch(databaseProvider).watchSetup(),
);

/// Whether [module] is on; on while the settings load.
bool moduleOn(WidgetRef ref, AppModule module) =>
    (ref.watch(setupProvider).value ?? AppSetup.initial).has(module);

final emergencyInfoProvider = StreamProvider<EmergencyInfo>(
  (ref) => ref.watch(databaseProvider).watchEmergencyInfo(),
);

final pillBoxProvider = StreamProvider<PillBoxSettings>(
  (ref) => ref.watch(databaseProvider).watchPillBox(),
);

final pharmacyVisitProvider = StreamProvider<PharmacyVisitSettings>(
  (ref) => ref.watch(databaseProvider).watchPharmacyVisit(),
);

final ordersProvider = StreamProvider<List<PharmacyOrder>>(
  (ref) => ref.watch(databaseProvider).watchOrders(),
);

/// Barcodes linked to a product outside the drug database.
final linkedCodesProvider = StreamProvider.family<List<ScannedCode>, int>(
  (ref, drugId) => ref.watch(databaseProvider).watchCodesOf(drugId),
);
