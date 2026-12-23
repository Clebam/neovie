import 'package:flutter_test/flutter_test.dart';
import 'package:neovie/domain/appointments.dart';
import 'package:neovie/domain/ocr/appointment_reading.dart';
import 'package:neovie/domain/ocr/layout.dart';

/// Invented convocations.
const _consultation = '''
CENTRE HOSPITALIER UNIVERSITAIRE EXEMPLE
Service de Néphrologie - Transplantation rénale
Bâtiment B, 2e étage, porte 12
12 rue de l'Exemple   75000 PARIS      Tél. 01 23 45 67 89
Le 02/12/2026
Madame Jeanne MODELE, née le 01/01/1970
CONVOCATION
Vous avez rendez-vous le jeudi 14 janvier 2027 à 9h30
Consultation de suivi de greffe avec le Dr Alice EXEMPLE
Merci de vous présenter à l'accueil 15 minutes avant.
Apportez vos derniers résultats et votre traitement.
''';

const _bloodAndConsult = '''
Hôpital de jour - Transplantation
Date : 21/01/2027
Heure : 08h00
Prise de sang à jeun au laboratoire, niveau 0
Puis consultation le 21/01/2027 à 10:30
''';

const _exam = '''
Clinique Exemple - Imagerie médicale
Rendez-vous : échographie rénale du greffon
Le 03/02/2027
Merci d'arriver 10 minutes avant.
''';

AppointmentSheet _read(String text) =>
    readAppointmentSheet(rowsOfText(text), now: DateTime(2026, 12, 10, 9));

/// Invented sheet laid out like a hospital's: contacts in a left column,
/// dates as headings, each followed by its times; the place at the bottom.
const _headings = '''
CENTRE HOSPITALIER EXEMPLE
Service de Néphrologie,		Avenue de l'Exemple - CS 10001
Infirmière Coordonnatrice		75000 Paris
Jeanne EXEMPLE		Paris, le 08/12/2026,
01.23.45.67.89		Votre rendez-vous de consultation est prévu le :
Avancée (IPA)		- 14/12/2026
Paul MODELE		A 8h15 pour bilan sanguin + analyse d'urines (merci d'apporter un échantillon
01.23.45.67.10		d'urine)
		A 11h00 pour le rdv médical
01.23.45.67.11		18/12/2026
exemple@chu-exemple.fr		A Zh15 pour bilan sanguin + analyse d'urines (merci d'apporter un échantillon
Hémodialyse		d'urine)
		A 9h00 pour le rdv avec Mme EXEMPLE infirmière du service
CHU-EX avenue de l'Exemple-Paris
Dans le service NEPH
Pour toute annulation merci de contacter le 01.23.45.67.89
''';

const _layouts = {
  'doctolib_sms': '''
Doctolib
Rappel : RDV demain à 14h15 avec Dr Paul EXEMPLE - Néphrologue
Centre Médical Exemple, 3 place de l'Exemple 75000 Paris
Pour annuler : doctolib.fr
''',
  'card_boxes': '''
VOTRE RENDEZ-VOUS
Date
mardi 19 janvier 2027
Heure
11:15
Service : Transplantation rénale
Lieu : Bâtiment C, rez-de-chaussée
''',
  'imaging_fasting': '''
CABINET D'IMAGERIE EXEMPLE
Madame, Monsieur,
Nous vous confirmons votre rendez-vous pour un scanner abdominal
le lundi 08/02/2027 à 15 h 40.
Vous devez être à jeun depuis 6 heures.
Merci d'apporter vos anciens examens.
''',
  'table': '''
Date\tHeure\tMotif\tLieu
12/01/2027\t08:30\tBilan sanguin\tLaboratoire niveau 0
12/01/2027\t10:00\tConsultation néphrologie\tPorte 4
26/01/2027\t09:00\tÉchographie du greffon\tImagerie
''',
  'day_hospital': '''
HÔPITAL DE JOUR DE TRANSPLANTATION
Programme du jeudi 4 février 2027
08h00 Accueil et prise de sang à jeun
09h30 Échographie rénale
11h00 Consultation avec le Dr EXEMPLE
''',
  'time_first': '''
Convocation
À 9h00, le 17/02/2027 : consultation annuelle de greffe
Service de Néphrologie, 2e étage
''',
  'mixed': '''
Votre rendez-vous de consultation est prévu le :
- 03/03/2027
A 8h00 pour bilan sanguin
A 9h30 pour le rdv médical
Par ailleurs, une échographie est prévue le 10/03/2027 à 14h00 au service d'imagerie.
''',
  'words': '''
Madame,
Vous êtes attendue le mercredi vingt-quatre février 2027 à 10 heures 30
pour votre consultation de suivi.
''',
  'portal': '''
Mon espace patient - Mes rendez-vous
Rendez-vous confirmé
Jeu. 25/02/2027 - 13:45
Consultation Néphrologie - Dr EXEMPLE
Site Exemple Nord, Hall A
''',
  'booklet': '''
Carnet de suivi
Prochain R.D.V. le 05/03/2027 à 11 h 00
Bilan : NFS, créatinine, tacrolimus
''',
  'no_a': '''
Rendez-vous le 09/03/2027
14:30 consultation de suivi
''',
  'colon_time': '''
Rendez-vous le 10/03/2027 : 9h15 pour la consultation
''',
};

