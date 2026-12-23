part of 'database.dart';

const _pillFormatKey = 'pill_format';
const _pillDaysAcrossKey = 'pill_days_across';
const _pillReminderKey = 'pill_reminder';
const _pillReminderMinutesKey = 'pill_reminder_minutes';
const _pillPreparedKey = 'pill_prepared';
const _pillContentsKey = 'pill_contents';

/// Pill box: format, reminder and prepared weeks.
extension PillBoxStore on AppDatabase {
  static const _pillKeys = [
    _pillFormatKey,
    _pillDaysAcrossKey,
    _pillReminderKey,
    _pillReminderMinutesKey,
    _pillPreparedKey,
    _pillContentsKey,
  ];

  Stream<PillBoxSettings> watchPillBox() =>
      _watchSettings(_pillKeys).map(_pillBoxOf);

  Future<PillBoxSettings> pillBox() async =>
      _pillBoxOf(await _settingsOf(_pillKeys));

  PillBoxSettings _pillBoxOf(Map<String, String> m) {
    final prepared = <DateTime, DateTime>{};
    for (final entry in (m[_pillPreparedKey] ?? '').split(',')) {
      final [week, at] = [...entry.split('@'), '', ''].sublist(0, 2);
      final w = DateTime.tryParse(week);
      final a = DateTime.tryParse(at);
      if (w != null && a != null) prepared[w] = a;
    }
    return (
      format: switch (m[_pillFormatKey]) {
        '2' => PillFormat.twoSlots,
        '4' => PillFormat.fourSlots,
        _ => null,
      },
      daysAcross: m[_pillDaysAcrossKey] != '0',
      reminder: m[_pillReminderKey] == '1',
      reminderMinutes:
          int.tryParse(m[_pillReminderMinutesKey] ?? '') ??
          defaultPillReminderMinutes,
      prepared: prepared,
      contents: decodePillContents(m[_pillContentsKey]),
    );
  }

  Future<void> setPillFormat(PillFormat format, {required bool daysAcross}) =>
      _putSettings({
        _pillFormatKey: format == PillFormat.twoSlots ? '2' : '4',
        _pillDaysAcrossKey: daysAcross ? '1' : '0',
      });

  Future<void> setPillReminder({required bool on, int? minutes}) =>
      _putSettings({
        _pillReminderKey: on ? '1' : '0',
        if (minutes != null) _pillReminderMinutesKey: '$minutes',
      });

  /// Marks the week starting on [monday] as prepared on [at] with
  /// [contents]; the last 12 weeks are kept.
  Future<void> markPillWeekPrepared(
    DateTime monday,
    DateTime at,
    PillContents contents,
  ) => transaction(() async {
    final current = await pillBox();
    final prepared = {...current.prepared, dateOf(monday): at};
    final weeks = prepared.keys.toList()..sort();
    final kept = weeks.skip(weeks.length > 12 ? weeks.length - 12 : 0);
    String day(DateTime d) => d.toIso8601String().substring(0, 10);
    await _putSetting(
      _pillPreparedKey,
      [for (final w in kept) '${day(w)}@${prepared[w]!.toIso8601String()}']
          .join(','),
    );
    await setPillContents(monday, contents, at);
  });

  /// Records what the week starting on [monday] holds; the weeks over at
  /// [now] are forgotten.
  Future<void> setPillContents(
    DateTime monday,
    PillContents contents,
    DateTime now,
  ) => transaction(() async {
    final weeks = {...(await pillBox()).contents, dateOf(monday): contents}
      ..removeWhere((week, _) => week.isBefore(mondayOf(now)));
    await _putSetting(_pillContentsKey, encodePillContents(weeks));
  });
}
