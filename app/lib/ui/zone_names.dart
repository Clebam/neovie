import '../domain/home_time.dart';
import '../l10n/app_localizations.dart';
import 'format.dart';

const _islands = {
  'Açores',
  'Bermudes',
  'Canaries',
  'Chagos',
  'Comores',
  'Féroé',
  'Galápagos',
  'Kerguelen',
  'Maldives',
  'Marquises',
};
const _feminine = {'Barbade', 'Dominique', 'Grenade'};
const _regions = {'Guadeloupe', 'Jamaïque', 'Martinique'};

/// Names starting with an aspirated h: « de Hanoï », not « d’Hanoï ».
final _aspirated = RegExp('^(Hano|Harare|Hobart|Hong|Hovd|Hô)');

/// [city] inside a sentence and the select value of its ARB "form" placeholder.
({String form, String name}) cityForm(String city) {
  if (city.startsWith('Le ')) {
    return (form: 'masculine', name: city.substring(3));
  }
  if (city.startsWith('Les ')) {
    return (form: 'islands', name: city.substring(4));
  }
  if (city.startsWith('Îles ')) {
    return (form: 'islands', name: 'îles ${city.substring(5)}');
  }
  if (city.startsWith('Île ')) {
    return (form: 'island', name: 'île ${city.substring(4)}');
  }
  final form = switch (city) {
    'Cap-Vert' => 'masculine',
    _ when _islands.contains(city) => 'islands',
    _ when _feminine.contains(city) => 'feminine',
    _ when _regions.contains(city) => 'region',
    _ when _aspirated.hasMatch(city) => 'other',
    _ => elision(city) == 'yes' ? 'vowel' : 'other',
  };
  return (form: form, name: city);
}

/// « de Paris », « d’Athènes », « du Caire ».
String ofCity(AppLocalizations l10n, String city) {
  final (:form, :name) = cityForm(city);
  return l10n.ofCity(form, name);
}

/// « à Paris », « au Caire », « aux Açores ».
String atCity(AppLocalizations l10n, String city) {
  final (:form, :name) = cityForm(city);
  return l10n.atCity(form, name);
}

/// Time at [at], with the home time when it differs: "02:00 (08:00 à Paris)".
String zonedTime(AppLocalizations l10n, DateTime at, HomeTime home) {
  final city = home.cityAt(at);
  if (city == null || !home.differsAt(at)) return timeOf(at);
  return l10n.timeWithHome(
    timeOf(at),
    timeOf(home.wallTime(at)),
    atCity(l10n, city),
  );
}
