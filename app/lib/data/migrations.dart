part of 'database.dart';

/// Upgrades from older schema versions; written once, never changed.
extension Migrations on AppDatabase {
  Future<void> _upgrade(Migrator m, int from) async {
    if (from < 2) await m.createTable(measurements);
    if (from < 3) await m.createTable(customParameters);
    if (from < 4) await m.createTable(appointments);
    if (from == 4) {
      await m.addColumn(appointments, appointments.beforeIntake);
    }
    if (from < 6) {
      await customStatement('ALTER TABLE drugs ADD COLUMN box_size INTEGER');
      await customStatement(
        'ALTER TABLE drugs ADD COLUMN box_opened_on INTEGER',
      );
    }
    if (from < 7) await _toBoxes(m);
    if (from == 7) await m.addColumn(drugBoxes, drugBoxes.reserve);
    if (from < 9) await _toSchedules(m, from);
    if (from >= 7 && from < 10) {
      await m.addColumn(drugBoxes, drugBoxes.splittable);
    }
    if (from < 11) await m.addColumn(intakeDrugs, intakeDrugs.addedAt);
    if (from >= 7 && from < 12) await m.addColumn(drugs, drugs.cleared);
    // Stopped and deleted drugs were both archived: the « Arrêtés » list starts empty.
    if (from < 12) {
      await customStatement('UPDATE drugs SET cleared = 1 WHERE active = 0');
    }
    if (from < 13) await _toLineRhythms(m);
    if (from < 14) await m.addColumn(intakeDrugs, intakeDrugs.dayParity);
    // v15: dated lines; one drug may have several lines in an intake.
    if (from < 15) {
      await m.alterTable(
        TableMigration(intakeDrugs, newColumns: [intakeDrugs.removedAt]),
      );
    }
    // v16: pharmacy orders and barcodes linked to a product.
    if (from < 16) {
      await m.createTable(pharmacyOrders);
      await m.createTable(scannedCodes);
      // Existing users with stock: « Dernier passage » is asked once.
      final stock = await customSelect(
        'SELECT 1 FROM drug_boxes WHERE opened_on IS NOT NULL LIMIT 1',
      ).get();
      if (stock.isNotEmpty) {
        await into(settings).insertOnConflictUpdate(
          SettingsCompanion.insert(
            key: _pharmacyVisitKey,
            value: const PharmacyVisitSettings().encode(),
          ),
        );
      }
    }
    // v17: former times of an intake; before v13 `intakes` was just rebuilt.
    if (from >= 13 && from < 17) {
      await m.addColumn(intakes, intakes.formerTimes);
    }
    if (from < 17) await m.createIndex(historyScheduledAt);
    if (from < 18) await _toCalendarDays();
    // Inside the transaction: a broken migration is rolled back.
    final broken = await customSelect('PRAGMA foreign_key_check').get();
    if (broken.isNotEmpty) {
      throw StateError('Migration broke foreign keys: ${broken.length}');
    }
  }

  /// v18: days stored as local midnights become [CalendarDay]s. 11 hours are
  /// added: right for a phone since moved up to 11 h west or 12 h east.
  Future<void> _toCalendarDays() async {
    for (final (table, column) in [
      ('drug_boxes', 'opened_on'),
      ('intake_drugs', 'start_on'),
      ('intake_drugs', 'end_on'),
      ('dose_steps', 'start_on'),
      ('pharmacy_orders', 'ordered_on'),
    ]) {
      await customStatement(
        'UPDATE $table SET $column = CAST(strftime(\'%s\', '
        "date($column + 39600, 'unixepoch', 'localtime')) AS INTEGER) "
        'WHERE $column IS NOT NULL',
      );
    }
  }

  /// v9: rhythms, start and end dates, tapering plans, as-needed drugs.
  /// Before v7, [_toBoxes] already rebuilt `drugs` with its current columns.
  Future<void> _toSchedules(Migrator m, int from) async {
    if (from >= 7) {
      await m.addColumn(drugs, drugs.asNeeded);
      await m.addColumn(drugs, drugs.instruction);
    }
    for (final column in ['every_days', 'every_months', 'start_on', 'end_on']) {
      await customStatement('ALTER TABLE intakes ADD COLUMN $column INTEGER');
    }
    await m.createTable(doseSteps);
    await m.createTable(asNeededDoses);
  }

