import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neovie/data/database.dart';

/// « La finir d'abord »: the old format goes by itself once its
/// switch day has come, unless boxes were added to it since.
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

  Future<(int, DrugBox, DrugBox)> seed() async {
    final id = await db.saveDrug(DrugsCompanion.insert(name: 'CellCept'), [
      DrugBoxesCompanion.insert(drugId: 0, strength: const Value('1000 mg')),
      DrugBoxesCompanion.insert(drugId: 0, strength: const Value('500 mg')),
    ]);
    final [big, small] = await db.boxesOf(id);
    return (id, big, small);
  }

  test('removed on its switch day, not before', () async {
    final (id, big, small) = await seed();
    await db.switchFormat(
      big.id,
      const {},
      at: DateTime(2027, 1, 5),
      deleteFormat: false,
    );
    expect(await db.dropFinishedFormats(DateTime(2027, 1, 4, 23)), isFalse);
    expect((await db.boxesOf(id)).length, 2);
    expect(await db.dropFinishedFormats(DateTime(2027, 1, 5, 8)), isTrue);
    expect([for (final b in await db.boxesOf(id)) b.id], [small.id]);
    // Done once.
    expect(await db.dropFinishedFormats(DateTime(2027, 1, 6)), isFalse);
  });

  test('kept when boxes were added to its reserve since', () async {
    final (id, big, _) = await seed();
    await db.switchFormat(
      big.id,
      const {},
      at: DateTime(2027, 1, 5),
      deleteFormat: false,
    );
    await db.addBoxes(big.id, count: 1, size: 30);
    expect(await db.dropFinishedFormats(DateTime(2027, 1, 5)), isFalse);
    expect((await db.boxesOf(id)).length, 2);
  });
}
