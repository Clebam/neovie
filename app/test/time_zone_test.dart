import 'package:flutter_test/flutter_test.dart';
import 'package:neovie/reminders/service.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

void main() {
  setUpAll(tzdata.initializeTimeZones);

  setUp(() => tz.setLocalLocation(tz.getLocation('Europe/Paris')));

  test('a new phone time zone replaces the one read at startup', () {
    expect(applyLocalZone('America/New_York'), isTrue);
    expect(tz.local.name, 'America/New_York');
    expect(applyLocalZone('America/New_York'), isFalse);
  });

  test('an unknown time zone keeps the current one', () {
    expect(applyLocalZone('Not/A_Zone'), isFalse);
    expect(tz.local.name, 'Europe/Paris');
  });
}
