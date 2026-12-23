part of 'database.dart';

/// Intakes, their dated drug lines and tapering steps.
extension IntakesStore on AppDatabase {
  Stream<List<IntakeWithDrugs>> watchIntakes() =>
      _intakesQuery().watch().asyncMap(_withSteps);

  Future<List<IntakeWithDrugs>> activeIntakes() async =>
      _withSteps(await _intakesQuery().get());

  Future<IntakeWithDrugs?> intake(int id) async =>
      (await _withSteps(await _intakesQuery(id).get())).firstOrNull;

  /// Groups the rows and attaches the tapering plans (written with their intake,
  /// so the intakes query is notified of their changes).
  Future<List<IntakeWithDrugs>> _withSteps(List<TypedResult> rows) async {
    if (rows.isEmpty) return const [];
    final grouped = _group(rows, await homeTime());
    final ids = [for (final g in grouped) g.intake.id];
    final rawSteps =
        await (select(doseSteps)
              ..where((s) => s.intakeId.isIn(ids))
              ..orderBy([
                (s) => OrderingTerm(expression: s.startOn),
                (s) => OrderingTerm(expression: s.id),
              ]))
            .get();
    if (rawSteps.isEmpty) return grouped;
    final boxes = {for (final b in await select(drugBoxes).get()) b.id: b};
    final byIntake = <int, Map<int, List<PlannedStep>>>{};
    for (final s in rawSteps) {
      byIntake
          .putIfAbsent(s.intakeId, () => {})
          .putIfAbsent(s.drugId, () => [])
          .add(PlannedStep(s, decodeParts(s.parts, boxes)));
    }
    return [
      for (final g in grouped)
        if (byIntake[g.intake.id] case final steps?)
          IntakeWithDrugs(
            g.intake,
            g.lines,
            steps: steps,
            closed: g.closed,
            home: g.home,
          )
        else
          g,
    ];
  }

  JoinedSelectStatement<HasResultSet, dynamic> _intakesQuery([int? id]) =>
      select(intakes).join([
          leftOuterJoin(
            intakeDrugs,
            intakeDrugs.intakeId.equalsExp(intakes.id),
          ),
          leftOuterJoin(drugs, drugs.id.equalsExp(intakeDrugs.drugId)),
          leftOuterJoin(
            intakeBoxes,
            intakeBoxes.intakeDrugId.equalsExp(intakeDrugs.id),
          ),
          leftOuterJoin(drugBoxes, drugBoxes.id.equalsExp(intakeBoxes.boxId)),
        ])
        ..where(id == null ? intakes.active : intakes.id.equals(id))
        ..orderBy([
          OrderingTerm(expression: intakes.minutes),
          OrderingTerm(expression: intakeDrugs.id),
          OrderingTerm(expression: drugBoxes.id),
        ]);

  List<IntakeWithDrugs> _group(List<TypedResult> rows, HomeTime home) {
    final byId = <int, IntakeWithDrugs>{};
    final linesById = <int, IntakeLine>{};
    for (final row in rows) {
      final intake = row.readTable(intakes);
      final entry = byId.putIfAbsent(
        intake.id,
        () => IntakeWithDrugs(intake, [], closed: [], home: home),
      );
      final line = row.readTableOrNull(intakeDrugs);
      if (line == null) continue;
      final current = linesById.putIfAbsent(line.id, () {
        final l = IntakeLine(line, row.readTable(drugs), []);
        (line.removedAt == null ? entry.lines : entry.closed).add(l);
        return l;
      });
      final part = row.readTableOrNull(intakeBoxes);
      if (part != null) {
        current.parts.add((box: row.readTable(drugBoxes), units: part.units));
      }
    }
    // A drug keeps its place in the intake when its line is replaced.
    for (final entry in byId.values) {
      if (entry.closed.isEmpty) continue;
      final first = <int, int>{};
      for (final l in [...entry.closed, ...entry.lines]) {
        final id = first[l.drug.id];
        if (id == null || l.line.id < id) first[l.drug.id] = l.line.id;
      }
      entry.lines.sort(
        (a, b) => first[a.drug.id]!.compareTo(first[b.drug.id]!),
      );
    }
    return byId.values.toList();
  }