  /// v13: the rhythm moves from the intake to each of its drug lines. A
  /// non-daily intake joins the daily one at the same time (same label first)
  /// when they share no drug; its lines keep its rhythm.
  Future<void> _toLineRhythms(Migrator m) async {
    for (final c in <GeneratedColumn>[
      intakeDrugs.weekdays,
      intakeDrugs.everyDays,
      intakeDrugs.everyMonths,
      intakeDrugs.startOn,
      intakeDrugs.endOn,
    ]) {
      await m.addColumn(intakeDrugs, c);
    }
    await customStatement(
      'UPDATE intake_drugs SET '
      '${[
        for (final c in ['weekdays', 'every_days', 'every_months', 'start_on', 'end_on']) '$c = (SELECT $c FROM intakes i WHERE i.id = intake_id)',
      ].join(', ')}',
    );
    final rows = await customSelect(
      'SELECT id, label, minutes, weekdays, start_on, end_on, created_at '
      'FROM intakes WHERE active = 1 ORDER BY id',
    ).get();
    bool daily(QueryRow r) =>
        r.read<int>('weekdays') == 127 &&
        r.readNullable<int>('start_on') == null &&
        r.readNullable<int>('end_on') == null;
    Future<Set<int>> drugsOf(int intake) async => {
      for (final r in await customSelect(
        'SELECT drug_id FROM intake_drugs WHERE intake_id = ?',
        variables: [Variable.withInt(intake)],
      ).get())
        r.read<int>('drug_id'),
    };
    for (final source in rows.where((r) => !daily(r))) {
      final sameTime = [
        for (final r in rows)
          if (daily(r) && r.read<int>('minutes') == source.read<int>('minutes'))
            r,
      ];
      final target =
          sameTime
              .where(
                (r) => r.read<String>('label') == source.read<String>('label'),
              )
              .firstOrNull ??
          sameTime.firstOrNull;
      if (target == null) continue;
      final from = source.read<int>('id');
      final to = target.read<int>('id');
      if ((await drugsOf(from)).intersection(await drugsOf(to)).isNotEmpty) {
        continue;
      }
      // Lines keep their own start: occurrences before it are not due.
      final created = source.readNullable<int>('created_at');
      final targetCreated = target.readNullable<int>('created_at');
      if (created != null &&
          (targetCreated == null || created > targetCreated)) {
        await customStatement(
          'UPDATE intake_drugs SET added_at = COALESCE(added_at, ?) '
          'WHERE intake_id = ?',
          [created, from],
        );
      } else if (created != null) {
        // Older source: the target starts earlier, its own lines keep their date.
        await customStatement(
          'UPDATE intake_drugs SET added_at = COALESCE(added_at, ?) '
          'WHERE intake_id = ?',
          [targetCreated, to],
        );
        await customStatement(
          'UPDATE intakes SET created_at = ? WHERE id = ?',
          [created, to],
        );
      }
      for (final table in ['intake_drugs', 'dose_steps', 'history']) {
        await customStatement(
          'UPDATE $table SET intake_id = ? WHERE intake_id = ?',
          [to, from],
        );
      }
      await customStatement('UPDATE intakes SET active = 0 WHERE id = ?', [
        from,
      ]);
    }
    await m.alterTable(
      TableMigration(intakes, newColumns: [intakes.formerTimes]),
    );
  }

  /// v7: each drug's strength and box become its single box; doses become breakdowns.
  Future<void> _toBoxes(Migrator m) async {
    await m.createTable(drugBoxes);
    await m.createTable(intakeBoxes);
    await m.addColumn(history, history.detail);
    await customStatement(
      'INSERT INTO drug_boxes (drug_id, strength, size, opened_on) '
      'SELECT id, strength, box_size, box_opened_on FROM drugs',
    );
    final lines = await customSelect(
      'SELECT l.id AS line, l.dose AS dose, b.id AS box, b.strength AS strength '
      'FROM intake_drugs l JOIN drug_boxes b ON b.drug_id = l.drug_id',
    ).get();
    for (final r in lines) {
      final units = unitsPerIntake(
        r.read<String>('dose'),
        r.readNullable<String>('strength'),
      );
      if (units == null) continue;
      await into(intakeBoxes).insert(
        IntakeBoxesCompanion.insert(
          intakeDrugId: r.read<int>('line'),
          boxId: r.read<int>('box'),
          units: units,
        ),
      );
    }
    await m.alterTable(
      TableMigration(
        drugs,
        newColumns: [drugs.asNeeded, drugs.instruction, drugs.cleared],
      ),
    );
  }
}