void main() {
  group('invented layouts (2026-12-11)', () {
    final now = DateTime(2026, 12, 11, 9);
    List<(DateTime, String?, String?)> read(String key) => [
      for (final a in readAppointmentSheet(
        rowsOfText(_layouts[key]!),
        now: now,
      ).appointments)
        (a.at, a.title, a.place),
    ];

    test('Doctolib reminder « demain »: dated from today, flagged', () {
      final [a] = readAppointmentSheet(
        rowsOfText(_layouts['doctolib_sms']!),
        now: now,
      ).appointments;
      expect(a.at, DateTime(2026, 12, 12, 14, 15));
      expect(a.title, contains('Néphrologue'));
      expect(a.flags, {AppointmentFlag.relativeDate});
    });

    test('Date and Heure boxes: the time two rows below', () {
      expect(read('card_boxes'), [
        (
          DateTime(2027, 1, 19, 11, 15),
          'Service : Transplantation rénale',
          'Lieu : Bâtiment C, rez-de-chaussée',
        ),
      ]);
    });

    test('table: title and place from their columns', () {
      expect(read('table'), [
        (DateTime(2027, 1, 12, 8, 30), 'Bilan sanguin', 'Laboratoire niveau 0'),
        (DateTime(2027, 1, 12, 10), 'Consultation néphrologie', 'Porte 4'),
        (DateTime(2027, 1, 26, 9), 'Échographie du greffon', 'Imagerie'),
      ]);
    });

    test('day hospital: one appointment per time under the date', () {
      expect(read('day_hospital').map((a) => (a.$1, a.$2)), [
        (DateTime(2027, 2, 4, 8), 'Accueil et prise de sang à jeun'),
        (DateTime(2027, 2, 4, 9, 30), 'Échographie rénale'),
        (DateTime(2027, 2, 4, 11), 'Consultation avec le Dr EXEMPLE'),
      ]);
    });

    test('mixed sheet: the sentence after the headings is kept', () {
      expect(read('mixed').map((a) => a.$1), [
        DateTime(2027, 3, 3, 8),
        DateTime(2027, 3, 3, 9, 30),
        DateTime(2027, 3, 10, 14),
      ]);
    });

    test('times before dates, without « à », after a colon; clean titles', () {
      expect(read('time_first').single.$2, 'Consultation annuelle de greffe');
      expect(read('no_a').single, (
        DateTime(2027, 3, 9, 14, 30),
        'Consultation de suivi',
        null,
      ));
      expect(read('colon_time').single.$1, DateTime(2027, 3, 10, 9, 15));
      expect(read('booklet').single.$1, DateTime(2027, 3, 5, 11));
      expect(read('imaging_fasting').single.$1, DateTime(2027, 2, 8, 15, 40));
    });

    test('patient portal: « confirmé » is not an IRM', () {
      expect(read('portal').single.$2, 'Consultation Néphrologie - Dr EXEMPLE');
    });

    test('« 10 heures 30 » is a time, « depuis 6 heures » is not', () {
      final [a] = readAppointmentSheet(
        rowsOfText('Rendez-vous le 24/02/2027 à 10 heures 30\n'),
        now: now,
      ).appointments;
      expect(a.at, DateTime(2027, 2, 24, 10, 30));
    });
  });

  test('a consultation: date, time, title, place; letter dates ignored', () {
    final sheet = _read(_consultation);
    final [a] = sheet.appointments;
    expect(a.at, DateTime(2027, 1, 14, 9, 30));
    expect(a.kind, AppointmentKind.followUp);
    expect(a.title, 'Consultation de suivi de greffe avec le Dr Alice EXEMPLE');
    expect(a.place, contains('Bâtiment B, 2e étage, porte 12'));
    expect(a.place, isNot(contains('01 23')));
    expect(a.flags, isEmpty);
    expect(a.fasting, isFalse);
    expect(sheet.unread, contains('CONVOCATION'));
  });

  test('a sheet with a consultation and a blood test the same day', () {
    final sheet = _read('''
CONVOCATION
Vous avez rendez-vous le jeudi 14 janvier 2027 à 9h30
Consultation de suivi de greffe avec le Dr Alice EXEMPLE
Prise de sang à jeun au laboratoire, niveau 0, le 14/01/2027 à 08h00
''');
    expect(sheet.appointments.map((a) => (a.at, a.kind, a.title, a.fasting)), [
      (
        DateTime(2027, 1, 14, 8),
        AppointmentKind.bloodTest,
        'Prise de sang à jeun au laboratoire, niveau 0',
        true,
      ),
      (
        DateTime(2027, 1, 14, 9, 30),
        AppointmentKind.followUp,
        'Consultation de suivi de greffe avec le Dr Alice EXEMPLE',
        false,
      ),
    ]);
  });

  test('two appointments the same day: blood test then consultation', () {
    final sheet = _read(_bloodAndConsult);
    expect(sheet.appointments.map((a) => (a.at, a.kind)), [
      (DateTime(2027, 1, 21, 8), AppointmentKind.bloodTest),
      (DateTime(2027, 1, 21, 10, 30), AppointmentKind.followUp),
    ]);
    expect(sheet.appointments.first.fasting, isTrue);
  });

  test('no time printed: flagged, to be set by the user', () {
    final [a] = _read(_exam).appointments;
    expect(a.at, DateTime(2027, 2, 3));
    expect(a.kind, AppointmentKind.exam);
    expect(a.flags, {AppointmentFlag.timeMissing});
    expect(a.title, contains('chographie rénale du greffon'));
    expect(a.place, 'Clinique Exemple - Imagerie médicale');
  });

  test('a very long header is cut to the place column size', () {
    final long = 'Clinique Exemple ${'x' * 300}';
    final [a] = _read(_exam.replaceFirst('Clinique Exemple', long))
        .appointments;
    expect(a.place!.length, lessThanOrEqualTo(200));
  });

  test(
    'phone numbers, birth dates and impossible days are not appointments',
    () {
      final sheet = _read('''
Secrétariat Tél : 02.12.27.33.44
Patient né le 12/03/52
Semaine le 14/01/2027 à 9h30 : consultation
Bilan le 31/04/2027 à 08h00
''');
      expect(sheet.appointments.map((a) => a.at), [
        DateTime(2027, 1, 14, 9, 30),
      ]);
      final [old] = _read(
        'Consultation le 12/03/52 à 9h00, Le 14/01/27 à 10h00',
      ).appointments;
      expect(old.at, DateTime(2027, 1, 14, 10));
    },
  );

  test('past or far dates', () {
    expect(_read('Consultation le 01/12/2026 à 10h00').appointments, isEmpty);
    final [far] = _read('Consultation le 01/12/2030 à 10h00').appointments;
    expect(far.flags, {AppointmentFlag.farFuture});
    expect(_read('Bonjour, rien ici.').appointments, isEmpty);
  });

  test('dates as headings, several times each, side column ignored', () {
    final sheet = readAppointmentSheet(
      rowsOfText(_headings),
      now: DateTime(2026, 12, 10, 9),
    );
    expect(sheet.appointments.map((a) => (a.at, a.kind, a.title)), [
      (
        DateTime(2026, 12, 14, 8, 15),
        AppointmentKind.bloodTest,
        "Bilan sanguin + analyse d'urines",
      ),
      (
        DateTime(2026, 12, 14, 11),
        AppointmentKind.followUp,
        'Rendez-vous médical',
      ),
      (
        DateTime(2026, 12, 18, 7, 15),
        AppointmentKind.bloodTest,
        "Bilan sanguin + analyse d'urines",
      ),
      (
        DateTime(2026, 12, 18, 9),
        AppointmentKind.followUp,
        'Rendez-vous avec Mme EXEMPLE infirmière du service',
      ),
    ]);
    expect(
      sheet.appointments.first.note,
      "Merci d'apporter un échantillon d'urine",
    );
    expect(sheet.appointments[1].note, isNull);
    expect(
      sheet.appointments.first.place,
      "CHU-EX avenue de l'Exemple-Paris, Dans le service NEPH",
    );
    expect(sheet.appointments.every((a) => a.flags.isEmpty), isTrue);
  });
}
