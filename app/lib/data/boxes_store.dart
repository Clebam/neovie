part of 'database.dart';

const _finishingKey = 'finishing_formats';

/// Boxes of each drug: formats, stock and reserve.
extension BoxesStore on AppDatabase {
  /// Boxes of the active drugs, by drug then strength order of entry.
  Stream<List<DrugBox>> watchBoxes() =>
      (select(drugBoxes)..orderBy([
            (b) => OrderingTerm(expression: b.drugId),
            (b) => OrderingTerm(expression: b.id),
          ]))
          .watch();

  Future<List<DrugBox>> boxesOf(int drugId) =>
      (select(drugBoxes)
            ..where((b) => b.drugId.equals(drugId))
            ..orderBy([(b) => OrderingTerm(expression: b.id)]))
          .get();

  Future<DrugBox?> _box(int id) =>
      (select(drugBoxes)..where((b) => b.id.equals(id))).getSingleOrNull();

  Future<void> _updateBox(int id, DrugBoxesCompanion change) =>
      (update(drugBoxes)..where((b) => b.id.equals(id))).write(change);

  /// Closed lines may still point to it; their history keeps the detail.
  Future<void> _deleteBox(int id) async {
    await (delete(intakeBoxes)..where((b) => b.boxId.equals(id))).go();
    await (delete(drugBoxes)..where((b) => b.id.equals(id))).go();
  }

  Future<void> _dropFormat(DrugBox box) async {
    await _deleteBox(box.id);
    await _resuggestStepParts(box.drugId, [box.id]);
  }

  Future<void> setSplittable(int boxId, bool splittable) =>
      _updateBox(boxId, DrugBoxesCompanion(splittable: Value(splittable)));

  /// True when an active intake takes units from this box.
  Future<bool> boxInUse(int boxId) async {
    final query =
        selectOnly(intakeBoxes).join([
            innerJoin(
              intakeDrugs,
              intakeDrugs.id.equalsExp(intakeBoxes.intakeDrugId),
            ),
            innerJoin(intakes, intakes.id.equalsExp(intakeDrugs.intakeId)),
          ])
          ..addColumns([intakeBoxes.id])
          ..where(
            intakeBoxes.boxId.equals(boxId) &
                intakes.active &
                intakeDrugs.removedAt.isNull(),
          )
          ..limit(1);
    return await query.getSingleOrNull() != null;
  }

  /// A box is open or in reserve.
  Future<bool> hasStock() => _exists(
    drugBoxes,
    drugBoxes.openedOn.isNotNull() |
        (drugBoxes.reserve.isNotNull() & drugBoxes.reserve.equals('').not()),
  );

  /// Boxes at hand after a prescription is read: one opened on [openedOn],
  /// the others in reserve.
  Future<void> setBoxStock(
    int boxId, {
    required int size,
    required int count,
    required DateTime openedOn,
  }) => _updateBox(
    boxId,
    DrugBoxesCompanion(
      size: Value(size),
      openedOn: Value(dateOf(openedOn)),
      reserve: Value(count > 1 ? List.filled(count - 1, size).join(',') : null),
    ),
  );

  /// Records a new box: same format unless [size] changes.
  /// [count] boxes of [size] units: opened on [openedOn] (the first one becomes the
  /// current box, the others go first in reserve), or after the stock when null.
  Future<void> addBoxes(
    int boxId, {
    required int count,
    required int size,
    DateTime? openedOn,
  }) => transaction(() async {
    final box = (await _box(boxId))!;
    final reserve = reserveOf(box);
    await _updateBox(
      boxId,
      openedOn == null
          ? DrugBoxesCompanion(
              reserve: Value(
                reserveText([...reserve, ...List.filled(count, size)]),
              ),
            )
          : DrugBoxesCompanion(
              size: Value(size),
              openedOn: Value(dateOf(openedOn)),
              reserve: Value(
                reserveText([...List.filled(count - 1, size), ...reserve]),
              ),
            ),
    );
  });