  /// Creates or replaces an intake and its drug lines in one transaction;
  /// a line without [parts] gets the suggested breakdown.
  /// [rhythms] by drug id; a drug without one keeps its rhythm, a new one is daily.
  /// [steps] replaces the tapering plans (by drug id); when null, the plans of the
  /// drugs still in the intake are kept. Days already covered by a plan replaced
  /// by nothing or by another dose keep the dose they had.
  Future<int> saveIntake(
    IntakesCompanion intake,
    List<({int drugId, String dose, Map<int, double>? parts})> lines, {
    DateTime? now,
    Map<int, Rhythm>? rhythms,
    Map<int, List<({DateTime startOn, String? dose})>>? steps,
  }) => transaction(() async {
    final savedAt = now ?? DateTime.now();
    final isNew = !intake.id.present;
    final oldIntake = isNew
        ? null
        : (await this.intake(intake.id.value))?.intake;
    final id = await _saveIntakeRow(intake, oldIntake, savedAt);
    final saved = (await this.intake(id))!.intake;
    final at = changesFrom(oldIntake, saved.minutes, savedAt, await homeTime());
    // The time before the change decides whether an occurrence used a line.
    final before = oldIntake ?? saved;
    final kept = {for (final l in lines) l.drugId};
    final old = {for (final l in await _openLines(id)) l.drugId: l};
    for (final l in old.values) {
      if (kept.contains(l.drugId)) continue;
      await _closeLine(l, before, at);
      await _deleteSteps(id, l.drugId, after: at);
    }
    for (final (:drugId, :dose, :parts) in lines) {
      final formerRhythm = switch (old[drugId]) {
        final line? => Rhythm.of(line),
        null => Rhythm.daily,
      };
      final rhythm = rhythms?[drugId] ?? formerRhythm;
      final newParts = parts ?? await _suggestedParts(drugId, dose);
      if (old[drugId] case final line? when steps != null) {
        final replaced =
            (steps[drugId] ?? const []).isEmpty || dose != line.dose;
        if (replaced && await _dateElapsedSteps(id, drugId, at)) {
          old.remove(drugId);
          for (final l in await _openLines(id)) {
            if (l.drugId == drugId) old[drugId] = l;
          }
        }
      }
      if (old[drugId] case final previous?) {
        await _changeLine(
          previous,
          before,
          at,
          dose: dose,
          rhythm: rhythm,
          parts: newParts,
        );
        continue;
      }
      if (!isNew && steps == null) await _deleteSteps(id, drugId);
      await _openLine(
        id,
        drugId,
        dose: dose,
        rhythm: rhythm,
        addedAt: isNew ? null : at,
        parts: newParts,
      );
    }
    if (steps != null) {
      for (final drugId in kept) {
        await _writeSteps(id, drugId, steps[drugId] ?? const []);
      }
    }
    return id;
  });

  /// Creates the intake, or changes it and records its former time.
  Future<int> _saveIntakeRow(
    IntakesCompanion intake,
    Intake? old,
    DateTime now,
  ) async {
    if (!intake.id.present) {
      return into(intakes).insert(intake.copyWith(createdAt: Value(now)));
    }
    final id = intake.id.value;
    await (update(intakes)..where((p) => p.id.equals(id))).write(
      intake.copyWith(createdAt: const Value.absent()),
    );
    if (old != null && intake.minutes.present) {
      await _changeTime(old, intake.minutes.value, now);
    }
    return id;
  }

  Future<List<IntakeDrug>> _openLines(int intakeId) => (select(
    intakeDrugs,
  )..where((l) => l.intakeId.equals(intakeId) & l.removedAt.isNull())).get();

