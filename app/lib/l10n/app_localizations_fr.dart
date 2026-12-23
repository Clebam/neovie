// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Néovie';

  @override
  String get slogan => 'Tant de jours à vivre, chaque jour à suivre';

  @override
  String get medicalDisclaimer =>
      'Cette application ne remplace pas l’avis de votre équipe médicale référente.';

  @override
  String get navToday => 'Aujourd’hui';

  @override
  String get navIntakes => 'Prises de médicaments';

  @override
  String get navDrugs => 'Médicaments';

  @override
  String get navSettings => 'Réglages';

  @override
  String get save => 'Enregistrer';

  @override
  String get cancel => 'Annuler';

  @override
  String get discardTitle => 'Quitter sans enregistrer ?';

  @override
  String get discardText => 'Les valeurs validées ne seront pas enregistrées.';

  @override
  String get discardLeave => 'Quitter';

  @override
  String get discardStay => 'Rester';

  @override
  String get delete => 'Supprimer';

  @override
  String error(String details) {
    return 'Une erreur est survenue : $details';
  }

  @override
  String get requiredField => 'Champ obligatoire';

  @override
  String get previousDay => 'Jour précédent';

  @override
  String get nextDay => 'Jour suivant';

  @override
  String get backToToday => 'Revenir à aujourd’hui';

  @override
  String get noIntakeThisDay => 'Aucune prise de médicaments prévue ce jour.';

  @override
  String get noIntakeConfigured =>
      'Aucune prise de médicaments prévue pour l’instant.\nAjoutez d’abord vos médicaments, puis leurs horaires.';

  @override
  String get noIntakePlanned =>
      'Aucune prise de médicaments prévue pour l’instant.';

  @override
  String get stateTaken => 'Validée';

  @override
  String get statePartial => 'Partielle';

  @override
  String get stateNotTaken => 'Non effectuée';

  @override
  String get statePostponed => 'Reportée';

  @override
  String get takenButton => 'Pris';

  @override
  String get allTaken => 'Tout marquer comme pris';

  @override
  String get clearEntry => 'Effacer la saisie';

  @override
  String get statusTaken => 'Pris';

  @override
  String get statusNotTaken => 'Non pris';

  @override
  String get intakesEmpty =>
      'Aucune prise de médicaments.\nChacune regroupe les médicaments à prendre au même moment.';

  @override
  String get newIntake => 'Nouvelle prise de médicaments';

  @override
  String get editIntake => 'Modifier la prise de médicaments';

  @override
  String get intakeLabel => 'Nom de la prise de médicaments';

  @override
  String get intakeLabelShort => 'Nom';

  @override
  String get intakeLabelHint => 'Ex. : Matin, Midi, Soir';

  @override
  String get time => 'Heure';

  @override
  String get everyDay => 'Tous les jours';

  @override
  String get atLeastOneDay => 'Choisissez au moins un jour';

  @override
  String get reminderLevel => 'Niveau de rappel';

  @override
  String globalLevel(String level) {
    return 'Par défaut ($level)';
  }

  @override
  String get addIntakeDrug => 'Ajouter un médicament';

  @override
  String get dose => 'Dose';

  @override
  String get doseToday => 'Dose aujourd’hui';

  @override
  String get doseFromPlan =>
      'C’est la dose du palier en cours dans le plan supprimé. Vérifiez-la sur votre ordonnance.';

  @override
  String get noDrugForIntake =>
      'Ajoutez d’abord un médicament dans l’onglet Médicaments.';

  @override
  String get deleteIntakeTitle => 'Supprimer cette prise de médicaments ?';

  @override
  String get deleteIntakeText => 'L’historique déjà saisi est conservé.';

  @override
  String get drugsEmpty =>
      'Aucun médicament.\nAjoutez ceux de votre ordonnance.';

  @override
  String get newDrug => 'Nouveau médicament';

  @override
  String get editDrug => 'Modifier le médicament';

  @override
  String get notes => 'Notes';

  @override
  String get suggestionsWarning =>
      'Liste indicative : vérifiez toujours avec votre ordonnance.';

  @override
  String drugInUse(String intakes) {
    return 'Utilisé dans : $intakes. Arrêtez-le pour le retirer de ces prises de médicaments.';
  }

  @override
  String get levelSimple => 'Notification simple';

  @override
  String get levelSimpleDetail =>
      'Une notification à l’heure de la prise de médicaments.';

  @override
  String get levelRepeat => 'Notification avec relance';

  @override
  String get levelRepeatDetail =>
      'La notification revient tant que la prise de médicaments n’est pas validée.';

  @override
  String get levelAlarm => 'Alarme insistante';

  @override
  String get levelAlarmDetail =>
      'Sonnerie d’alarme en plein écran, 1 min au plus, reprise toutes les 5 min jusqu’à « Pris » ou « Reporter ».';

  @override
  String get globalReminderLevel => 'Niveau de rappel par défaut';

  @override
  String get globalReminderLevelDetail =>
      'Chaque prise de médicaments peut avoir son propre niveau.';

  @override
  String get about => 'À propos';

  @override
  String notifTitle(String time) {
    return 'Prise de médicaments de $time';
  }

  @override
  String notifRepeatTitle(String time) {
    return 'Rappel : prise de médicaments de $time';
  }

  @override
  String get notifBody => 'Ouvrez Néovie pour la valider.';

  @override
  String get notifPostpone => 'Reporter 15 min';

  @override
  String get remindersChannel => 'Rappels de prises de médicaments';

  @override
  String get alarmsChannel => 'Alarmes de prises de médicaments';

  @override
  String get postponedChannel => 'Rappels reportés';

  @override
  String notifPostponedBody(String time) {
    return 'Rappel reporté à $time.';
  }

  @override
  String toSettleBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count prises de médicaments précédentes n’ont pas été validées.',
      one: 'Une prise de médicaments précédente n’a pas été validée.',
    );
    return '$_temp0';
  }

  @override
  String get missedDoseTitle => 'Prise de médicaments oubliée';

  @override
  String get settleTitle => 'Prise de médicaments à valider';

  @override
  String savedConfirmation(String intake, String time) {
    return '$intake : prise de médicaments à $time enregistrée.';
  }

  @override
  String get settle => 'Régulariser';

  @override
  String addedAfter(String time) {
    return 'Ajoutée après $time';
  }

  @override
  String get settleQuestion =>
      'Cette prise de médicaments n’a pas été validée. Avez-vous finalement pris vos médicaments ?';

  @override
  String get yes => 'Oui';

  @override
  String get no => 'Non';

  @override
  String get intakeTimeTitle =>
      'À quelle heure avez-vous pris vos médicaments ?';

  @override
  String scheduledTime(String time) {
    return 'À l’heure prévue ($time)';
  }

  @override
  String nowTime(String time) {
    return 'Maintenant ($time)';
  }

  @override
  String get otherTime => 'Autre heure…';

  @override
  String get missedAlertTitle => 'Prise de médicaments non effectuée';

  @override
  String get defaultTeam => 'l’équipe médicale référente';

  @override
  String get teamMissing =>
      'Ajoutez le numéro de votre équipe médicale référente dans Réglages pour l’appeler d’ici.';

  @override
  String get openSettings => 'Réglages';

  @override
  String get close => 'Fermer';

  @override
  String get teamName => 'Nom du service';

  @override
  String get teamNameHint => 'Ex. : Néphrologie – greffe';

  @override
  String get teamPhone => 'Téléphone';

  @override
  String get permissionsTitle => 'Autorisations des rappels';

  @override
  String get permissionNotifications => 'Notifications';

  @override
  String get permissionExactAlarms => 'Alarmes à l’heure exacte';

  @override
  String get permissionFullScreen => 'Alarme en plein écran';

  @override
  String get permissionFullScreenDetail =>
      'Nécessaire pour le niveau « Alarme insistante ».';

  @override
  String get alarmSound => 'Sonnerie de l’alarme';

  @override
  String get alarmSoundDefault => 'Son d’alarme par défaut du téléphone';

  @override
  String get alarmSoundPicked => 'Sonnerie choisie';

  @override
  String get alarmSoundDetail =>
      'Pour Néovie seulement, jouée au volume des alarmes du téléphone.';

  @override
  String get alarmSoundTest => 'Tester';

  @override
  String get alarmSoundStop => 'Arrêter';

  @override
  String get allow => 'Autoriser';

  @override
  String get allowed => 'Autorisé';

  @override
  String get remindersBlocked =>
      'Notifications bloquées : aucun rappel n’arrivera.';

  @override
  String get remindersInexact =>
      'Les rappels peuvent arriver en retard. Autorisez les alarmes à l’heure exacte.';

  @override
  String get remindersNotPlanned =>
      'Vos rappels de médicaments ne sont pas programmés';

  @override
  String get remindersNotPlannedDetail =>
      'Surveillez vous-même l’heure de vos médicaments. Si ce message reste affiché, redémarrez votre téléphone.';

  @override
  String get otherRemindersNotPlanned =>
      'Certains rappels ne sont pas programmés';

  @override
  String get otherRemindersNotPlannedDetail =>
      'Vos rappels de médicaments ne sont pas concernés. Vérifiez vous-même vos rendez-vous et vos renouvellements.';

  @override
  String get planAgain => 'Réessayer';

  @override
  String get unsavedChange =>
      'Votre dernier changement n’a pas été enregistré. Recommencez. Si cela se reproduit, libérez de l’espace sur votre téléphone.';

  @override
  String postponed15(String intake) {
    return '$intake : rappel reporté de 15 min.';
  }

  @override
  String get confirmSettlementTitle => 'Valider la régularisation';

  @override
  String resultTaken(String time) {
    return 'Médicaments pris à $time';
  }

  @override
  String get resultNotTaken => 'Médicaments non pris';

  @override
  String get noteOptional => 'Note (facultative)';

  @override
  String get noteHint => 'Ex. : oubli au travail, horaire décalé…';

  @override
  String get confirm => 'Valider';

  @override
  String get unusualValueTitle => 'Valeur inhabituelle';

  @override
  String get fixEntry => 'Corriger';

  @override
  String unusualValueLine(String parameter, String value, String unit) {
    return '$parameter : $value $unit';
  }

  @override
  String noteLabel(String note) {
    return 'Note : $note';
  }

  @override
  String intakeReference(String label, String day, String time) {
    return '$label, $day $time';
  }

  @override
  String get navTracking => 'Suivi';

  @override
  String get trackingLabs => 'Analyses';

  @override
  String get trackingVitals => 'Constantes';

  @override
  String get noValue => 'Aucune valeur';

  @override
  String get newLabPanel => 'Nouveau bilan';

  @override
  String get labPanelHint =>
      'Remplissez ce qui est sur le compte rendu du laboratoire.';

  @override
  String get atLeastOneValue => 'Saisissez au moins une valeur';

  @override
  String get invalidNumber => 'Nombre invalide';

  @override
  String get addMeasurement => 'Ajouter';

  @override
  String get newMeasurement => 'Nouvelle valeur';

  @override
  String get editMeasurement => 'Modifier la valeur';

  @override
  String get measuredAt => 'Date';

  @override
  String get value => 'Valeur';

  @override
  String get systolic => 'Systolique';

  @override
  String get diastolic => 'Diastolique';

  @override
  String get deleteMeasurementTitle => 'Supprimer cette valeur ?';

  @override
  String get units => 'Unités';

  @override
  String get unitsDetail =>
      'Unité utilisée pour saisir et afficher chaque paramètre.';

  @override
  String get protocolDetail =>
      'Recopiez les consignes remises par votre équipe médicale référente. Elles s’affichent quand une prise de médicaments n’a pas été effectuée.';

  @override
  String get protocolHint => 'Ex. : consignes de la notice remise à la sortie';

  @override
  String get protocolSaved => 'Consignes enregistrées';

  @override
  String get paramCreatinine => 'Créatinine';

  @override
  String get paramEgfr => 'DFG';

  @override
  String get paramTacrolimus => 'Tacrolimus (résiduel)';

  @override
  String get paramCiclosporin => 'Ciclosporine (résiduelle)';

  @override
  String get paramUrea => 'Urée';

  @override
  String get paramPotassium => 'Potassium';

  @override
  String get paramHemoglobin => 'Hémoglobine';

  @override
  String get paramGlucose => 'Glycémie';

  @override
  String get paramProteinuria => 'Protéinurie';

  @override
  String get paramBloodPressure => 'Tension artérielle';

  @override
  String get paramWeight => 'Poids';

  @override
  String get paramTemperature => 'Température';

  @override
  String get paramUrineOutput => 'Diurèse (24 h)';

  @override
  String get paramFluidIntake => 'Boissons (24 h)';

  @override
  String get paramEverolimus => 'Évérolimus (résiduel)';

  @override
  String get paramSodium => 'Sodium';

  @override
  String get paramBicarbonate => 'Bicarbonates';

  @override
  String get paramCalcium => 'Calcium';

  @override
  String get paramPhosphorus => 'Phosphore';

  @override
  String get paramMagnesium => 'Magnésium';

  @override
  String get paramUricAcid => 'Acide urique';

  @override
  String get paramLeukocytes => 'Leucocytes';

  @override
  String get paramPlatelets => 'Plaquettes';

  @override
  String get paramHba1c => 'HbA1c';

  @override
  String get paramCPeptide => 'Peptide C';

  @override
  String get paramLipase => 'Lipase';

  @override
  String get paramAmylase => 'Amylase';

  @override
  String get paramAlt => 'ALAT (TGP)';

  @override
  String get paramAst => 'ASAT (TGO)';

  @override
  String get paramGgt => 'Gamma-GT';

  @override
  String get paramAlp => 'Phosphatases alcalines';

  @override
  String get paramBilirubin => 'Bilirubine totale';

  @override
  String get paramProthrombin => 'Taux de prothrombine (TP)';

  @override
  String get paramAlbumin => 'Albumine';

  @override
  String get paramCrp => 'CRP';

  @override
  String get paramNtProBnp => 'NT-proBNP';

  @override
  String get paramCholesterol => 'Cholestérol total';

  @override
  String get paramLdl => 'LDL-cholestérol';

  @override
  String get paramHdl => 'HDL-cholestérol';

  @override
  String get paramTriglycerides => 'Triglycérides';

  @override
  String get paramVitaminD => 'Vitamine D';

  @override
  String get paramFerritin => 'Ferritine';

  @override
  String get paramPth => 'Parathormone (PTH)';

  @override
  String get paramCmvLoad => 'Charge virale CMV';

  @override
  String get paramBkLoad => 'Charge virale BK';

  @override
  String get paramHeartRate => 'Fréquence cardiaque';

  @override
  String get paramSpo2 => 'Saturation en oxygène (SpO2)';

  @override
  String get paramFev1 => 'VEMS (spiromètre)';

  @override
  String get paramFvc => 'CVF (spiromètre)';

  @override
  String get organKidney => 'Rein';

  @override
  String get organLiver => 'Foie';

  @override
  String get organHeart => 'Cœur';

  @override
  String get organLung => 'Poumon';

  @override
  String get organPancreas => 'Pancréas';

  @override
  String get organOther => 'Autre greffe';

  @override
  String get organOtherHint =>
      'Autre greffe : pas de mesures proposées d’office, vous choisissez les vôtres.';

  @override
  String get organsTitle => 'Organe greffé';

  @override
  String get organsDetail =>
      'Néovie propose les mesures à suivre selon l’organe.';

  @override
  String get organQuestion => 'Quel organe vous a été greffé ?';

  @override
  String get organQuestionDetail =>
      'Néovie vous propose les mesures à suivre selon l’organe. Vous pourrez le changer dans Réglages > Suivi.';

  @override
  String get organBannerDetail =>
      'Pour vous proposer les bonnes mesures à suivre.';

  @override
  String get organChoose => 'Choisir';

  @override
  String get trackedCritical => 'Toujours suivis';

  @override
  String get trackedCriticalDetail => 'Essentiels pour l’organe greffé.';

  @override
  String get trackedUsual => 'Souvent suivis';

  @override
  String get trackedUsualDetail => 'Activez ceux que votre équipe surveille.';

  @override
  String get trackedOthers => 'Autres paramètres';

  @override
  String get searchParameter => 'Rechercher une analyse ou une constante';

  @override
  String createFreeEntry(String name) {
    return 'Créer « $name »';
  }

  @override
  String get trackingHint => 'La liste se modifie dans Réglages > Suivi.';

  @override
  String trackedParametersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count paramètres',
      one: '1 paramètre',
    );
    return '$_temp0';
  }

  @override
  String get trackedParameters => 'Paramètres suivis';

  @override
  String get editTrackedList => 'Modifier la liste';

  @override
  String get removeKeepsValues =>
      'Retirer une ligne ne supprime pas ses valeurs.';

  @override
  String get addLine => 'Ajouter une ligne';

  @override
  String get removeLine => 'Retirer de la liste';

  @override
  String get noTrackedParameter =>
      'Aucun paramètre suivi. Ajoutez des lignes ou choisissez un modèle dans Réglages.';

  @override
  String get noTrackedLab => 'Aucune analyse suivie : ajoutez une ligne.';

  @override
  String get newFreeEntry => 'Créer une entrée';

  @override
  String get freeEntryName => 'Nom';

  @override
  String get freeEntryUnit => 'Unité (facultative)';

  @override
  String get kindLab => 'Analyse';

  @override
  String get kindVital => 'Constante';

  @override
  String get twoValues => 'Deux valeurs (ex. 120/80)';

  @override
  String get value1 => 'Valeur 1';

  @override
  String get value2 => 'Valeur 2';

  @override
  String get myEntries => 'Mes entrées';

  @override
  String get chartPeriod3Months => '3 mois';

  @override
  String get chartPeriodYear => '1 an';

  @override
  String get chartPeriodAll => 'Tout';

  @override
  String chartSummary(int count, String first, String last) {
    return 'Courbe de $count mesures. Première : $first. Dernière : $last.';
  }

  @override
  String get chartNeedsTwo =>
      'Il faut au moins deux valeurs sur la période pour tracer la courbe.';

  @override
  String get earlyIntakeTitle => 'Prise de médicaments en avance';

  @override
  String earlyIntakeMessage(String time, String delay) {
    return 'Cette prise de médicaments est prévue à $time, dans $delay.';
  }

  @override
  String get earlyIntakeConfirm => 'Valider quand même';

  @override
  String get appointments => 'Rendez-vous';

  @override
  String get noAppointment => 'Aucun rendez-vous à venir.';

  @override
  String get newAppointment => 'Nouveau rendez-vous';

  @override
  String get appointmentManual => 'Saisir';

  @override
  String get pickFromContacts => 'Choisir dans mes contacts';

  @override
  String get contactEmail => 'E-mail (facultatif)';

  @override
  String get emailInvalid =>
      'Une adresse e-mail contient un « @ », par exemple nom@exemple.fr.';

  @override
  String get sendEmail => 'Envoyer un e-mail';

  @override
  String get emergencyContactEmail => 'E-mail de la personne à prévenir';

  @override
  String get allTitle => 'Titre pour tous';

  @override
  String get allPlace => 'Lieu pour tous';

  @override
  String get allNote => 'Note pour tous';

  @override
  String get forAllHelp =>
      'Plusieurs rendez-vous lus. Un champ rempli ici s’applique à tous et remplace celui de chaque rendez-vous.';

  @override
  String get editAppointment => 'Modifier le rendez-vous';

  @override
  String get appointmentKind => 'Type';

  @override
  String get kindFollowUp => 'Suivi greffe';

  @override
  String get kindBloodTest => 'Prise de sang';

  @override
  String get kindExam => 'Examen';

  @override
  String get appointmentTitle => 'Titre (facultatif)';

  @override
  String get appointmentTitleHint => 'Ex. : échographie du greffon';

  @override
  String get appointmentAt => 'Date et heure';

  @override
  String get appointmentPlace => 'Lieu (facultatif)';

  @override
  String get appointmentNotes => 'Notes (facultatives)';

  @override
  String get appointmentReminders => 'Rappels';

  @override
  String get noReminder => 'Aucun rappel';

  @override
  String get addReminder => 'Ajouter un rappel';

  @override
  String reminderBefore(String delay) {
    return '$delay avant';
  }

  @override
  String get reminderAmount => 'Combien de temps avant ?';

  @override
  String get unitMinutes => 'minutes';

  @override
  String get unitHours => 'heures';

  @override
  String get unitDays => 'jours';

  @override
  String get duplicate => 'Dupliquer';

  @override
  String get deleteAppointmentTitle => 'Supprimer ce rendez-vous ?';

  @override
  String get pastAppointments => 'Passés';

  @override
  String get nextAppointment => 'Prochain rendez-vous';

  @override
  String resultsBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Résultats à saisir ($count) :',
      one: 'Résultats à saisir :',
    );
    return '$_temp0';
  }

  @override
  String get enterResults => 'Saisir';

  @override
  String get dismissResults => 'Ignorer';

  @override
  String get appointmentsChannel => 'Rendez-vous';

  @override
  String appointmentNotifTitle(String when) {
    return 'Rendez-vous $when';
  }

  @override
  String get appointmentNotifBody => 'Ouvrez Néovie pour les détails.';

  @override
  String appointmentChainBody(int count, String times) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Puis $count autres rendez-vous au même endroit ($times).',
      one: 'Puis un autre rendez-vous au même endroit ($times).',
    );
    return '$_temp0 Ouvrez Néovie pour les détails.';
  }

  @override
  String resultsNotifTitle(String date) {
    return 'Rendez-vous du $date';
  }

  @override
  String get resultsNotifBody =>
      'Pensez à saisir les résultats quand vous les avez. Ouvrez Néovie pour les détails.';

  @override
  String get beforeIntake => 'Avant la prise de médicaments';

  @override
  String get beforeIntakeDetail =>
      'Rappel sur la première prise de médicaments du jour. Suivez la consigne de votre équipe médicale référente.';

  @override
  String get scheduleConflictTitle => 'Horaire incompatible';

  @override
  String scheduleConflictMessage(
    String intake,
    String intakeTime,
    String testTime,
  ) {
    return 'La prise de médicaments « $intake » est prévue à $intakeTime, avant la prise de sang de $testTime. Demandez à votre équipe médicale référente comment faire.';
  }

  @override
  String get changeTime => 'Modifier l’heure';

  @override
  String get saveAnyway => 'Enregistrer quand même';

  @override
  String bloodTestBeforeCard(String time) {
    return 'Prise de sang à $time, à faire avant cette prise de médicaments';
  }

  @override
  String get bloodTestPendingTitle => 'Prise de sang avant le traitement';

  @override
  String bloodTestPendingMessage(String time) {
    return 'Votre prise de sang est prévue à $time, avant cette prise de médicaments. Validez vos médicaments une fois la prise de sang faite.';
  }

  @override
  String get backupTitle => 'Sauvegarde';

  @override
  String get backupDetail =>
      'Vos données restent sur votre téléphone. Exportez régulièrement une sauvegarde chiffrée et gardez-la ailleurs (Drive, mail, ordinateur).';

  @override
  String get backupExport => 'Enregistrer une sauvegarde dans le téléphone';

  @override
  String get backupExportDetail =>
      'Dans Téléchargements ou un dossier de votre choix';

  @override
  String get backupShare => 'Partager une sauvegarde';

  @override
  String get backupShareDetail => 'Drive, mail, ordinateur…';

  @override
  String get backupRestore => 'Restaurer une sauvegarde';

  @override
  String get backupRestoreDetail =>
      'Remplace toutes les données de l’application';

  @override
  String get backupPasswordTitle => 'Mot de passe de la sauvegarde';

  @override
  String get backupPasswordExportDetail =>
      'Au moins 32 caractères : gardez-le dans un gestionnaire de mots de passe (Bitwarden…). Il n’est enregistré nulle part dans Néovie. Sans lui, la sauvegarde ne peut pas être lue.';

  @override
  String get backupPassword => 'Mot de passe';

  @override
  String get backupPasswordConfirm => 'Confirmer le mot de passe';

  @override
  String backupPasswordTooShort(int count) {
    return 'Au moins $count caractères';
  }

  @override
  String get backupPasswordMismatch => 'Les deux mots de passe sont différents';

  @override
  String get backupShareSubject => 'Sauvegarde Néovie';

  @override
  String get backupRestoreConfirmTitle => 'Remplacer toutes les données ?';

  @override
  String get backupRestoreConfirmMessage =>
      'Médicaments, horaires, historique, mesures, rendez-vous et réglages actuels seront remplacés par ceux de la sauvegarde.';

  @override
  String get replace => 'Remplacer';

  @override
  String get backupRestored => 'Sauvegarde restaurée';

  @override
  String get backupSaved => 'Sauvegarde enregistrée';

  @override
  String get backupWrongPassword =>
      'Mot de passe incorrect, ou ce fichier n’est pas une sauvegarde Néovie';

  @override
  String get backupNewerVersion =>
      'Cette sauvegarde vient d’une version plus récente de Néovie. Mettez l’application à jour.';

  @override
  String backupFailed(String error) {
    return 'Échec : $error';
  }

  @override
  String get startupErrorTitle => 'Vos données ne peuvent pas être lues';

  @override
  String get startupErrorMessage =>
      'Néovie ne peut pas lire les données enregistrées sur votre téléphone. Cela peut arriver après la restauration du téléphone ou l’effacement des données de l’application.';

  @override
  String get startupErrorChoice =>
      'Si vous avez une sauvegarde (fichier .neovie), restaurez-la. Sinon, vous pouvez repartir de zéro.';

  @override
  String get startupRestoreConfirmTitle =>
      'Remplacer les données de ce téléphone ?';

  @override
  String get startupRestoreConfirmMessage =>
      'Les données illisibles de ce téléphone seront effacées et remplacées par celles de la sauvegarde.';

  @override
  String get startupReset => 'Repartir de zéro';

  @override
  String get startupResetTitle => 'Effacer toutes les données ?';

  @override
  String get startupResetMessage =>
      'Toutes les données de Néovie sur votre téléphone seront effacées : médicaments, horaires, historique, suivi, rendez-vous et réglages. Vous ne pourrez pas les récupérer sans sauvegarde.';

  @override
  String get startupResetCheck =>
      'Je comprends que toutes mes données seront effacées';

  @override
  String get startupResetConfirm => 'Tout effacer';

  @override
  String get renewalsChannel => 'Renouvellements';

  @override
  String get renewalTitle => 'Rappel de stock';

  @override
  String renewalBody(String date) {
    return 'Fin du stock estimée : $date. Pensez à l’ordonnance et à la pharmacie.';
  }

  @override
  String get renewedCheckTitle => 'Avez-vous renouvelé vos médicaments ?';

  @override
  String renewedCheckBody(String date) {
    return 'Fin du stock estimée : $date. Une fois les boîtes récupérées, notez-les dans la fiche du médicament (« J’ai récupéré des boîtes »).';
  }

  @override
  String get boxSize => 'Unités par boîte';

  @override
  String get boxOpenedOn => 'Boîte ouverte le';

  @override
  String get boxOpenedOnUnset => 'Date non renseignée';

  @override
  String boxNotComputable(String dose) {
    return 'Stock non calculable : la prise de médicaments avec « $dose » n’a pas de détail par boîte. Complétez-le dans Traitement › Planning.';
  }

  @override
  String get boxIncomplete =>
      'Indiquez le nombre d’unités et la date d’ouverture pour recevoir un rappel avant la fin de la boîte.';

  @override
  String get entryCheckTitle => 'Vérifiez votre saisie';

  @override
  String entryCheckTyped(String drug, String typed) {
    return '$drug : $typed';
  }

  @override
  String entryCheckBox(String strength) {
    return 'boîte de $strength';
  }

  @override
  String get entryCheckHint => 'Vérifiez le nombre et l’unité.';

  @override
  String entryCheckBoxes(String strengths) {
    return 'Boîtes connues : $strengths';
  }

  @override
  String get renewalDelay => 'Rappel de renouvellement';

  @override
  String get renewalDelayDetail =>
      'Prévenir avant la fin estimée du stock (plus tôt si la pharmacie doit commander), puis 2 jours avant : « avez-vous renouvelé ? »';

  @override
  String daysBefore(int count) {
    return '$count jours avant';
  }

  @override
  String get boxUnits => 'unité(s)';

  @override
  String formUnit(String form) {
    String _temp0 = intl.Intl.selectLogic(form, {
      'tablet': 'comprimé',
      'gelcap': 'gélule',
      'capsule': 'capsule',
      'sachet': 'sachet',
      'other': 'unité',
    });
    return '$_temp0';
  }

  @override
  String formUnits(String form) {
    String _temp0 = intl.Intl.selectLogic(form, {
      'tablet': 'comprimés',
      'gelcap': 'gélules',
      'capsule': 'capsules',
      'sachet': 'sachets',
      'other': 'unités',
    });
    return '$_temp0';
  }

  @override
  String formUnitMaybePlural(String form) {
    String _temp0 = intl.Intl.selectLogic(form, {
      'tablet': 'comprimé(s)',
      'gelcap': 'gélule(s)',
      'capsule': 'capsule(s)',
      'sachet': 'sachet(s)',
      'other': 'unité(s)',
    });
    return '$_temp0';
  }

  @override
  String boxContent(String units, String strength) {
    return '$units de $strength';
  }

  @override
  String unitsOfStrength(String units, String strength) {
    return '$units de $strength';
  }

  @override
  String get andAHalf => 'et demi';

  @override
  String get freeTextUnit => 'Autre (texte libre)';

  @override
  String entrySaved(String intake) {
    return '$intake : saisie enregistrée.';
  }

  @override
  String drugDataSource(String source, String date) {
    return 'Suggestions de médicaments : $source, mise à jour du $date. Données réutilisées sans caution de ces organismes.';
  }

  @override
  String get drugInUseTitle => 'Médicament utilisé';

  @override
  String deleteDrugTitle(String drug) {
    return 'Supprimer $drug ?';
  }

  @override
  String get deleteDrugText =>
      'S’il a déjà été pris, il reste dans l’historique des jours passés.';

  @override
  String get drugDeleted => 'Médicament supprimé';

  @override
  String get drugArchived =>
      'Médicament retiré des listes. L’historique est conservé.';

  @override
  String deleteFreeEntryTitle(String name) {
    return 'Supprimer la saisie « $name » ?';
  }

  @override
  String get deleteFreeEntryText => 'Elle n’a aucune valeur enregistrée.';

  @override
  String freeEntryHasValues(String name) {
    return '« $name » a des valeurs enregistrées : retirez-la seulement de la liste.';
  }

  @override
  String get removeBox => 'Retirer cette boîte';

  @override
  String get boxInUse =>
      'Une prise de médicaments utilise cette boîte. Modifiez-la d’abord dans Traitement › Planning.';

  @override
  String get breakdownMissingTitle => 'Détail non rempli';

  @override
  String breakdownMissing(String drug) {
    return 'Indiquez combien d’unités de chaque boîte vous prenez pour $drug. Sans cela, la fin de la boîte ne peut pas être calculée.';
  }

  @override
  String checkBeforeSaving(int count) {
    return '$count points à vérifier';
  }

  @override
  String get boxEndedTitle => 'Stock de médicaments terminé ?';

  @override
  String boxEndedBody(String date) {
    return 'Le stock devait se terminer le $date. Notez les boîtes récupérées dans la fiche du médicament (« J’ai récupéré des boîtes »).';
  }

  @override
  String get receiveBoxesTile => 'J’ai récupéré des boîtes';

  @override
  String get receiveBoxesHint => 'elles vont en réserve';

  @override
  String get openBoxTile => 'J’ouvre une boîte';

  @override
  String get openBoxHint => 'la suivante prend le relais';

  @override
  String myStockUntil(String date) {
    return 'Mon stock · jusqu’au $date';
  }

  @override
  String get myStock => 'Mon stock';

  @override
  String get noBoxInStock => 'aucune boîte';

  @override
  String get otherFormat => 'Autre';

  @override
  String get strengthLabel => 'Dosage';

  @override
  String get howManyBoxes => 'Combien de boîtes ?';

  @override
  String yourStockOf(String strength) {
    return 'Votre stock de $strength';
  }

  @override
  String get newInReserve => 'nouvelles, en réserve après les autres';

  @override
  String get stockUntilLead => 'Stock jusqu’au ';

  @override
  String get addToStock => 'Ajouter au stock';

  @override
  String boxesAddedSnack(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count boîtes ajoutées à la réserve',
      one: '1 boîte ajoutée à la réserve',
    );
    return '$_temp0';
  }

  @override
  String currentBoxOpened(String date) {
    return 'La boîte en cours (ouverte le $date)…';
  }

  @override
  String get currentEnded => 'est terminée';

  @override
  String get currentSetAside => 'est mise de côté';

  @override
  String get currentSetAsideHint =>
      'elle reste dans le stock, à finir plus tard';

  @override
  String openExplainEnded(String date) {
    return 'La boîte en cours sort du stock, une boîte de la réserve est ouverte le $date.';
  }

  @override
  String openExplainAside(String date) {
    return 'Une boîte de la réserve est ouverte le $date.';
  }

  @override
  String openedOnLabel(String date) {
    return 'Ouverte le $date';
  }

  @override
  String get openAction => 'Ouvrir';

  @override
  String boxOpenedSnack(String date) {
    return 'Boîte ouverte le $date';
  }

  @override
  String get noReserveToOpen =>
      'Aucune boîte en réserve pour ce dosage. Notez d’abord les boîtes récupérées (« J’ai récupéré des boîtes »).';

  @override
  String get removeBoxesTitle => 'Retirer une boîte du stock';

  @override
  String get removeBoxesHint => 'Boîte perdue, périmée, donnée…';

  @override
  String get boxesRemovedLabel => 'Boîtes retirées';

  @override
  String get removeAction => 'Retirer';

  @override
  String boxesRemovedSnack(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count boîtes retirées du stock',
      one: '1 boîte retirée du stock',
    );
    return '$_temp0';
  }

  @override
  String usedByIntakes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'utilisé par $count prises de médicaments',
      one: 'utilisé par 1 prise de médicaments',
      zero: 'utilisé par aucune prise de médicaments',
    );
    return '$_temp0';
  }

  @override
  String get editFormat => 'Modifier le format';

  @override
  String get deleteFormat => 'Supprimer ce format';

  @override
  String deleteFormatTitle(String strength) {
    return 'Supprimer le format $strength ?';
  }

  @override
  String get deleteFormatEmpty =>
      'Il n’a aucune boîte en stock et aucune prise de médicaments ne l’utilise.';

  @override
  String get deleteFormatWithStock =>
      'Ses boîtes sortent du stock. Aucune prise de médicaments ne l’utilise.';

  @override
  String formatDeletedSnack(String strength) {
    return 'Format $strength supprimé';
  }

  @override
  String switchTitle(String strength) {
    return 'Passer au $strength';
  }

  @override
  String switchUsedBy(String times, String strength) {
    return 'Les prises de médicaments de $times utilisent le $strength.';
  }

  @override
  String switchBecomes(String strength) {
    return 'Avec le $strength, chaque prise de médicaments devient :';
  }

  @override
  String get switchNoBreakdownTitle => 'Pas de répartition possible';

  @override
  String switchNoBreakdownText(String dose, String strength) {
    return 'La dose « $dose » ne dit pas combien de $strength prendre.';
  }

  @override
  String switchPickDose(String strength) {
    return 'Indiquez la dose avec le $strength :';
  }

  @override
  String get checkPrescription => 'À vérifier sur votre ordonnance.';

  @override
  String switchStockLeft(String strength) {
    return 'Il reste des boîtes de $strength :';
  }

  @override
  String get finishFirst => 'La finir d’abord';

  @override
  String finishFirstHint(String strength, String date) {
    return 'passage au $strength le $date';
  }

  @override
  String switchToday(String strength) {
    return 'Passer au $strength aujourd’hui';
  }

  @override
  String switchTodayHint(String strength) {
    return 'les boîtes de $strength sortent du stock';
  }

  @override
  String stockOfLabel(String strength) {
    return 'Stock $strength';
  }

  @override
  String switchedToday(String strength) {
    return 'Passé au $strength';
  }

  @override
  String switchedFrom(String date, String detail) {
    return 'À partir du $date : $detail';
  }

  @override
  String pendingSwitch(String strength, String date, String detail) {
    return '$strength jusqu’au $date, puis $detail à chaque prise de médicaments';
  }

  @override
  String get addOtherStrength => 'Autre dosage';

  @override
  String get pharmacyVisitSection => 'Passage en pharmacie';

  @override
  String get lastVisitTitle => 'Dernier passage';

  @override
  String get lastVisitDetail =>
      'Noté automatiquement quand vous validez vos boîtes, modifiable.';

  @override
  String get lastVisitUnknown => 'Non renseigné';

  @override
  String get lastVisitMissing => 'Dernier passage : non renseigné';

  @override
  String get minVisitDelayTitle => 'Délai minimum entre deux passages';

  @override
  String get minVisitDelayDetail =>
      'Avant ce délai, la pharmacie peut refuser de renouveler. Réglez-le selon votre pharmacie (21 jours par défaut).';

  @override
  String daysCount(int count) {
    return '$count jours';
  }

  @override
  String get lastVisitAsk =>
      'Quand êtes-vous allé(e) à la pharmacie pour la dernière fois ?';

  @override
  String get lastVisitAskDetail =>
      'Néovie en tient compte pour vous proposer le bon jour pour le prochain passage.';

  @override
  String get lastVisitThisWeek => 'Cette semaine';

  @override
  String get lastVisit2to3Weeks => 'Il y a 2-3 semaines';

  @override
  String get lastVisitOverMonth => 'Il y a plus d’un mois';

  @override
  String get lastVisitPickDate => 'Choisir la date';

  @override
  String get lastVisitDontKnow => 'Je ne sais pas';

  @override
  String get nextVisitTitle => 'Prochain passage';

  @override
  String get pharmacyCalendarTitle => 'Pharmacie';

  @override
  String get visitDone => 'J’ai récupéré ces boîtes';

  @override
  String get nothingToPickUp => 'Rien à récupérer pour l’instant.';

  @override
  String get onOrderSection => 'En commande à la pharmacie';

  @override
  String get onOrderSwitch => 'En commande à la pharmacie';

  @override
  String ordersKeepVisit(String date) {
    return 'Le prochain passage reste compté à partir du $date.';
  }

  @override
  String boxesAddedLine(String label, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count boîtes ajoutées au stock',
      one: '1 boîte ajoutée au stock',
    );
    return '$label : $_temp0';
  }

  @override
  String advisedUntil(String date) {
    return 'Conseillé jusqu’au $date';
  }

  @override
  String advisedBetween(String from, String until) {
    return 'Conseillé du $from au $until';
  }

  @override
  String get thinkOfPrescription => 'Pensez à l’ordonnance';

  @override
  String lastVisitAndPrescription(String date) {
    return 'Dernier passage le $date · pensez à l’ordonnance';
  }

  @override
  String get stockLead => 'stock ';

  @override
  String boxCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count boîtes',
      one: '1 boîte',
    );
    return '$_temp0';
  }

  @override
  String visitValidated(String date) {
    return 'Passage du $date validé';
  }

  @override
  String get visitValidatedHint => 'Appuyez pour corriger la date';

  @override
  String get otherDate => 'Autre date';

  @override
  String currentStockUntil(String date) {
    return 'stock actuel jusqu’au $date';
  }

  @override
  String get orderPickedUp => 'Commande récupérée';

  @override
  String get orderAddedSnack => 'Commande ajoutée au stock';

  @override
  String get previousMonth => 'Mois précédent';

  @override
  String get nextMonth => 'Mois suivant';

  @override
  String markTooEarly(int count) {
    return 'trop tôt (moins de $count jours)';
  }

  @override
  String get markTooEarlyShort => 'trop tôt';

  @override
  String get markAdvised => 'conseillé';

  @override
  String get markLastStockDay => 'dernier jour de stock';

  @override
  String get markMissing => 'il manquerait au moins un médicament';

  @override
  String get markNothing => 'rien de prévu';

  @override
  String explainTooEarly(int count, String date) {
    return 'Moins de $count jours depuis le passage du $date : la pharmacie peut refuser de renouveler.';
  }

  @override
  String explainAdvised(String names) {
    return 'À récupérer : $names.';
  }

  @override
  String explainLastStockDay(String names, String date) {
    return '$names finit ce jour-là. À partir du $date, il manquerait au moins un médicament.';
  }

  @override
  String explainStockEnd(String names) {
    return '$names finit ce jour-là.';
  }

  @override
  String explainMissing(String date) {
    return 'Le stock d’au moins un médicament s’arrête le $date.';
  }

  @override
  String get prepareVisit => 'Préparer mon passage';

  @override
  String get pharmacyCalendarLinkDetail =>
      'Les jours conseillés pour votre prochain passage';

  @override
  String pharmacyBeforeCard(String date) {
    return 'Pharmacie avant le $date';
  }

  @override
  String pharmacyPossibleCard(String date) {
    return 'Pharmacie possible dès le $date';
  }

  @override
  String get visitConflictShort =>
      'Délai entre deux passages pas atteint avant la fin du stock : voyez avec votre pharmacie';

  @override
  String visitConflictBanner(
    int count,
    String lastVisit,
    String earliest,
    String end,
  ) {
    return 'Le délai de $count jours depuis votre dernier passage ($lastVisit) finit le $earliest, après la fin de votre stock ($end). Voyez avec votre pharmacie.';
  }

  @override
  String get seePharmacyCalendar => 'Voir le calendrier';

  @override
  String get pharmacyCalendarAction => 'Calendrier de la pharmacie';

  @override
  String get recordVisitSwitch => 'Noter ce passage en pharmacie';

  @override
  String recordVisitHint(int count) {
    return 'Dernier passage : aujourd’hui. Le délai de $count jours repart de cette date.';
  }

  @override
  String codeWillLink(String code) {
    return 'Code $code : il sera associé à ce produit.';
  }

  @override
  String orderToPickUp(String name) {
    return 'Commande à récupérer : $name';
  }

  @override
  String get linkCodeAction => 'Associer à un produit';

  @override
  String get linkCodeTitle => 'Associer ce code à';

  @override
  String linkCodeDetail(String code) {
    return 'Code $code. Gardé sur ce téléphone, pour reconnaître ce produit la prochaine fois.';
  }

  @override
  String get linkCodeNewProduct => '+ Saisir un nouveau produit';

  @override
  String get linkedCodesTitle => 'Codes-barres associés';

  @override
  String linkedCodeLine(String code) {
    return 'Code $code';
  }

  @override
  String get deleteLinkedCode => 'Supprimer l’association';

  @override
  String get linkedOtherProduct =>
      'Ce code est associé à un autre produit de votre liste.';

  @override
  String get openedBoxCount => '1 boîte entamée';

  @override
  String fullBoxCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count boîtes pleines',
      one: '1 boîte pleine',
    );
    return '$_temp0';
  }

  @override
  String get andWord => ' et ';

  @override
  String stockUntilShort(String date) {
    return 'jusqu’au $date';
  }

  @override
  String stockUntilSpoken(String date) {
    return 'stock jusqu’au $date';
  }

  @override
  String stockRenewSpoken(String date) {
    return 'à renouveler au prochain passage, stock jusqu’au $date';
  }

  @override
  String stockEndedSpoken(String date) {
    return 'stock terminé le $date';
  }

  @override
  String get rescueTitle => 'Ma dose de secours';

  @override
  String get rescueSection => 'Dose de secours';

  @override
  String get rescueIntro =>
      'Une réserve de médicaments à garder sur vous (portefeuille, sac) pour un imprévu. Néovie note ce qu’elle contient et vous rappelle de la vérifier.';

  @override
  String get rescueCreate => 'Créer ma dose de secours';

  @override
  String get rescueCardEmpty =>
      'Pour un imprévu : une réserve à garder sur vous';

  @override
  String get rescuePlace => 'Où la gardez-vous ?';

  @override
  String get rescuePlaceHint => 'Portefeuille, sac…';

  @override
  String get rescueContent => 'Contenu';

  @override
  String get rescueAdd => 'Ajouter un médicament';

  @override
  String get rescueNoDrug =>
      'Tous vos médicaments sont déjà dans la dose de secours.';

  @override
  String get rescueLess => 'Une unité de moins';

  @override
  String get rescueMore => 'Une unité de plus';

  @override
  String get rescueEmptyContent => 'Aucun médicament pour l’instant';

  @override
  String get rescueCheck => 'Vérification';

  @override
  String get rescueRemind => 'Rappel de vérification';

  @override
  String get rescueRemindDetail => 'Tous les 30 jours';

  @override
  String rescueRemindNext(String date) {
    return 'Tous les 30 jours · prochain le $date';
  }

  @override
  String rescueCheckedOn(String date) {
    return 'Vérifiée le $date';
  }

  @override
  String get rescueCheckedToday => 'Vérifiée aujourd’hui';

  @override
  String rescueLastUse(String date) {
    return 'Dernière utilisation le $date';
  }

  @override
  String get rescueUse => 'J’ai utilisé ma dose de secours';

  @override
  String get rescueUsedAsk => 'Vous avez utilisé votre dose de secours ?';

  @override
  String get rescueUsedDetail =>
      'Néovie la note « à refaire ». Pensez à valider votre prise de médicaments comme d’habitude.';

  @override
  String get rescueUsedConfirm => 'Oui, je l’ai utilisée';

  @override
  String get rescueToMake => 'Dose de secours à refaire';

  @override
  String rescueUsedOn(String date, String time) {
    return 'Utilisée le $date à $time';
  }

  @override
  String get rescueMade => 'Dose de secours refaite';

  @override
  String get rescueDelete => 'Supprimer la dose de secours';

  @override
  String get rescueDeleteAsk => 'Supprimer la dose de secours ?';

  @override
  String get rescueCardTitle => 'Dose de secours';

  @override
  String rescueCardPlace(String place) {
    return 'Dose de secours · $place';
  }

  @override
  String get rescueSee => 'Voir';

  @override
  String get rescueNotifTitle => 'Vérifiez votre dose de secours';

  @override
  String get rescueNotifBody =>
      'Est-elle toujours avec vous et complète ? Les médicaments peuvent se périmer : regardez les dates sur les plaquettes.';

  @override
  String get rescueChannel => 'Dose de secours';

  @override
  String get showDetail => 'Détail';

  @override
  String get hideDetail => 'Masquer le détail';

  @override
  String renewBannerEndedLine(String box, String date) {
    return '$box : stock terminé le $date';
  }

  @override
  String get seeDrug => 'Voir';

  @override
  String get seeDrugs => 'Voir les médicaments';

  @override
  String pharmacyTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count médicaments',
      one: '1 médicament',
    );
    return 'Passage en pharmacie : $_temp0 à renouveler';
  }

  @override
  String pharmacyBody(String date) {
    return 'Première fin de stock estimée : $date. Pensez à l’ordonnance et récupérez tout au même passage.';
  }

  @override
  String get pharmacyCheckBody =>
      'Une fois les boîtes récupérées, notez-les dans la fiche de chaque médicament (« J’ai récupéré des boîtes »).';

  @override
  String get pharmacyInterval => 'Rythme habituel';

  @override
  String get pharmacyIntervalDetail =>
      'Tous les combien vous passez en pharmacie. Néovie regroupe ce qu’il faut récupérer pour ne pas avoir à revenir avant le passage suivant.';

  @override
  String pharmacyIntervalValue(int days) {
    return 'Tous les $days jours';
  }

  @override
  String get addBoxes => 'J’ai récupéré ou ouvert une boîte';

  @override
  String get stopDrug => 'Arrêter ce médicament';

  @override
  String stopDrugTitle(String drug) {
    return 'Arrêter $drug ?';
  }

  @override
  String stopDrugIntakes(String intakes) {
    return 'Il sera retiré de : $intakes. Une prise de médicaments qui ne contient que lui est supprimée.';
  }

  @override
  String get stopDrugText =>
      'L’historique est conservé. Pour un changement d’ordonnance (autre forme, autre molécule), ajoutez ensuite le nouveau médicament et ses horaires.';

  @override
  String get stopDrugConfirm => 'Arrêter';

  @override
  String stopDrugDone(String drug) {
    return '$drug est arrêté';
  }

  @override
  String stopDrugEmptied(String intakes) {
    return 'Prises de médicaments supprimées car vides : $intakes.';
  }

  @override
  String get stopDrugNext =>
      'Vérifiez vos prises de médicaments. Ajouter le nouveau médicament maintenant ?';

  @override
  String get addNewDrug => 'Ajouter le nouveau médicament';

  @override
  String get done => 'Terminé';

  @override
  String get settingsReminders => 'Rappels des prises de médicaments';

  @override
  String get settingsDrugs => 'Médicaments et pharmacie';

  @override
  String settingsDrugsSummary(int days) {
    return 'Renouvellement $days jours avant la fin du stock';
  }

  @override
  String get settingsMissedDose => 'En cas d’oubli';

  @override
  String get settingsTeamUnset => 'Équipe médicale référente non renseignée';

  @override
  String get settingsTracking => 'Suivi (bilans, mesures)';

  @override
  String get settingsBackupSummary =>
      'Exporter ou restaurer une sauvegarde chiffrée';

  @override
  String get advanced => 'Avancé';

  @override
  String takenAtTime(String time) {
    return 'Pris à $time';
  }

  @override
  String get takenTimeAsked => 'Heure demandée en validant';

  @override
  String atTime(String time) {
    return 'à $time';
  }

  @override
  String get takenInSeveral => 'Pris en plusieurs fois';

  @override
  String get takenAllAtOnce => 'Tout à la même heure';

  @override
  String takenInSeveralSaved(String detail) {
    return 'En plusieurs fois : $detail';
  }

  @override
  String partNotTaken(String part) {
    return '$part non pris';
  }

  @override
  String partNotTakenRow(String units) {
    return '$units · Non pris';
  }

  @override
  String get partTakenAfterAll => 'Finalement pris';

  @override
  String get lateAlertTitle => 'Prise de médicaments en retard';

  @override
  String lateLine(String drug, String time, String delay) {
    return '$drug : pris à $time ($delay de retard)';
  }

  @override
  String get validateIntake => 'J’ai pris mes médicaments';

  @override
  String toTakeAt(String time) {
    return 'À prendre à $time';
  }

  @override
  String takenAtState(String time) {
    return 'Validée à $time';
  }

  @override
  String lateBy(String delay) {
    return 'En retard de $delay';
  }

  @override
  String veryLateBy(String delay) {
    return 'Retard important : $delay';
  }

  @override
  String get notValidated => 'Non validée';

  @override
  String historyDrugStatus(String name, String dose, String status) {
    return '$name $dose : $status';
  }

  @override
  String get historyDrugTaken => 'pris';

  @override
  String get historyDrugNotTaken => 'pas pris';

  @override
  String get historyDrugNotMarked => 'pas noté';

  @override
  String get ifMissed => 'En cas d’oubli';

  @override
  String get veryLateAlertTitle => 'Retard important';

  @override
  String get forgottenTitle => 'Prise de médicaments oubliée';

  @override
  String forgottenBefore(String time) {
    return 'Il est plus de $time : cette prise de médicaments est considérée comme oubliée.\n\nSi vous ne les avez pas encore pris, ne prenez pas ces médicaments sans l’avis de votre équipe médicale référente.';
  }

  @override
  String forgottenSince(String date, String time) {
    return 'L’heure limite était le $date à $time : cette prise de médicaments est considérée comme oubliée.\n\nSi vous ne les avez pas encore pris, ne prenez pas ces médicaments sans l’avis de votre équipe médicale référente.';
  }

  @override
  String get alreadyTaken => 'Je les ai déjà pris';

  @override
  String stockOutBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Stocks épuisés',
      one: 'Stock épuisé',
    );
    return '$_temp0';
  }

  @override
  String get refillAction => 'J’ai récupéré mes boîtes';

  @override
  String get entryWhichDrug => 'Quel médicament ?';

  @override
  String get entrySearchHint => 'Le nom écrit sur la boîte, ou la molécule';

  @override
  String entryUseFree(String name) {
    return 'Utiliser « $name »';
  }

  @override
  String get entryUseFreeHint => 'Pas dans la liste : saisie libre';

  @override
  String get entryWhichForm => 'Sous quelle forme ?';

  @override
  String entryWhichBoxes(String elision, String name) {
    String _temp0 = intl.Intl.selectLogic(elision, {
      'yes': 'd’',
      'other': 'de ',
    });
    return 'Quelles boîtes $_temp0$name avez-vous ?';
  }

  @override
  String get entryBoxesHelp =>
      'Touchez chaque boîte de votre ordonnance : regardez le chiffre écrit après le nom.';

  @override
  String get entryOtherBox => 'Autre boîte';

  @override
  String get entryWrittenOnBox => 'Écrit sur la boîte';

  @override
  String get entryWrittenOnBoxHint => 'ex. 5';

  @override
  String entryHowMany(String elision, String units) {
    String _temp0 = intl.Intl.selectLogic(elision, {
      'yes': 'd’',
      'other': 'de ',
    });
    return 'Combien $_temp0$units dans la boîte ?';
  }

  @override
  String get entryUsualSizes => 'Formats courants pour cette boîte';

  @override
  String get entryCheck => 'Tout est juste ?';

  @override
  String get entryStepBoxes => 'Vos boîtes';

  @override
  String get entryStepCheck => 'Vérifier';

  @override
  String get entryModify => 'Modifier';

  @override
  String get entryContinue => 'Continuer';

  @override
  String get entryBack => 'Retour';

  @override
  String get entryIntakesLater =>
      'Les prises de médicaments (heure, quantité à prendre) se règlent ensuite dans Traitement › Planning.';

  @override
  String get listAnd => ' et ';

  @override
  String boxOf(int size) {
    return 'boîte de $size';
  }

  @override
  String openedOn(String date) {
    return 'ouverte le $date';
  }

  @override
  String estimatedEnd(String date) {
    return 'fin estimée le $date';
  }

  @override
  String todayDate(String date) {
    return 'Aujourd’hui, $date';
  }

  @override
  String get drugSheetTitle => 'Fiche du médicament';

  @override
  String get drugSheetHint =>
      'Touchez une ligne ou une boîte pour la corriger.';

  @override
  String get drugSheetDrug => 'Médicament';

  @override
  String get drugSheetBoxes => 'Vos boîtes';

  @override
  String get drugSheetNoIntake => 'Dans aucune prise de médicaments';

  @override
  String doseAtTime(String dose, String time) {
    return '$dose à $time';
  }

  @override
  String get drugSheetIntakesHint =>
      'Les prises de médicaments se règlent dans Traitement › Planning.';

  @override
  String get otherActions => 'Autres actions';

  @override
  String get stopDrugDetail => 'Il reste dans l’historique.';

  @override
  String get addNote => 'Ajouter une note';

  @override
  String get addNoteDetail => 'Une remarque à garder sur ce médicament.';

  @override
  String get deleteDrugDetail =>
      'Retiré de vos listes. L’historique des prises de médicaments est conservé.';

  @override
  String boxOpenedStep(String date) {
    return 'Ouverte le $date';
  }

  @override
  String get today => 'Aujourd’hui';

  @override
  String unitsLeft(int count, String units) {
    return 'reste environ $count $units';
  }

  @override
  String estimatedEndStep(String date) {
    return 'Fin estimée le $date';
  }

  @override
  String inDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'dans $count jours',
      one: 'demain',
      zero: 'aujourd’hui',
    );
    return '$_temp0';
  }

  @override
  String reserveStep(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Puis les $count boîtes en réserve',
      one: 'Puis la boîte en réserve',
    );
    return '$_temp0';
  }

  @override
  String untilDate(String date) {
    return 'jusqu’au $date';
  }

  @override
  String get toRenewTag => 'À renouveler';

  @override
  String intakeTitle(String label) {
    return 'Prise de médicaments : $label';
  }

  @override
  String questionOf(int index, int count, String name) {
    return 'Question $index sur $count · $name';
  }

  @override
  String get intakeQTime => 'l’heure';

  @override
  String get intakeQDrugs => 'les médicaments';

  @override
  String get intakeWhatTime => 'À quelle heure prenez-vous vos médicaments ?';

  @override
  String get minus15 => '15 minutes plus tôt';

  @override
  String get decrease => 'Diminuer';

  @override
  String get increase => 'Augmenter';

  @override
  String get typeNumber => 'Saisir le nombre';

  @override
  String get plus15 => '15 minutes plus tard';

  @override
  String get byQuarter => 'Par pas de 15 min. Touchez l’heure pour la choisir.';

  @override
  String get labelMorning => 'Matin';

  @override
  String get labelNoon => 'Midi';

  @override
  String get labelEvening => 'Soir';

  @override
  String get labelBedtime => 'Coucher';

  @override
  String get whichDays => 'Quels jours ?';

  @override
  String intakeWhichDrugs(String time) {
    return 'Quels médicaments prenez-vous à $time ?';
  }

  @override
  String get intakeWhichDrugsHelp =>
      'Cochez tout ce que vous prenez à ce moment-là.';

  @override
  String alsoAt(String times) {
    return 'aussi prévu à $times';
  }

  @override
  String get drugNotInList => 'Médicament absent de la liste';

  @override
  String get drugNotInListHint => 'Il sera ajouté à l’onglet Médicaments.';

  @override
  String intakeHowMuch(String elision, String drug, String time) {
    String _temp0 = intl.Intl.selectLogic(elision, {
      'yes': 'd’',
      'other': 'de ',
    });
    return 'Combien $_temp0$drug prenez-vous à $time ?';
  }

  @override
  String get asOnPrescription => 'Comme écrit sur votre ordonnance.';

  @override
  String howManyPerBox(String elision, String units) {
    String _temp0 = intl.Intl.selectLogic(elision, {
      'yes': 'd’',
      'other': 'de ',
    });
    return 'Combien $_temp0$units de chaque boîte ?';
  }

  @override
  String toTake(String dose) {
    return 'À prendre : $dose';
  }

  @override
  String get typedDoseNoFit =>
      'Cette dose ne tombe pas juste avec vos boîtes. Vérifiez la dose ou réglez boîte par boîte ci-dessous.';

  @override
  String get halfNotConfirmed =>
      'Cette dose demande de couper un comprimé en deux. Vérifiez qu’il porte une barre de sécabilité, ou demandez à votre pharmacien.';

  @override
  String thatIs(String detail) {
    return 'soit $detail';
  }

  @override
  String get nothingToTake => 'Ajoutez au moins une unité';

  @override
  String get touchToFix => 'Touchez une ligne pour la corriger.';

  @override
  String get ficheModified => 'modifié';

  @override
  String get ficheNew => 'nouveau';

  @override
  String get ficheEveryDay => 'Tous les jours';

  @override
  String get ficheSteps => 'Paliers de dose';

  @override
  String get ficheNoSteps => 'Aucun';

  @override
  String get ficheDeleteIntake => 'Supprimer cette prise de médicaments';

  @override
  String ficheDrugCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count médicaments',
      one: '1 médicament',
    );
    return '$_temp0';
  }

  @override
  String ficheAppliesFrom(String when) {
    return 'Les changements s’appliquent à partir de la prise de médicaments de $when. Les précédentes ne changent pas.';
  }

  @override
  String whenToday(String time) {
    return 'aujourd’hui $time';
  }

  @override
  String whenTomorrow(String time) {
    return 'demain $time';
  }

  @override
  String get shortBloodPressure => 'Tension';

  @override
  String get shortFluidIntake => 'Boissons';

  @override
  String get shortUrineOutput => 'Diurèse';

  @override
  String goalShort(String amount) {
    return 'objectif $amount';
  }

  @override
  String drinksSamePeriod(String amount) {
    return 'Boissons sur la même période : $amount';
  }

  @override
  String onDate(String date) {
    return 'le $date';
  }

  @override
  String trendSince(String delta, String date) {
    return '$delta depuis le $date';
  }

  @override
  String get whatToNote => 'Que voulez-vous noter ?';

  @override
  String get bloodTestResults => 'Résultats d’une prise de sang';

  @override
  String get todayMeasures => 'Mesures du jour';

  @override
  String get over24h => 'sur 24 h';

  @override
  String get twoNumbers => '2 chiffres';

  @override
  String get upcomingShort => 'À venir';

  @override
  String measureOfDay(String name) {
    return '$name du jour';
  }

  @override
  String get bigNumber => 'Le grand chiffre';

  @override
  String get smallNumber => 'Le petit chiffre';

  @override
  String todayAt(String time) {
    return 'aujourd’hui $time';
  }

  @override
  String get teamGoalTitle => 'Objectif de boissons';

  @override
  String get teamGoalHelp => 'Donné par votre équipe, par 24 h';

  @override
  String get addTeamGoal => 'Ajouter l’objectif donné par votre équipe';

  @override
  String teamGoal(String amount) {
    return 'Objectif donné par votre équipe : $amount';
  }

  @override
  String get drinksLast24h => 'Boissons des dernières 24 h';

  @override
  String get urineLast24h => 'Diurèse des dernières 24 h';

  @override
  String drunkBetween(String start, String end) {
    return 'Total bu de $start à $end (même période que la diurèse)';
  }

  @override
  String collectedBetween(String start, String end) {
    return 'Total recueilli de $start à $end';
  }

  @override
  String get litres => 'litres';

  @override
  String get drinksSamePeriodTitle => 'Boissons sur la même période';

  @override
  String get notEnteredYet => 'Pas encore saisies';

  @override
  String get last7Days => '7 derniers jours';

  @override
  String dailyBarsSemantics(String values) {
    return '7 derniers jours : $values';
  }

  @override
  String get inOut7Days => 'Entrées et sorties, 7 jours';

  @override
  String get labHistory => 'Historique des bilans';

  @override
  String panelOf(String date) {
    return 'Bilan du $date';
  }

  @override
  String get noLabPanelYet => 'Aucun bilan pour l’instant';

  @override
  String labPanelsSince(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bilans depuis le $date',
      one: '1 bilan depuis le $date',
    );
    return '$_temp0';
  }

  @override
  String get bloodTest => 'Prise de sang';

  @override
  String get otherLab => 'Autre analyse';

  @override
  String get otherLabHint =>
      'Une analyse ajoutée ici reste dans la liste pour les prochains bilans.';

  @override
  String get roleNephrologist => 'Néphrologue';

  @override
  String get roleNurse => 'Infirmier/ère';

  @override
  String get roleDietitian => 'Diététicien/ne';

  @override
  String get rolePharmacy => 'Pharmacie';

  @override
  String get roleLaboratory => 'Laboratoire';

  @override
  String get rolePsychologist => 'Psychologue';

  @override
  String get roleGp => 'Médecin traitant';

  @override
  String get roleSocialWorker => 'Assistant/e social/e';

  @override
  String get roleOther => 'Autre';

  @override
  String get call => 'Appeler';

  @override
  String get callPharmacy => 'Appeler la pharmacie';

  @override
  String get myTeam => 'Équipe médicale référente';

  @override
  String get teamAndContacts => 'Équipe médicale et contacts';

  @override
  String get teamAndContactsShort => 'Contacts';

  @override
  String get teamAndContactsDetail =>
      'Centre de greffe, médecin traitant, pharmacie';

  @override
  String get addContact => 'Ajouter un contact';

  @override
  String get editContact => 'Modifier le contact';

  @override
  String get mainContact => 'Contact principal';

  @override
  String get editMainContact => 'Modifier le contact principal';

  @override
  String get fillMainContact => 'Renseigner le contact principal';

  @override
  String get openingHours => 'Heures ouvrables';

  @override
  String get afterHours => 'En dehors des heures ouvrables';

  @override
  String get afterHoursDetail => 'Nuit, week-end, jours fériés';

  @override
  String get otherContacts => 'Autres contacts';

  @override
  String get usualPharmacy => 'Ma pharmacie habituelle';

  @override
  String get usualPharmacyDetail =>
      'Proposée avec le bouton « Appeler la pharmacie » sur les écrans de stock.';

  @override
  String get teamPlace => 'Lieu (facultatif)';

  @override
  String get teamPlaceHint => 'Ex. : CHU · consultation greffe';

  @override
  String get openingDays => 'Du lundi au vendredi';

  @override
  String get teamAlwaysOpen => 'Joignable 24 h/24, 7 j/7';

  @override
  String get whoIsIt => 'Qui est-ce ?';

  @override
  String get contactName => 'Nom';

  @override
  String get afterHoursShort => 'en dehors des heures';

  @override
  String get openingHoursShort => 'heures ouvrables';

  @override
  String get settingsGroupIntakes => 'Mes prises de médicaments';

  @override
  String get settingsGroupTracking => 'Mon suivi';

  @override
  String get settingsGroupApp => 'L’application';

  @override
  String get display => 'Affichage';

  @override
  String get largeTextOn => 'Grand texte : activé';

  @override
  String get largeTextOff => 'Grand texte : désactivé';

  @override
  String get myPharmacy => 'Ma pharmacie';

  @override
  String get noPharmacy =>
      'Ajoutez-la dans Équipe médicale référente (type Pharmacie)';

  @override
  String get tierPlanned => 'Heure prévue';

  @override
  String get lateState => 'En retard';

  @override
  String get tierMissed => 'Prise de médicaments oubliée';

  @override
  String get lateNoted => 'Le retard est noté dans votre historique.';

  @override
  String get lateRepeat =>
      'Si les retards se répètent, vous pouvez en parler à votre équipe médicale référente.';

  @override
  String lateCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'C’est votre ${count}e retard en 7 jours.',
      one: 'C’est votre 1er retard en 7 jours.',
    );
    return '$_temp0';
  }

  @override
  String get veryLateReport =>
      'Signalez ce retard à votre équipe médicale référente lors de votre prochain rendez-vous de suivi.';

  @override
  String veryLateReportOn(String date) {
    return 'Signalez ce retard à votre équipe médicale référente lors de votre prochain rendez-vous de suivi ($date).';
  }

  @override
  String veryLateRepeated(int count) {
    return '${count}e retard important en 7 jours : prévenez votre équipe rapidement.';
  }

  @override
  String forgottenAfterValidated(String time) {
    return 'Validée après $time, au-delà de la moitié du temps avant la prise de médicaments suivante.';
  }

  @override
  String get missedAdvice =>
      'En cas de doute, appelez votre équipe. Ne doublez pas la dose et ne décalez pas la prise de médicaments suivante sans son avis.';

  @override
  String get followProtocol =>
      'Suivez les consignes de votre équipe en cas d’oubli :';

  @override
  String get protocolNotYet =>
      'Vous n’avez pas encore enregistré les consignes de votre équipe.';

  @override
  String get protocolEnter => 'Enregistrer les consignes';

  @override
  String get callTeam => 'Appeler l’équipe';

  @override
  String get aboutBrief => 'Néovie en bref';

  @override
  String get aboutBriefDoes =>
      'Vous aide à suivre vos prises de médicaments, vos rendez-vous et vos résultats.';

  @override
  String get aboutBriefNoDose => 'Ne donne jamais de conseil de dose.';

  @override
  String get aboutData => 'Vos données';

  @override
  String get aboutDataText =>
      'Elles restent sur votre téléphone, chiffrées. Rien n’est envoyé.';

  @override
  String get aboutBackup => 'Sauvegarder mes données';

  @override
  String get aboutSources => 'Sources';

  @override
  String aboutSourcesText(String date) {
    return 'Données issues de la base de données publique des médicaments (base-donnees-publique.​medicaments.​gouv.fr), mise à jour du $date. Cette mention ne vaut pas caution de l’ANSM, de la HAS ou de l’UNCAM.';
  }

  @override
  String get aboutPrivacy => 'Confidentialité';

  @override
  String get aboutPrivacyText =>
      'Néovie ne collecte aucune donnée. Tout ce que vous saisissez reste sur votre téléphone, dans une base chiffrée. Aucun compte, aucun serveur, aucune publicité, aucun suivi.\n\nLes photos et documents lus pour remplir l’application sont analysés sur le téléphone ; rien n’est envoyé. Une sauvegarde n’est créée que si vous la demandez, à l’endroit que vous choisissez, protégée par votre mot de passe.\n\nLes notifications n’affichent jamais le nom d’un médicament.\n\nSupprimer l’application efface toutes ses données du téléphone. Vos sauvegardes restent là où vous les avez mises.';

  @override
  String get aboutLegal => 'Mentions légales';

  @override
  String get aboutLegalText =>
      'Néovie est une application de suivi personnel. Elle n’est pas un dispositif médical, ne pose pas de diagnostic et ne donne jamais de conseil de dose. Suivez toujours les consignes de votre équipe médicale référente.\n\nÉditeur : Clebam\nContact : https://github.com/Clebam/neovie\n\nHébergeur de la page de présentation : GitHub, Inc., 88 Colin P. Kelly Jr. Street, San Francisco, CA 94107, États-Unis.';

  @override
  String get aboutLicences => 'Licences des logiciels libres';

  @override
  String aboutVersion(String version, String build, String commit) {
    return 'Version $version (build $build) · $commit';
  }

  @override
  String get pillTab => 'Pilulier';

  @override
  String get pillPrepareTitle => 'Préparer mon pilulier de la semaine';

  @override
  String get pillPrepareTitleShort => 'Préparer mon pilulier';

  @override
  String pillWeek(String start, String end) {
    return 'Semaine du $start au $end';
  }

  @override
  String pillChangesOn(String drug, String date) {
    return '$drug change le $date';
  }

  @override
  String get pillCurrent => 'Pilulier en cours';

  @override
  String pillCurrentWeek(String start, String end, String prepared) {
    return 'du $start au $end, préparé le $prepared';
  }

  @override
  String pillLastCell(String day, String slot) {
    return 'dernière case : $day $slot';
  }

  @override
  String get pillToCheck => 'Vérifiez votre pilulier';

  @override
  String pillToCheckChanged(int count, String drugs) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$drugs ont été modifiés',
      one: '$drugs a été modifié',
    );
    return '$_temp0 depuis sa préparation.';
  }

  @override
  String pillToCheckAdded(int count, String drugs) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$drugs ont été ajoutés',
      one: '$drugs a été ajouté',
    );
    return '$_temp0 depuis sa préparation.';
  }

  @override
  String pillToCheckStopped(int count, String drugs) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$drugs ont été arrêtés',
      one: '$drugs a été arrêté',
    );
    return '$_temp0 depuis sa préparation.';
  }

  @override
  String get pillToCheckDone => 'C’est vérifié';

  @override
  String get pillFromToday =>
      'À partir d’aujourd’hui : les jours passés ne sont pas comptés.';

  @override
  String get pillReminder => 'Rappel en fin de pilulier';

  @override
  String get pillReminderDetail => 'Une notification pour préparer le suivant';

  @override
  String get pillReminderNeedsOne =>
      'Disponible après la préparation d’un premier pilulier';

  @override
  String get pillReminderWhen => 'Quand';

  @override
  String pillReminderWhenValue(String time) {
    return 'Le jour de la dernière case, à $time';
  }

  @override
  String get pillFormatUnset => 'Format : à choisir à la première préparation';

  @override
  String pillFormatValue(String slots) {
    return 'Format · 7 jours, $slots';
  }

  @override
  String get pillFormatTwo => 'Matin et Soir';

  @override
  String get pillFormatFour => 'Matin, Midi, Soir et Coucher';

  @override
  String get pillFormatTitle => 'Format du pilulier';

  @override
  String get pillFormatQuestion => 'Combien de cases par jour ?';

  @override
  String get pillDirectionQuestion => 'Dans quel sens ?';

  @override
  String get pillDaysAcross => 'Les jours en colonnes (L M M J V S D en haut)';

  @override
  String get pillDaysDown => 'Les jours en lignes';

  @override
  String get pillDayLetters => 'L M M J V S D';

  @override
  String get pillSlotMorning => 'Matin';

  @override
  String get pillSlotMorningShort => 'Mat.';

  @override
  String get pillSlotNoon => 'Midi';

  @override
  String get pillSlotEvening => 'Soir';

  @override
  String get pillSlotNight => 'Coucher';

  @override
  String get pillSlotNightShort => 'Couch.';

  @override
  String get pillTipCalm =>
      'Préparez au calme, avec votre ordonnance sous les yeux.';

  @override
  String get pillTipBlister =>
      'Avant de sortir un médicament de sa plaquette à l’avance, vérifiez avec votre pharmacien que c’est possible. Selon votre pilulier, une plaquette découpée à la bonne taille peut y entrer.';

  @override
  String get pillTipDrawings =>
      'Les dessins des médicaments ne correspondent pas forcément à leur forme ou à leur couleur réelles.';

  @override
  String get pillToTakeOut => 'À sortir pour la semaine';

  @override
  String get pillNothing =>
      'Aucun médicament à mettre dans le pilulier cette semaine.';

  @override
  String pillStockShort(int stock, String missing) {
    return 'stock : $stock, il en manque $missing';
  }

  @override
  String pillOutside(String drugs) {
    return 'Hors pilulier (liquide, injection ou sachet) : $drugs';
  }

  @override
  String pillWrongParts(String drugs) {
    return 'Attention : pour $drugs, les boîtes enregistrées ne donnent pas la dose prévue (une boîte a peut-être été supprimée). Vérifiez la répartition dans Traitement › Planning avant de préparer le pilulier.';
  }

  @override
  String pillNoParts(String drugs) {
    return 'Attention : $drugs n’est pas dans le pilulier, Néovie ne sait pas quelles boîtes utiliser pour la dose. Ajoutez sa boîte ou vérifiez la répartition dans Traitement › Planning.';
  }

  @override
  String pillLineWrongParts(String total) {
    return 'Les boîtes ne donnent que $total : vérifiez la répartition.';
  }

  @override
  String pillStart(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Commencer ($count médicaments)',
      one: 'Commencer (1 médicament)',
    );
    return '$_temp0';
  }

  @override
  String get pillAlreadyDone => 'Déjà fait';

  @override
  String pillDrugOf(int index, int count) {
    return 'Médicament $index sur $count';
  }

  @override
  String pillPerCell(String count, String unit, String strength) {
    return '$count $unit de $strength par case';
  }

  @override
  String pillCellRead(String cell, String units) {
    return '$cell : $units';
  }

  @override
  String pillCellReadPlaced(String cell, String placed) {
    return '$cell : $placed déjà dans la case';
  }

  @override
  String pillCellReadBoth(String cell, String placed, String units) {
    return '$cell : $placed déjà dans la case, $units à ajouter';
  }

  @override
  String pillCellReadChecked(String cell) {
    return '$cell, vérifiée';
  }

  @override
  String get pillPerCellVaries =>
      'Le nombre change selon la case : suivez les dessins.';

  @override
  String pillAlreadyIn(String strengths) {
    return 'déjà dans la case ($strengths)';
  }

  @override
  String pillToAdd(String strength) {
    return 'à ajouter ($strength)';
  }

  @override
  String pillBoxDoneNextBox(String strength) {
    return '$strength fait · Dosage suivant';
  }

  @override
  String pillBoxDoneNextDrug(String strength) {
    return '$strength fait · Médicament suivant';
  }

  @override
  String pillBoxDoneCheck(String strength) {
    return '$strength fait · vérifier le pilulier';
  }

  @override
  String get pillCheckTitle => 'Vérifier mon pilulier';

  @override
  String pillCellsOf(int done, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      done,
      locale: localeName,
      other: '$done cases',
      one: '$done case',
    );
    return '$_temp0 sur $count';
  }

  @override
  String get pillChanges => 'change';

  @override
  String pillInsteadOf(String dose) {
    return 'au lieu de $dose';
  }

  @override
  String pillInsteadOfStep(String dose, String date) {
    return 'au lieu de $dose (palier du $date)';
  }

  @override
  String get pillCellChecked => 'Case vérifiée · suivante';

  @override
  String get pillDone => 'Case vérifiée · terminer';

  @override
  String get pillAllChecked => 'Tout est vérifié · terminer';

  @override
  String pillPrepared(String week) {
    return 'Pilulier préparé : $week';
  }

  @override
  String get pillNotifTitle => 'Votre pilulier se termine';

  @override
  String get pillNotifBody =>
      'Ouvrez Néovie pour préparer la semaine suivante.';

  @override
  String get pillNotifPrepare => 'Préparer';

  @override
  String get pillNotifLater => 'Plus tard';

  @override
  String get pillChannel => 'Pilulier';

  @override
  String get instructionsTitle => 'Consignes de votre équipe';

  @override
  String get instructionsEmpty =>
      'Recopiez ou importez les consignes remises par votre équipe médicale référente. Elles s’affichent quand une prise de médicaments est en retard important ou oubliée.';

  @override
  String get instructionsType => 'Saisir';

  @override
  String get instructionsModify => 'Modifier';

  @override
  String get instructionsImport => 'Importer';

  @override
  String get instructionsImportTitle => 'Importer les consignes';

  @override
  String get instructionsCheckRead =>
      'Voici le texte lu sur le document. Relisez-le et corrigez-le si besoin avant de l’enregistrer.';

  @override
  String get pdfUnreadable =>
      'Ce PDF ne s’ouvre pas : il est abîmé ou protégé par un mot de passe. Vous pouvez photographier le document à la place.';

  @override
  String get backupTooLarge =>
      'Ce fichier est trop gros pour être une sauvegarde Néovie.';

  @override
  String noPhoneApp(String phone) {
    return 'Aucune appli Téléphone n’a pu s’ouvrir. Numéro à composer : $phone';
  }

  @override
  String noEmailApp(String email) {
    return 'Aucune appli d’e-mail n’a pu s’ouvrir. Adresse : $email';
  }

  @override
  String get drugGone => 'Ce médicament a été supprimé.';

  @override
  String get intakeGone => 'Cette prise de médicaments a été supprimée.';

  @override
  String get importAccessFailed =>
      'Néovie n’a pas pu ouvrir l’appareil photo ou le fichier. Vérifiez ses autorisations dans les réglages du téléphone, ou saisissez les consignes.';

  @override
  String get documentAccessFailed =>
      'Néovie n’a pas pu ouvrir l’appareil photo ou le fichier. Vérifiez ses autorisations dans les réglages du téléphone.';

  @override
  String get instructionsNothingRead =>
      'Aucun texte n’a pu être lu sur ce document. Vous pouvez saisir les consignes.';

  @override
  String instructionsTooLong(int count, int max) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);
    final intl.NumberFormat maxNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String maxString = maxNumberFormat.format(max);

    return '$countString caractères sur $maxString. Gardez seulement les consignes utiles.';
  }

  @override
  String documentMorePages(int count) {
    return 'Seules les $count premières pages du document ont été lues.';
  }

  @override
  String get importTakePhoto => 'Prendre une photo';

  @override
  String get importTakePhotoDetail => 'de la feuille papier';

  @override
  String get importPickImage => 'Choisir une image';

  @override
  String get importPickImageDetail => 'photo déjà prise';

  @override
  String get importPickPdf => 'Choisir un PDF';

  @override
  String get importPickPdfDetail => 'reçu par e-mail ou scanné';

  @override
  String get readOnPhone =>
      'Le texte est lu sur le téléphone, rien n’est envoyé.';

  @override
  String get delaysTitle => 'Délais';

  @override
  String get delaysToValidate => 'À valider';

  @override
  String delaysValidatedOn(String date) {
    return 'Validés le $date';
  }

  @override
  String delaysChangedOn(String date) {
    return 'Modifiés le $date';
  }

  @override
  String get delaysCheckWithTeam =>
      'Ces délais sont des valeurs de départ. Vérifiez-les avec votre équipe médicale, qui peut vous en indiquer d’autres, puis validez-les ou modifiez-les avec le crayon.';

  @override
  String get delaysConfirm => 'Valider ces délais';

  @override
  String get delaysHelp => 'Que font ces délais ?';

  @override
  String get delaysHelpNote =>
      'Ces délais changent seulement l’affichage et les messages de Néovie, jamais votre traitement.';

  @override
  String get delaysReset => 'Revenir aux seuils standards';

  @override
  String get missedAfterLabel => 'Oubliée après';

  @override
  String get missedAfterValue =>
      'la moitié du temps jusqu’à la suivante (12 h au plus)';

  @override
  String get levelsExampleTitle =>
      'Voir un exemple et le rôle de chaque niveau';

  @override
  String get roleLate =>
      'Noté dans votre historique. Si les retards se répètent, vous pouvez en parler à votre équipe.';

  @override
  String get roleVeryLate =>
      'Les consignes de votre équipe sont rappelées. À signaler lors de votre prochain rendez-vous de suivi.';

  @override
  String get roleMissed =>
      'Les consignes de votre équipe sont rappelées. Ne la prenez pas sans l’avis de votre équipe.';

  @override
  String get lateAfter => '« En retard » après';

  @override
  String get veryLateAfter => '« Retard important » après';

  @override
  String get largeText => 'Grand texte';

  @override
  String get largeTextDetail =>
      'Agrandit les textes et les boutons de l’application';

  @override
  String get preview => 'Aperçu';

  @override
  String get previewIntake => '08:00 · Matin';

  @override
  String get previewDrug => 'Médicament 5 mg';

  @override
  String get previewDetail => 'soit 1 gélule de 5 mg';

  @override
  String get textSize => 'Taille du texte';

  @override
  String get phoneSizeAdds => 'Le réglage du téléphone s’ajoute à celui-ci';

  @override
  String get largeTextAskTitle => 'Agrandir le texte ?';

  @override
  String get largeTextAskText =>
      'Le texte de votre téléphone est déjà agrandi. Voulez-vous aussi agrandir celui de l’application ? Vous pourrez changer cela dans Réglages > Affichage.';

  @override
  String openingHoursRange(String opens, String closes) {
    return 'lun.–ven. $opens–$closes';
  }

  @override
  String get openingAlways => '24 h/24, 7 j/7';

  @override
  String lateDelaysSummary(String late, String veryLate) {
    return 'En retard après $late, retard important après $veryLate';
  }

  @override
  String exampleIntake(String time) {
    return 'Exemple : prise de médicaments de $time';
  }

  @override
  String get rhythmWeekdays => 'Certains jours de la semaine';

  @override
  String get rhythmEveryDay => 'Tous les jours';

  @override
  String get rhythmDays => 'Tous les … jours';

  @override
  String get rhythmMonths => 'Tous les … mois';

  @override
  String get rhythmParity => 'Les jours pairs ou impairs du mois';

  @override
  String get rhythmOddDays => 'Les jours impairs (1, 3, 5…)';

  @override
  String get rhythmEvenDays => 'Les jours pairs (2, 4, 6…)';

  @override
  String get parityHint =>
      'Le 31 et le 1er sont deux jours impairs de suite. Deux médicaments pris l’un les jours pairs, l’autre les jours impairs ne tombent jamais le même jour.';

  @override
  String everyNDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tous les $count jours',
      two: 'Un jour sur deux',
      one: 'Tous les jours',
    );
    return '$_temp0';
  }

  @override
  String everyNMonths(int count, int day) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tous les $count mois, le $day',
      one: 'Tous les mois, le $day',
    );
    return '$_temp0';
  }

  @override
  String daysWord(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'jours',
      one: 'jour',
    );
    return '$_temp0';
  }

  @override
  String get monthsWord => 'mois';

  @override
  String get firstDay => 'Premier jour';

  @override
  String fromDate(String date) {
    return 'à partir du $date';
  }

  @override
  String get monthDayHint =>
      'Le même jour chaque mois (le dernier jour du mois s’il est plus court).';

  @override
  String get untilWhen => 'Jusqu’à quand ?';

  @override
  String get noEndDate => 'Sans date de fin';

  @override
  String get endOnChoice => 'Jusqu’à une date';

  @override
  String get lastDay => 'Dernier jour';

  @override
  String get lastDayHelp =>
      'Pour un traitement de durée limitée. Après ce jour, ce médicament n’est plus à prendre et ses rappels s’arrêtent.';

  @override
  String get endBeforeStart => 'Le dernier jour est avant le premier jour.';

  @override
  String get endInPast => 'Ce jour est déjà passé.';

  @override
  String get chooseDate => 'Choisir la date';

  @override
  String get rhythmTitle => 'Rythme';

  @override
  String rhythmTitleOf(String elision, String name) {
    String _temp0 = intl.Intl.selectLogic(elision, {
      'yes': 'd’',
      'other': 'de ',
    });
    return 'Rythme $_temp0$name';
  }

  @override
  String rhythmLine(String rhythm) {
    return 'Rythme : $rhythm';
  }

  @override
  String get validate => 'Valider';

  @override
  String intakeEnded(String date) {
    return 'Terminé le $date';
  }

  @override
  String get taperTitle => 'Plan dégressif';

  @override
  String get taperEntry => 'Dose qui change par paliers';

  @override
  String get taperEntryHelp =>
      'Par exemple une dose qui baisse chaque semaine, selon votre ordonnance.';

  @override
  String get taperEdit => 'Modifier le plan';

  @override
  String get taperIntro => 'Notez les paliers de votre ordonnance.';

  @override
  String taperBefore(String dose) {
    return 'Avant le premier palier, la dose reste $dose.';
  }

  @override
  String get taperFirstDay => 'Premier jour du plan';

  @override
  String taperStep(int n) {
    return 'Palier $n';
  }

  @override
  String get taperDuring => 'Pendant';

  @override
  String taperFromOn(String date) {
    return 'à partir du $date';
  }

  @override
  String taperStepWithDose(int n, String dose) {
    return 'Palier $n · $dose';
  }

  @override
  String taperSince(String date) {
    return 'depuis le $date';
  }

  @override
  String taperUntil(String date) {
    return 'jusqu’au $date';
  }

  @override
  String get taperAddStep => 'Ajouter un palier';

  @override
  String get taperRemoveStep => 'Retirer ce palier';

  @override
  String get taperAfter => 'Après le dernier palier';

  @override
  String get taperKeep => 'Garder la dernière dose';

  @override
  String get taperStop => 'Arrêter ce médicament';

  @override
  String taperStopOn(String date) {
    return 'Arrêt le $date';
  }

  @override
  String get taperDelete => 'Supprimer le plan';

  @override
  String get taperDone => 'Valider le plan';

  @override
  String get taperDoseMissing => 'Indiquez la dose de chaque palier.';

  @override
  String taperStepLine(String date, String dose) {
    return 'dès le $date : $dose';
  }

  @override
  String taperStopLine(String date) {
    return 'dès le $date : arrêt';
  }

  @override
  String get taperBadge => 'Plan dégressif';

  @override
  String taperCurrent(int n, int total) {
    return 'Palier $n sur $total';
  }

  @override
  String get asNeededSection => 'Si besoin';

  @override
  String get fixedTimesSection => 'À heures fixes';

  @override
  String stoppedSection(int count) {
    return 'Arrêtés ($count)';
  }

  @override
  String get stoppedTag => 'Arrêté';

  @override
  String get planNext => 'Planifier le suivant';

  @override
  String get planNextDateHint =>
      'Date proposée d’après les rendez-vous précédents : vérifiez-la avec votre convocation.';

  @override
  String get clearStopped => 'Vider la liste';

  @override
  String get clearStoppedTitle => 'Vider la liste des médicaments arrêtés ?';

  @override
  String get clearStoppedText =>
      'Ils n’apparaîtront plus ici, et on ne peut pas revenir en arrière. Les prises de médicaments déjà notées restent dans l’historique.';

  @override
  String get clearStoppedConfirm => 'Vider';

  @override
  String get resumeDrug => 'Reprendre ce médicament';

  @override
  String get resumeDrugDetail =>
      'Il revient dans la liste ; vous choisirez ensuite ses horaires.';

  @override
  String get asNeededTaken => 'J’en ai pris';

  @override
  String asNeededLogTitle(String elision, String drug) {
    String _temp0 = intl.Intl.selectLogic(elision, {
      'yes': 'd’',
      'other': 'de ',
    });
    return 'Prise $_temp0$drug';
  }

  @override
  String get asNeededNone => 'Aucune prise de médicaments ce jour.';

  @override
  String asNeededDoseAt(String dose, String time) {
    return '$dose à $time';
  }

  @override
  String asNeededDayList(String list) {
    return 'Ce jour : $list';
  }

  @override
  String get asNeededNoteHint => 'Ex. : 1 comprimé, 3 par jour au maximum';

  @override
  String get asNeededTime => 'Pris à';

  @override
  String asNeededSaved(String drug, String time) {
    return '$drug : pris à $time, c’est noté.';
  }

  @override
  String get asNeededDeleteTitle => 'Supprimer cette prise de médicaments ?';

  @override
  String get asNeededRecent => 'Pris récemment';

  @override
  String get asNeededRecentNone => 'Aucune prise de médicaments notée.';

  @override
  String asNeededDayDate(String date, String time) {
    return '$date, $time';
  }

  @override
  String get howTaken => 'Comment le prenez-vous ?';

  @override
  String get takenScheduled => 'À heures fixes';

  @override
  String get takenScheduledDetail =>
      'Vous l’ajouterez ensuite à vos prises de médicaments, avec des rappels.';

  @override
  String get takenAsNeeded => 'Seulement si besoin';

  @override
  String get takenAsNeededDetail =>
      'Pas de rappel. Vous notez chaque prise de ce médicament sur l’écran du jour.';

  @override
  String get whichBox => 'Quelle boîte ?';

  @override
  String get howMany => 'Combien ?';

  @override
  String stockCovers(String date) {
    return 'Le stock suffit jusqu’à la fin du traitement, le $date.';
  }

  @override
  String splitQuestion(String elision, String drug) {
    String _temp0 = intl.Intl.selectLogic(elision, {
      'yes': 'd’',
      'other': 'de ',
    });
    return 'Les comprimés $_temp0$drug peuvent-ils être coupés en deux ?';
  }

  @override
  String get splitHelp =>
      'Vérifiez sur votre ordonnance ou demandez à votre pharmacien. Avec « Non », chaque dose est faite de comprimés entiers.';

  @override
  String get endedIntakes => 'Prises de médicaments terminées';

  @override
  String endedIntakesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count prises de médicaments terminées depuis plus d’un mois',
      one: '1 prise de médicaments terminée depuis plus d’un mois',
    );
    return '$_temp0';
  }

  @override
  String get splitScored =>
      'D’après la base des médicaments, ces comprimés sont sécables. Vérifiez sur votre ordonnance ou demandez à votre pharmacien.';

  @override
  String get instructionQuestion => 'Consigne spécifique ?';

  @override
  String get instructionInfo =>
      'À titre informatif : Néovie l’affiche telle quelle, sans la vérifier ni rien calculer.';

  @override
  String get instructionLabel => 'Consigne (facultative)';

  @override
  String get instructionLabelShort => 'Consigne';

  @override
  String get instructionHint => 'Ex. : pendant le repas';

  @override
  String get notifLastBody =>
      'Dernier rappel programmé : ouvrez Néovie pour la valider et programmer les suivants.';

  @override
  String get edit => 'Modifier';

  @override
  String get notSet => 'Non renseigné';

  @override
  String get clear => 'Effacer';

  @override
  String drugIntakesTitle(String drug) {
    return 'Quand prenez-vous $drug ?';
  }

  @override
  String get drugIntakesHelp =>
      'Cochez vos prises de médicaments et indiquez la dose prescrite : Néovie calcule combien en prendre dans chaque boîte.';

  @override
  String get drugIntakesHelpNoBox =>
      'Cochez vos prises de médicaments et indiquez la dose prescrite.';

  @override
  String proposedDoseEach(String form) {
    String _temp0 = intl.Intl.selectLogic(form, {
      'tablet': 'un comprimé',
      'gelcap': 'une gélule',
      'capsule': 'une capsule',
      'sachet': 'un sachet',
      'other': 'une unité',
    });
    return 'Dose proposée : $_temp0 de chaque dosage. Corrigez-la selon votre ordonnance et relisez bien.';
  }

  @override
  String proposedDoseOne(String form) {
    String _temp0 = intl.Intl.selectLogic(form, {
      'tablet': 'un comprimé',
      'gelcap': 'une gélule',
      'capsule': 'une capsule',
      'sachet': 'un sachet',
      'other': 'une unité',
    });
    return 'Dose proposée : $_temp0. Corrigez-la selon votre ordonnance et relisez bien.';
  }

  @override
  String get differentRhythm =>
      'Rythme différent selon la prise de médicaments';

  @override
  String get sameRhythm => 'Même rythme pour toutes les prises de médicaments';

  @override
  String get addIntakeTime => 'Ajouter une prise de médicaments';

  @override
  String get noIntakeYet =>
      'Pas encore de prise de médicaments : ajoutez-en une.';

  @override
  String get noBreakdownFound =>
      'Néovie ne trouve pas comment faire cette dose avec vos boîtes. Vérifiez-la.';

  @override
  String countDoseHint(String form) {
    String _temp0 = intl.Intl.selectLogic(form, {
      'tablet': 'comprimés',
      'gelcap': 'gélules',
      'capsule': 'capsules',
      'sachet': 'sachets',
      'other': 'unités',
    });
    return 'Pas de dosage en mg sur la boîte : la dose se compte en $_temp0.';
  }

  @override
  String get later => 'Plus tard';

  @override
  String get hide => 'Masquer';

  @override
  String get navAppointments => 'Rendez-vous';

  @override
  String get flStart => 'Démarrer avec Néovie';

  @override
  String get flSkipPresentation => 'Passer la présentation';

  @override
  String get flSkipSetup => 'Passer la configuration';

  @override
  String get flSkipHandsOn => 'Passer la prise en main';

  @override
  String get flSetupNeovie => 'Configurer Néovie';

  @override
  String get flLetsGo => 'C’est parti';

  @override
  String get flShowHow => 'Voir comment';

  @override
  String get flP1Title => 'Tout d’abord, qu’est-ce que Néovie ?';

  @override
  String get flP1Text =>
      'Un carnet de suivi pour la vie après une greffe.\nIl vous accompagne au quotidien, sur votre téléphone.\nPensé pour les patients, avec ce qui compte pour vous.';

  @override
  String get flP2Title => 'Des rappels pour ne plus oublier';

  @override
  String get flP2Text =>
      'Néovie vous prévient à l’heure de chaque prise de médicaments.\nTant que vous ne l’avez pas validée, le rappel revient.\nNotification discrète ou alarme : vous choisissez.';

  @override
  String get flP3Title => 'Votre traitement du jour, d’un coup d’œil';

  @override
  String get flP3Text =>
      'Chaque prise de médicaments, avec ce qu’il faut prendre.\nUn geste pour dire « Pris ».\nNéovie garde la trace, utile pour en parler avec votre équipe médicale.';

  @override
  String get flP4Title => 'Votre traitement en quelques secondes';

  @override
  String get flP4Text =>
      'Scannez la boîte ou photographiez l’ordonnance.\nOu saisissez-le à la main.\nNéovie calcule combien en prendre dans chaque boîte pour la dose prescrite.';

  @override
  String get flP5Title => 'Plus de panne de médicaments';

  @override
  String get flP5Text =>
      'Néovie suit votre stock de boîtes.\nIl vous prévient quand il est temps d’aller à la pharmacie.\nDe retour de la pharmacie, un geste met votre stock à jour.';

  @override
  String get flP6Title => 'Vos résultats et vos rendez-vous au même endroit';

  @override
  String get flP6Text =>
      'Les mesures qui comptent pour votre greffe : créatinine, tension, poids…\nVos rendez-vous et prises de sang, avec leurs rappels.\nVous activez seulement ce dont vous avez besoin.';

  @override
  String get flP7Title => 'Vos données restent chez vous';

  @override
  String get flP7Text =>
      'Tout est chiffré sur votre téléphone. Rien n’est envoyé.\nVos sauvegardes sont protégées par un mot de passe.\nNéovie ne donne pas de conseil médical : votre équipe médicale reste votre interlocuteur.';

  @override
  String get flT1Title => 'Maintenant, préparons Néovie pour vous';

  @override
  String get flT1Text =>
      'Quelques questions, environ 2 minutes.\nTout reste modifiable ensuite.';

  @override
  String get flTimesTitle => 'Vos horaires de prises de médicaments';

  @override
  String get flTimesDetail =>
      'Néovie prépare 4 prises de médicaments. Touchez un horaire pour le changer.';

  @override
  String get flTimesNote =>
      'Si aucun médicament n’y est lié, la prise de médicaments n’apparaît pas dans « Aujourd’hui ».';

  @override
  String get flRemindersText =>
      'Pour vous prévenir à l’heure exacte de chaque prise de médicaments, Néovie a besoin de deux autorisations d’Android.\nTouchez « Activer les rappels » : Android vous les demande l’une après l’autre.\nLes notifications ne montrent jamais le nom de vos médicaments.';

  @override
  String get flT2Title => 'Prise en main';

  @override
  String get flT2Text =>
      'Néovie est configuré.\nVoyons maintenant comment ajouter votre traitement, puis à vous de jouer.';

  @override
  String get flStepsTitle => 'Ajouter votre traitement, en 3 étapes';

  @override
  String get flStepsDetail =>
      'Le plus simple : avoir l’ordonnance sous la main.';

  @override
  String get flStep1 => '1. Photographier l’ordonnance';

  @override
  String get flStep1Detail =>
      'Néovie lit les médicaments, les doses et la durée.';

  @override
  String get flStep2 => '2. Vérifier et compter vos boîtes';

  @override
  String get flStep2Detail => 'Vous validez chaque ligne, puis votre stock.';

  @override
  String get flStep3 => '3. Cocher quand vous les prenez';

  @override
  String get flStep3Detail => 'Néovie vous le rappelle à l’heure.';

  @override
  String get flStepsNote =>
      'Pas d’ordonnance sous la main ? Vous pourrez aussi scanner une boîte ou saisir à la main.';

  @override
  String get discoveryMode => 'Mode découverte';

  @override
  String get discoveryNothingSaved =>
      'Exemple : essayez les boutons, rien n’est enregistré.';

  @override
  String get flSampleDoctor => 'Dr Exemple – ordonnance du 01/12';

  @override
  String get flSampleLine1 => 'Exemplium 5 mg : 1 gélule matin et soir';

  @override
  String get flSampleLine2 => 'Démoprax 500 mg : 2 comprimés matin et soir';

  @override
  String get flSampleDuration => 'QSP 3 mois';

  @override
  String get flSampleDrug1 => 'Exemplium 5 mg';

  @override
  String get flSampleDose1 => '1 gélule matin et soir';

  @override
  String get flSampleDrug2 => 'Démoprax 500 mg';

  @override
  String get flSampleDose2 => '2 comprimés matin et soir';

  @override
  String get flPhotoTitle => '1. Photographiez l’ordonnance';

  @override
  String get flPhotoButton => 'Prendre la photo';

  @override
  String get flPhotoExplain =>
      'Dans l’appli, ce bouton prend la photo. Vous pouvez aussi choisir une photo déjà prise ou un PDF.';

  @override
  String get flPhotoText =>
      'Posez l’ordonnance à plat, bien éclairée.\nToute la page dans le cadre, sans reflet.';

  @override
  String get flReadTitle => '2. Néovie lit l’ordonnance';

  @override
  String get flReadText =>
      'La lecture se fait sur votre téléphone. Rien n’est envoyé.\nLa photo est effacée après la lecture.\nNéovie repère chaque médicament, son dosage, les moments où le prendre et la durée (« QSP 3 mois »).';

  @override
  String get flCheckTitle => '3. Vérifiez chaque ligne';

  @override
  String get flCheckExplain =>
      'Dans l’appli, « Valider » confirme cette ligne. Vous pouvez aussi corriger le texte lu avant de valider.';

  @override
  String get flCheckExplainFlag =>
      'Quand un nombre ou une unité mérite un second regard, Néovie l’indique ici. Relisez avec l’ordonnance, corrigez si besoin, puis validez.';

  @override
  String get flCheckText =>
      'L’ordonnance reste affichée à côté de ce que Néovie a lu.\nSeules les lignes que vous validez sont enregistrées.';

  @override
  String get flBoxesTitle => '4. Vos boîtes';

  @override
  String get flBoxesLess => 'Une boîte de moins';

  @override
  String get flBoxesMore => 'Une boîte de plus';

  @override
  String get flBoxesProposed => 'Proposé d’après « QSP 3 mois »';

  @override
  String get flBoxesExplainMore =>
      'Dans l’appli, ce bouton ajoute une boîte à votre stock.';

  @override
  String get flBoxesExplainLess =>
      'Dans l’appli, ce bouton retire une boîte de votre stock.';

  @override
  String get flBoxesExplainScan =>
      'Dans l’appli, ce bouton lit le code carré de la boîte : le nom et le dosage se remplissent seuls.';

  @override
  String get flBoxesText =>
      'Néovie propose un nombre de boîtes d’après la durée de l’ordonnance.\nCorrigez-le selon les boîtes que vous avez.\nUne boîte d’un autre dosage ? Scannez-la.';

  @override
  String get flTickTitle => '5. Cochez quand vous les prenez';

  @override
  String get flTickTaken => 'Validée à 08:00';

  @override
  String get flTickExplain =>
      'Dans l’appli, ce bouton note l’heure de la prise de médicaments.';

  @override
  String get flTickText =>
      'À l’heure prévue, Néovie vous le rappelle.\nTouchez « J’ai pris mes médicaments » quand c’est fait.';

  @override
  String get flFirstTitle => 'À vous : ajoutons votre premier médicament';

  @override
  String get flFirstDetail => 'Prenez une boîte ou votre ordonnance.';

  @override
  String get flWayScan => 'Scanner une boîte';

  @override
  String get flWayScanDetail => 'Un médicament à la fois';

  @override
  String get flWayPrescription => 'Photographier l’ordonnance';

  @override
  String get flWayPrescriptionDetail => 'Plusieurs médicaments d’un coup';

  @override
  String get flWayManual => 'Saisir à la main';

  @override
  String flDayAdded(int count, String drugs) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$drugs sont ajoutés.',
      one: '$drugs est ajouté.',
    );
    return '$_temp0';
  }

  @override
  String get flDayTitle => 'Vérifiez votre traitement';

  @override
  String get flDayDetail =>
      'Relisez-le avant que les rappels démarrent. Touchez une carte pour corriger.';

  @override
  String flDayHidden(String names) {
    return '$names n’apparaissent pas : aucun médicament n’y est lié.';
  }

  @override
  String flDayHiddenOne(String name) {
    return '$name n’apparaît pas : aucun médicament n’y est lié.';
  }

  @override
  String get flAddAnother => 'Ajouter un autre médicament';

  @override
  String get flContactsTitle => 'Vos contacts utiles';

  @override
  String get flContactsDetail => 'Pour les appeler en un geste depuis Néovie.';

  @override
  String get flContactTeamDetail => 'Centre de greffe, jour et nuit';

  @override
  String get flContactPharmacyDetail =>
      'Pour vérifier qu’un médicament est en stock';

  @override
  String get flContactsNote =>
      'Médecin traitant, personne à prévenir et infos d’urgence : à compléter quand vous voulez dans Réglages > Mon suivi.';

  @override
  String get flAdd => 'Ajouter';

  @override
  String get onboardingNext => 'Suivant';

  @override
  String get onboardingSkip => 'Passer';

  @override
  String get onboardingWelcomeText =>
      'Néovie vous aide à suivre votre traitement après votre greffe, jour après jour.';

  @override
  String onboardingProgress(int current, int total) {
    return 'Étape $current sur $total';
  }

  @override
  String get modulesTitle => 'Ce que vous voulez utiliser';

  @override
  String get modulesDetail =>
      'Vous pourrez changer d’avis à tout moment dans Réglages > Modules.';

  @override
  String get moduleIntakes => 'Prises de médicaments';

  @override
  String get moduleIntakesDetail =>
      'Vos médicaments et leurs rappels. Toujours actif.';

  @override
  String get moduleTracking => 'Suivi';

  @override
  String get moduleTrackingDetail =>
      'Résultats d’analyses et constantes (poids, tension…).';

  @override
  String get moduleAppointments => 'Rendez-vous';

  @override
  String get moduleAppointmentsDetail =>
      'Consultations et prises de sang, avec leurs rappels.';

  @override
  String get moduleBoxes => 'Boîtes et renouvellement';

  @override
  String get moduleBoxesDetail =>
      'Stock de vos boîtes et rappel avant d’aller à la pharmacie.';

  @override
  String get modulesOffNote =>
      'Désactiver un module masque ses écrans et ses rappels. Vos données sont gardées.';

  @override
  String get onboardingRemindersTitle => 'Rappels de prises de médicaments';

  @override
  String get onboardingEnableReminders => 'Activer les rappels';

  @override
  String get stepTreatment => 'Mon traitement';

  @override
  String get stepTreatmentDetail =>
      'Ajoutez un premier médicament, puis ses horaires.';

  @override
  String get stepTeam => 'Équipe médicale référente';

  @override
  String get stepTeamDetail => 'Pour l’appeler en un geste en cas de besoin.';

  @override
  String get stepPharmacy => 'Ma pharmacie';

  @override
  String get stepPharmacyDetail =>
      'Pour l’appeler en cas de besoin, par exemple pour vérifier qu’un médicament est en stock.';

  @override
  String get stepEmergency => 'En cas d’urgence';

  @override
  String get stepEmergencyDetail => 'Greffe, allergies, personne à prévenir.';

  @override
  String get stepDone => 'Fait';

  @override
  String get addIntakeNow => 'Ajouter un horaire';

  @override
  String get noIntakeTag => 'Pas encore d’horaire · Ajouter';

  @override
  String drugsWithoutIntakeTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count médicaments sans horaire',
      one: '1 médicament sans horaire',
    );
    return '$_temp0';
  }

  @override
  String get drugsWithoutIntakeText =>
      'Sans horaire : pas de rappel, ni de ligne sur cet écran.';

  @override
  String get toCompleteTitle => 'À compléter';

  @override
  String get settingsModules => 'Modules';

  @override
  String get replayIntro => 'Relancer le premier lancement';

  @override
  String get emergencyTitle => 'En cas d’urgence';

  @override
  String get emergencyTransplanted => 'Greffe';

  @override
  String emergencyTransplantedOrgan(String organs) {
    return 'Greffe de $organs';
  }

  @override
  String emergencySince(String date) {
    return 'depuis le $date';
  }

  @override
  String get emergencyEmpty =>
      'Rien n’est encore renseigné. Le traitement et l’équipe médicale référente sont repris automatiquement.';

  @override
  String get emergencyFill => 'Remplir';

  @override
  String get emergencyTreatment => 'Traitement actuel';

  @override
  String get emergencyNoTreatment => 'Aucune prise de médicaments programmée';

  @override
  String get emergencyAllergies => 'Allergies et intolérances';

  @override
  String get emergencyAllergiesHint => 'Exemple : pénicilline';

  @override
  String get emergencyBloodGroup => 'Groupe sanguin';

  @override
  String get emergencyInstructions => 'Consignes de mon centre';

  @override
  String get emergencyInstructionsHint =>
      'Recopiez ce que votre centre de greffe vous a remis';

  @override
  String get emergencyContact => 'Personne à prévenir';

  @override
  String get emergencyContactName => 'Personne à prévenir (nom)';

  @override
  String get emergencyContactPhone => 'Téléphone de la personne à prévenir';

  @override
  String emergencyUpdated(String date) {
    return 'Mis à jour le $date';
  }

  @override
  String get emergencyOpenAndroid => 'Ouvrir Android';

  @override
  String get emergencyAndroidPath =>
      'Dans Android : Paramètres > Sécurité et urgence > Informations médicales (le chemin varie selon le téléphone).';

  @override
  String emergencyTeamLine(String phone) {
    return 'Équipe médicale référente : $phone';
  }

  @override
  String get emergencyEditHint =>
      'Tout est facultatif. Le traitement et l’équipe médicale référente sont repris de l’application.';

  @override
  String get emergencyTransplantDate => 'Date de la greffe';

  @override
  String get emergencyCentre => 'Centre de greffe';

  @override
  String get emergencyCentreHint => 'Hôpital et service';

  @override
  String get settingsAdvice => 'Conseils pratiques';

  @override
  String get adviceSummary => 'Imprévus, pharmacie, voyage';

  @override
  String get adviceIntro =>
      'Quelques habitudes simples pour ne jamais manquer une prise de médicaments.';

  @override
  String get adviceDailyTitle => 'Au quotidien';

  @override
  String get adviceDailyTips =>
      'Prenez vos médicaments à heure fixe.\nAssociez chaque prise de médicaments à un geste habituel, comme le petit-déjeuner.\nGardez quelques doses sur vous, dans leur boîte d’origine.\nRangez vos médicaments au sec et au frais.\nUn pilulier aide une fois le traitement stable.\nDemandez conseil avant tout autre médicament ou complément.\nVoyez avec votre équipe médicale les aliments déconseillés, voire interdits, avec vos médicaments.\nLavez-vous souvent les mains.';

  @override
  String get advicePharmacyTitle => 'Pharmacie et ordonnance';

  @override
  String get advicePharmacyTips =>
      'Renouvelez quelques jours avant la fin du stock.\nChoisissez une pharmacie habituelle et présentez-lui votre traitement.\nGardez une photo de votre ordonnance en cours.\nDemandez la nouvelle ordonnance avant qu’elle expire.\nUne boîte manque ? Appelez la pharmacie le jour même.';

  @override
  String get adviceTravelTitle => 'En voyage';

  @override
  String get adviceTravelTips =>
      'Emportez le double de médicaments nécessaires.\nEn avion, gardez-les en cabine, répartis dans deux sacs.\nEmportez l’ordonnance et la liste de vos médicaments.\nRepérez un centre de greffe près de votre destination.\nDécalage horaire : demandez à votre équipe comment décaler vos prises de médicaments.\nVérifiez que votre assurance couvre les soins et le rapatriement.\nParlez de votre voyage à votre équipe avant de partir.';

  @override
  String get adviceReadyTitle => 'Être prêt en cas d’imprévu';

  @override
  String get adviceFooter =>
      'Ces conseils sont généraux. Les consignes de votre équipe médicale référente passent toujours en premier.';

  @override
  String get scanCountTitle => 'Combien de boîtes avez-vous ?';

  @override
  String scanBoxesTitle(String elision, String drug) {
    String _temp0 = intl.Intl.selectLogic(elision, {
      'yes': 'd’',
      'other': 'de ',
    });
    return 'Vos boîtes $_temp0$drug';
  }

  @override
  String get scanBoxesHelp =>
      'Vous pouvez scanner d’autres dosages ou continuer.';

  @override
  String get scanAnother => 'Scanner un autre dosage';

  @override
  String scanOtherDrug(String drug) {
    return 'Cette boîte est un autre médicament ($drug). Ajoutez-le ensuite, séparément.';
  }

  @override
  String boxOfUnits(int size, String units) {
    return 'boîte de $size $units';
  }

  @override
  String boxesWord(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'boîtes',
      one: 'boîte',
    );
    return '$_temp0';
  }

  @override
  String boxesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count boîtes',
      one: '1 boîte',
    );
    return '$_temp0';
  }

  @override
  String stockSummary(
    String boxes,
    String elision,
    String drug,
    int size,
    String sizeUnits,
    int total,
    String totalUnits,
  ) {
    String _temp0 = intl.Intl.selectLogic(elision, {
      'yes': 'd’',
      'other': 'de ',
    });
    return '$boxes $_temp0$drug de $size $sizeUnits = $total $totalUnits en stock';
  }

  @override
  String proposedDoseNext(String form) {
    String _temp0 = intl.Intl.selectLogic(form, {
      'tablet': 'un comprimé',
      'gelcap': 'une gélule',
      'capsule': 'une capsule',
      'sachet': 'un sachet',
      'other': 'une unité',
    });
    return 'Au prochain écran, Néovie propose $_temp0 de chaque dosage : à corriger selon votre ordonnance.';
  }

  @override
  String get scanBox => 'Scanner la boîte';

  @override
  String get scanBoxShort => 'Scanner';

  @override
  String get scanTitle => 'Scanner une boîte';

  @override
  String get scanTorch => 'Lampe';

  @override
  String get scanHint =>
      'Placez le petit carré noir et blanc ou le code-barres de la boîte dans le cadre.';

  @override
  String get scanUnknown =>
      'Ce produit n’est pas dans la base des médicaments (complément alimentaire, parapharmacie…). Associez-le à un produit de votre liste.';

  @override
  String get scanGaveUp =>
      'Le code n’a pas pu être lu. Rapprochez-vous, allumez la lampe, ou saisissez le médicament à la main (nom et dosage).';

  @override
  String get scanRetry => 'Réessayer';

  @override
  String get scanTypeInstead => 'Saisir à la main';

  @override
  String get scanNoCamera =>
      'Néovie n’a pas accès à l’appareil photo. Autorisez-le dans les paramètres d’Android, ou saisissez le médicament à la main (nom et dosage).';

  @override
  String get scanCameraError =>
      'L’appareil photo n’a pas pu s’ouvrir. Saisissez le médicament à la main (nom et dosage).';

  @override
  String get scanFoundTitle => 'Boîte reconnue';

  @override
  String scanExpiry(String date) {
    return 'Péremption indiquée sur la boîte : $date';
  }

  @override
  String get scanCheck => 'Vérifiez que c’est bien la boîte en main.';

  @override
  String get scanUse => 'Utiliser';

  @override
  String get scanMismatchTitle => 'Ce n’est pas la même boîte';

  @override
  String scanMismatchText(String scanned, String expected) {
    return 'La boîte scannée est $scanned, pas $expected. Vérifiez sur votre ordonnance ou demandez à votre pharmacien.';
  }

  @override
  String get scanMismatchKeep => 'Ajouter quand même';

  @override
  String get readPrescription => 'Lire une ordonnance';

  @override
  String get readLabReport => 'Lire un compte rendu d’analyses';

  @override
  String get readAppointment => 'Scanner une convocation';

  @override
  String get reviewNeedTime => 'Indiquez l’heure du rendez-vous.';

  @override
  String get reviewPastDate => 'Date passée : corrigez-la avec le document.';

  @override
  String get reportProblem => 'Signaler un problème';

  @override
  String get reportHint => 'Que s’est-il passé ? Qu’attendiez-vous ?';

  @override
  String get reportAttachScreen => 'Joindre une capture de cet écran';

  @override
  String get reportSaved =>
      'Signalement enregistré. Envoyez-le depuis Réglages › Signaler un problème.';

  @override
  String get reportsSummary => 'Décrire un souci et l’envoyer au développeur';

  @override
  String get reportsHelp =>
      'Chaque signalement est gardé sur ce téléphone. Envoyez-les quand vous voulez avec le bouton ci-dessous (e-mail, messagerie…). Une capture peut montrer vos données de santé : choisissez à qui vous l’envoyez.';

  @override
  String get reportButtonSetting => 'Bouton sur tous les écrans';

  @override
  String get reportButtonSettingDetail =>
      'Petit bouton à gauche de l’écran pour signaler sur le moment';

  @override
  String reportsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count signalements à envoyer',
      one: '1 signalement à envoyer',
      zero: 'Aucun signalement à envoyer',
    );
    return '$_temp0';
  }

  @override
  String get reportsShare => 'Envoyer les signalements';

  @override
  String get reportsShareSubject => 'Néovie – signalements';

  @override
  String get reportsDelete => 'Supprimer tous les signalements';

  @override
  String get flagRelativeDate =>
      'Date écrite « demain » ou « aujourd’hui » : comptée à partir d’aujourd’hui, vérifiez-la';

  @override
  String get flagFarFuture => 'Date dans plus de deux ans';

  @override
  String get fastingNote => 'À jeun (lu sur la convocation)';

  @override
  String get readDocumentPrivacy =>
      'La lecture se fait sur votre téléphone. Rien n’est envoyé.';

  @override
  String get readTakePhoto => 'Prendre une photo';

  @override
  String get readPickPhoto => 'Choisir une photo';

  @override
  String get readPickPdf => 'Importer un PDF';

  @override
  String get reviewReading => 'Lecture du document…';

  @override
  String get reviewReadFailed =>
      'Le document n’a pas pu être lu. Essayez une photo plus nette, bien éclairée, document à plat.';

  @override
  String get reviewWarning =>
      'Vérifiez chaque valeur avec le document : la lecture automatique peut se tromper.';

  @override
  String get reviewHideDocument => 'Masquer le document';

  @override
  String get reviewShowDocument => 'Afficher le document';

  @override
  String get reviewSampleDate => 'Date du prélèvement';

  @override
  String get reviewPrescriptionDate => 'Date de l’ordonnance';

  @override
  String get reviewNothingFound =>
      'Rien n’a été reconnu. Les lignes lues sont ci-dessous ; vous pouvez saisir les valeurs à la main.';

  @override
  String get reviewNothingRead =>
      'Rien n’a été reconnu. Vous pouvez saisir les valeurs à la main.';

  @override
  String reviewUnread(int count) {
    return 'Lignes non comprises ($count)';
  }

  @override
  String get reviewValidateAll => 'Tout valider';

  @override
  String get reviewValidateAllTitle => 'Tout valider ?';

  @override
  String get reviewValidateAllText =>
      'Avez-vous comparé chaque valeur au document ?';

  @override
  String reviewValidateAllBlocked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count valeurs restent à corriger avant de pouvoir les valider.',
      one: '1 valeur reste à corriger avant de pouvoir la valider.',
    );
    return '$_temp0';
  }

  @override
  String reviewSave(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Enregistrer ($count)',
      zero: 'Enregistrer',
    );
    return '$_temp0';
  }

  @override
  String reviewSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count éléments enregistrés',
      one: '1 élément enregistré',
    );
    return '$_temp0';
  }

  @override
  String reviewAsRead(String text) {
    return 'Lu : $text';
  }

  @override
  String reviewUseHint(String value) {
    return 'Corriger en $value ?';
  }

  @override
  String get reviewValidated => 'Validé';

  @override
  String get reviewValidate => 'Valider';

  @override
  String get reviewValue => 'Valeur';

  @override
  String get reviewUnit => 'Unité';

  @override
  String get reviewDrugName => 'Médicament';

  @override
  String get reviewStrength => 'Dosage de la boîte';

  @override
  String get reviewDrugOnly =>
      'Ajouté sans horaire : créez ses prises de médicaments dans Traitement › Planning.';

  @override
  String reviewDuration(int days) {
    return 'Durée lue : $days jours (pour information)';
  }

  @override
  String get reviewNeedValue => 'Saisissez la valeur.';

  @override
  String get reviewNeedUnit => 'Choisissez l’unité.';

  @override
  String get reviewImpossible =>
      'Valeur impossible : corrigez-la avec le document.';

  @override
  String get reviewNeedName => 'Saisissez le nom.';

  @override
  String get momentMorning => 'Matin';

  @override
  String get momentNoon => 'Midi';

  @override
  String get momentEvening => 'Soir';

  @override
  String get momentBedtime => 'Coucher';

  @override
  String get flagUnknownUnit => 'Unité non lue ou inconnue pour cette analyse';

  @override
  String get flagImpossible =>
      'Valeur impossible pour cette analyse : virgule perdue ou chiffre en trop ?';

  @override
  String get flagConfusable => 'Un caractère a pu être mal lu (0/O, 1/l, 5/S)';

  @override
  String get flagFutureDate => 'date dans le futur';

  @override
  String get flagOldDate => 'ordonnance de plus d’un an';

  @override
  String get flagNotInDatabase => 'Médicament absent de la base';

  @override
  String get flagApproximateName => 'Nom approché : vérifiez l’orthographe';

  @override
  String get flagUnknownStrength => 'Ce dosage n’existe pas pour ce médicament';

  @override
  String get flagFormMismatch => 'Forme différente de celle de la base';

  @override
  String get flagUnusualDose => 'Vérifiez le nombre et l’unité';

  @override
  String get flagNotWholeUnits =>
      'La dose ne tombe pas en unités entières (ou en demis pour un comprimé sécable)';

  @override
  String get flagTooManyIntakes => 'Plus de 6 prises de médicaments par jour';

  @override
  String get flagImpossibleTime => 'Heure impossible';

  @override
  String get flagLongDuration => 'Durée de plus d’un an';

  @override
  String get flagTimesMissing => 'Horaires non indiqués';

  @override
  String get flagSomeDaysOnly => 'Seulement certains jours';

  @override
  String get flagConflict =>
      'Cette ligne de l’ordonnance se contredit : choisissez ce qui correspond à votre ordonnance.';

  @override
  String get flagTapering =>
      'La dose change dans le temps (paliers) : vous pourrez saisir les paliers après l’enregistrement.';

  @override
  String get reviewChoose => 'Propositions :';

  @override
  String get reviewNeedChoice => 'Choisissez une proposition';

  @override
  String get reviewAsNeeded =>
      'Pris si besoin : pas de rappel, vous le notez quand vous le prenez.';

  @override
  String reviewAnnounced(int announced, int read) {
    return '$announced médicaments annoncés sur l’ordonnance, $read lus : vérifiez qu’aucun ne manque.';
  }

  @override
  String get taperAskTitle => 'Dose par paliers';

  @override
  String taperAskText(String elision, String drug) {
    String _temp0 = intl.Intl.selectLogic(elision, {
      'yes': 'd’',
      'other': 'de ',
    });
    return 'La dose $_temp0$drug change dans le temps (paliers). Voulez-vous saisir les paliers maintenant ? Néovie ne les lit pas sur l’ordonnance.';
  }

  @override
  String get taperAskEnter => 'Saisir les paliers';

  @override
  String get prescriptionBoxesTitle => 'Vos boîtes';

  @override
  String get boxSizeMissing =>
      'À compléter : sans ce nombre, cette boîte n’est pas comptée.';

  @override
  String get boxSizeMissingTitle => 'Unités par boîte à compléter';

  @override
  String boxSizeMissingText(String boxes) {
    return '$boxes : sans le nombre d’unités par boîte, Néovie ne peut pas suivre ce qu’il vous reste.';
  }

  @override
  String get boxSizeMissingFill => 'Compléter';

  @override
  String get boxSizeMissingSkip => 'Enregistrer sans';

  @override
  String get daysAskTitle => 'Pour combien de temps ?';

  @override
  String get daysAskText =>
      'Néovie n’a pas trouvé la durée sur l’ordonnance (« QSP… »). Elle sert à estimer vos boîtes. Pour combien de temps est-elle faite ?';

  @override
  String get daysAskOneMonth => '1 mois';

  @override
  String get daysAskThreeMonths => '3 mois';

  @override
  String get daysAskSixMonths => '6 mois';

  @override
  String get daysAskUnknown => 'Je ne sais pas (je compterai mes boîtes)';

  @override
  String get prescriptionBoxesCountHelp =>
      'Comptez les boîtes que vous avez chez vous et indiquez-les ci-dessous, ou scannez une boîte.';

  @override
  String prescriptionBoxesHelp(int days) {
    return 'Néovie propose un nombre de boîtes d’après l’ordonnance ($days jours de traitement). Corrigez-le selon les boîtes que vous avez, ou scannez une boîte.';
  }

  @override
  String get flTreatmentOk => 'C’est bon, mon traitement est juste';

  @override
  String get planDay => 'Jour';

  @override
  String get planWeek => 'Semaine';

  @override
  String get planMonth => '30 jours';

  @override
  String get planPreviousPeriod => 'Période précédente';

  @override
  String get planNextPeriod => 'Période suivante';

  @override
  String planRange(String from, String to) {
    return 'Du $from au $to';
  }

  @override
  String get planNoFixedTime => 'Sans heure fixe';

  @override
  String get planAsNeeded => 'si besoin';

  @override
  String get planNothing => 'Aucun médicament à prendre ce jour-là.';

  @override
  String get planEveryDay => 'tous les jours';

  @override
  String planChangeOn(String date, String dose) {
    return '$date → $dose';
  }

  @override
  String get planDoseDown => 'Dose en baisse';

  @override
  String get planDoseUp => 'Dose en hausse';

  @override
  String get historyTitle => 'Historique';

  @override
  String get historyCalendar => 'Calendrier';

  @override
  String get historyEvents => 'Événements notables';

  @override
  String get historyShowAsNeeded =>
      'Afficher les prises de médicaments si besoin';

  @override
  String get historyPreviousMonth => 'Mois précédent';

  @override
  String get historyNextMonth => 'Mois suivant';

  @override
  String get historyLegendOk => 'Tout à l’heure';

  @override
  String get historyLegendLate => 'Retard ou reporté';

  @override
  String get historyLegendMissed => 'Oubli ou non validé';

  @override
  String historyMonthSummary(int ok, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      ok,
      locale: localeName,
      other: '$ok jours',
      one: '1 jour',
      zero: 'Aucun jour',
    );
    return '$_temp0 sur $total sans souci';
  }

  @override
  String historyMissedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count oublis',
      one: '1 oubli',
    );
    return '$_temp0';
  }

  @override
  String historyLateCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count retards',
      one: '1 retard',
    );
    return '$_temp0';
  }

  @override
  String get historyNothingDue =>
      'Aucune prise de médicaments prévue ce jour-là.';

  @override
  String get historyNoEvent => 'Aucun événement notable pour l’instant.';

  @override
  String historyTakenLate(String time, String delay) {
    return 'Validée à $time, $delay de retard';
  }

  @override
  String historyAsNeeded(String dose, String time) {
    return 'Si besoin · $dose à $time';
  }

  @override
  String get adviceDailySummary =>
      'Heure fixe, geste habituel, doses sur vous…';

  @override
  String get advicePharmacySummary =>
      'Renouveler à temps, pharmacie habituelle…';

  @override
  String get adviceTravelSummary => 'Le double de médicaments, en cabine…';

  @override
  String adviceReadyDone(int done, int total) {
    return '$done sur $total faits';
  }

  @override
  String get adviceReadyEmergency => 'Vos infos d’urgence';

  @override
  String get adviceReadyNumbers =>
      'Les numéros de votre équipe et de votre pharmacie';

  @override
  String get adviceReadyReminders => 'Les rappels autorisés sur le téléphone';

  @override
  String get adviceReadyBackup => 'Une sauvegarde de Néovie';

  @override
  String adviceReadyBackupOn(String date) {
    return 'Dernière sauvegarde le $date';
  }

  @override
  String get adviceReadyRelative =>
      'Dites à un proche où sont vos médicaments.';

  @override
  String get adviceDone => 'Fait';

  @override
  String get adviceFill => 'Remplir';

  @override
  String get adviceAdd => 'Ajouter';

  @override
  String get adviceCheck => 'Vérifier';

  @override
  String get adviceBackup => 'Sauvegarder';

  @override
  String emergencyTransplantedOn(String date) {
    return 'le $date';
  }

  @override
  String get emergencyAndroidFill => 'Remplir les infos médicales d’Android';

  @override
  String get emergencyAndroidWhy =>
      'Les secours les lisent sans déverrouiller le téléphone. Néovie ne peut pas les écrire : copiez chaque champ, puis collez-le dans Android.';

  @override
  String get emergencyFieldTreatment => 'Traitements médicamenteux';

  @override
  String get emergencyFieldAllergies => 'Allergies';

  @override
  String get emergencyFieldConditions => 'Maladies';

  @override
  String get emergencyFieldBlood => 'Groupe sanguin';

  @override
  String get emergencyCopyField => 'Copier';

  @override
  String emergencyCopiedOn(String date) {
    return 'Copié le $date';
  }

  @override
  String emergencyToRecopy(String date) {
    return 'Changé depuis la copie du $date : à recopier';
  }

  @override
  String get emergencyConditionsOptional =>
      'Facultatif : ajoutez-le à ce que vous avez déjà écrit.';

  @override
  String emergencyBloodPick(String group) {
    return '$group (à choisir dans la liste d’Android)';
  }

  @override
  String get emergencyLockScreen =>
      'Pour l’écran verrouillé : en bas de l’écran Android, « Modifier le paramètre ». N’y mettez que ce qui aide les secours.';

  @override
  String get emergencyAfterHoursLabel => 'Nuit et week-end';

  @override
  String get emergencyNotFilled => 'Non renseigné';

  @override
  String emergencyFieldCopied(String field) {
    return '$field copié';
  }

  @override
  String get flSnipBox5 => '2 gélules de 5 mg';

  @override
  String get flSnipBox1 => '2 gélules de 1 mg';

  @override
  String get flSnipScanned => 'Exemplium 5 mg · 30 gélules, reconnu';

  @override
  String get flSnipRenewTitle => 'Boîte à renouveler';

  @override
  String get flSnipRenewLine => 'Exemplium 5 mg : il reste environ 5 jours';

  @override
  String get flSnipCreatinine => 'Créatinine';

  @override
  String get flSnipAppointment => 'Rendez-vous le 14/01/2027 à 09:30';

  @override
  String get flSnipEncrypted => 'Chiffré sur ce téléphone';

  @override
  String get flSnipNothingSent => 'Rien n’est envoyé';

  @override
  String get flSnipBackupPassword => 'Sauvegardes protégées par mot de passe';

  @override
  String get flSnipRenewNotif =>
      'Fin du stock estimée : 16/12. Pensez à l’ordonnance et à la pharmacie.';

  @override
  String get emergencyToCopyAgain => 'Infos d’urgence à recopier dans Android';

  @override
  String get emergencyCopyAgain => 'Recopier';

  @override
  String get navTreatment => 'Traitement';

  @override
  String get treatmentPlanning => 'Planning';

  @override
  String get planAsNeededLong => 'Si besoin';

  @override
  String appointmentInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dans $count jours',
      one: 'Demain',
      zero: 'Aujourd’hui',
    );
    return '$_temp0';
  }

  @override
  String pastAppointmentsCount(int count) {
    return 'Rendez-vous passés ($count)';
  }

  @override
  String get resultsDone => 'Résultats traités';

  @override
  String get resultsToEnter => 'Saisir les résultats';

  @override
  String get stepPlaces => 'Vos lieux de soins';

  @override
  String get stepPlacesDetail =>
      'Hôpital, laboratoire : à choisir en un geste pour un rendez-vous, avec l’itinéraire';

  @override
  String get carePlaces => 'Mes lieux de soins';

  @override
  String get carePlacesDetail =>
      'Hôpital, laboratoire, cabinet : proposés pour vos rendez-vous';

  @override
  String get carePlacesEmpty =>
      'Aucun lieu pour l’instant. Les lieux tapés dans un rendez-vous s’ajoutent aussi ici.';

  @override
  String get addCarePlace => 'Ajouter un lieu';

  @override
  String get editCarePlace => 'Lieu de soins';

  @override
  String get carePlaceName => 'Nom (ex. CHU · Hôpital de jour)';

  @override
  String get carePlaceAddress => 'Adresse (facultatif)';

  @override
  String get carePlaceAddressHint =>
      'Pour « Itinéraire » : l’adresse est envoyée à l’appli de cartes seulement quand vous touchez le bouton.';

  @override
  String get directions => 'Itinéraire';

  @override
  String get directionsFailed => 'Aucune appli de cartes n’a pu s’ouvrir.';

  @override
  String get appointmentSheet => 'Rendez-vous';

  @override
  String get appointmentGone => 'Ce rendez-vous n’existe plus.';

  @override
  String get appointmentNote => 'Note';

  @override
  String get appointmentHasNote => 'Avec une note';

  @override
  String intakeOfDay(String day) {
    return 'Prise de médicaments du $day';
  }

  @override
  String intakeOfYesterday(String day) {
    return 'Prise de médicaments d’hier, $day';
  }

  @override
  String intakeOfTomorrow(String day) {
    return 'Prise de médicaments de demain, $day';
  }

  @override
  String get yesterday => 'Hier';

  @override
  String get dayBeforeYesterday => 'Avant-hier';

  @override
  String get tomorrow => 'Demain';

  @override
  String get dayAfterTomorrow => 'Après-demain';

  @override
  String daysAgo(int count) {
    return 'Il y a $count jours';
  }

  @override
  String relativeInDays(int count) {
    return 'Dans $count jours';
  }

  @override
  String get appointmentToday => 'Rendez-vous aujourd’hui';

  @override
  String get pulseOptional => 'Pouls (facultatif)';

  @override
  String get notifView => 'Voir';

  @override
  String reportsSentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count déjà envoyés',
      one: '1 déjà envoyé',
    );
    return '$_temp0';
  }

  @override
  String get reportsShareDetail => 'En un seul fichier zip';

  @override
  String get reportsSave => 'Enregistrer sur le téléphone';

  @override
  String get reportsSaveDetail =>
      'Tous les signalements en un fichier zip, dans le dossier de votre choix (par exemple Download)';

  @override
  String get reportsSaved => 'Fichier enregistré';

  @override
  String get reportsResend => 'Renvoyer les signalements déjà envoyés';

  @override
  String get reportsDeleteSent => 'Supprimer les signalements envoyés';

  @override
  String timeWithHome(String time, String homeTime, String city) {
    return '$time ($homeTime $city)';
  }

  @override
  String ofCity(String form, String city) {
    String _temp0 = intl.Intl.selectLogic(form, {
      'vowel': 'd’$city',
      'masculine': 'du $city',
      'islands': 'des $city',
      'feminine': 'de la $city',
      'region': 'de la $city',
      'island': 'de l’$city',
      'other': 'de $city',
    });
    return '$_temp0';
  }

  @override
  String atCity(String form, String city) {
    String _temp0 = intl.Intl.selectLogic(form, {
      'masculine': 'au $city',
      'islands': 'aux $city',
      'feminine': 'à la $city',
      'region': 'en $city',
      'island': 'à l’$city',
      'other': 'à $city',
    });
    return '$_temp0';
  }

  @override
  String get zoneNoticeTitle => 'Vous avez changé de fuseau horaire';

  @override
  String zoneNoticeText(String ofCity) {
    return 'Vos rappels restent à l’heure $ofCity. Touchez pour choisir.';
  }

  @override
  String get zoneChannel => 'Changement de fuseau horaire';

  @override
  String zoneBanner(String ofCity) {
    return 'Rappels à l’heure $ofCity.';
  }

  @override
  String get zoneChange => 'Changer';

  @override
  String get zoneQuestion => 'À quelle heure voulez-vous vos rappels ?';

  @override
  String zoneKeep(String ofCity) {
    return 'Garder l’heure $ofCity';
  }

  @override
  String get zoneLocal => 'Prendre l’heure locale';

  @override
  String zoneTimesHere(String times) {
    return '$times ici';
  }

  @override
  String zoneAlreadyPast(int count, String times) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Les prises de médicaments de $times sont déjà passées.',
      one: 'La prise de médicaments de $times est déjà passée.',
    );
    return '$_temp0';
  }

  @override
  String get lostPhotoTitle => 'Votre photo a été retrouvée';

  @override
  String lostPhotoText(String use) {
    String _temp0 = intl.Intl.selectLogic(use, {
      'prescription':
          'Néovie s’est fermée pendant la photo de votre ordonnance.',
      'labReport': 'Néovie s’est fermée pendant la photo de votre compte rendu d’analyses.',
      'appointment':
          'Néovie s’est fermée pendant la photo de votre convocation.',
      'other':
          'Néovie s’est fermée pendant la photo des consignes de votre équipe.',
    });
    return '$_temp0';
  }

  @override
  String get lostPhotoDelete => 'Supprimer la photo';

  @override
  String get zoneFollowTeam => 'Suivez les consignes de votre équipe.';
}
