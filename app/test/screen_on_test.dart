import 'package:drift/drift.dart' hide Column, isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neovie/app.dart';
import 'package:neovie/data/database.dart';
import 'package:neovie/data/providers.dart';
import 'package:neovie/data/suggestions.dart';

/// « Aujourd'hui » keeps the screen on, but not without a touch for 10 minutes.
void main() {
  setUpAll(() => initializeDateFormatting('fr'));

  const channel =
      'dev.flutter.pigeon.wakelock_plus_platform_interface.WakelockPlusApi.toggle';
  // Bytes of a true value inside the message of the plugin.
  const trueByte = 1;
  late AppDatabase db;
  late DateTime now;
  late List<bool> screenOn;

  setUp(() {
    now = DateTime(2026, 12, 22, 10);
    screenOn = [];
    db = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
  });
  tearDown(() => db.close());

  Future<void> open(WidgetTester tester) async {
    tester.binding.defaultBinaryMessenger.setMockMessageHandler(channel, (
      message,
    ) async {
      screenOn.add(message!.getUint8(message.lengthInBytes - 1) == trueByte);
      return const StandardMessageCodec().encodeMessage(<Object?>[null]);
    });
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMessageHandler(
        channel,
        null,
      ),
    );
    final drug = await db.addDrug(DrugsCompanion.insert(name: 'Exemplium'));
    await db.saveIntake(IntakesCompanion.insert(label: 'Soir', minutes: 1200), [
      (drugId: drug, dose: '1 comprimé', parts: null),
    ], now: DateTime(2026, 12, 22, 9));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          drugCatalogProvider.overrideWithValue(DrugCatalog.empty),
          clockProvider.overrideWithValue(() => now),
        ],
        child: const NeovieApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// One minute at a time, like the clock of the screen.
  Future<void> wait(WidgetTester tester, int minutes) async {
    for (var i = 0; i < minutes; i++) {
      now = now.add(const Duration(minutes: 1));
      await tester.pump(const Duration(minutes: 1));
    }
  }

  final title = find.byKey(const Key('openHistory'));

  testWidgets('goes off after 10 minutes, back on at the next touch', (
    tester,
  ) async {
    await open(tester);
    expect(screenOn, [true]);
    await wait(tester, 9);
    expect(screenOn, [true]);
    await wait(tester, 1);
    expect(screenOn, [true, false]);

    final touch = await tester.startGesture(tester.getCenter(title));
    await touch.cancel();
    await tester.pump();
    expect(screenOn, [true, false, true]);
  });

  testWidgets('each touch starts the 10 minutes again', (tester) async {
    await open(tester);
    await wait(tester, 9);
    final touch = await tester.startGesture(tester.getCenter(title));
    await touch.cancel();
    await wait(tester, 9);
    expect(screenOn, [true]);
    await wait(tester, 1);
    expect(screenOn, [true, false]);
  });

  testWidgets('goes off when another screen opens', (tester) async {
    await open(tester);
    await tester.tap(title);
    await tester.pumpAndSettle();
    expect(screenOn, [true, false]);
  });
}
