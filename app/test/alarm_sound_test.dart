import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neovie/data/database.dart';
import 'package:neovie/data/providers.dart';
import 'package:neovie/domain/reminders.dart';
import 'package:neovie/l10n/app_localizations.dart';
import 'package:neovie/reminders/providers.dart';
import 'package:neovie/reminders/service.dart';
import 'package:neovie/ui/alarm_sound_tile.dart';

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

  test('default: phone alarm sound on the existing channel', () async {
    final sound = await db.watchAlarmSound().first;
    expect(sound.uri, isNull);
    expect(sound.soundUri, AlarmSound.defaultUri);
    expect(sound.channelId, 'alarms_v1');
  });

  test('each new sound gets a new channel; same sound keeps it', () async {
    await db.setAlarmSound('content://media/internal/audio/media/12', 'Gong');
    var sound = await db.watchAlarmSound().first;
    expect(sound.uri, 'content://media/internal/audio/media/12');
    expect(sound.title, 'Gong');
    expect(sound.channelId, 'alarms_v2');

    await db.setAlarmSound('content://media/internal/audio/media/12', 'Gong');
    expect((await db.watchAlarmSound().first).channelId, 'alarms_v2');

    await db.setAlarmSound(null, null);
    sound = await db.watchAlarmSound().first;
    expect(sound.uri, isNull);
    expect(sound.title, isNull);
    expect(sound.soundUri, AlarmSound.defaultUri);
    expect(sound.channelId, 'alarms_v3');
  });

  testWidgets('tile: picks a sound, tests and stops it', (tester) async {
    final reminders = NoopReminders()
      ..nextPick = const PickedSound('content://media/x/7', 'Carillon');
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          remindersProvider.overrideWithValue(reminders),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: AlarmSoundTile()),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining("Son d’alarme par défaut"), findsOneWidget);

    await tester.tap(find.text("Sonnerie de l’alarme"));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Carillon'), findsOneWidget);

    await tester.tap(find.text('Tester'));
    await tester.pump();
    expect(reminders.played, ['content://media/x/7']);
    expect(find.text('Arrêter'), findsOneWidget);
    await tester.pump(const Duration(seconds: 9));
    expect(find.text('Tester'), findsOneWidget);
  });
}
