import 'package:flutter_test/flutter_test.dart';
import 'package:neovie/l10n/app_localizations_fr.dart';

void main() {
  test('counts read well at 0, 1 and 2', () {
    final l10n = AppLocalizationsFr();
    expect(
      [
        for (final n in [0, 1, 2]) l10n.reportsCount(n),
      ],
      [
        'Aucun signalement à envoyer',
        '1 signalement à envoyer',
        '2 signalements à envoyer',
      ],
    );
    expect(
      [
        for (final n in [0, 1, 2]) l10n.pillCellsOf(n, 14),
      ],
      ['0 case sur 14', '1 case sur 14', '2 cases sur 14'],
    );
    expect(l10n.boxesCount(1), '1 boîte');
    expect(l10n.boxesCount(2), '2 boîtes');
  });
}
