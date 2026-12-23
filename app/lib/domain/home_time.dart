import 'dart:convert';

import 'package:timezone/timezone.dart' as tz;

import 'rhythm.dart';

/// The intake times are read in [zone], named after [city], since [from].
typedef ZoneSwitch = ({DateTime from, String zone, String city});

/// City of a time zone identifier ("America/New_York" → "New York").
String zoneCity(String zone) => zone.split('/').last.replaceAll('_', ' ');

/// Time zones the intake times follow, whatever the phone's: changed only by the
/// user, an occurrence already due keeps its instant. Days are calendar days of
/// that zone, carried as a phone midnight.
class HomeTime {
  const HomeTime([this.switches = const []]);

  /// The intake times follow the phone.
  static const phone = HomeTime();

  factory HomeTime.of(String zone, [String? city]) => HomeTime([
    (from: DateTime.utc(1970), zone: zone, city: city ?? zoneCity(zone)),
  ]);

  /// Oldest first; the first zone also applies to everything before it.
  final List<ZoneSwitch> switches;

  /// Zone in use now, null when the times follow the phone.
  String? get zone => switches.lastOrNull?.zone;

  /// Same current zone, without the earlier ones.
  HomeTime get current =>
      switches.length < 2 ? this : HomeTime([switches.last]);

  HomeTime switchedTo(String zone, String city, DateTime at) =>
      HomeTime([...switches, (from: at, zone: zone, city: city)]);

  /// Instant of [minutes] since midnight on the home [day].
  DateTime at(DateTime day, int minutes) {
    if (switches.isEmpty) return _onPhone(day, minutes);
    var at = _inZone(switches.first.zone, day, minutes);
    for (final s in switches.skip(1)) {
      if (at.isAfter(s.from)) at = _inZone(s.zone, day, minutes);
    }
    return at;
  }

  /// Home day at [instant].
  DateTime dayOf(DateTime instant) => dateOf(wallTime(instant));

  /// Date and time read on a clock of the home zone at [instant].
  DateTime wallTime(DateTime instant) {
    final zone = zoneAt(instant);
    final location = zone == null ? null : _location(zone);
    if (location == null || _sameOffset(location, instant)) return instant;
    final t = tz.TZDateTime.from(instant, location);
    return DateTime(t.year, t.month, t.day, t.hour, t.minute, t.second);
  }

  /// Zone the times were read in at [instant].
  String? zoneAt(DateTime instant) => _switchAt(instant)?.zone;

  /// City naming [zoneAt].
  String? cityAt(DateTime instant) => _switchAt(instant)?.city;

  ZoneSwitch? _switchAt(DateTime instant) =>
      switches.where((s) => instant.isAfter(s.from)).lastOrNull ??
      switches.firstOrNull;

  /// Whether a clock of the home zone shows another time than the phone.
  bool differsAt(DateTime instant) {
    final location = switch (zoneAt(instant)) {
      final zone? => _location(zone),
      null => null,
    };
    return location != null && !_sameOffset(location, instant);
  }

  String encode() => jsonEncode([
    for (final s in switches)
      {'from': s.from.millisecondsSinceEpoch, 'zone': s.zone, 'city': s.city},
  ]);

  /// The phone's time when [text] is missing or unreadable.
  static HomeTime decode(String? text) {
    if (text == null) return phone;
    try {
      return HomeTime([
        if (jsonDecode(text) case final List<Object?> list)
          for (final s in list)
            if (s case {
              'from': final int from,
              'zone': final String zone,
              'city': final String city,
            })
              (
                from: DateTime.fromMillisecondsSinceEpoch(from),
                zone: zone,
                city: city,
              ),
      ]);
    } on FormatException {
      return phone;
    }
  }

  static tz.Location? _location(String zone) =>
      tz.timeZoneDatabase.locations[zone];

  static bool _sameOffset(tz.Location location, DateTime instant) =>
      location.timeZone(instant.millisecondsSinceEpoch).offset ==
      instant.toLocal().timeZoneOffset;

  static DateTime _onPhone(DateTime day, int minutes) =>
      DateTime(day.year, day.month, day.day, minutes ~/ 60, minutes % 60);

  static DateTime _inZone(String zone, DateTime day, int minutes) {
    final local = _onPhone(day, minutes);
    final location = _location(zone);
    if (location == null || _sameOffset(location, local)) return local;
    final t = tz.TZDateTime(
      location,
      day.year,
      day.month,
      day.day,
      minutes ~/ 60,
      minutes % 60,
    );
    return DateTime.fromMillisecondsSinceEpoch(t.millisecondsSinceEpoch);
  }
}
