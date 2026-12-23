part of 'database.dart';

/// Before organs: kidneySimple, kidneyAdvanced or custom.
const _templateKey = 'tracking_template';
const _organsKey = 'tracking_organs';
const _trackedKey = 'tracked_parameters';

/// Followed parameters, their measurements, and appointments.
extension TrackingStore on AppDatabase {
  /// Organs and chosen parameters come from settings; profiles from before the
  /// organs keep the list of their template.
  Future<Tracking> tracking() async {
    final m = await _settingsOf([_organsKey, _templateKey, _trackedKey]);
    final organs = {
      for (final name in (m[_organsKey] ?? '').split(','))
        ?Organ.values.asNameMap()[name],
    };
    final stored = m[_trackedKey]
        ?.split(',')
        .where((k) => k.isNotEmpty)
        .toList();
    final keys = switch (m[_templateKey]) {
      _ when m.containsKey(_organsKey) => stored ?? const <String>[],
      'custom' => stored ?? const <String>[],
      'kidneyAdvanced' => [
        'tacrolimus',
        'ciclosporin',
        'urea',
        'potassium',
        'hemoglobin',
        'glucose',
        'proteinuria',
        ...commonVitals,
        'urineOutput',
        'fluidIntake',
      ],
      _ => defaultTrackedKeys(Organ.initial),
    };
    final customs = await select(customParameters).get();
    return Tracking(
      organs: organs.isEmpty ? Organ.initial : organs,
      organChosen:
          m.containsKey(_organsKey) ||
          const ['kidneySimple', 'kidneyAdvanced'].contains(m[_templateKey]),
      keys: keys,
      customs: [
        for (final c in customs)
          Parameter.custom(
            id: c.id,
            name: c.name,
            unit: c.unit,
            kind: c.kind,
            twoValues: c.twoValues,
          ),
      ],
    );
  }

  Stream<Tracking> watchTracking() async* {
    yield await tracking();
    await for (final _ in tableUpdates(
      TableUpdateQuery.onAllTables([settings, customParameters]),
    )) {
      yield await tracking();
    }
  }

  /// Changing organs keeps the parameters already chosen.
  Future<void> setOrgans(Set<Organ> organs) => transaction(() async {
    final keys = (await tracking()).keys;
    await _saveTracking(organs, keys);
  });

  Future<void> setTrackedKeys(List<String> keys) => transaction(() async {
    await _saveTracking((await tracking()).organs, keys);
  });

  Future<void> _saveTracking(Set<Organ> organs, List<String> keys) =>
      _putSettings({
        _organsKey: [
          for (final o in Organ.values)
            if (organs.contains(o)) o.name,
        ].join(','),
        _trackedKey: keys.join(','),
        _templateKey: null,
      });

  Future<void> addTracked(String key) => transaction(() async {
    final keys = (await tracking()).keys;
    if (!keys.contains(key)) await setTrackedKeys([...keys, key]);
  });

  Future<void> removeTracked(String key) => transaction(() async {
    final keys = (await tracking()).keys;
    await setTrackedKeys([...keys.where((k) => k != key)]);
  });

  /// Creates a free entry and tracks it; returns its key.
  Future<String> addCustomParameter({
    required String name,
    required String unit,
    required ParameterKind kind,
    bool twoValues = false,
  }) => transaction(() async {
    final id = await into(customParameters).insert(
      CustomParametersCompanion.insert(
        name: name.trim(),
        unit: unit.trim(),
        kind: kind,
        twoValues: Value(twoValues),
      ),
    );
    final key = Parameter.customKey(id);
    await addTracked(key);
    return key;
  });

  /// Deletes a free entry without any value; false (nothing done) otherwise.
  Future<bool> deleteCustomParameter(int id) => transaction(() async {
    final key = Parameter.customKey(id);
    if (await hasMeasurements(key)) return false;
    if ((await tracking()).keys.contains(key)) await removeTracked(key);
    await (delete(customParameters)..where((c) => c.id.equals(id))).go();
    return true;
  });

  Future<int> addMeasurement(MeasurementsCompanion entry) =>
      into(measurements)
          .insert(entry.copyWith(recordedAt: Value(DateTime.now())));

  /// Saves several results of one blood test at the same date.
  Future<void> addLabPanel(
    DateTime measuredAt,
    Map<String, double> values, {
    Map<String, double> second = const {},
    String? note,
  }) => transaction(() async {
    for (final e in values.entries) {
      await addMeasurement(
        MeasurementsCompanion.insert(
          parameter: e.key,
          value: e.value,
          value2: Value(second[e.key]),
          measuredAt: measuredAt,
          note: Value(note),
          recordedAt: DateTime.now(),
        ),
      );
    }
  });

  Future<void> updateMeasurement(Measurement entry) =>
      update(measurements).replace(entry);

  Future<void> deleteMeasurement(int id) =>
      (delete(measurements)..where((m) => m.id.equals(id))).go();

  Future<bool> hasMeasurements(String parameter) =>
      _exists(measurements, measurements.parameter.equals(parameter));

  /// Newest first.
  Stream<List<Measurement>> watchMeasurements(String parameter) =>
      (select(measurements)
            ..where((m) => m.parameter.equals(parameter))
            ..orderBy([
              (m) => OrderingTerm.desc(m.measuredAt),
              (m) => OrderingTerm.desc(m.id),
            ]))
          .watch();

  /// Every measurement, newest first.
  Stream<List<Measurement>> watchAllMeasurements() =>
      (select(measurements)..orderBy([
            (m) => OrderingTerm.desc(m.measuredAt),
            (m) => OrderingTerm.desc(m.id),
          ]))
          .watch();

  Stream<List<Appointment>> watchAppointments() => (select(
    appointments,
  )..orderBy([(a) => OrderingTerm(expression: a.at)])).watch();

  Future<Appointment?> appointment(int id) =>
      (select(appointments)..where((a) => a.id.equals(id))).getSingleOrNull();

  Future<int> addAppointment(AppointmentsCompanion entry) =>
      into(appointments).insert(entry);

  Future<void> updateAppointment(Appointment entry) =>
      update(appointments).replace(entry);

  Future<void> deleteAppointment(int id) =>
      (delete(appointments)..where((a) => a.id.equals(id))).go();

  Future<void> setResultsHandled(int id) =>
      (update(appointments)..where((a) => a.id.equals(id))).write(
        const AppointmentsCompanion(resultsHandled: Value(true)),
      );
}
