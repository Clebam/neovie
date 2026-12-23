part of 'database.dart';

/// History of the intakes, and as-needed doses.
extension MarksStore on AppDatabase {
  /// Records the same status for every drug of an intake occurrence.
  /// [onlyUnmarked] keeps the drugs already marked untouched.
  Future<void> markIntake(
    int intakeId,
    DateTime scheduledAt,
    IntakeStatus status, {
    DateTime? takenAt,
    String? note,
    bool onlyUnmarked = false,
  }) => transaction(() async {
    final marked = {
      if (onlyUnmarked)
        for (final h
            in await (select(history)..where(
                  (h) =>
                      h.intakeId.equals(intakeId) &
                      h.scheduledAt.equals(scheduledAt),
                ))
                .get())
          if (h.status != IntakeStatus.postponed) h.drugId,
    };
    final lines = (await intake(intakeId))?.atInstant(scheduledAt).lines;
    for (final l in lines ?? const <IntakeLine>[]) {
      if (marked.contains(l.drug.id)) continue;
      await _insertMark(
        l.line,
        scheduledAt,
        status,
        takenAt,
        note,
        _breakdown(l.parts),
      );
    }
  });

  /// [detail] replaces the breakdown text (intake taken in several times).
  /// The dose and breakdown are the ones in force on [scheduledAt] (tapering plan).
  Future<void> markDrug(
    IntakeDrug line,
    DateTime scheduledAt,
    IntakeStatus status, {
    DateTime? takenAt,
    String? note,
    String? detail,
  }) async {
    final current = (await intake(line.intakeId))
        ?.atInstant(scheduledAt)
        .lines
        .where((l) => l.drug.id == line.drugId)
        .firstOrNull;
    await _insertMark(
      current?.line ?? line,
      scheduledAt,
      status,
      takenAt,
      note,
      detail ?? _breakdown(current?.parts ?? const []),
    );
  }

  String? _breakdown(List<BoxPart> parts) =>
      parts.isEmpty ? null : detailLabel(parts);

  Future<void> _insertMark(
    IntakeDrug line,
    DateTime scheduledAt,
    IntakeStatus status,
    DateTime? takenAt,
    String? note,
    String? detail,
  ) => into(history).insert(
    HistoryCompanion.insert(
      intakeId: line.intakeId,
      drugId: line.drugId,
      scheduledAt: scheduledAt,
      dose: line.dose,
      detail: Value(detail),
      status: status,
      takenAt: Value(
        status == IntakeStatus.taken ? (takenAt ?? DateTime.now()) : null,
      ),
      note: Value(note),
      recordedAt: DateTime.now(),
    ),
    onConflict: DoUpdate.withExcluded(
      (old, excluded) => HistoryCompanion.custom(
        status: excluded.status,
        detail: excluded.detail,
        takenAt: excluded.takenAt,
        note: excluded.note,
        recordedAt: excluded.recordedAt,
      ),
      target: [history.intakeId, history.drugId, history.scheduledAt],
    ),
  );

  /// Removes the marks of an intake occurrence (undo).
  Future<void> clearIntake(int intakeId, DateTime scheduledAt) =>
      (delete(history)..where(
            (h) =>
                h.intakeId.equals(intakeId) & h.scheduledAt.equals(scheduledAt),
          ))
          .go();

  Stream<List<HistoryEntry>> watchDayHistory(DateTime day) {
    final start = dateOf(day);
    return watchHistoryBetween(start, addDays(start, 1));
  }

  Future<List<HistoryEntry>> historyBetween(DateTime start, DateTime end) =>
      _historyBetween(start, end).get();

  Stream<List<HistoryEntry>> watchHistoryBetween(
    DateTime start,
    DateTime end,
  ) => _historyBetween(start, end).watch();

  SimpleSelectStatement<$HistoryTable, HistoryEntry> _historyBetween(
    DateTime start,
    DateTime end,
  ) => select(history)
    ..where(
      (h) =>
          h.scheduledAt.isBiggerOrEqualValue(start) &
          h.scheduledAt.isSmallerThanValue(end),
    );

  /// Newest first.
  Stream<List<AsNeededDose>> watchAsNeededDoses() => (select(
    asNeededDoses,
  )..orderBy([(d) => OrderingTerm.desc(d.takenAt)])).watch();

  Future<int> logAsNeededDose({
    required int drugId,
    required String dose,
    required DateTime takenAt,
    int? boxId,
    double? units,
    String? note,
  }) => into(asNeededDoses).insert(
    AsNeededDosesCompanion.insert(
      drugId: drugId,
      boxId: Value(boxId),
      units: Value(units),
      dose: dose,
      takenAt: takenAt,
      note: Value(note),
      recordedAt: DateTime.now(),
    ),
  );

  Future<void> deleteAsNeededDose(int id) =>
      (delete(asNeededDoses)..where((d) => d.id.equals(id))).go();
}