  /// Writes [box] back as it was (undo of a stock change).
  Future<void> restoreBox(DrugBox box) => _updateBox(
    box.id,
    DrugBoxesCompanion(
      size: Value(box.size),
      openedOn: Value(box.openedOn),
      reserve: Value(box.reserve),
    ),
  );

  /// The first box in reserve becomes the current one, opened on [openedOn].
  /// [keepUnits] > 0: the current box is set aside with that many units, at
  /// the end of the reserve; otherwise it leaves the stock.
  Future<void> openNextBox(
    int boxId, {
    required DateTime openedOn,
    int keepUnits = 0,
  }) => transaction(() async {
    final box = (await _box(boxId))!;
    final reserve = reserveOf(box);
    if (reserve.isEmpty) return;
    final next = reserve.removeAt(0);
    await _updateBox(
      boxId,
      DrugBoxesCompanion(
        size: Value(next),
        openedOn: Value(dateOf(openedOn)),
        reserve: Value(reserveText([...reserve, if (keepUnits > 0) keepUnits])),
      ),
    );
  });

  /// Takes [count] boxes out of the stock (lost, expired, given): the last
  /// ones of the reserve first, then the current box.
  Future<void> removeBoxes(int boxId, int count) => transaction(() async {
    final box = (await _box(boxId))!;
    final reserve = reserveOf(box);
    final fromReserve = count < reserve.length ? count : reserve.length;
    final kept = reserve.sublist(0, reserve.length - fromReserve);
    final clearCurrent = count > fromReserve;
    await _updateBox(
      boxId,
      DrugBoxesCompanion(
        reserve: Value(reserveText(kept)),
        openedOn: clearCurrent ? const Value(null) : const Value.absent(),
      ),
    );
  });

  /// One-tap refill, all boxes or none: [counts] boxes per box id, opened
  /// [today] for the ids in [ended], after the stock for the others.
  Future<void> refillBoxes(
    Map<int, ({int count, int size})> counts, {
    required Set<int> ended,
    required DateTime today,
  }) => transaction(() async {
    for (final MapEntry(key: id, value: c) in counts.entries) {
      await addBoxes(
        id,
        count: c.count,
        size: c.size,
        openedOn: ended.contains(id) ? today : null,
      );
    }
  });

  /// Lets the reserve take over the boxes that ended before [today].
  Future<void> rollOverBoxes(
    List<DrugBox> boxes,
    List<IntakeWithDrugs> intakes,
    DateTime today, {
    List<AsNeededDose> doses = const [],
  }) => transaction(() async {
    for (final b in boxes) {
      if (rollOver(b, intakes, today, doses: doses) case final r?) {
        await _updateBox(
          b.id,
          DrugBoxesCompanion(
            size: Value(r.size),
            openedOn: Value(r.openedOn),
            reserve: Value(reserveText(r.reserve)),
          ),
        );
      }
    }
  });

  /// Deletes a format no active intake uses; returns what [restoreBoxFormat] needs.
  Future<({DrugBox box, List<IntakeBox> parts})> deleteBoxFormat(int boxId) =>
      transaction(() async {
        final box = (await _box(boxId))!;
        final parts = await (select(
          intakeBoxes,
        )..where((b) => b.boxId.equals(boxId))).get();
        await _dropFormat(box);
        return (box: box, parts: parts);
      });

  /// Undo of [deleteBoxFormat].
  Future<void> restoreBoxFormat(DrugBox box, List<IntakeBox> parts) =>
      transaction(() async {
        await into(drugBoxes).insert(box);
        for (final p in parts) {
          await into(intakeBoxes).insert(p);
        }
      });