  /// Records the time [old] had until now and, when today moves to the new time,
  /// keeps today's entries attached to it.
  Future<void> _changeTime(Intake old, int minutes, DateTime now) async {
    if (minutes == old.minutes) return;
    final home = await homeTime();
    final from = firstOccurrenceFrom(
      minutes,
      changesFrom(old, minutes, now, home),
      const [],
      home,
    );
    final firstDay = movedDay(old, minutes, from, home);
    await (update(intakes)..where((p) => p.id.equals(old.id))).write(
      IntakesCompanion(
        formerTimes: Value(
          encodeFormerTimes(formerTimesAfter(old, minutes, firstDay, home)),
        ),
      ),
    );
    final before = scheduledTime(old, firstDay, home);
    if (firstDay != home.dayOf(now) || from == before) return;
    final atOldTime =
        history.intakeId.equals(old.id) & history.scheduledAt.equals(before);
    final moved = await (select(history)..where((h) => atOldTime)).get();
    if (moved.isEmpty) return;
    await (delete(
          history,
        )..where((h) => h.intakeId.equals(old.id) & h.scheduledAt.equals(from)))
        .go();
    await (update(history)..where((h) => atOldTime)).write(
      HistoryCompanion(scheduledAt: Value(from)),
    );
  }

  /// Soft delete: history keeps pointing to the intake.
  Future<void> deleteIntake(int id) =>
      (update(intakes)..where((p) => p.id.equals(id))).write(
        const IntakesCompanion(active: Value(false)),
      );

  /// Adds one drug line to an intake, the other lines untouched; the units per
  /// box are suggested like in [saveIntake].
  Future<void> addIntakeLine(
    int intakeId,
    int drugId,
    String dose, {
    DateTime? now,
    Rhythm rhythm = Rhythm.daily,
  }) => transaction(() async {
    await _deleteSteps(intakeId, drugId);
    await _openLine(
      intakeId,
      drugId,
      dose: dose,
      rhythm: rhythm,
      addedAt: now ?? DateTime.now(),
      parts: await _suggestedParts(drugId, dose),
    );
  });

  /// The intakes of [drugId] as ticked on « Quand prenez-vous … ? »: dose and
  /// rhythm per intake id. A line of an intake left out is removed (with its
  /// tapering plan); a changed dose gets the suggested breakdown again.
  Future<void> setDrugIntakes(
    int drugId,
    Map<int, ({String dose, Rhythm rhythm})> wanted, {
    DateTime? now,
  }) => transaction(() async {
    final at = now ?? DateTime.now();
    for (final i in await activeIntakes()) {
      final line = i.lines.where((l) => l.drug.id == drugId).firstOrNull?.line;
      final w = wanted[i.intake.id];
      if (line == null) {
        if (w != null) {
          await addIntakeLine(
            i.intake.id,
            drugId,
            w.dose,
            now: at,
            rhythm: w.rhythm,
          );
        }
        continue;
      }
      if (w == null) {
        await _closeLine(line, i.intake, at);
        await _deleteSteps(i.intake.id, drugId, after: at);
        continue;
      }
      if (w.dose == line.dose && w.rhythm == Rhythm.of(line)) continue;
      final parts = w.dose == line.dose
          ? null
          : await _suggestedParts(drugId, w.dose);
      await _replaceLine(
        line,
        i.intake,
        at,
        dose: w.dose,
        rhythm: w.rhythm,
        parts: parts,
      );
    }
  });

  /// Replaces the tapering plan of [drugId] in [intakeId] only.
  Future<void> setDoseSteps(
    int intakeId,
    int drugId,
    List<({DateTime startOn, String? dose})> steps,
  ) => transaction(() => _writeSteps(intakeId, drugId, steps));

  Future<void> _writeSteps(
    int intakeId,
    int drugId,
    List<({DateTime startOn, String? dose})> steps,
  ) async {
    await _deleteSteps(intakeId, drugId);
    if (steps.isEmpty) return;
    final boxes = await boxesOf(drugId);
    final form = (await drug(drugId))?.form;
    for (final (:startOn, :dose) in steps) {
      final parts = dose == null
          ? null
          : suggestBreakdown(dose, boxes, form: form);
      await into(doseSteps).insert(
        DoseStepsCompanion.insert(
          intakeId: intakeId,
          drugId: drugId,
          startOn: dateOf(startOn),
          dose: Value(dose),
          parts: Value(parts == null ? null : encodeParts(parts)),
        ),
      );
    }
  }

