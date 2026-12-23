part of 'database.dart';

/// Drugs of the treatment, active or stopped.
extension DrugsStore on AppDatabase {
  Stream<List<Drug>> watchDrugs() =>
      (select(drugs)
            ..where((m) => m.active)
            ..orderBy([(m) => OrderingTerm(expression: m.name.lower())]))
          .watch();

  /// Stopped drugs still shown in the « Arrêtés » list.
  Stream<List<Drug>> watchStoppedDrugs() =>
      (select(drugs)
            ..where((m) => m.active.not() & m.cleared.not())
            ..orderBy([(m) => OrderingTerm(expression: m.name.lower())]))
          .watch();

  /// Empties the « Arrêtés » list for good; history keeps the drugs.
  Future<void> clearStoppedDrugs() =>
      (update(drugs)..where((m) => m.active.not())).write(
        const DrugsCompanion(cleared: Value(true)),
      );

  /// Takes a stopped drug again: back in the lists, no intake yet.
  Future<void> resumeDrug(int id) =>
      (update(drugs)..where((m) => m.id.equals(id))).write(
        const DrugsCompanion(active: Value(true), cleared: Value(false)),
      );

  Stream<Drug?> watchDrug(int id) =>
      (select(drugs)..where((m) => m.id.equals(id))).watchSingleOrNull();

  Future<Drug?> drug(int id) =>
      (select(drugs)..where((m) => m.id.equals(id))).getSingleOrNull();

  Future<void> setDrugNotes(int id, String? notes) => (update(
    drugs,
  )..where((d) => d.id.equals(id))).write(DrugsCompanion(notes: Value(notes)));

  /// Adds a drug with a single box; returns the drug id.
  Future<int> addDrug(DrugsCompanion entry, {String? strength}) =>
      transaction(() async {
        final id = await into(drugs).insert(entry);
        await into(drugBoxes).insert(
          DrugBoxesCompanion.insert(drugId: id, strength: Value(strength)),
        );
        return id;
      });

  /// Saves a drug and its boxes: [boxes] with an id are updated, others inserted,
  /// [removedBoxIds] deleted (callers check [boxInUse] first). Returns the drug id.
  /// A box whose strength changes gets the breakdowns using it suggested again from [now].
  Future<int> saveDrug(
    DrugsCompanion drug,
    List<DrugBoxesCompanion> boxes, {
    List<int> removedBoxIds = const [],
    DateTime? now,
  }) => transaction(() async {
    final int id;
    final strengths = {
      if (drug.id.present)
        for (final b in await boxesOf(drug.id.value)) b.id: b.strength,
    };
    final resized = [
      for (final b in boxes)
        if (b.id.present &&
            b.strength.present &&
            strengths.containsKey(b.id.value) &&
            strengths[b.id.value] != b.strength.value)
          b.id.value,
    ];
    if (drug.id.present) {
      id = drug.id.value;
      await (update(drugs)..where((d) => d.id.equals(id))).write(drug);
    } else {
      id = await into(drugs).insert(drug);
    }
    for (final boxId in removedBoxIds) {
      await _deleteBox(boxId);
    }
    for (final b in boxes) {
      if (b.id.present) {
        await _updateBox(b.id.value, b.copyWith(drugId: Value(id)));
      } else {
        await into(drugBoxes).insert(b.copyWith(drugId: Value(id)));
      }
    }
    if (removedBoxIds.isNotEmpty || resized.isNotEmpty) {
      await _resuggestStepParts(id, [...removedBoxIds, ...resized]);
    }
    if (resized.isNotEmpty) {
      await _resuggestLineParts(id, resized, now ?? DateTime.now());
    }
    return id;
  });

  /// Labels of the active intakes that use this drug.
  Future<List<String>> intakesUsing(int drugId) {
    final query =
        select(intakes).join([
          innerJoin(intakeDrugs, intakeDrugs.intakeId.equalsExp(intakes.id)),
        ])..where(
          intakes.active &
              intakeDrugs.drugId.equals(drugId) &
              intakeDrugs.removedAt.isNull(),
        );
    return query.map((row) => row.readTable(intakes).label).get();
  }

  /// Deletes a drug nothing points to; archives it when history or an old intake does.
  Future<DrugRemoval> removeDrug(int id) => transaction(() async {
    if (await _exists(history, history.drugId.equals(id)) ||
        await _exists(intakeDrugs, intakeDrugs.drugId.equals(id)) ||
        await _exists(asNeededDoses, asNeededDoses.drugId.equals(id))) {
      await archiveDrug(id, cleared: true);
      return DrugRemoval.archived;
    }
    await (delete(drugs)..where((d) => d.id.equals(id))).go();
    return DrugRemoval.deleted;
  });

  /// Stops a drug: removes it from every active intake, deletes the intakes left
  /// empty, archives it. History keeps it. Returns the labels of the deleted intakes.
  Future<List<String>> stopDrug(int drugId) => transaction(() async {
    final emptied = <String>[];
    final now = DateTime.now();
    for (final i in await activeIntakes()) {
      if (!i.lines.any((l) => l.drug.id == drugId)) continue;
      for (final l in i.lines.where((l) => l.drug.id == drugId)) {
        await _closeLine(l.line, i.intake, now);
      }
      await _deleteSteps(i.intake.id, drugId, after: now);
      if (i.lines.every((l) => l.drug.id == drugId)) {
        await deleteIntake(i.intake.id);
        emptied.add(i.intake.label);
      }
    }
    await archiveDrug(drugId);
    return emptied;
  });

  Future<void> archiveDrug(int id, {bool cleared = false}) =>
      (update(drugs)..where((m) => m.id.equals(id))).write(
        DrugsCompanion(active: const Value(false), cleared: Value(cleared)),
      );
}
