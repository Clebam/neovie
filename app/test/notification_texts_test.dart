import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:neovie/data/database.dart';
import 'package:neovie/domain/appointments.dart';
import 'package:neovie/domain/home_time.dart';
import 'package:neovie/domain/renewal.dart';
import 'package:neovie/l10n/app_localizations_fr.dart';
import 'package:neovie/ui/format.dart';
import 'package:neovie/ui/reminders_root.dart';

const _drug = Drug(
  id: 1,
  name: 'Prograf',
  active: true,
  cleared: false,
  asNeeded: false,
);
const _other = Drug(
  id: 2,
  name: 'CellCept',
  active: true,
  cleared: false,
  asNeeded: false,
);

BoxToRenew _box(Drug drug, DateTime end) => (
  drug: drug,
  box: DrugBox(id: drug.id, drugId: drug.id, strength: '1 mg', size: 60),
  end: end,
);

RenewalReminder _renewal(RenewalKind kind, List<BoxToRenew> items) =>
    (id: 1, fireAt: DateTime(2026, 12, 10, 9), items: items, kind: kind);

void main() {
  final l10n = AppLocalizationsFr();
  setUpAll(() => initializeDateFormatting('fr'));

  void expectNeutral(String text) {
    for (final secret in ['Prograf', 'CellCept', '1 mg', 'Néphro', 'CHU']) {
      expect(text, isNot(contains(secret)), reason: text);
    }
  }

  test('intake reminders show the time only', () {
    final texts = reminderTexts(l10n);
    final at = DateTime(2026, 12, 7, 8);
    expect(texts.title(0, at, HomeTime.phone), 'Prise de médicaments de 08:00');
    expect(
      texts.title(2, at, HomeTime.phone),
      'Rappel\u00a0: prise de médicaments de 08:00',
    );
    expect(texts.body, 'Ouvrez Néovie pour la valider.');
    expect(
      texts.postponedBody(DateTime(2026, 12, 7, 8, 15)),
      'Rappel reporté à 08:15.',
    );
  });

  test('renewal reminders name no drug', () {
    final texts = renewalTexts(l10n);
    final end = DateTime(2026, 12, 18);
    for (final kind in RenewalKind.values) {
      for (final items in [
        [_box(_drug, end)],
        [_box(_drug, end), _box(_other, end)],
      ]) {
        final r = _renewal(kind, items);
        expectNeutral(texts.title(r));
        expectNeutral(texts.body(r));
      }
    }
    expect(
      texts.title(_renewal(RenewalKind.renew, [_box(_drug, end)])),
      'Rappel de stock',
    );
  });

  test('the pharmacy reminder counts drugs, not strengths', () {
    final texts = renewalTexts(l10n);
    final end = DateTime(2026, 12, 18);
    final otherStrength = (
      drug: _drug,
      box: const DrugBox(id: 9, drugId: 1, strength: '5 mg', size: 30),
      end: end,
    );
    String title(List<BoxToRenew> items) =>
        texts.title(_renewal(RenewalKind.renew, items));
    expect(
      title([_box(_drug, end), otherStrength]),
      'Passage en pharmacie\u00a0: 1 médicament à renouveler',
    );
    expect(
      title([_box(_drug, end), otherStrength, _box(_other, end)]),
      'Passage en pharmacie\u00a0: 2 médicaments à renouveler',
    );
  });

  test('the ended-stock text keeps the weekday in lower case and names '
      'the real button', () {
    final body = renewalTexts(
      l10n,
    ).body(_renewal(RenewalKind.ended, [_box(_drug, DateTime(2026, 12, 18))]));
    expect(body, contains('le vendredi 18/12/2026'));
    expect(body, contains("«\u00a0J’ai récupéré des boîtes\u00a0»"));
  });

  test('"de" becomes "d\'" before a vowel or h', () {
    for (final word in ['Advagraf', 'unités', 'Hydrocortisone', 'Élidel']) {
      expect(elision(word), 'yes', reason: word);
    }
    for (final word in ['Prograf', 'gélules', 'comprimés', '', ' Rapamune']) {
      expect(elision(word), 'other', reason: word);
    }
    expect(
      l10n.entryWhichBoxes(elision('Advagraf'), 'Advagraf'),
      "Quelles boîtes d’Advagraf avez-vous\u202f?",
    );
    expect(
      l10n.entryWhichBoxes(elision('Prograf'), 'Prograf'),
      'Quelles boîtes de Prograf avez-vous\u202f?',
    );
    expect(
      l10n.rhythmTitleOf(elision('Oméprazole'), 'Oméprazole'),
      'Rythme d’Oméprazole',
    );
    expect(
      l10n.intakeHowMuch(elision('Advagraf'), 'Advagraf', '08:00'),
      "Combien d’Advagraf prenez-vous à 08:00\u202f?",
    );
    expect(
      l10n.entryHowMany(elision('unités'), 'unités'),
      "Combien d’unités dans la boîte\u202f?",
    );
    expect(
      l10n.howManyPerBox(elision('gélules'), 'gélules'),
      'Combien de gélules de chaque boîte\u202f?',
    );
  });

  test('appointment reminders show the time, not the type or place', () {
    final texts = appointmentTexts(l10n);
    final a = Appointment(
      id: 1,
      kind: AppointmentKind.followUp,
      title: 'Néphro',
      at: DateTime(2026, 12, 9, 9),
      place: 'CHU',
      notes: 'Prograf 1 mg',
      reminders: '',
      beforeIntake: false,
      resultsHandled: false,
    );
    final second = a.copyWith(id: 2, at: DateTime(2026, 12, 9, 10, 30));
    AppointmentReminder r({
      List<Appointment> following = const [],
      bool results = false,
    }) => (
      id: 1,
      fireAt: DateTime(2026, 12, 8, 9),
      appointment: a,
      following: following,
      results: results,
    );
    expect(texts.title(r()), 'Rendez-vous mer. 09/12/2026 09:00');
    expect(
      texts.body(r(following: [second])),
      startsWith('Puis un autre rendez-vous au même endroit (10:30).'),
    );
    expect(texts.title(r(results: true)), 'Rendez-vous du 09/12');
    for (final reminder in [
      r(),
      r(following: [second]),
      r(results: true),
    ]) {
      expectNeutral(texts.title(reminder));
      expectNeutral(texts.body(reminder));
    }
  });
}
