import 'package:flutter_test/flutter_test.dart';
import 'package:neovie/l10n/app_localizations_fr.dart';
import 'package:neovie/ui/zone_names.dart';

void main() {
  final l10n = AppLocalizationsFr();

  const names = {
    'Paris': ('de Paris', 'à Paris'),
    'Athènes': ('d’Athènes', 'à Athènes'),
    'Hanoï': ('de Hanoï', 'à Hanoï'),
    'Helsinki': ('d’Helsinki', 'à Helsinki'),
    'New York': ('de New York', 'à New York'),
    'Le Caire': ('du Caire', 'au Caire'),
    'La Réunion': ('de La Réunion', 'à La Réunion'),
    'Açores': ('des Açores', 'aux Açores'),
    'Martinique': ('de la Martinique', 'en Martinique'),
    'Barbade': ('de la Barbade', 'à la Barbade'),
    'Île de Pâques': ('de l’île de Pâques', 'à l’île de Pâques'),
    'Îles Cook': ('des îles Cook', 'aux îles Cook'),
  };

  for (final MapEntry(key: city, value: (of, at)) in names.entries) {
    test('$city: « $of », « $at »', () {
      expect(ofCity(l10n, city), of);
      expect(atCity(l10n, city), at);
    });
  }
}
