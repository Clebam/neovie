import 'package:flutter_test/flutter_test.dart';
import 'package:neovie/data/database.dart';
import 'package:neovie/domain/intake_time.dart';

/// A past day keeps the time its intake had that day.
void main() {
  final created = DateTime(2026, 12, 1, 7);

  Intake intake(int minutes, {String? former, DateTime? createdAt}) => Intake(
    id: 1,
    label: 'Matin',
    minutes: minutes,
    formerTimes: former,
    active: true,
    createdAt: createdAt ?? created,
  );

  /// Times recorded when [old] moves to [minutes] from [from].
  String? after(Intake old, int minutes, DateTime from) =>
      encodeFormerTimes(formerTimesAfter(old, minutes, from));

  test('former times are read back, unreadable parts are ignored', () {
    const text = '480@2026-12-10 540@2026-12-15';
    expect(encodeFormerTimes(decodeFormerTimes(text)), text);
    expect(decodeFormerTimes(null), isEmpty);
    expect(encodeFormerTimes(const []), isNull);
    expect(
      encodeFormerTimes(decodeFormerTimes('x@2026-12-10 480 540@2026-12-15')),
      '540@2026-12-15',
    );
  });

  test('each day has the time in force that day', () {
    final i = intake(600, former: '480@2026-12-10 540@2026-12-15');
    expect(minutesOn(i, DateTime(2026, 12, 9, 23)), 480);
    expect(minutesOn(i, DateTime(2026, 12, 10)), 540);
    expect(minutesOn(i, DateTime(2026, 12, 14, 23, 59)), 540);
    expect(minutesOn(i, DateTime(2026, 12, 15)), 600);
    expect(
      scheduledTime(i, DateTime(2026, 12, 14, 20)),
      DateTime(2026, 12, 14, 9),
    );
  });

  test('a time changed at 07:00 before the first intake starts today', () {
    final now = DateTime(2026, 12, 14, 7);
    expect(changesFrom(intake(480), 1320, now), DateTime(2026, 12, 14));
  });

  test('a change adds the time in force the day before', () {
    expect(after(intake(480), 540, DateTime(2026, 12, 14)), '480@2026-12-14');
    expect(
      after(intake(540, former: '480@2026-12-10'), 600, DateTime(2026, 12, 14)),
      '480@2026-12-10 540@2026-12-14',
    );
  });

  test('two changes the same day keep one former time', () {
    final day = DateTime(2026, 12, 14);
    final i = intake(540, former: '480@2026-12-14');
    expect(after(i, 600, day), '480@2026-12-14');
    expect(after(i, 480, day), isNull, reason: 'back to the old time');
  });

  test('a change on the creation day leaves nothing', () {
    final i = intake(480, createdAt: DateTime(2026, 12, 14, 7));
    expect(after(i, 540, DateTime(2026, 12, 14)), isNull);
    expect(after(i, 540, DateTime(2026, 12, 15)), '480@2026-12-15');
  });

  test('the last occurrence before a change is at the old time', () {
    final i = intake(540, former: '1200@2026-12-14');
    expect(
      lastOccurrence(i, DateTime(2026, 12, 14, 8)),
      DateTime(2026, 12, 13, 20),
    );
    expect(
      lastOccurrence(i, DateTime(2026, 12, 14, 10)),
      DateTime(2026, 12, 14, 9),
    );
  });
}