  /// Turns the steps of [drugId] started by the day of [now] into dated lines;
  /// false when none has started.
  Future<bool> _dateElapsedSteps(int intakeId, int drugId, DateTime now) async {
    final home = await homeTime();
    final today = home.dayOf(now);
    final elapsed = [
      for (final s
          in await (select(doseSteps)
                ..where(
                  (s) => s.intakeId.equals(intakeId) & s.drugId.equals(drugId),
                )
                ..orderBy([
                  (s) => OrderingTerm(expression: s.startOn),
                  (s) => OrderingTerm(expression: s.id),
                ]))
              .get())
        if (!s.startOn.isAfter(today)) s,
    ];
    if (elapsed.isEmpty) return false;
    final boxes = {for (final b in await boxesOf(drugId)) b.id: b};
    final starts = [for (final s in elapsed) home.at(s.startOn, 0)];
    final lines =
        await (select(intakeDrugs)..where(
              (l) => l.intakeId.equals(intakeId) & l.drugId.equals(drugId),
            ))
            .get();
    for (final line in lines) {
      final periods =
          <
            ({
              DateTime? from,
              DateTime? to,
              String dose,
              Map<int, double> parts,
            })
          >[];
      void add(DateTime? from, DateTime? to, String? dose, Map<int, double> p) {
        final start = _later(from, line.addedAt);
        final end = to == null || (line.removedAt?.isBefore(to) ?? false)
            ? line.removedAt
            : to;
        if (dose == null) return;
        if (start != null && end != null && !start.isBefore(end)) return;
        periods.add((from: start, to: end, dose: dose, parts: p));
      }

      add(null, starts.first, line.dose, await _partsOf(line.id));
      for (final (i, s) in elapsed.indexed) {
        add(starts[i], i + 1 < starts.length ? starts[i + 1] : null, s.dose, {
          for (final p in decodeParts(s.parts, boxes)) p.box.id: p.units,
        });
      }
      if (periods.isEmpty) {
        await (update(intakeDrugs)..where((l) => l.id.equals(line.id))).write(
          IntakeDrugsCompanion(removedAt: Value(line.addedAt)),
        );
      }
      for (final (i, p) in periods.indexed) {
        final dated = line
            .toCompanion(false)
            .copyWith(
              id: i == 0 ? Value(line.id) : const Value.absent(),
              dose: Value(p.dose),
              addedAt: Value(p.from),
              removedAt: Value(p.to),
            );
        final id = await into(intakeDrugs).insertOnConflictUpdate(dated);
        await _writeParts(i == 0 ? line.id : id, p.parts);
      }
    }
    return true;
  }

  Future<Map<int, double>> _suggestedParts(int drugId, String dose) async => {
    for (final p
        in suggestBreakdown(
              dose,
              await boxesOf(drugId),
              form: (await drug(drugId))?.form,
            ) ??
            const <BoxPart>[])
      if (p.units > 0) p.box.id: p.units,
  };

  Future<Map<int, double>> _partsOf(int lineId) async => {
    for (final b in await (select(
      intakeBoxes,
    )..where((b) => b.intakeDrugId.equals(lineId))).get())
      b.boxId: b.units,
  };

  Future<void> _writeParts(int lineId, Map<int, double> parts) async {
    await (delete(
      intakeBoxes,
    )..where((b) => b.intakeDrugId.equals(lineId))).go();
    for (final MapEntry(key: boxId, value: units) in parts.entries) {
      if (units <= 0) continue;
      await into(intakeBoxes).insert(
        IntakeBoxesCompanion.insert(
          intakeDrugId: lineId,
          boxId: boxId,
          units: units,
        ),
      );
    }
  }

  /// Whether an occurrence of [intake] already used [line] before [now]; if
  /// not, the line can be changed or deleted without dating.
  Future<bool> _lineUsed(IntakeDrug line, Intake intake, DateTime now) async {
    final start = line.addedAt ?? intake.createdAt;
    return start == null ||
        !lastOccurrence(intake, now, await homeTime()).isBefore(start);
  }

