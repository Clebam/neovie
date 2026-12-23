import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import '../data/providers.dart';
import '../l10n/app_localizations.dart';
import '../reminders/providers.dart';
import 'large_text.dart';

/// « Sonnerie de l'alarme »: Android's picker on alarm sounds, and a test at the alarm volume.
class AlarmSoundTile extends ConsumerStatefulWidget {
  const AlarmSoundTile({super.key});

  @override
  ConsumerState<AlarmSoundTile> createState() => _AlarmSoundTileState();
}

class _AlarmSoundTileState extends ConsumerState<AlarmSoundTile> {
  static const _testLength = Duration(seconds: 8);
  Timer? _stop;

  bool get _playing => _stop != null;

  Future<void> _pick() async {
    await _stopTest();
    final current = ref.read(alarmSoundProvider).value;
    final picked = await ref
        .read(remindersProvider)
        .pickAlarmSound(current?.uri);
    if (picked == null) return;
    await ref.read(databaseProvider).setAlarmSound(picked.uri, picked.title);
  }

  Future<void> _test() async {
    if (_playing) return _stopTest();
    final uri = ref.read(alarmSoundProvider).value?.uri;
    await ref.read(remindersProvider).playAlarmSound(uri);
    if (!mounted) return;
    setState(() => _stop = Timer(_testLength, _stopTest));
  }

  Future<void> _stopTest() async {
    _stop?.cancel();
    if (mounted && _playing) setState(() => _stop = null);
    await ref.read(remindersProvider).stopAlarmSound();
  }

  @override
  void dispose() {
    if (_stop != null) {
      _stop!.cancel();
      unawaited(ref.read(remindersProvider).stopAlarmSound());
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final sound = ref.watch(alarmSoundProvider).value;
    final name = sound?.uri == null
        ? l10n.alarmSoundDefault
        : (sound?.title ?? l10n.alarmSoundPicked);
    return EndTile(
      leading: const Icon(Symbols.music_note_rounded),
      title: Text(l10n.alarmSound),
      subtitle: Text('$name\n${l10n.alarmSoundDetail}'),
      onTap: _pick,
      end: TextButton(
        onPressed: _test,
        child: Text(_playing ? l10n.alarmSoundStop : l10n.alarmSoundTest),
      ),
    );
  }
}