  /// The lines of [partsByLine] take their new breakdown from [at]
  /// (dated change: the old line is closed, a new one opened). With
  /// [deleteFormat], the format [fromBoxId] and its stock go right away.
  Future<void> switchFormat(
    int fromBoxId,
    Map<int, ({String dose, Map<int, double> parts})> partsByLine, {
    required DateTime at,
    required bool deleteFormat,
  }) => transaction(() async {
    for (final MapEntry(key: lineId, value: (:dose, :parts))
        in partsByLine.entries) {
      final line = await (select(
        intakeDrugs,
      )..where((l) => l.id.equals(lineId))).getSingle();
      final intake = await (select(
        intakes,
      )..where((i) => i.id.equals(line.intakeId))).getSingle();
      await _replaceLine(
        line,
        intake,
        at,
        dose: dose,
        rhythm: Rhythm.of(line),
        parts: parts,
      );
    }
    if (deleteFormat) {
      await _dropFormat((await _box(fromBoxId))!);
    } else {
      // « La finir d'abord »: the format goes once its last box is finished.
      final finishing = await _finishingFormats();
      finishing[fromBoxId] = at;
      await _setFinishingFormats(finishing);
    }
  });

  /// Formats switched with « La finir d'abord » whose switch day has come:
  /// removed like « Supprimer ce format » (history kept), unless boxes were
  /// added to their reserve since. True when a format was removed.
  Future<bool> dropFinishedFormats(DateTime now) => transaction(() async {
    final finishing = await _finishingFormats();
    final today = dateOf(now);
    final due = [
      for (final MapEntry(:key, :value) in finishing.entries)
        if (!value.isAfter(today)) key,
    ];
    if (due.isEmpty) return false;
    var removed = false;
    for (final id in due) {
      finishing.remove(id);
      final box = await _box(id);
      if (box == null || reserveOf(box).isNotEmpty) continue;
      await _dropFormat(box);
      removed = true;
    }
    await _setFinishingFormats(finishing);
    return removed;
  });

  Future<Map<int, DateTime>> _finishingFormats() async {
    final stored = await _setting(_finishingKey);
    if (stored == null) return {};
    return {
      for (final MapEntry(:key, :value)
          in (jsonDecode(stored) as Map<String, dynamic>).entries)
        int.parse(key): DateTime.parse(value as String),
    };
  }

  Future<void> _setFinishingFormats(Map<int, DateTime> formats) => _putSetting(
    _finishingKey,
    jsonEncode({
      for (final MapEntry(:key, :value) in formats.entries)
        '$key': value.toIso8601String().substring(0, 10),
    }),
  );

  /// Active lines of [drugId] taking units from one of [boxIds] get the
  /// suggested breakdown from [now] (the box strength changed).
  Future<void> _resuggestLineParts(
    int drugId,
    List<int> boxIds,
    DateTime now,
  ) async {
    for (final i in await activeIntakes()) {
      for (final l in i.lines.where((l) => l.drug.id == drugId)) {
        if (!l.parts.any((p) => boxIds.contains(p.box.id))) continue;
        await _changeLine(
          l.line,
          i.intake,
          now,
          dose: l.line.dose,
          rhythm: Rhythm.of(l.line),
          parts: await _suggestedParts(drugId, l.line.dose),
        );
      }
    }
  }

  /// Tapering steps that took units from a deleted box get the breakdown
  /// suggested with the boxes left (none when it cannot be split).
  Future<void> _resuggestStepParts(int drugId, List<int> removed) async {
    final boxes = await boxesOf(drugId);
    final form = (await drug(drugId))?.form;
    for (final step in await (select(
      doseSteps,
    )..where((s) => s.drugId.equals(drugId))).get()) {
      final dose = step.dose;
      final ids = [
        for (final item in (step.parts ?? '').split(','))
          int.tryParse(item.split(':').first),
      ];
      if (dose == null || !ids.any(removed.contains)) continue;
      final parts = suggestBreakdown(dose, boxes, form: form);
      await (update(doseSteps)..where((s) => s.id.equals(step.id))).write(
        DoseStepsCompanion(
          parts: Value(parts == null ? null : encodeParts(parts)),
        ),
      );
    }
  }
}