  /// Ends [line] at [now]; earlier occurrences keep it. Deleted when unused.
  Future<void> _closeLine(IntakeDrug line, Intake intake, DateTime now) async {
    if (await _lineUsed(line, intake, now)) {
      await (update(intakeDrugs)..where((l) => l.id.equals(line.id))).write(
        IntakeDrugsCompanion(removedAt: Value(now)),
      );
    } else {
      await (delete(intakeDrugs)..where((l) => l.id.equals(line.id))).go();
    }
  }

  /// Applies a new dose, rhythm or breakdown from [now]: [line] is closed and
  /// a new line opens, or [line] is changed in place when no occurrence used it.
  /// [parts] null keeps the breakdown of [line].
  Future<void> _replaceLine(
    IntakeDrug line,
    Intake intake,
    DateTime now, {
    required String dose,
    required Rhythm rhythm,
    Map<int, double>? parts,
  }) async {
    if (!await _lineUsed(line, intake, now)) {
      await (update(intakeDrugs)..where((l) => l.id.equals(line.id))).write(
        _withRhythm(IntakeDrugsCompanion(dose: Value(dose)), rhythm),
      );
      if (parts != null) await _writeParts(line.id, parts);
      return;
    }
    await (update(intakeDrugs)..where((l) => l.id.equals(line.id))).write(
      IntakeDrugsCompanion(removedAt: Value(now)),
    );
    await _openLine(
      line.intakeId,
      line.drugId,
      dose: dose,
      rhythm: rhythm,
      addedAt: now,
      parts: parts ?? await _partsOf(line.id),
    );
  }

  /// [_replaceLine], only when something changes.
  Future<void> _changeLine(
    IntakeDrug line,
    Intake intake,
    DateTime now, {
    required String dose,
    required Rhythm rhythm,
    required Map<int, double> parts,
  }) async {
    if (dose == line.dose &&
        rhythm == Rhythm.of(line) &&
        _sameParts(await _partsOf(line.id), parts)) {
      return;
    }
    await _replaceLine(
      line,
      intake,
      now,
      dose: dose,
      rhythm: rhythm,
      parts: parts,
    );
  }

  Future<void> _openLine(
    int intakeId,
    int drugId, {
    required String dose,
    required Rhythm rhythm,
    required DateTime? addedAt,
    required Map<int, double> parts,
  }) async {
    final id = await into(intakeDrugs).insert(
      _withRhythm(
        IntakeDrugsCompanion.insert(
          intakeId: intakeId,
          drugId: drugId,
          dose: dose,
          addedAt: Value(addedAt),
        ),
        rhythm,
      ),
    );
    await _writeParts(id, parts);
  }

  IntakeDrugsCompanion _withRhythm(IntakeDrugsCompanion line, Rhythm r) {
    final c = r.columns;
    return line.copyWith(
      weekdays: c.weekdays,
      everyDays: c.everyDays,
      everyMonths: c.everyMonths,
      dayParity: c.dayParity,
      startOn: c.startOn,
      endOn: c.endOn,
    );
  }

  /// Deletes the tapering plan of [drugId] in [intakeId]. With [after], only
  /// the steps starting after that day: earlier occurrences of a removed line
  /// keep their dose. A drug added again starts without the old plan.
  Future<void> _deleteSteps(int intakeId, int drugId, {DateTime? after}) =>
      (delete(doseSteps)..where(
            (s) =>
                s.intakeId.equals(intakeId) &
                s.drugId.equals(drugId) &
                (after == null
                    ? const Constant(true)
                    : s.startOn.isBiggerThanValue(
                        const CalendarDay().toSql(after),
                      )),
          ))
          .go();
}

DateTime? _later(DateTime? a, DateTime? b) {
  if (a == null || b == null) return a ?? b;
  return a.isAfter(b) ? a : b;
}

bool _sameParts(Map<int, double> a, Map<int, double> b) {
  final x = {
    for (final e in a.entries)
      if (e.value > 0) e.key: e.value,
  };
  final y = {
    for (final e in b.entries)
      if (e.value > 0) e.key: e.value,
  };
  return x.length == y.length && x.entries.every((e) => y[e.key] == e.value);
}
