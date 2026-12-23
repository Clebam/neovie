import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_test/flutter_test.dart';
import 'package:neovie/data/database.dart';
import 'package:neovie/domain/reminders.dart';
import 'package:neovie/domain/rhythm.dart';
import 'package:neovie/l10n/app_localizations.dart';
import 'package:neovie/reminders/background.dart';
import 'package:neovie/reminders/service.dart';
import 'package:neovie/ui/reminders_root.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
  });
  tearDown(() => db.close());

  Future<int> prednisone() async {
    final id = await db.addDrug(
      DrugsCompanion.insert(name: 'Prednisone', form: const Value('comprimé')),
      strength: '5 mg',
    );
    final one = (await db.boxesOf(id)).single;
    await db.saveDrug(DrugsCompanion(id: Value(id)), [
      DrugBoxesCompanion(id: Value(one.id)),
      DrugBoxesCompanion.insert(drugId: id, strength: const Value('1 mg')),
    ]);
    return id;
  }

  test(
    'a tapering plan is saved with its breakdown and used when marking',
    () async {
      final drug = await prednisone();
      final id = await db.saveIntake(
        IntakesCompanion.insert(label: 'Matin', minutes: 480),
        [(drugId: drug, dose: '25 mg', parts: null)],
        now: DateTime(2026, 12, 1),
        steps: {
          drug: [
            (startOn: DateTime(2026, 12, 10), dose: '17 mg'),
            (startOn: DateTime(2026, 12, 17), dose: null),
          ],
        },
      );
      final p = (await db.intake(id))!;
      final step = p.on(DateTime(2026, 12, 12)).lines.single;
      expect(step.line.dose, '17 mg');
      expect(
        {for (final part in step.parts) part.box.strength: part.units},
        {'5 mg': 3, '1 mg': 2},
      );

      await db.markIntake(id, DateTime(2026, 12, 9, 8), IntakeStatus.taken);
      await db.markIntake(id, DateTime(2026, 12, 12, 8), IntakeStatus.taken);
      await db.markIntake(id, DateTime(2026, 12, 18, 8), IntakeStatus.taken);
      final history = await db.select(db.history).get();
      expect(
        [for (final h in history) (h.dose, h.detail)],
        [('25 mg', '5 × 5 mg'), ('17 mg', '3 × 5 mg + 2 × 1 mg')],
      );
    },
  );

  test('saving without a plan keeps it for the drugs still there', () async {
    final drug = await prednisone();
    final other = await db.addDrug(DrugsCompanion.insert(name: 'Autre'));
    final id = await db.saveIntake(
      IntakesCompanion.insert(label: 'Matin', minutes: 480),
      [
        (drugId: drug, dose: '25 mg', parts: null),
        (drugId: other, dose: '1', parts: null),
      ],
      now: DateTime(2026, 12, 1),
      steps: {
        drug: [(startOn: DateTime(2026, 12, 10), dose: '10 mg')],
        other: [(startOn: DateTime(2026, 12, 10), dose: null)],
      },
    );
    await db.saveIntake(
      IntakesCompanion(id: Value(id), label: const Value('Matin')),
      [(drugId: drug, dose: '25 mg', parts: null)],
      now: DateTime(2026, 12, 5, 9),
    );
    // The removed drug's step had not started yet: it goes.
    final steps = await db.select(db.doseSteps).get();
    expect(steps.map((s) => (s.drugId, s.dose)), [(drug, '10 mg')]);
  });

  test('schedule fields round-trip', () async {
    final drug = await prednisone();
    await db.saveIntake(
      IntakesCompanion.insert(label: 'Vitamine D', minutes: 600),
      [(drugId: drug, dose: '1', parts: null)],
      rhythms: {
        drug: Rhythm(
          everyMonths: 1,
          startOn: DateTime(2026, 12, 15),
          endOn: DateTime(2027, 6, 15),
        ),
      },
    );
    final i = (await db.activeIntakes()).single.lines.single.line;
    expect(
      (i.everyMonths, i.everyDays, i.startOn, i.endOn),
      (1, null, DateTime(2026, 12, 15), DateTime(2027, 6, 15)),
    );
  });

  test(
    'as-needed doses are logged, deleted, and keep the drug archived',
    () async {
      final drug = await db.addDrug(
        DrugsCompanion.insert(
          name: 'Doliprane',
          asNeeded: const Value(true),
          instruction: const Value('3 g par jour au maximum'),
        ),
        strength: '1 g',
      );
      final box = (await db.boxesOf(drug)).single;
      final first = await db.logAsNeededDose(
        drugId: drug,
        boxId: box.id,
        units: 1,
        dose: '1 g',
        takenAt: DateTime(2026, 12, 9, 14),
      );
      await db.logAsNeededDose(
        drugId: drug,
        boxId: box.id,
        units: 1,
        dose: '1 g',
        takenAt: DateTime(2026, 12, 9, 20),
      );
      final doses = await db.watchAsNeededDoses().first;
      expect(doses.map((d) => d.takenAt.hour), [20, 14]);
      await db.deleteAsNeededDose(first);
      expect(await db.watchAsNeededDoses().first, hasLength(1));
      expect(await db.removeDrug(drug), DrugRemoval.archived);
      final d = (await db.drug(drug))!;
      expect((d.asNeeded, d.instruction), (true, '3 g par jour au maximum'));
    },
  );

  test('the background task plans the dated reminders again', () async {
    final drug = await prednisone();
    final now = DateTime.now();
    await db.saveIntake(
      IntakesCompanion.insert(label: 'Matin', minutes: 480),
      [(drugId: drug, dose: '5 mg', parts: null)],
      rhythms: {
        drug: Rhythm(
          everyDays: 2,
          startOn: DateTime(now.year, now.month, now.day + 1),
        ),
      },
      now: now,
    );
    final reminders = NoopReminders();
    await replanIntakeReminders(
      db,
      reminders,
      reminderTexts(lookupAppLocalizations(const Locale('fr'))),
      now,
    );
    final plan = reminders.syncs.single;
    expect(plan.where((r) => r.rank == 0), hasLength(datedOccurrences));
    expect(plan.where((r) => r.last).map((r) => r.at).toSet(), hasLength(1));
  });
}
