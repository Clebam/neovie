import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('fr')];

  /// Application name
  ///
  /// In fr, this message translates to:
  /// **'Néovie'**
  String get appTitle;

  /// Tagline
  ///
  /// In fr, this message translates to:
  /// **'Tant de jours à vivre, chaque jour à suivre'**
  String get slogan;

  /// Medical disclaimer
  ///
  /// In fr, this message translates to:
  /// **'Cette application ne remplace pas l’avis de votre équipe médicale référente.'**
  String get medicalDisclaimer;

  /// No description provided for @navToday.
  ///
  /// In fr, this message translates to:
  /// **'Aujourd’hui'**
  String get navToday;

  /// No description provided for @navIntakes.
  ///
  /// In fr, this message translates to:
  /// **'Prises de médicaments'**
  String get navIntakes;

  /// No description provided for @navDrugs.
  ///
  /// In fr, this message translates to:
  /// **'Médicaments'**
  String get navDrugs;

  /// No description provided for @navSettings.
  ///
  /// In fr, this message translates to:
  /// **'Réglages'**
  String get navSettings;

  /// No description provided for @save.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get cancel;

  /// No description provided for @discardTitle.
  ///
  /// In fr, this message translates to:
  /// **'Quitter sans enregistrer ?'**
  String get discardTitle;

  /// No description provided for @discardText.
  ///
  /// In fr, this message translates to:
  /// **'Les valeurs validées ne seront pas enregistrées.'**
  String get discardText;

  /// No description provided for @discardLeave.
  ///
  /// In fr, this message translates to:
  /// **'Quitter'**
  String get discardLeave;

  /// No description provided for @discardStay.
  ///
  /// In fr, this message translates to:
  /// **'Rester'**
  String get discardStay;

  /// No description provided for @delete.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer'**
  String get delete;

  /// No description provided for @error.
  ///
  /// In fr, this message translates to:
  /// **'Une erreur est survenue : {details}'**
  String error(String details);

  /// No description provided for @requiredField.
  ///
  /// In fr, this message translates to:
  /// **'Champ obligatoire'**
  String get requiredField;

  /// No description provided for @previousDay.
  ///
  /// In fr, this message translates to:
  /// **'Jour précédent'**
  String get previousDay;

  /// No description provided for @nextDay.
  ///
  /// In fr, this message translates to:
  /// **'Jour suivant'**
  String get nextDay;

  /// No description provided for @backToToday.
  ///
  /// In fr, this message translates to:
  /// **'Revenir à aujourd’hui'**
  String get backToToday;

  /// No description provided for @noIntakeThisDay.
  ///
  /// In fr, this message translates to:
  /// **'Aucune prise de médicaments prévue ce jour.'**
  String get noIntakeThisDay;

  /// No description provided for @noIntakeConfigured.
  ///
  /// In fr, this message translates to:
  /// **'Aucune prise de médicaments prévue pour l’instant.\nAjoutez d’abord vos médicaments, puis leurs horaires.'**
  String get noIntakeConfigured;

  /// No description provided for @noIntakePlanned.
  ///
  /// In fr, this message translates to:
  /// **'Aucune prise de médicaments prévue pour l’instant.'**
  String get noIntakePlanned;

  /// No description provided for @stateTaken.
  ///
  /// In fr, this message translates to:
  /// **'Validée'**
  String get stateTaken;

  /// No description provided for @statePartial.
  ///
  /// In fr, this message translates to:
  /// **'Partielle'**
  String get statePartial;

  /// No description provided for @stateNotTaken.
  ///
  /// In fr, this message translates to:
  /// **'Non effectuée'**
  String get stateNotTaken;

  /// No description provided for @statePostponed.
  ///
  /// In fr, this message translates to:
  /// **'Reportée'**
  String get statePostponed;

  /// No description provided for @takenButton.
  ///
  /// In fr, this message translates to:
  /// **'Pris'**
  String get takenButton;

  /// No description provided for @allTaken.
  ///
  /// In fr, this message translates to:
  /// **'Tout marquer comme pris'**
  String get allTaken;

  /// No description provided for @clearEntry.
  ///
  /// In fr, this message translates to:
  /// **'Effacer la saisie'**
  String get clearEntry;

  /// No description provided for @statusTaken.
  ///
  /// In fr, this message translates to:
  /// **'Pris'**
  String get statusTaken;

  /// No description provided for @statusNotTaken.
  ///
  /// In fr, this message translates to:
  /// **'Non pris'**
  String get statusNotTaken;

  /// No description provided for @intakesEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucune prise de médicaments.\nChacune regroupe les médicaments à prendre au même moment.'**
  String get intakesEmpty;

  /// No description provided for @newIntake.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle prise de médicaments'**
  String get newIntake;

  /// No description provided for @editIntake.
  ///
  /// In fr, this message translates to:
  /// **'Modifier la prise de médicaments'**
  String get editIntake;

  /// No description provided for @intakeLabel.
  ///
  /// In fr, this message translates to:
  /// **'Nom de la prise de médicaments'**
  String get intakeLabel;

  /// No description provided for @intakeLabelShort.
  ///
  /// In fr, this message translates to:
  /// **'Nom'**
  String get intakeLabelShort;

  /// No description provided for @intakeLabelHint.
  ///
  /// In fr, this message translates to:
  /// **'Ex. : Matin, Midi, Soir'**
  String get intakeLabelHint;

  /// No description provided for @time.
  ///
  /// In fr, this message translates to:
  /// **'Heure'**
  String get time;

  /// No description provided for @everyDay.
  ///
  /// In fr, this message translates to:
  /// **'Tous les jours'**
  String get everyDay;

  /// No description provided for @atLeastOneDay.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez au moins un jour'**
  String get atLeastOneDay;

  /// No description provided for @reminderLevel.
  ///
  /// In fr, this message translates to:
  /// **'Niveau de rappel'**
  String get reminderLevel;

  /// No description provided for @globalLevel.
  ///
  /// In fr, this message translates to:
  /// **'Par défaut ({level})'**
  String globalLevel(String level);

  /// No description provided for @addIntakeDrug.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter un médicament'**
  String get addIntakeDrug;

  /// No description provided for @dose.
  ///
  /// In fr, this message translates to:
  /// **'Dose'**
  String get dose;

  /// No description provided for @doseToday.
  ///
  /// In fr, this message translates to:
  /// **'Dose aujourd’hui'**
  String get doseToday;

  /// No description provided for @doseFromPlan.
  ///
  /// In fr, this message translates to:
  /// **'C’est la dose du palier en cours dans le plan supprimé. Vérifiez-la sur votre ordonnance.'**
  String get doseFromPlan;

  /// No description provided for @noDrugForIntake.
  ///
  /// In fr, this message translates to:
  /// **'Ajoutez d’abord un médicament dans l’onglet Médicaments.'**
  String get noDrugForIntake;

  /// No description provided for @deleteIntakeTitle.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer cette prise de médicaments ?'**
  String get deleteIntakeTitle;

  /// No description provided for @deleteIntakeText.
  ///
  /// In fr, this message translates to:
  /// **'L’historique déjà saisi est conservé.'**
  String get deleteIntakeText;

  /// No description provided for @drugsEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucun médicament.\nAjoutez ceux de votre ordonnance.'**
  String get drugsEmpty;

  /// No description provided for @newDrug.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau médicament'**
  String get newDrug;

  /// No description provided for @editDrug.
  ///
  /// In fr, this message translates to:
  /// **'Modifier le médicament'**
  String get editDrug;

  /// No description provided for @notes.
  ///
  /// In fr, this message translates to:
  /// **'Notes'**
  String get notes;

  /// No description provided for @suggestionsWarning.
  ///
  /// In fr, this message translates to:
  /// **'Liste indicative : vérifiez toujours avec votre ordonnance.'**
  String get suggestionsWarning;

  /// No description provided for @drugInUse.
  ///
  /// In fr, this message translates to:
  /// **'Utilisé dans : {intakes}. Arrêtez-le pour le retirer de ces prises de médicaments.'**
  String drugInUse(String intakes);

  /// No description provided for @levelSimple.
  ///
  /// In fr, this message translates to:
  /// **'Notification simple'**
  String get levelSimple;

  /// No description provided for @levelSimpleDetail.
  ///
  /// In fr, this message translates to:
  /// **'Une notification à l’heure de la prise de médicaments.'**
  String get levelSimpleDetail;

  /// No description provided for @levelRepeat.
  ///
  /// In fr, this message translates to:
  /// **'Notification avec relance'**
  String get levelRepeat;

  /// No description provided for @levelRepeatDetail.
  ///
  /// In fr, this message translates to:
  /// **'La notification revient tant que la prise de médicaments n’est pas validée.'**
  String get levelRepeatDetail;

  /// No description provided for @levelAlarm.
  ///
  /// In fr, this message translates to:
  /// **'Alarme insistante'**
  String get levelAlarm;

  /// No description provided for @levelAlarmDetail.
  ///
  /// In fr, this message translates to:
  /// **'Sonnerie d’alarme en plein écran, 1 min au plus, reprise toutes les 5 min jusqu’à « Pris » ou « Reporter ».'**
  String get levelAlarmDetail;

  /// No description provided for @globalReminderLevel.
  ///
  /// In fr, this message translates to:
  /// **'Niveau de rappel par défaut'**
  String get globalReminderLevel;

  /// No description provided for @globalReminderLevelDetail.
  ///
  /// In fr, this message translates to:
  /// **'Chaque prise de médicaments peut avoir son propre niveau.'**
  String get globalReminderLevelDetail;

  /// No description provided for @about.
  ///
  /// In fr, this message translates to:
  /// **'À propos'**
  String get about;

  /// No description provided for @notifTitle.
  ///
  /// In fr, this message translates to:
  /// **'Prise de médicaments de {time}'**
  String notifTitle(String time);

  /// No description provided for @notifRepeatTitle.
  ///
  /// In fr, this message translates to:
  /// **'Rappel : prise de médicaments de {time}'**
  String notifRepeatTitle(String time);

  /// No description provided for @notifBody.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrez Néovie pour la valider.'**
  String get notifBody;

  /// No description provided for @notifPostpone.
  ///
  /// In fr, this message translates to:
  /// **'Reporter 15 min'**
  String get notifPostpone;

  /// No description provided for @remindersChannel.
  ///
  /// In fr, this message translates to:
  /// **'Rappels de prises de médicaments'**
  String get remindersChannel;

  /// No description provided for @alarmsChannel.
  ///
  /// In fr, this message translates to:
  /// **'Alarmes de prises de médicaments'**
  String get alarmsChannel;

  /// No description provided for @postponedChannel.
  ///
  /// In fr, this message translates to:
  /// **'Rappels reportés'**
  String get postponedChannel;

  /// No description provided for @notifPostponedBody.
  ///
  /// In fr, this message translates to:
  /// **'Rappel reporté à {time}.'**
  String notifPostponedBody(String time);

  /// No description provided for @toSettleBanner.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{Une prise de médicaments précédente n’a pas été validée.} other{{count} prises de médicaments précédentes n’ont pas été validées.}}'**
  String toSettleBanner(int count);

  /// No description provided for @missedDoseTitle.
  ///
  /// In fr, this message translates to:
  /// **'Prise de médicaments oubliée'**
  String get missedDoseTitle;

  /// No description provided for @settleTitle.
  ///
  /// In fr, this message translates to:
  /// **'Prise de médicaments à valider'**
  String get settleTitle;

  /// No description provided for @savedConfirmation.
  ///
  /// In fr, this message translates to:
  /// **'{intake} : prise de médicaments à {time} enregistrée.'**
  String savedConfirmation(String intake, String time);

  /// No description provided for @settle.
  ///
  /// In fr, this message translates to:
  /// **'Régulariser'**
  String get settle;

  /// No description provided for @addedAfter.
  ///
  /// In fr, this message translates to:
  /// **'Ajoutée après {time}'**
  String addedAfter(String time);

  /// No description provided for @settleQuestion.
  ///
  /// In fr, this message translates to:
  /// **'Cette prise de médicaments n’a pas été validée. Avez-vous finalement pris vos médicaments ?'**
  String get settleQuestion;

  /// No description provided for @yes.
  ///
  /// In fr, this message translates to:
  /// **'Oui'**
  String get yes;

  /// No description provided for @no.
  ///
  /// In fr, this message translates to:
  /// **'Non'**
  String get no;

  /// No description provided for @intakeTimeTitle.
  ///
  /// In fr, this message translates to:
  /// **'À quelle heure avez-vous pris vos médicaments ?'**
  String get intakeTimeTitle;

  /// No description provided for @scheduledTime.
  ///
  /// In fr, this message translates to:
  /// **'À l’heure prévue ({time})'**
  String scheduledTime(String time);

  /// No description provided for @nowTime.
  ///
  /// In fr, this message translates to:
  /// **'Maintenant ({time})'**
  String nowTime(String time);

  /// No description provided for @otherTime.
  ///
  /// In fr, this message translates to:
  /// **'Autre heure…'**
  String get otherTime;

  /// No description provided for @missedAlertTitle.
  ///
  /// In fr, this message translates to:
  /// **'Prise de médicaments non effectuée'**
  String get missedAlertTitle;

  /// No description provided for @defaultTeam.
  ///
  /// In fr, this message translates to:
  /// **'l’équipe médicale référente'**
  String get defaultTeam;

  /// No description provided for @teamMissing.
  ///
  /// In fr, this message translates to:
  /// **'Ajoutez le numéro de votre équipe médicale référente dans Réglages pour l’appeler d’ici.'**
  String get teamMissing;

  /// No description provided for @openSettings.
  ///
  /// In fr, this message translates to:
  /// **'Réglages'**
  String get openSettings;

  /// No description provided for @close.
  ///
  /// In fr, this message translates to:
  /// **'Fermer'**
  String get close;

  /// No description provided for @teamName.
  ///
  /// In fr, this message translates to:
  /// **'Nom du service'**
  String get teamName;

  /// No description provided for @teamNameHint.
  ///
  /// In fr, this message translates to:
  /// **'Ex. : Néphrologie – greffe'**
  String get teamNameHint;

  /// No description provided for @teamPhone.
  ///
  /// In fr, this message translates to:
  /// **'Téléphone'**
  String get teamPhone;

  /// No description provided for @permissionsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Autorisations des rappels'**
  String get permissionsTitle;

  /// No description provided for @permissionNotifications.
  ///
  /// In fr, this message translates to:
  /// **'Notifications'**
  String get permissionNotifications;

  /// No description provided for @permissionExactAlarms.
  ///
  /// In fr, this message translates to:
  /// **'Alarmes à l’heure exacte'**
  String get permissionExactAlarms;

  /// No description provided for @permissionFullScreen.
  ///
  /// In fr, this message translates to:
  /// **'Alarme en plein écran'**
  String get permissionFullScreen;

  /// No description provided for @permissionFullScreenDetail.
  ///
  /// In fr, this message translates to:
  /// **'Nécessaire pour le niveau « Alarme insistante ».'**
  String get permissionFullScreenDetail;

  /// No description provided for @alarmSound.
  ///
  /// In fr, this message translates to:
  /// **'Sonnerie de l’alarme'**
  String get alarmSound;

  /// No description provided for @alarmSoundDefault.
  ///
  /// In fr, this message translates to:
  /// **'Son d’alarme par défaut du téléphone'**
  String get alarmSoundDefault;

  /// No description provided for @alarmSoundPicked.
  ///
  /// In fr, this message translates to:
  /// **'Sonnerie choisie'**
  String get alarmSoundPicked;

  /// No description provided for @alarmSoundDetail.
  ///
  /// In fr, this message translates to:
  /// **'Pour Néovie seulement, jouée au volume des alarmes du téléphone.'**
  String get alarmSoundDetail;

  /// No description provided for @alarmSoundTest.
  ///
  /// In fr, this message translates to:
  /// **'Tester'**
  String get alarmSoundTest;

  /// No description provided for @alarmSoundStop.
  ///
  /// In fr, this message translates to:
  /// **'Arrêter'**
  String get alarmSoundStop;

  /// No description provided for @allow.
  ///
  /// In fr, this message translates to:
  /// **'Autoriser'**
  String get allow;

  /// No description provided for @allowed.
  ///
  /// In fr, this message translates to:
  /// **'Autorisé'**
  String get allowed;

  /// No description provided for @remindersBlocked.
  ///
  /// In fr, this message translates to:
  /// **'Notifications bloquées : aucun rappel n’arrivera.'**
  String get remindersBlocked;

  /// No description provided for @remindersInexact.
  ///
  /// In fr, this message translates to:
  /// **'Les rappels peuvent arriver en retard. Autorisez les alarmes à l’heure exacte.'**
  String get remindersInexact;

  /// No description provided for @remindersNotPlanned.
  ///
  /// In fr, this message translates to:
  /// **'Vos rappels de médicaments ne sont pas programmés'**
  String get remindersNotPlanned;

  /// No description provided for @remindersNotPlannedDetail.
  ///
  /// In fr, this message translates to:
  /// **'Surveillez vous-même l’heure de vos médicaments. Si ce message reste affiché, redémarrez votre téléphone.'**
  String get remindersNotPlannedDetail;

  /// No description provided for @otherRemindersNotPlanned.
  ///
  /// In fr, this message translates to:
  /// **'Certains rappels ne sont pas programmés'**
  String get otherRemindersNotPlanned;

  /// No description provided for @otherRemindersNotPlannedDetail.
  ///
  /// In fr, this message translates to:
  /// **'Vos rappels de médicaments ne sont pas concernés. Vérifiez vous-même vos rendez-vous et vos renouvellements.'**
  String get otherRemindersNotPlannedDetail;

  /// No description provided for @planAgain.
  ///
  /// In fr, this message translates to:
  /// **'Réessayer'**
  String get planAgain;

  /// No description provided for @unsavedChange.
  ///
  /// In fr, this message translates to:
  /// **'Votre dernier changement n’a pas été enregistré. Recommencez. Si cela se reproduit, libérez de l’espace sur votre téléphone.'**
  String get unsavedChange;

  /// No description provided for @postponed15.
  ///
  /// In fr, this message translates to:
  /// **'{intake} : rappel reporté de 15 min.'**
  String postponed15(String intake);

  /// No description provided for @confirmSettlementTitle.
  ///
  /// In fr, this message translates to:
  /// **'Valider la régularisation'**
  String get confirmSettlementTitle;

  /// No description provided for @resultTaken.
  ///
  /// In fr, this message translates to:
  /// **'Médicaments pris à {time}'**
  String resultTaken(String time);

  /// No description provided for @resultNotTaken.
  ///
  /// In fr, this message translates to:
  /// **'Médicaments non pris'**
  String get resultNotTaken;

  /// No description provided for @noteOptional.
  ///
  /// In fr, this message translates to:
  /// **'Note (facultative)'**
  String get noteOptional;

  /// No description provided for @noteHint.
  ///
  /// In fr, this message translates to:
  /// **'Ex. : oubli au travail, horaire décalé…'**
  String get noteHint;

  /// No description provided for @confirm.
  ///
  /// In fr, this message translates to:
  /// **'Valider'**
  String get confirm;

  /// No description provided for @unusualValueTitle.
  ///
  /// In fr, this message translates to:
  /// **'Valeur inhabituelle'**
  String get unusualValueTitle;

  /// No description provided for @fixEntry.
  ///
  /// In fr, this message translates to:
  /// **'Corriger'**
  String get fixEntry;

  /// No description provided for @unusualValueLine.
  ///
  /// In fr, this message translates to:
  /// **'{parameter} : {value} {unit}'**
  String unusualValueLine(String parameter, String value, String unit);

  /// No description provided for @noteLabel.
  ///
  /// In fr, this message translates to:
  /// **'Note : {note}'**
  String noteLabel(String note);

  /// No description provided for @intakeReference.
  ///
  /// In fr, this message translates to:
  /// **'{label}, {day} {time}'**
  String intakeReference(String label, String day, String time);

  /// No description provided for @navTracking.
  ///
  /// In fr, this message translates to:
  /// **'Suivi'**
  String get navTracking;

  /// No description provided for @trackingLabs.
  ///
  /// In fr, this message translates to:
  /// **'Analyses'**
  String get trackingLabs;

  /// No description provided for @trackingVitals.
  ///
  /// In fr, this message translates to:
  /// **'Constantes'**
  String get trackingVitals;

  /// No description provided for @noValue.
  ///
  /// In fr, this message translates to:
  /// **'Aucune valeur'**
  String get noValue;

  /// No description provided for @newLabPanel.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau bilan'**
  String get newLabPanel;

  /// No description provided for @labPanelHint.
  ///
  /// In fr, this message translates to:
  /// **'Remplissez ce qui est sur le compte rendu du laboratoire.'**
  String get labPanelHint;

  /// No description provided for @atLeastOneValue.
  ///
  /// In fr, this message translates to:
  /// **'Saisissez au moins une valeur'**
  String get atLeastOneValue;

  /// No description provided for @invalidNumber.
  ///
  /// In fr, this message translates to:
  /// **'Nombre invalide'**
  String get invalidNumber;

  /// No description provided for @addMeasurement.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter'**
  String get addMeasurement;

  /// No description provided for @newMeasurement.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle valeur'**
  String get newMeasurement;

  /// No description provided for @editMeasurement.
  ///
  /// In fr, this message translates to:
  /// **'Modifier la valeur'**
  String get editMeasurement;

  /// No description provided for @measuredAt.
  ///
  /// In fr, this message translates to:
  /// **'Date'**
  String get measuredAt;

  /// No description provided for @value.
  ///
  /// In fr, this message translates to:
  /// **'Valeur'**
  String get value;

  /// No description provided for @systolic.
  ///
  /// In fr, this message translates to:
  /// **'Systolique'**
  String get systolic;

  /// No description provided for @diastolic.
  ///
  /// In fr, this message translates to:
  /// **'Diastolique'**
  String get diastolic;

  /// No description provided for @deleteMeasurementTitle.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer cette valeur ?'**
  String get deleteMeasurementTitle;

  /// No description provided for @units.
  ///
  /// In fr, this message translates to:
  /// **'Unités'**
  String get units;

  /// No description provided for @unitsDetail.
  ///
  /// In fr, this message translates to:
  /// **'Unité utilisée pour saisir et afficher chaque paramètre.'**
  String get unitsDetail;

  /// No description provided for @protocolDetail.
  ///
  /// In fr, this message translates to:
  /// **'Recopiez les consignes remises par votre équipe médicale référente. Elles s’affichent quand une prise de médicaments n’a pas été effectuée.'**
  String get protocolDetail;

  /// No description provided for @protocolHint.
  ///
  /// In fr, this message translates to:
  /// **'Ex. : consignes de la notice remise à la sortie'**
  String get protocolHint;

  /// No description provided for @protocolSaved.
  ///
  /// In fr, this message translates to:
  /// **'Consignes enregistrées'**
  String get protocolSaved;

  /// No description provided for @paramCreatinine.
  ///
  /// In fr, this message translates to:
  /// **'Créatinine'**
  String get paramCreatinine;

  /// No description provided for @paramEgfr.
  ///
  /// In fr, this message translates to:
  /// **'DFG'**
  String get paramEgfr;

  /// No description provided for @paramTacrolimus.
  ///
  /// In fr, this message translates to:
  /// **'Tacrolimus (résiduel)'**
  String get paramTacrolimus;

  /// No description provided for @paramCiclosporin.
  ///
  /// In fr, this message translates to:
  /// **'Ciclosporine (résiduelle)'**
  String get paramCiclosporin;

  /// No description provided for @paramUrea.
  ///
  /// In fr, this message translates to:
  /// **'Urée'**
  String get paramUrea;

  /// No description provided for @paramPotassium.
  ///
  /// In fr, this message translates to:
  /// **'Potassium'**
  String get paramPotassium;

  /// No description provided for @paramHemoglobin.
  ///
  /// In fr, this message translates to:
  /// **'Hémoglobine'**
  String get paramHemoglobin;

  /// No description provided for @paramGlucose.
  ///
  /// In fr, this message translates to:
  /// **'Glycémie'**
  String get paramGlucose;

  /// No description provided for @paramProteinuria.
  ///
  /// In fr, this message translates to:
  /// **'Protéinurie'**
  String get paramProteinuria;

  /// No description provided for @paramBloodPressure.
  ///
  /// In fr, this message translates to:
  /// **'Tension artérielle'**
  String get paramBloodPressure;

  /// No description provided for @paramWeight.
  ///
  /// In fr, this message translates to:
  /// **'Poids'**
  String get paramWeight;

  /// No description provided for @paramTemperature.
  ///
  /// In fr, this message translates to:
  /// **'Température'**
  String get paramTemperature;

  /// No description provided for @paramUrineOutput.
  ///
  /// In fr, this message translates to:
  /// **'Diurèse (24 h)'**
  String get paramUrineOutput;

  /// No description provided for @paramFluidIntake.
  ///
  /// In fr, this message translates to:
  /// **'Boissons (24 h)'**
  String get paramFluidIntake;

  /// Tracked parameter name.
  ///
  /// In fr, this message translates to:
  /// **'Évérolimus (résiduel)'**
  String get paramEverolimus;

  /// Tracked parameter name.
  ///
  /// In fr, this message translates to:
  /// **'Sodium'**
  String get paramSodium;

  /// Tracked parameter name.
  ///
  /// In fr, this message translates to:
  /// **'Bicarbonates'**
  String get paramBicarbonate;

  /// Tracked parameter name.
  ///
  /// In fr, this message translates to:
  /// **'Calcium'**
  String get paramCalcium;

  /// Tracked parameter name.
  ///
  /// In fr, this message translates to:
  /// **'Phosphore'**
  String get paramPhosphorus;

  /// Tracked parameter name.
  ///
  /// In fr, this message translates to:
  /// **'Magnésium'**
  String get paramMagnesium;

  /// Tracked parameter name.
  ///
  /// In fr, this message translates to:
  /// **'Acide urique'**
  String get paramUricAcid;

  /// Tracked parameter name.
  ///
  /// In fr, this message translates to:
  /// **'Leucocytes'**
  String get paramLeukocytes;

  /// Tracked parameter name.
  ///
  /// In fr, this message translates to:
  /// **'Plaquettes'**
  String get paramPlatelets;

  /// Tracked parameter name.
  ///
  /// In fr, this message translates to:
  /// **'HbA1c'**
  String get paramHba1c;

  /// Tracked parameter name.
  ///
  /// In fr, this message translates to:
  /// **'Peptide C'**
  String get paramCPeptide;

  /// Tracked parameter name.
  ///
  /// In fr, this message translates to:
  /// **'Lipase'**
  String get paramLipase;

  /// Tracked parameter name.
  ///
  /// In fr, this message translates to:
  /// **'Amylase'**
  String get paramAmylase;

  /// Tracked parameter name.
  ///
  /// In fr, this message translates to:
  /// **'ALAT (TGP)'**
  String get paramAlt;

  /// Tracked parameter name.
  ///
  /// In fr, this message translates to:
  /// **'ASAT (TGO)'**
  String get paramAst;

  /// Tracked parameter name.
  ///
  /// In fr, this message translates to:
  /// **'Gamma-GT'**
  String get paramGgt;

  /// Tracked parameter name.
  ///
  /// In fr, this message translates to:
  /// **'Phosphatases alcalines'**
  String get paramAlp;

  /// Tracked parameter name.
  ///
  /// In fr, this message translates to:
  /// **'Bilirubine totale'**
  String get paramBilirubin;

  /// Tracked parameter name.
  ///
  /// In fr, this message translates to:
  /// **'Taux de prothrombine (TP)'**
  String get paramProthrombin;

  /// Tracked parameter name.
  ///
  /// In fr, this message translates to:
  /// **'Albumine'**
  String get paramAlbumin;

  /// Tracked parameter name.
  ///
  /// In fr, this message translates to:
  /// **'CRP'**
  String get paramCrp;

  /// Tracked parameter name.
  ///
  /// In fr, this message translates to:
  /// **'NT-proBNP'**
  String get paramNtProBnp;

  /// Tracked parameter name.
  ///
  /// In fr, this message translates to:
  /// **'Cholestérol total'**
  String get paramCholesterol;

  /// Tracked parameter name.
  ///
  /// In fr, this message translates to:
  /// **'LDL-cholestérol'**
  String get paramLdl;

  /// Tracked parameter name.
  ///
  /// In fr, this message translates to:
  /// **'HDL-cholestérol'**
  String get paramHdl;

  /// Tracked parameter name.
  ///
  /// In fr, this message translates to:
  /// **'Triglycérides'**
  String get paramTriglycerides;

  /// Tracked parameter name.
  ///
  /// In fr, this message translates to:
  /// **'Vitamine D'**
  String get paramVitaminD;

  /// Tracked parameter name.
  ///
  /// In fr, this message translates to:
  /// **'Ferritine'**
  String get paramFerritin;

  /// Tracked parameter name.
  ///
  /// In fr, this message translates to:
  /// **'Parathormone (PTH)'**
  String get paramPth;

  /// Tracked parameter name.
  ///
  /// In fr, this message translates to:
  /// **'Charge virale CMV'**
  String get paramCmvLoad;

  /// Tracked parameter name.
  ///
  /// In fr, this message translates to:
  /// **'Charge virale BK'**
  String get paramBkLoad;

  /// Tracked parameter name.
  ///
  /// In fr, this message translates to:
  /// **'Fréquence cardiaque'**
  String get paramHeartRate;

  /// Tracked parameter name.
  ///
  /// In fr, this message translates to:
  /// **'Saturation en oxygène (SpO2)'**
  String get paramSpo2;

  /// Tracked parameter name.
  ///
  /// In fr, this message translates to:
  /// **'VEMS (spiromètre)'**
  String get paramFev1;

  /// Tracked parameter name.
  ///
  /// In fr, this message translates to:
  /// **'CVF (spiromètre)'**
  String get paramFvc;

  /// Transplanted organ.
  ///
  /// In fr, this message translates to:
  /// **'Rein'**
  String get organKidney;

  /// Transplanted organ.
  ///
  /// In fr, this message translates to:
  /// **'Foie'**
  String get organLiver;

  /// Transplanted organ.
  ///
  /// In fr, this message translates to:
  /// **'Cœur'**
  String get organHeart;

  /// Transplanted organ.
  ///
  /// In fr, this message translates to:
  /// **'Poumon'**
  String get organLung;

  /// Transplanted organ.
  ///
  /// In fr, this message translates to:
  /// **'Pancréas'**
  String get organPancreas;

  /// No description provided for @organOther.
  ///
  /// In fr, this message translates to:
  /// **'Autre greffe'**
  String get organOther;

  /// No description provided for @organOtherHint.
  ///
  /// In fr, this message translates to:
  /// **'Autre greffe : pas de mesures proposées d’office, vous choisissez les vôtres.'**
  String get organOtherHint;

  /// Tracking settings: transplanted organ(s).
  ///
  /// In fr, this message translates to:
  /// **'Organe greffé'**
  String get organsTitle;

  /// Under the organ chips.
  ///
  /// In fr, this message translates to:
  /// **'Néovie propose les mesures à suivre selon l’organe.'**
  String get organsDetail;

  /// Onboarding question and day banner title.
  ///
  /// In fr, this message translates to:
  /// **'Quel organe vous a été greffé ?'**
  String get organQuestion;

  /// Under the organ question.
  ///
  /// In fr, this message translates to:
  /// **'Néovie vous propose les mesures à suivre selon l’organe. Vous pourrez le changer dans Réglages > Suivi.'**
  String get organQuestionDetail;

  /// Day banner asking the organ.
  ///
  /// In fr, this message translates to:
  /// **'Pour vous proposer les bonnes mesures à suivre.'**
  String get organBannerDetail;

  /// Day banner action: choose the organ.
  ///
  /// In fr, this message translates to:
  /// **'Choisir'**
  String get organChoose;

  /// Section of the critical parameters of the organ.
  ///
  /// In fr, this message translates to:
  /// **'Toujours suivis'**
  String get trackedCritical;

  /// Under the critical section title.
  ///
  /// In fr, this message translates to:
  /// **'Essentiels pour l’organe greffé.'**
  String get trackedCriticalDetail;

  /// Section of the usual parameters of the organ, off by default.
  ///
  /// In fr, this message translates to:
  /// **'Souvent suivis'**
  String get trackedUsual;

  /// Under the usual section title.
  ///
  /// In fr, this message translates to:
  /// **'Activez ceux que votre équipe surveille.'**
  String get trackedUsualDetail;

  /// Section of the parameters added by search or free entry.
  ///
  /// In fr, this message translates to:
  /// **'Autres paramètres'**
  String get trackedOthers;

  /// Search field of the add sheet.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher une analyse ou une constante'**
  String get searchParameter;

  /// Add sheet: create a free entry with the searched name.
  ///
  /// In fr, this message translates to:
  /// **'Créer « {name} »'**
  String createFreeEntry(String name);

  /// Under the add grid of the Suivi tab.
  ///
  /// In fr, this message translates to:
  /// **'La liste se modifie dans Réglages > Suivi.'**
  String get trackingHint;

  /// No description provided for @trackedParametersCount.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 paramètre} other{{count} paramètres}}'**
  String trackedParametersCount(int count);

  /// No description provided for @trackedParameters.
  ///
  /// In fr, this message translates to:
  /// **'Paramètres suivis'**
  String get trackedParameters;

  /// No description provided for @editTrackedList.
  ///
  /// In fr, this message translates to:
  /// **'Modifier la liste'**
  String get editTrackedList;

  /// No description provided for @removeKeepsValues.
  ///
  /// In fr, this message translates to:
  /// **'Retirer une ligne ne supprime pas ses valeurs.'**
  String get removeKeepsValues;

  /// No description provided for @addLine.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter une ligne'**
  String get addLine;

  /// No description provided for @removeLine.
  ///
  /// In fr, this message translates to:
  /// **'Retirer de la liste'**
  String get removeLine;

  /// No description provided for @noTrackedParameter.
  ///
  /// In fr, this message translates to:
  /// **'Aucun paramètre suivi. Ajoutez des lignes ou choisissez un modèle dans Réglages.'**
  String get noTrackedParameter;

  /// No description provided for @noTrackedLab.
  ///
  /// In fr, this message translates to:
  /// **'Aucune analyse suivie : ajoutez une ligne.'**
  String get noTrackedLab;

  /// No description provided for @newFreeEntry.
  ///
  /// In fr, this message translates to:
  /// **'Créer une entrée'**
  String get newFreeEntry;

  /// No description provided for @freeEntryName.
  ///
  /// In fr, this message translates to:
  /// **'Nom'**
  String get freeEntryName;

  /// No description provided for @freeEntryUnit.
  ///
  /// In fr, this message translates to:
  /// **'Unité (facultative)'**
  String get freeEntryUnit;

  /// No description provided for @kindLab.
  ///
  /// In fr, this message translates to:
  /// **'Analyse'**
  String get kindLab;

  /// No description provided for @kindVital.
  ///
  /// In fr, this message translates to:
  /// **'Constante'**
  String get kindVital;

  /// No description provided for @twoValues.
  ///
  /// In fr, this message translates to:
  /// **'Deux valeurs (ex. 120/80)'**
  String get twoValues;

  /// No description provided for @value1.
  ///
  /// In fr, this message translates to:
  /// **'Valeur 1'**
  String get value1;

  /// No description provided for @value2.
  ///
  /// In fr, this message translates to:
  /// **'Valeur 2'**
  String get value2;

  /// No description provided for @myEntries.
  ///
  /// In fr, this message translates to:
  /// **'Mes entrées'**
  String get myEntries;

  /// No description provided for @chartPeriod3Months.
  ///
  /// In fr, this message translates to:
  /// **'3 mois'**
  String get chartPeriod3Months;

  /// No description provided for @chartPeriodYear.
  ///
  /// In fr, this message translates to:
  /// **'1 an'**
  String get chartPeriodYear;

  /// No description provided for @chartPeriodAll.
  ///
  /// In fr, this message translates to:
  /// **'Tout'**
  String get chartPeriodAll;

  /// No description provided for @chartSummary.
  ///
  /// In fr, this message translates to:
  /// **'Courbe de {count} mesures. Première : {first}. Dernière : {last}.'**
  String chartSummary(int count, String first, String last);

  /// No description provided for @chartNeedsTwo.
  ///
  /// In fr, this message translates to:
  /// **'Il faut au moins deux valeurs sur la période pour tracer la courbe.'**
  String get chartNeedsTwo;

  /// No description provided for @earlyIntakeTitle.
  ///
  /// In fr, this message translates to:
  /// **'Prise de médicaments en avance'**
  String get earlyIntakeTitle;

  /// No description provided for @earlyIntakeMessage.
  ///
  /// In fr, this message translates to:
  /// **'Cette prise de médicaments est prévue à {time}, dans {delay}.'**
  String earlyIntakeMessage(String time, String delay);

  /// No description provided for @earlyIntakeConfirm.
  ///
  /// In fr, this message translates to:
  /// **'Valider quand même'**
  String get earlyIntakeConfirm;

  /// No description provided for @appointments.
  ///
  /// In fr, this message translates to:
  /// **'Rendez-vous'**
  String get appointments;

  /// No description provided for @noAppointment.
  ///
  /// In fr, this message translates to:
  /// **'Aucun rendez-vous à venir.'**
  String get noAppointment;

  /// No description provided for @newAppointment.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau rendez-vous'**
  String get newAppointment;

  /// No description provided for @appointmentManual.
  ///
  /// In fr, this message translates to:
  /// **'Saisir'**
  String get appointmentManual;

  /// No description provided for @pickFromContacts.
  ///
  /// In fr, this message translates to:
  /// **'Choisir dans mes contacts'**
  String get pickFromContacts;

  /// No description provided for @contactEmail.
  ///
  /// In fr, this message translates to:
  /// **'E-mail (facultatif)'**
  String get contactEmail;

  /// No description provided for @emailInvalid.
  ///
  /// In fr, this message translates to:
  /// **'Une adresse e-mail contient un « @ », par exemple nom@exemple.fr.'**
  String get emailInvalid;

  /// No description provided for @sendEmail.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer un e-mail'**
  String get sendEmail;

  /// No description provided for @emergencyContactEmail.
  ///
  /// In fr, this message translates to:
  /// **'E-mail de la personne à prévenir'**
  String get emergencyContactEmail;

  /// No description provided for @allTitle.
  ///
  /// In fr, this message translates to:
  /// **'Titre pour tous'**
  String get allTitle;

  /// No description provided for @allPlace.
  ///
  /// In fr, this message translates to:
  /// **'Lieu pour tous'**
  String get allPlace;

  /// No description provided for @allNote.
  ///
  /// In fr, this message translates to:
  /// **'Note pour tous'**
  String get allNote;

  /// No description provided for @forAllHelp.
  ///
  /// In fr, this message translates to:
  /// **'Plusieurs rendez-vous lus. Un champ rempli ici s’applique à tous et remplace celui de chaque rendez-vous.'**
  String get forAllHelp;

  /// No description provided for @editAppointment.
  ///
  /// In fr, this message translates to:
  /// **'Modifier le rendez-vous'**
  String get editAppointment;

  /// No description provided for @appointmentKind.
  ///
  /// In fr, this message translates to:
  /// **'Type'**
  String get appointmentKind;

  /// No description provided for @kindFollowUp.
  ///
  /// In fr, this message translates to:
  /// **'Suivi greffe'**
  String get kindFollowUp;

  /// No description provided for @kindBloodTest.
  ///
  /// In fr, this message translates to:
  /// **'Prise de sang'**
  String get kindBloodTest;

  /// No description provided for @kindExam.
  ///
  /// In fr, this message translates to:
  /// **'Examen'**
  String get kindExam;

  /// No description provided for @appointmentTitle.
  ///
  /// In fr, this message translates to:
  /// **'Titre (facultatif)'**
  String get appointmentTitle;

  /// No description provided for @appointmentTitleHint.
  ///
  /// In fr, this message translates to:
  /// **'Ex. : échographie du greffon'**
  String get appointmentTitleHint;

  /// No description provided for @appointmentAt.
  ///
  /// In fr, this message translates to:
  /// **'Date et heure'**
  String get appointmentAt;

  /// No description provided for @appointmentPlace.
  ///
  /// In fr, this message translates to:
  /// **'Lieu (facultatif)'**
  String get appointmentPlace;

  /// No description provided for @appointmentNotes.
  ///
  /// In fr, this message translates to:
  /// **'Notes (facultatives)'**
  String get appointmentNotes;

  /// No description provided for @appointmentReminders.
  ///
  /// In fr, this message translates to:
  /// **'Rappels'**
  String get appointmentReminders;

  /// No description provided for @noReminder.
  ///
  /// In fr, this message translates to:
  /// **'Aucun rappel'**
  String get noReminder;

  /// No description provided for @addReminder.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter un rappel'**
  String get addReminder;

  /// No description provided for @reminderBefore.
  ///
  /// In fr, this message translates to:
  /// **'{delay} avant'**
  String reminderBefore(String delay);

  /// No description provided for @reminderAmount.
  ///
  /// In fr, this message translates to:
  /// **'Combien de temps avant ?'**
  String get reminderAmount;

  /// No description provided for @unitMinutes.
  ///
  /// In fr, this message translates to:
  /// **'minutes'**
  String get unitMinutes;

  /// No description provided for @unitHours.
  ///
  /// In fr, this message translates to:
  /// **'heures'**
  String get unitHours;

  /// No description provided for @unitDays.
  ///
  /// In fr, this message translates to:
  /// **'jours'**
  String get unitDays;

  /// No description provided for @duplicate.
  ///
  /// In fr, this message translates to:
  /// **'Dupliquer'**
  String get duplicate;

  /// No description provided for @deleteAppointmentTitle.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer ce rendez-vous ?'**
  String get deleteAppointmentTitle;

  /// No description provided for @pastAppointments.
  ///
  /// In fr, this message translates to:
  /// **'Passés'**
  String get pastAppointments;

  /// No description provided for @nextAppointment.
  ///
  /// In fr, this message translates to:
  /// **'Prochain rendez-vous'**
  String get nextAppointment;

  /// No description provided for @resultsBanner.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{Résultats à saisir :} other{Résultats à saisir ({count}) :}}'**
  String resultsBanner(int count);

  /// No description provided for @enterResults.
  ///
  /// In fr, this message translates to:
  /// **'Saisir'**
  String get enterResults;

  /// No description provided for @dismissResults.
  ///
  /// In fr, this message translates to:
  /// **'Ignorer'**
  String get dismissResults;

  /// No description provided for @appointmentsChannel.
  ///
  /// In fr, this message translates to:
  /// **'Rendez-vous'**
  String get appointmentsChannel;

  /// No description provided for @appointmentNotifTitle.
  ///
  /// In fr, this message translates to:
  /// **'Rendez-vous {when}'**
  String appointmentNotifTitle(String when);

  /// No description provided for @appointmentNotifBody.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrez Néovie pour les détails.'**
  String get appointmentNotifBody;

  /// No description provided for @appointmentChainBody.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{Puis un autre rendez-vous au même endroit ({times}).} other{Puis {count} autres rendez-vous au même endroit ({times}).}} Ouvrez Néovie pour les détails.'**
  String appointmentChainBody(int count, String times);

  /// No description provided for @resultsNotifTitle.
  ///
  /// In fr, this message translates to:
  /// **'Rendez-vous du {date}'**
  String resultsNotifTitle(String date);

  /// No description provided for @resultsNotifBody.
  ///
  /// In fr, this message translates to:
  /// **'Pensez à saisir les résultats quand vous les avez. Ouvrez Néovie pour les détails.'**
  String get resultsNotifBody;

  /// No description provided for @beforeIntake.
  ///
  /// In fr, this message translates to:
  /// **'Avant la prise de médicaments'**
  String get beforeIntake;

  /// No description provided for @beforeIntakeDetail.
  ///
  /// In fr, this message translates to:
  /// **'Rappel sur la première prise de médicaments du jour. Suivez la consigne de votre équipe médicale référente.'**
  String get beforeIntakeDetail;

  /// No description provided for @scheduleConflictTitle.
  ///
  /// In fr, this message translates to:
  /// **'Horaire incompatible'**
  String get scheduleConflictTitle;

  /// No description provided for @scheduleConflictMessage.
  ///
  /// In fr, this message translates to:
  /// **'La prise de médicaments « {intake} » est prévue à {intakeTime}, avant la prise de sang de {testTime}. Demandez à votre équipe médicale référente comment faire.'**
  String scheduleConflictMessage(
    String intake,
    String intakeTime,
    String testTime,
  );

  /// No description provided for @changeTime.
  ///
  /// In fr, this message translates to:
  /// **'Modifier l’heure'**
  String get changeTime;

  /// No description provided for @saveAnyway.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer quand même'**
  String get saveAnyway;

  /// No description provided for @bloodTestBeforeCard.
  ///
  /// In fr, this message translates to:
  /// **'Prise de sang à {time}, à faire avant cette prise de médicaments'**
  String bloodTestBeforeCard(String time);

  /// No description provided for @bloodTestPendingTitle.
  ///
  /// In fr, this message translates to:
  /// **'Prise de sang avant le traitement'**
  String get bloodTestPendingTitle;

  /// No description provided for @bloodTestPendingMessage.
  ///
  /// In fr, this message translates to:
  /// **'Votre prise de sang est prévue à {time}, avant cette prise de médicaments. Validez vos médicaments une fois la prise de sang faite.'**
  String bloodTestPendingMessage(String time);

  /// No description provided for @backupTitle.
  ///
  /// In fr, this message translates to:
  /// **'Sauvegarde'**
  String get backupTitle;

  /// No description provided for @backupDetail.
  ///
  /// In fr, this message translates to:
  /// **'Vos données restent sur votre téléphone. Exportez régulièrement une sauvegarde chiffrée et gardez-la ailleurs (Drive, mail, ordinateur).'**
  String get backupDetail;

  /// No description provided for @backupExport.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer une sauvegarde dans le téléphone'**
  String get backupExport;

  /// Backup saved through the Android file dialog.
  ///
  /// In fr, this message translates to:
  /// **'Dans Téléchargements ou un dossier de votre choix'**
  String get backupExportDetail;

  /// Backup sent through the share sheet.
  ///
  /// In fr, this message translates to:
  /// **'Partager une sauvegarde'**
  String get backupShare;

  /// Where a shared backup can go.
  ///
  /// In fr, this message translates to:
  /// **'Drive, mail, ordinateur…'**
  String get backupShareDetail;

  /// No description provided for @backupRestore.
  ///
  /// In fr, this message translates to:
  /// **'Restaurer une sauvegarde'**
  String get backupRestore;

  /// No description provided for @backupRestoreDetail.
  ///
  /// In fr, this message translates to:
  /// **'Remplace toutes les données de l’application'**
  String get backupRestoreDetail;

  /// No description provided for @backupPasswordTitle.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe de la sauvegarde'**
  String get backupPasswordTitle;

  /// No description provided for @backupPasswordExportDetail.
  ///
  /// In fr, this message translates to:
  /// **'Au moins 32 caractères : gardez-le dans un gestionnaire de mots de passe (Bitwarden…). Il n’est enregistré nulle part dans Néovie. Sans lui, la sauvegarde ne peut pas être lue.'**
  String get backupPasswordExportDetail;

  /// No description provided for @backupPassword.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe'**
  String get backupPassword;

  /// No description provided for @backupPasswordConfirm.
  ///
  /// In fr, this message translates to:
  /// **'Confirmer le mot de passe'**
  String get backupPasswordConfirm;

  /// No description provided for @backupPasswordTooShort.
  ///
  /// In fr, this message translates to:
  /// **'Au moins {count} caractères'**
  String backupPasswordTooShort(int count);

  /// No description provided for @backupPasswordMismatch.
  ///
  /// In fr, this message translates to:
  /// **'Les deux mots de passe sont différents'**
  String get backupPasswordMismatch;

  /// No description provided for @backupShareSubject.
  ///
  /// In fr, this message translates to:
  /// **'Sauvegarde Néovie'**
  String get backupShareSubject;

  /// No description provided for @backupRestoreConfirmTitle.
  ///
  /// In fr, this message translates to:
  /// **'Remplacer toutes les données ?'**
  String get backupRestoreConfirmTitle;

  /// No description provided for @backupRestoreConfirmMessage.
  ///
  /// In fr, this message translates to:
  /// **'Médicaments, horaires, historique, mesures, rendez-vous et réglages actuels seront remplacés par ceux de la sauvegarde.'**
  String get backupRestoreConfirmMessage;

  /// No description provided for @replace.
  ///
  /// In fr, this message translates to:
  /// **'Remplacer'**
  String get replace;

  /// No description provided for @backupRestored.
  ///
  /// In fr, this message translates to:
  /// **'Sauvegarde restaurée'**
  String get backupRestored;

  /// Snackbar after saving a backup file.
  ///
  /// In fr, this message translates to:
  /// **'Sauvegarde enregistrée'**
  String get backupSaved;

  /// No description provided for @backupWrongPassword.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe incorrect, ou ce fichier n’est pas une sauvegarde Néovie'**
  String get backupWrongPassword;

  /// No description provided for @backupNewerVersion.
  ///
  /// In fr, this message translates to:
  /// **'Cette sauvegarde vient d’une version plus récente de Néovie. Mettez l’application à jour.'**
  String get backupNewerVersion;

  /// No description provided for @backupFailed.
  ///
  /// In fr, this message translates to:
  /// **'Échec : {error}'**
  String backupFailed(String error);

  /// No description provided for @startupErrorTitle.
  ///
  /// In fr, this message translates to:
  /// **'Vos données ne peuvent pas être lues'**
  String get startupErrorTitle;

  /// No description provided for @startupErrorMessage.
  ///
  /// In fr, this message translates to:
  /// **'Néovie ne peut pas lire les données enregistrées sur votre téléphone. Cela peut arriver après la restauration du téléphone ou l’effacement des données de l’application.'**
  String get startupErrorMessage;

  /// No description provided for @startupErrorChoice.
  ///
  /// In fr, this message translates to:
  /// **'Si vous avez une sauvegarde (fichier .neovie), restaurez-la. Sinon, vous pouvez repartir de zéro.'**
  String get startupErrorChoice;

  /// No description provided for @startupRestoreConfirmTitle.
  ///
  /// In fr, this message translates to:
  /// **'Remplacer les données de ce téléphone ?'**
  String get startupRestoreConfirmTitle;

  /// No description provided for @startupRestoreConfirmMessage.
  ///
  /// In fr, this message translates to:
  /// **'Les données illisibles de ce téléphone seront effacées et remplacées par celles de la sauvegarde.'**
  String get startupRestoreConfirmMessage;

  /// No description provided for @startupReset.
  ///
  /// In fr, this message translates to:
  /// **'Repartir de zéro'**
  String get startupReset;

  /// No description provided for @startupResetTitle.
  ///
  /// In fr, this message translates to:
  /// **'Effacer toutes les données ?'**
  String get startupResetTitle;

  /// No description provided for @startupResetMessage.
  ///
  /// In fr, this message translates to:
  /// **'Toutes les données de Néovie sur votre téléphone seront effacées : médicaments, horaires, historique, suivi, rendez-vous et réglages. Vous ne pourrez pas les récupérer sans sauvegarde.'**
  String get startupResetMessage;

  /// No description provided for @startupResetCheck.
  ///
  /// In fr, this message translates to:
  /// **'Je comprends que toutes mes données seront effacées'**
  String get startupResetCheck;

  /// No description provided for @startupResetConfirm.
  ///
  /// In fr, this message translates to:
  /// **'Tout effacer'**
  String get startupResetConfirm;

  /// No description provided for @renewalsChannel.
  ///
  /// In fr, this message translates to:
  /// **'Renouvellements'**
  String get renewalsChannel;

  /// No description provided for @renewalTitle.
  ///
  /// In fr, this message translates to:
  /// **'Rappel de stock'**
  String get renewalTitle;

  /// No description provided for @renewalBody.
  ///
  /// In fr, this message translates to:
  /// **'Fin du stock estimée : {date}. Pensez à l’ordonnance et à la pharmacie.'**
  String renewalBody(String date);

  /// No description provided for @renewedCheckTitle.
  ///
  /// In fr, this message translates to:
  /// **'Avez-vous renouvelé vos médicaments ?'**
  String get renewedCheckTitle;

  /// No description provided for @renewedCheckBody.
  ///
  /// In fr, this message translates to:
  /// **'Fin du stock estimée : {date}. Une fois les boîtes récupérées, notez-les dans la fiche du médicament (« J’ai récupéré des boîtes »).'**
  String renewedCheckBody(String date);

  /// No description provided for @boxSize.
  ///
  /// In fr, this message translates to:
  /// **'Unités par boîte'**
  String get boxSize;

  /// No description provided for @boxOpenedOn.
  ///
  /// In fr, this message translates to:
  /// **'Boîte ouverte le'**
  String get boxOpenedOn;

  /// No description provided for @boxOpenedOnUnset.
  ///
  /// In fr, this message translates to:
  /// **'Date non renseignée'**
  String get boxOpenedOnUnset;

  /// No description provided for @boxNotComputable.
  ///
  /// In fr, this message translates to:
  /// **'Stock non calculable : la prise de médicaments avec « {dose} » n’a pas de détail par boîte. Complétez-le dans Traitement › Planning.'**
  String boxNotComputable(String dose);

  /// No description provided for @boxIncomplete.
  ///
  /// In fr, this message translates to:
  /// **'Indiquez le nombre d’unités et la date d’ouverture pour recevoir un rappel avant la fin de la boîte.'**
  String get boxIncomplete;

  /// No description provided for @entryCheckTitle.
  ///
  /// In fr, this message translates to:
  /// **'Vérifiez votre saisie'**
  String get entryCheckTitle;

  /// No description provided for @entryCheckTyped.
  ///
  /// In fr, this message translates to:
  /// **'{drug} : {typed}'**
  String entryCheckTyped(String drug, String typed);

  /// No description provided for @entryCheckBox.
  ///
  /// In fr, this message translates to:
  /// **'boîte de {strength}'**
  String entryCheckBox(String strength);

  /// No description provided for @entryCheckHint.
  ///
  /// In fr, this message translates to:
  /// **'Vérifiez le nombre et l’unité.'**
  String get entryCheckHint;

  /// No description provided for @entryCheckBoxes.
  ///
  /// In fr, this message translates to:
  /// **'Boîtes connues : {strengths}'**
  String entryCheckBoxes(String strengths);

  /// No description provided for @renewalDelay.
  ///
  /// In fr, this message translates to:
  /// **'Rappel de renouvellement'**
  String get renewalDelay;

  /// No description provided for @renewalDelayDetail.
  ///
  /// In fr, this message translates to:
  /// **'Prévenir avant la fin estimée du stock (plus tôt si la pharmacie doit commander), puis 2 jours avant : « avez-vous renouvelé ? »'**
  String get renewalDelayDetail;

  /// No description provided for @daysBefore.
  ///
  /// In fr, this message translates to:
  /// **'{count} jours avant'**
  String daysBefore(int count);

  /// No description provided for @boxUnits.
  ///
  /// In fr, this message translates to:
  /// **'unité(s)'**
  String get boxUnits;

  /// No description provided for @formUnit.
  ///
  /// In fr, this message translates to:
  /// **'{form, select, tablet{comprimé} gelcap{gélule} capsule{capsule} sachet{sachet} other{unité}}'**
  String formUnit(String form);

  /// No description provided for @formUnits.
  ///
  /// In fr, this message translates to:
  /// **'{form, select, tablet{comprimés} gelcap{gélules} capsule{capsules} sachet{sachets} other{unités}}'**
  String formUnits(String form);

  /// No description provided for @formUnitMaybePlural.
  ///
  /// In fr, this message translates to:
  /// **'{form, select, tablet{comprimé(s)} gelcap{gélule(s)} capsule{capsule(s)} sachet{sachet(s)} other{unité(s)}}'**
  String formUnitMaybePlural(String form);

  /// No description provided for @boxContent.
  ///
  /// In fr, this message translates to:
  /// **'{units} de {strength}'**
  String boxContent(String units, String strength);

  /// No description provided for @unitsOfStrength.
  ///
  /// In fr, this message translates to:
  /// **'{units} de {strength}'**
  String unitsOfStrength(String units, String strength);

  /// No description provided for @andAHalf.
  ///
  /// In fr, this message translates to:
  /// **'et demi'**
  String get andAHalf;

  /// No description provided for @freeTextUnit.
  ///
  /// In fr, this message translates to:
  /// **'Autre (texte libre)'**
  String get freeTextUnit;

  /// No description provided for @entrySaved.
  ///
  /// In fr, this message translates to:
  /// **'{intake} : saisie enregistrée.'**
  String entrySaved(String intake);

  /// No description provided for @drugDataSource.
  ///
  /// In fr, this message translates to:
  /// **'Suggestions de médicaments : {source}, mise à jour du {date}. Données réutilisées sans caution de ces organismes.'**
  String drugDataSource(String source, String date);

  /// No description provided for @drugInUseTitle.
  ///
  /// In fr, this message translates to:
  /// **'Médicament utilisé'**
  String get drugInUseTitle;

  /// No description provided for @deleteDrugTitle.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer {drug} ?'**
  String deleteDrugTitle(String drug);

  /// No description provided for @deleteDrugText.
  ///
  /// In fr, this message translates to:
  /// **'S’il a déjà été pris, il reste dans l’historique des jours passés.'**
  String get deleteDrugText;

  /// No description provided for @drugDeleted.
  ///
  /// In fr, this message translates to:
  /// **'Médicament supprimé'**
  String get drugDeleted;

  /// No description provided for @drugArchived.
  ///
  /// In fr, this message translates to:
  /// **'Médicament retiré des listes. L’historique est conservé.'**
  String get drugArchived;

  /// No description provided for @deleteFreeEntryTitle.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer la saisie « {name} » ?'**
  String deleteFreeEntryTitle(String name);

  /// No description provided for @deleteFreeEntryText.
  ///
  /// In fr, this message translates to:
  /// **'Elle n’a aucune valeur enregistrée.'**
  String get deleteFreeEntryText;

  /// No description provided for @freeEntryHasValues.
  ///
  /// In fr, this message translates to:
  /// **'« {name} » a des valeurs enregistrées : retirez-la seulement de la liste.'**
  String freeEntryHasValues(String name);

  /// No description provided for @removeBox.
  ///
  /// In fr, this message translates to:
  /// **'Retirer cette boîte'**
  String get removeBox;

  /// No description provided for @boxInUse.
  ///
  /// In fr, this message translates to:
  /// **'Une prise de médicaments utilise cette boîte. Modifiez-la d’abord dans Traitement › Planning.'**
  String get boxInUse;

  /// No description provided for @breakdownMissingTitle.
  ///
  /// In fr, this message translates to:
  /// **'Détail non rempli'**
  String get breakdownMissingTitle;

  /// No description provided for @breakdownMissing.
  ///
  /// In fr, this message translates to:
  /// **'Indiquez combien d’unités de chaque boîte vous prenez pour {drug}. Sans cela, la fin de la boîte ne peut pas être calculée.'**
  String breakdownMissing(String drug);

  /// No description provided for @checkBeforeSaving.
  ///
  /// In fr, this message translates to:
  /// **'{count} points à vérifier'**
  String checkBeforeSaving(int count);

  /// No description provided for @boxEndedTitle.
  ///
  /// In fr, this message translates to:
  /// **'Stock de médicaments terminé ?'**
  String get boxEndedTitle;

  /// No description provided for @boxEndedBody.
  ///
  /// In fr, this message translates to:
  /// **'Le stock devait se terminer le {date}. Notez les boîtes récupérées dans la fiche du médicament (« J’ai récupéré des boîtes »).'**
  String boxEndedBody(String date);

  /// No description provided for @receiveBoxesTile.
  ///
  /// In fr, this message translates to:
  /// **'J’ai récupéré des boîtes'**
  String get receiveBoxesTile;

  /// No description provided for @receiveBoxesHint.
  ///
  /// In fr, this message translates to:
  /// **'elles vont en réserve'**
  String get receiveBoxesHint;

  /// No description provided for @openBoxTile.
  ///
  /// In fr, this message translates to:
  /// **'J’ouvre une boîte'**
  String get openBoxTile;

  /// No description provided for @openBoxHint.
  ///
  /// In fr, this message translates to:
  /// **'la suivante prend le relais'**
  String get openBoxHint;

  /// No description provided for @myStockUntil.
  ///
  /// In fr, this message translates to:
  /// **'Mon stock · jusqu’au {date}'**
  String myStockUntil(String date);

  /// No description provided for @myStock.
  ///
  /// In fr, this message translates to:
  /// **'Mon stock'**
  String get myStock;

  /// No description provided for @noBoxInStock.
  ///
  /// In fr, this message translates to:
  /// **'aucune boîte'**
  String get noBoxInStock;

  /// No description provided for @otherFormat.
  ///
  /// In fr, this message translates to:
  /// **'Autre'**
  String get otherFormat;

  /// No description provided for @strengthLabel.
  ///
  /// In fr, this message translates to:
  /// **'Dosage'**
  String get strengthLabel;

  /// No description provided for @howManyBoxes.
  ///
  /// In fr, this message translates to:
  /// **'Combien de boîtes ?'**
  String get howManyBoxes;

  /// No description provided for @yourStockOf.
  ///
  /// In fr, this message translates to:
  /// **'Votre stock de {strength}'**
  String yourStockOf(String strength);

  /// No description provided for @newInReserve.
  ///
  /// In fr, this message translates to:
  /// **'nouvelles, en réserve après les autres'**
  String get newInReserve;

  /// No description provided for @stockUntilLead.
  ///
  /// In fr, this message translates to:
  /// **'Stock jusqu’au '**
  String get stockUntilLead;

  /// No description provided for @addToStock.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter au stock'**
  String get addToStock;

  /// No description provided for @boxesAddedSnack.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 boîte ajoutée à la réserve} other{{count} boîtes ajoutées à la réserve}}'**
  String boxesAddedSnack(int count);

  /// No description provided for @currentBoxOpened.
  ///
  /// In fr, this message translates to:
  /// **'La boîte en cours (ouverte le {date})…'**
  String currentBoxOpened(String date);

  /// No description provided for @currentEnded.
  ///
  /// In fr, this message translates to:
  /// **'est terminée'**
  String get currentEnded;

  /// No description provided for @currentSetAside.
  ///
  /// In fr, this message translates to:
  /// **'est mise de côté'**
  String get currentSetAside;

  /// No description provided for @currentSetAsideHint.
  ///
  /// In fr, this message translates to:
  /// **'elle reste dans le stock, à finir plus tard'**
  String get currentSetAsideHint;

  /// No description provided for @openExplainEnded.
  ///
  /// In fr, this message translates to:
  /// **'La boîte en cours sort du stock, une boîte de la réserve est ouverte le {date}.'**
  String openExplainEnded(String date);

  /// No description provided for @openExplainAside.
  ///
  /// In fr, this message translates to:
  /// **'Une boîte de la réserve est ouverte le {date}.'**
  String openExplainAside(String date);

  /// No description provided for @openedOnLabel.
  ///
  /// In fr, this message translates to:
  /// **'Ouverte le {date}'**
  String openedOnLabel(String date);

  /// No description provided for @openAction.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrir'**
  String get openAction;

  /// No description provided for @boxOpenedSnack.
  ///
  /// In fr, this message translates to:
  /// **'Boîte ouverte le {date}'**
  String boxOpenedSnack(String date);

  /// No description provided for @noReserveToOpen.
  ///
  /// In fr, this message translates to:
  /// **'Aucune boîte en réserve pour ce dosage. Notez d’abord les boîtes récupérées (« J’ai récupéré des boîtes »).'**
  String get noReserveToOpen;

  /// No description provided for @removeBoxesTitle.
  ///
  /// In fr, this message translates to:
  /// **'Retirer une boîte du stock'**
  String get removeBoxesTitle;

  /// No description provided for @removeBoxesHint.
  ///
  /// In fr, this message translates to:
  /// **'Boîte perdue, périmée, donnée…'**
  String get removeBoxesHint;

  /// No description provided for @boxesRemovedLabel.
  ///
  /// In fr, this message translates to:
  /// **'Boîtes retirées'**
  String get boxesRemovedLabel;

  /// No description provided for @removeAction.
  ///
  /// In fr, this message translates to:
  /// **'Retirer'**
  String get removeAction;

  /// No description provided for @boxesRemovedSnack.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 boîte retirée du stock} other{{count} boîtes retirées du stock}}'**
  String boxesRemovedSnack(int count);

  /// No description provided for @usedByIntakes.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{utilisé par aucune prise de médicaments} =1{utilisé par 1 prise de médicaments} other{utilisé par {count} prises de médicaments}}'**
  String usedByIntakes(int count);

  /// No description provided for @editFormat.
  ///
  /// In fr, this message translates to:
  /// **'Modifier le format'**
  String get editFormat;

  /// No description provided for @deleteFormat.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer ce format'**
  String get deleteFormat;

  /// No description provided for @deleteFormatTitle.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer le format {strength} ?'**
  String deleteFormatTitle(String strength);

  /// No description provided for @deleteFormatEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Il n’a aucune boîte en stock et aucune prise de médicaments ne l’utilise.'**
  String get deleteFormatEmpty;

  /// No description provided for @deleteFormatWithStock.
  ///
  /// In fr, this message translates to:
  /// **'Ses boîtes sortent du stock. Aucune prise de médicaments ne l’utilise.'**
  String get deleteFormatWithStock;

  /// No description provided for @formatDeletedSnack.
  ///
  /// In fr, this message translates to:
  /// **'Format {strength} supprimé'**
  String formatDeletedSnack(String strength);

  /// No description provided for @switchTitle.
  ///
  /// In fr, this message translates to:
  /// **'Passer au {strength}'**
  String switchTitle(String strength);

  /// No description provided for @switchUsedBy.
  ///
  /// In fr, this message translates to:
  /// **'Les prises de médicaments de {times} utilisent le {strength}.'**
  String switchUsedBy(String times, String strength);

  /// No description provided for @switchBecomes.
  ///
  /// In fr, this message translates to:
  /// **'Avec le {strength}, chaque prise de médicaments devient :'**
  String switchBecomes(String strength);

  /// No description provided for @switchNoBreakdownTitle.
  ///
  /// In fr, this message translates to:
  /// **'Pas de répartition possible'**
  String get switchNoBreakdownTitle;

  /// No description provided for @switchNoBreakdownText.
  ///
  /// In fr, this message translates to:
  /// **'La dose « {dose} » ne dit pas combien de {strength} prendre.'**
  String switchNoBreakdownText(String dose, String strength);

  /// No description provided for @switchPickDose.
  ///
  /// In fr, this message translates to:
  /// **'Indiquez la dose avec le {strength} :'**
  String switchPickDose(String strength);

  /// No description provided for @checkPrescription.
  ///
  /// In fr, this message translates to:
  /// **'À vérifier sur votre ordonnance.'**
  String get checkPrescription;

  /// No description provided for @switchStockLeft.
  ///
  /// In fr, this message translates to:
  /// **'Il reste des boîtes de {strength} :'**
  String switchStockLeft(String strength);

  /// No description provided for @finishFirst.
  ///
  /// In fr, this message translates to:
  /// **'La finir d’abord'**
  String get finishFirst;

  /// No description provided for @finishFirstHint.
  ///
  /// In fr, this message translates to:
  /// **'passage au {strength} le {date}'**
  String finishFirstHint(String strength, String date);

  /// No description provided for @switchToday.
  ///
  /// In fr, this message translates to:
  /// **'Passer au {strength} aujourd’hui'**
  String switchToday(String strength);

  /// No description provided for @switchTodayHint.
  ///
  /// In fr, this message translates to:
  /// **'les boîtes de {strength} sortent du stock'**
  String switchTodayHint(String strength);

  /// No description provided for @stockOfLabel.
  ///
  /// In fr, this message translates to:
  /// **'Stock {strength}'**
  String stockOfLabel(String strength);

  /// No description provided for @switchedToday.
  ///
  /// In fr, this message translates to:
  /// **'Passé au {strength}'**
  String switchedToday(String strength);

  /// No description provided for @switchedFrom.
  ///
  /// In fr, this message translates to:
  /// **'À partir du {date} : {detail}'**
  String switchedFrom(String date, String detail);

  /// No description provided for @pendingSwitch.
  ///
  /// In fr, this message translates to:
  /// **'{strength} jusqu’au {date}, puis {detail} à chaque prise de médicaments'**
  String pendingSwitch(String strength, String date, String detail);

  /// No description provided for @addOtherStrength.
  ///
  /// In fr, this message translates to:
  /// **'Autre dosage'**
  String get addOtherStrength;

  /// No description provided for @pharmacyVisitSection.
  ///
  /// In fr, this message translates to:
  /// **'Passage en pharmacie'**
  String get pharmacyVisitSection;

  /// No description provided for @lastVisitTitle.
  ///
  /// In fr, this message translates to:
  /// **'Dernier passage'**
  String get lastVisitTitle;

  /// No description provided for @lastVisitDetail.
  ///
  /// In fr, this message translates to:
  /// **'Noté automatiquement quand vous validez vos boîtes, modifiable.'**
  String get lastVisitDetail;

  /// No description provided for @lastVisitUnknown.
  ///
  /// In fr, this message translates to:
  /// **'Non renseigné'**
  String get lastVisitUnknown;

  /// No description provided for @lastVisitMissing.
  ///
  /// In fr, this message translates to:
  /// **'Dernier passage : non renseigné'**
  String get lastVisitMissing;

  /// No description provided for @minVisitDelayTitle.
  ///
  /// In fr, this message translates to:
  /// **'Délai minimum entre deux passages'**
  String get minVisitDelayTitle;

  /// No description provided for @minVisitDelayDetail.
  ///
  /// In fr, this message translates to:
  /// **'Avant ce délai, la pharmacie peut refuser de renouveler. Réglez-le selon votre pharmacie (21 jours par défaut).'**
  String get minVisitDelayDetail;

  /// No description provided for @daysCount.
  ///
  /// In fr, this message translates to:
  /// **'{count} jours'**
  String daysCount(int count);

  /// No description provided for @lastVisitAsk.
  ///
  /// In fr, this message translates to:
  /// **'Quand êtes-vous allé(e) à la pharmacie pour la dernière fois ?'**
  String get lastVisitAsk;

  /// No description provided for @lastVisitAskDetail.
  ///
  /// In fr, this message translates to:
  /// **'Néovie en tient compte pour vous proposer le bon jour pour le prochain passage.'**
  String get lastVisitAskDetail;

  /// No description provided for @lastVisitThisWeek.
  ///
  /// In fr, this message translates to:
  /// **'Cette semaine'**
  String get lastVisitThisWeek;

  /// No description provided for @lastVisit2to3Weeks.
  ///
  /// In fr, this message translates to:
  /// **'Il y a 2-3 semaines'**
  String get lastVisit2to3Weeks;

  /// No description provided for @lastVisitOverMonth.
  ///
  /// In fr, this message translates to:
  /// **'Il y a plus d’un mois'**
  String get lastVisitOverMonth;

  /// No description provided for @lastVisitPickDate.
  ///
  /// In fr, this message translates to:
  /// **'Choisir la date'**
  String get lastVisitPickDate;

  /// No description provided for @lastVisitDontKnow.
  ///
  /// In fr, this message translates to:
  /// **'Je ne sais pas'**
  String get lastVisitDontKnow;

  /// No description provided for @nextVisitTitle.
  ///
  /// In fr, this message translates to:
  /// **'Prochain passage'**
  String get nextVisitTitle;

  /// No description provided for @pharmacyCalendarTitle.
  ///
  /// In fr, this message translates to:
  /// **'Pharmacie'**
  String get pharmacyCalendarTitle;

  /// No description provided for @visitDone.
  ///
  /// In fr, this message translates to:
  /// **'J’ai récupéré ces boîtes'**
  String get visitDone;

  /// No description provided for @nothingToPickUp.
  ///
  /// In fr, this message translates to:
  /// **'Rien à récupérer pour l’instant.'**
  String get nothingToPickUp;

  /// No description provided for @onOrderSection.
  ///
  /// In fr, this message translates to:
  /// **'En commande à la pharmacie'**
  String get onOrderSection;

  /// No description provided for @onOrderSwitch.
  ///
  /// In fr, this message translates to:
  /// **'En commande à la pharmacie'**
  String get onOrderSwitch;

  /// No description provided for @ordersKeepVisit.
  ///
  /// In fr, this message translates to:
  /// **'Le prochain passage reste compté à partir du {date}.'**
  String ordersKeepVisit(String date);

  /// No description provided for @boxesAddedLine.
  ///
  /// In fr, this message translates to:
  /// **'{label} : {count, plural, =1{1 boîte ajoutée au stock} other{{count} boîtes ajoutées au stock}}'**
  String boxesAddedLine(String label, int count);

  /// No description provided for @advisedUntil.
  ///
  /// In fr, this message translates to:
  /// **'Conseillé jusqu’au {date}'**
  String advisedUntil(String date);

  /// No description provided for @advisedBetween.
  ///
  /// In fr, this message translates to:
  /// **'Conseillé du {from} au {until}'**
  String advisedBetween(String from, String until);

  /// No description provided for @thinkOfPrescription.
  ///
  /// In fr, this message translates to:
  /// **'Pensez à l’ordonnance'**
  String get thinkOfPrescription;

  /// No description provided for @lastVisitAndPrescription.
  ///
  /// In fr, this message translates to:
  /// **'Dernier passage le {date} · pensez à l’ordonnance'**
  String lastVisitAndPrescription(String date);

  /// No description provided for @stockLead.
  ///
  /// In fr, this message translates to:
  /// **'stock '**
  String get stockLead;

  /// No description provided for @boxCountLabel.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 boîte} other{{count} boîtes}}'**
  String boxCountLabel(int count);

  /// No description provided for @visitValidated.
  ///
  /// In fr, this message translates to:
  /// **'Passage du {date} validé'**
  String visitValidated(String date);

  /// No description provided for @visitValidatedHint.
  ///
  /// In fr, this message translates to:
  /// **'Appuyez pour corriger la date'**
  String get visitValidatedHint;

  /// No description provided for @otherDate.
  ///
  /// In fr, this message translates to:
  /// **'Autre date'**
  String get otherDate;

  /// No description provided for @currentStockUntil.
  ///
  /// In fr, this message translates to:
  /// **'stock actuel jusqu’au {date}'**
  String currentStockUntil(String date);

  /// No description provided for @orderPickedUp.
  ///
  /// In fr, this message translates to:
  /// **'Commande récupérée'**
  String get orderPickedUp;

  /// No description provided for @orderAddedSnack.
  ///
  /// In fr, this message translates to:
  /// **'Commande ajoutée au stock'**
  String get orderAddedSnack;

  /// No description provided for @previousMonth.
  ///
  /// In fr, this message translates to:
  /// **'Mois précédent'**
  String get previousMonth;

  /// No description provided for @nextMonth.
  ///
  /// In fr, this message translates to:
  /// **'Mois suivant'**
  String get nextMonth;

  /// No description provided for @markTooEarly.
  ///
  /// In fr, this message translates to:
  /// **'trop tôt (moins de {count} jours)'**
  String markTooEarly(int count);

  /// No description provided for @markTooEarlyShort.
  ///
  /// In fr, this message translates to:
  /// **'trop tôt'**
  String get markTooEarlyShort;

  /// No description provided for @markAdvised.
  ///
  /// In fr, this message translates to:
  /// **'conseillé'**
  String get markAdvised;

  /// No description provided for @markLastStockDay.
  ///
  /// In fr, this message translates to:
  /// **'dernier jour de stock'**
  String get markLastStockDay;

  /// No description provided for @markMissing.
  ///
  /// In fr, this message translates to:
  /// **'il manquerait au moins un médicament'**
  String get markMissing;

  /// No description provided for @markNothing.
  ///
  /// In fr, this message translates to:
  /// **'rien de prévu'**
  String get markNothing;

  /// No description provided for @explainTooEarly.
  ///
  /// In fr, this message translates to:
  /// **'Moins de {count} jours depuis le passage du {date} : la pharmacie peut refuser de renouveler.'**
  String explainTooEarly(int count, String date);

  /// No description provided for @explainAdvised.
  ///
  /// In fr, this message translates to:
  /// **'À récupérer : {names}.'**
  String explainAdvised(String names);

  /// No description provided for @explainLastStockDay.
  ///
  /// In fr, this message translates to:
  /// **'{names} finit ce jour-là. À partir du {date}, il manquerait au moins un médicament.'**
  String explainLastStockDay(String names, String date);

  /// No description provided for @explainStockEnd.
  ///
  /// In fr, this message translates to:
  /// **'{names} finit ce jour-là.'**
  String explainStockEnd(String names);

  /// No description provided for @explainMissing.
  ///
  /// In fr, this message translates to:
  /// **'Le stock d’au moins un médicament s’arrête le {date}.'**
  String explainMissing(String date);

  /// No description provided for @prepareVisit.
  ///
  /// In fr, this message translates to:
  /// **'Préparer mon passage'**
  String get prepareVisit;

  /// No description provided for @pharmacyCalendarLinkDetail.
  ///
  /// In fr, this message translates to:
  /// **'Les jours conseillés pour votre prochain passage'**
  String get pharmacyCalendarLinkDetail;

  /// No description provided for @pharmacyBeforeCard.
  ///
  /// In fr, this message translates to:
  /// **'Pharmacie avant le {date}'**
  String pharmacyBeforeCard(String date);

  /// No description provided for @pharmacyPossibleCard.
  ///
  /// In fr, this message translates to:
  /// **'Pharmacie possible dès le {date}'**
  String pharmacyPossibleCard(String date);

  /// No description provided for @visitConflictShort.
  ///
  /// In fr, this message translates to:
  /// **'Délai entre deux passages pas atteint avant la fin du stock : voyez avec votre pharmacie'**
  String get visitConflictShort;

  /// No description provided for @visitConflictBanner.
  ///
  /// In fr, this message translates to:
  /// **'Le délai de {count} jours depuis votre dernier passage ({lastVisit}) finit le {earliest}, après la fin de votre stock ({end}). Voyez avec votre pharmacie.'**
  String visitConflictBanner(
    int count,
    String lastVisit,
    String earliest,
    String end,
  );

  /// No description provided for @seePharmacyCalendar.
  ///
  /// In fr, this message translates to:
  /// **'Voir le calendrier'**
  String get seePharmacyCalendar;

  /// No description provided for @pharmacyCalendarAction.
  ///
  /// In fr, this message translates to:
  /// **'Calendrier de la pharmacie'**
  String get pharmacyCalendarAction;

  /// No description provided for @recordVisitSwitch.
  ///
  /// In fr, this message translates to:
  /// **'Noter ce passage en pharmacie'**
  String get recordVisitSwitch;

  /// No description provided for @recordVisitHint.
  ///
  /// In fr, this message translates to:
  /// **'Dernier passage : aujourd’hui. Le délai de {count} jours repart de cette date.'**
  String recordVisitHint(int count);

  /// No description provided for @codeWillLink.
  ///
  /// In fr, this message translates to:
  /// **'Code {code} : il sera associé à ce produit.'**
  String codeWillLink(String code);

  /// No description provided for @orderToPickUp.
  ///
  /// In fr, this message translates to:
  /// **'Commande à récupérer : {name}'**
  String orderToPickUp(String name);

  /// No description provided for @linkCodeAction.
  ///
  /// In fr, this message translates to:
  /// **'Associer à un produit'**
  String get linkCodeAction;

  /// No description provided for @linkCodeTitle.
  ///
  /// In fr, this message translates to:
  /// **'Associer ce code à'**
  String get linkCodeTitle;

  /// No description provided for @linkCodeDetail.
  ///
  /// In fr, this message translates to:
  /// **'Code {code}. Gardé sur ce téléphone, pour reconnaître ce produit la prochaine fois.'**
  String linkCodeDetail(String code);

  /// No description provided for @linkCodeNewProduct.
  ///
  /// In fr, this message translates to:
  /// **'+ Saisir un nouveau produit'**
  String get linkCodeNewProduct;

  /// No description provided for @linkedCodesTitle.
  ///
  /// In fr, this message translates to:
  /// **'Codes-barres associés'**
  String get linkedCodesTitle;

  /// No description provided for @linkedCodeLine.
  ///
  /// In fr, this message translates to:
  /// **'Code {code}'**
  String linkedCodeLine(String code);

  /// No description provided for @deleteLinkedCode.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer l’association'**
  String get deleteLinkedCode;

  /// No description provided for @linkedOtherProduct.
  ///
  /// In fr, this message translates to:
  /// **'Ce code est associé à un autre produit de votre liste.'**
  String get linkedOtherProduct;

  /// No description provided for @openedBoxCount.
  ///
  /// In fr, this message translates to:
  /// **'1 boîte entamée'**
  String get openedBoxCount;

  /// No description provided for @fullBoxCount.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 boîte pleine} other{{count} boîtes pleines}}'**
  String fullBoxCount(int count);

  /// No description provided for @andWord.
  ///
  /// In fr, this message translates to:
  /// **' et '**
  String get andWord;

  /// No description provided for @stockUntilShort.
  ///
  /// In fr, this message translates to:
  /// **'jusqu’au {date}'**
  String stockUntilShort(String date);

  /// No description provided for @stockUntilSpoken.
  ///
  /// In fr, this message translates to:
  /// **'stock jusqu’au {date}'**
  String stockUntilSpoken(String date);

  /// No description provided for @stockRenewSpoken.
  ///
  /// In fr, this message translates to:
  /// **'à renouveler au prochain passage, stock jusqu’au {date}'**
  String stockRenewSpoken(String date);

  /// No description provided for @stockEndedSpoken.
  ///
  /// In fr, this message translates to:
  /// **'stock terminé le {date}'**
  String stockEndedSpoken(String date);

  /// No description provided for @rescueTitle.
  ///
  /// In fr, this message translates to:
  /// **'Ma dose de secours'**
  String get rescueTitle;

  /// No description provided for @rescueSection.
  ///
  /// In fr, this message translates to:
  /// **'Dose de secours'**
  String get rescueSection;

  /// No description provided for @rescueIntro.
  ///
  /// In fr, this message translates to:
  /// **'Une réserve de médicaments à garder sur vous (portefeuille, sac) pour un imprévu. Néovie note ce qu’elle contient et vous rappelle de la vérifier.'**
  String get rescueIntro;

  /// No description provided for @rescueCreate.
  ///
  /// In fr, this message translates to:
  /// **'Créer ma dose de secours'**
  String get rescueCreate;

  /// No description provided for @rescueCardEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Pour un imprévu : une réserve à garder sur vous'**
  String get rescueCardEmpty;

  /// No description provided for @rescuePlace.
  ///
  /// In fr, this message translates to:
  /// **'Où la gardez-vous ?'**
  String get rescuePlace;

  /// No description provided for @rescuePlaceHint.
  ///
  /// In fr, this message translates to:
  /// **'Portefeuille, sac…'**
  String get rescuePlaceHint;

  /// No description provided for @rescueContent.
  ///
  /// In fr, this message translates to:
  /// **'Contenu'**
  String get rescueContent;

  /// No description provided for @rescueAdd.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter un médicament'**
  String get rescueAdd;

  /// No description provided for @rescueNoDrug.
  ///
  /// In fr, this message translates to:
  /// **'Tous vos médicaments sont déjà dans la dose de secours.'**
  String get rescueNoDrug;

  /// No description provided for @rescueLess.
  ///
  /// In fr, this message translates to:
  /// **'Une unité de moins'**
  String get rescueLess;

  /// No description provided for @rescueMore.
  ///
  /// In fr, this message translates to:
  /// **'Une unité de plus'**
  String get rescueMore;

  /// No description provided for @rescueEmptyContent.
  ///
  /// In fr, this message translates to:
  /// **'Aucun médicament pour l’instant'**
  String get rescueEmptyContent;

  /// No description provided for @rescueCheck.
  ///
  /// In fr, this message translates to:
  /// **'Vérification'**
  String get rescueCheck;

  /// No description provided for @rescueRemind.
  ///
  /// In fr, this message translates to:
  /// **'Rappel de vérification'**
  String get rescueRemind;

  /// No description provided for @rescueRemindDetail.
  ///
  /// In fr, this message translates to:
  /// **'Tous les 30 jours'**
  String get rescueRemindDetail;

  /// No description provided for @rescueRemindNext.
  ///
  /// In fr, this message translates to:
  /// **'Tous les 30 jours · prochain le {date}'**
  String rescueRemindNext(String date);

  /// No description provided for @rescueCheckedOn.
  ///
  /// In fr, this message translates to:
  /// **'Vérifiée le {date}'**
  String rescueCheckedOn(String date);

  /// No description provided for @rescueCheckedToday.
  ///
  /// In fr, this message translates to:
  /// **'Vérifiée aujourd’hui'**
  String get rescueCheckedToday;

  /// No description provided for @rescueLastUse.
  ///
  /// In fr, this message translates to:
  /// **'Dernière utilisation le {date}'**
  String rescueLastUse(String date);

  /// No description provided for @rescueUse.
  ///
  /// In fr, this message translates to:
  /// **'J’ai utilisé ma dose de secours'**
  String get rescueUse;

  /// No description provided for @rescueUsedAsk.
  ///
  /// In fr, this message translates to:
  /// **'Vous avez utilisé votre dose de secours ?'**
  String get rescueUsedAsk;

  /// No description provided for @rescueUsedDetail.
  ///
  /// In fr, this message translates to:
  /// **'Néovie la note « à refaire ». Pensez à valider votre prise de médicaments comme d’habitude.'**
  String get rescueUsedDetail;

  /// No description provided for @rescueUsedConfirm.
  ///
  /// In fr, this message translates to:
  /// **'Oui, je l’ai utilisée'**
  String get rescueUsedConfirm;

  /// No description provided for @rescueToMake.
  ///
  /// In fr, this message translates to:
  /// **'Dose de secours à refaire'**
  String get rescueToMake;

  /// No description provided for @rescueUsedOn.
  ///
  /// In fr, this message translates to:
  /// **'Utilisée le {date} à {time}'**
  String rescueUsedOn(String date, String time);

  /// No description provided for @rescueMade.
  ///
  /// In fr, this message translates to:
  /// **'Dose de secours refaite'**
  String get rescueMade;

  /// No description provided for @rescueDelete.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer la dose de secours'**
  String get rescueDelete;

  /// No description provided for @rescueDeleteAsk.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer la dose de secours ?'**
  String get rescueDeleteAsk;

  /// No description provided for @rescueCardTitle.
  ///
  /// In fr, this message translates to:
  /// **'Dose de secours'**
  String get rescueCardTitle;

  /// No description provided for @rescueCardPlace.
  ///
  /// In fr, this message translates to:
  /// **'Dose de secours · {place}'**
  String rescueCardPlace(String place);

  /// No description provided for @rescueSee.
  ///
  /// In fr, this message translates to:
  /// **'Voir'**
  String get rescueSee;

  /// No description provided for @rescueNotifTitle.
  ///
  /// In fr, this message translates to:
  /// **'Vérifiez votre dose de secours'**
  String get rescueNotifTitle;

  /// No description provided for @rescueNotifBody.
  ///
  /// In fr, this message translates to:
  /// **'Est-elle toujours avec vous et complète ? Les médicaments peuvent se périmer : regardez les dates sur les plaquettes.'**
  String get rescueNotifBody;

  /// No description provided for @rescueChannel.
  ///
  /// In fr, this message translates to:
  /// **'Dose de secours'**
  String get rescueChannel;

  /// No description provided for @showDetail.
  ///
  /// In fr, this message translates to:
  /// **'Détail'**
  String get showDetail;

  /// No description provided for @hideDetail.
  ///
  /// In fr, this message translates to:
  /// **'Masquer le détail'**
  String get hideDetail;

  /// No description provided for @renewBannerEndedLine.
  ///
  /// In fr, this message translates to:
  /// **'{box} : stock terminé le {date}'**
  String renewBannerEndedLine(String box, String date);

  /// No description provided for @seeDrug.
  ///
  /// In fr, this message translates to:
  /// **'Voir'**
  String get seeDrug;

  /// No description provided for @seeDrugs.
  ///
  /// In fr, this message translates to:
  /// **'Voir les médicaments'**
  String get seeDrugs;

  /// No description provided for @pharmacyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Passage en pharmacie : {count, plural, =1{1 médicament} other{{count} médicaments}} à renouveler'**
  String pharmacyTitle(int count);

  /// No description provided for @pharmacyBody.
  ///
  /// In fr, this message translates to:
  /// **'Première fin de stock estimée : {date}. Pensez à l’ordonnance et récupérez tout au même passage.'**
  String pharmacyBody(String date);

  /// No description provided for @pharmacyCheckBody.
  ///
  /// In fr, this message translates to:
  /// **'Une fois les boîtes récupérées, notez-les dans la fiche de chaque médicament (« J’ai récupéré des boîtes »).'**
  String get pharmacyCheckBody;

  /// No description provided for @pharmacyInterval.
  ///
  /// In fr, this message translates to:
  /// **'Rythme habituel'**
  String get pharmacyInterval;

  /// No description provided for @pharmacyIntervalDetail.
  ///
  /// In fr, this message translates to:
  /// **'Tous les combien vous passez en pharmacie. Néovie regroupe ce qu’il faut récupérer pour ne pas avoir à revenir avant le passage suivant.'**
  String get pharmacyIntervalDetail;

  /// No description provided for @pharmacyIntervalValue.
  ///
  /// In fr, this message translates to:
  /// **'Tous les {days} jours'**
  String pharmacyIntervalValue(int days);

  /// No description provided for @addBoxes.
  ///
  /// In fr, this message translates to:
  /// **'J’ai récupéré ou ouvert une boîte'**
  String get addBoxes;

  /// No description provided for @stopDrug.
  ///
  /// In fr, this message translates to:
  /// **'Arrêter ce médicament'**
  String get stopDrug;

  /// No description provided for @stopDrugTitle.
  ///
  /// In fr, this message translates to:
  /// **'Arrêter {drug} ?'**
  String stopDrugTitle(String drug);

  /// No description provided for @stopDrugIntakes.
  ///
  /// In fr, this message translates to:
  /// **'Il sera retiré de : {intakes}. Une prise de médicaments qui ne contient que lui est supprimée.'**
  String stopDrugIntakes(String intakes);

  /// No description provided for @stopDrugText.
  ///
  /// In fr, this message translates to:
  /// **'L’historique est conservé. Pour un changement d’ordonnance (autre forme, autre molécule), ajoutez ensuite le nouveau médicament et ses horaires.'**
  String get stopDrugText;

  /// No description provided for @stopDrugConfirm.
  ///
  /// In fr, this message translates to:
  /// **'Arrêter'**
  String get stopDrugConfirm;

  /// No description provided for @stopDrugDone.
  ///
  /// In fr, this message translates to:
  /// **'{drug} est arrêté'**
  String stopDrugDone(String drug);

  /// No description provided for @stopDrugEmptied.
  ///
  /// In fr, this message translates to:
  /// **'Prises de médicaments supprimées car vides : {intakes}.'**
  String stopDrugEmptied(String intakes);

  /// No description provided for @stopDrugNext.
  ///
  /// In fr, this message translates to:
  /// **'Vérifiez vos prises de médicaments. Ajouter le nouveau médicament maintenant ?'**
  String get stopDrugNext;

  /// No description provided for @addNewDrug.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter le nouveau médicament'**
  String get addNewDrug;

  /// No description provided for @done.
  ///
  /// In fr, this message translates to:
  /// **'Terminé'**
  String get done;

  /// No description provided for @settingsReminders.
  ///
  /// In fr, this message translates to:
  /// **'Rappels des prises de médicaments'**
  String get settingsReminders;

  /// No description provided for @settingsDrugs.
  ///
  /// In fr, this message translates to:
  /// **'Médicaments et pharmacie'**
  String get settingsDrugs;

  /// No description provided for @settingsDrugsSummary.
  ///
  /// In fr, this message translates to:
  /// **'Renouvellement {days} jours avant la fin du stock'**
  String settingsDrugsSummary(int days);

  /// No description provided for @settingsMissedDose.
  ///
  /// In fr, this message translates to:
  /// **'En cas d’oubli'**
  String get settingsMissedDose;

  /// No description provided for @settingsTeamUnset.
  ///
  /// In fr, this message translates to:
  /// **'Équipe médicale référente non renseignée'**
  String get settingsTeamUnset;

  /// No description provided for @settingsTracking.
  ///
  /// In fr, this message translates to:
  /// **'Suivi (bilans, mesures)'**
  String get settingsTracking;

  /// No description provided for @settingsBackupSummary.
  ///
  /// In fr, this message translates to:
  /// **'Exporter ou restaurer une sauvegarde chiffrée'**
  String get settingsBackupSummary;

  /// No description provided for @advanced.
  ///
  /// In fr, this message translates to:
  /// **'Avancé'**
  String get advanced;

  /// No description provided for @takenAtTime.
  ///
  /// In fr, this message translates to:
  /// **'Pris à {time}'**
  String takenAtTime(String time);

  /// No description provided for @takenTimeAsked.
  ///
  /// In fr, this message translates to:
  /// **'Heure demandée en validant'**
  String get takenTimeAsked;

  /// No description provided for @atTime.
  ///
  /// In fr, this message translates to:
  /// **'à {time}'**
  String atTime(String time);

  /// No description provided for @takenInSeveral.
  ///
  /// In fr, this message translates to:
  /// **'Pris en plusieurs fois'**
  String get takenInSeveral;

  /// No description provided for @takenAllAtOnce.
  ///
  /// In fr, this message translates to:
  /// **'Tout à la même heure'**
  String get takenAllAtOnce;

  /// No description provided for @takenInSeveralSaved.
  ///
  /// In fr, this message translates to:
  /// **'En plusieurs fois : {detail}'**
  String takenInSeveralSaved(String detail);

  /// Saved detail of a box part not taken, e.g. « 2 × 1 mg non pris » (mg is masculine).
  ///
  /// In fr, this message translates to:
  /// **'{part} non pris'**
  String partNotTaken(String part);

  /// No description provided for @partNotTakenRow.
  ///
  /// In fr, this message translates to:
  /// **'{units} · Non pris'**
  String partNotTakenRow(String units);

  /// No description provided for @partTakenAfterAll.
  ///
  /// In fr, this message translates to:
  /// **'Finalement pris'**
  String get partTakenAfterAll;

  /// No description provided for @lateAlertTitle.
  ///
  /// In fr, this message translates to:
  /// **'Prise de médicaments en retard'**
  String get lateAlertTitle;

  /// No description provided for @lateLine.
  ///
  /// In fr, this message translates to:
  /// **'{drug} : pris à {time} ({delay} de retard)'**
  String lateLine(String drug, String time, String delay);

  /// No description provided for @validateIntake.
  ///
  /// In fr, this message translates to:
  /// **'J’ai pris mes médicaments'**
  String get validateIntake;

  /// No description provided for @toTakeAt.
  ///
  /// In fr, this message translates to:
  /// **'À prendre à {time}'**
  String toTakeAt(String time);

  /// No description provided for @takenAtState.
  ///
  /// In fr, this message translates to:
  /// **'Validée à {time}'**
  String takenAtState(String time);

  /// No description provided for @lateBy.
  ///
  /// In fr, this message translates to:
  /// **'En retard de {delay}'**
  String lateBy(String delay);

  /// No description provided for @veryLateBy.
  ///
  /// In fr, this message translates to:
  /// **'Retard important : {delay}'**
  String veryLateBy(String delay);

  /// No description provided for @notValidated.
  ///
  /// In fr, this message translates to:
  /// **'Non validée'**
  String get notValidated;

  /// No description provided for @historyDrugStatus.
  ///
  /// In fr, this message translates to:
  /// **'{name} {dose} : {status}'**
  String historyDrugStatus(String name, String dose, String status);

  /// No description provided for @historyDrugTaken.
  ///
  /// In fr, this message translates to:
  /// **'pris'**
  String get historyDrugTaken;

  /// No description provided for @historyDrugNotTaken.
  ///
  /// In fr, this message translates to:
  /// **'pas pris'**
  String get historyDrugNotTaken;

  /// No description provided for @historyDrugNotMarked.
  ///
  /// In fr, this message translates to:
  /// **'pas noté'**
  String get historyDrugNotMarked;

  /// No description provided for @ifMissed.
  ///
  /// In fr, this message translates to:
  /// **'En cas d’oubli'**
  String get ifMissed;

  /// No description provided for @veryLateAlertTitle.
  ///
  /// In fr, this message translates to:
  /// **'Retard important'**
  String get veryLateAlertTitle;

  /// No description provided for @forgottenTitle.
  ///
  /// In fr, this message translates to:
  /// **'Prise de médicaments oubliée'**
  String get forgottenTitle;

  /// No description provided for @forgottenBefore.
  ///
  /// In fr, this message translates to:
  /// **'Il est plus de {time} : cette prise de médicaments est considérée comme oubliée.\n\nSi vous ne les avez pas encore pris, ne prenez pas ces médicaments sans l’avis de votre équipe médicale référente.'**
  String forgottenBefore(String time);

  /// No description provided for @forgottenSince.
  ///
  /// In fr, this message translates to:
  /// **'L’heure limite était le {date} à {time} : cette prise de médicaments est considérée comme oubliée.\n\nSi vous ne les avez pas encore pris, ne prenez pas ces médicaments sans l’avis de votre équipe médicale référente.'**
  String forgottenSince(String date, String time);

  /// No description provided for @alreadyTaken.
  ///
  /// In fr, this message translates to:
  /// **'Je les ai déjà pris'**
  String get alreadyTaken;

  /// No description provided for @stockOutBanner.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{Stock épuisé} other{Stocks épuisés}}'**
  String stockOutBanner(int count);

  /// Banner action: one-tap refill of the boxes to renew.
  ///
  /// In fr, this message translates to:
  /// **'J’ai récupéré mes boîtes'**
  String get refillAction;

  /// No description provided for @entryWhichDrug.
  ///
  /// In fr, this message translates to:
  /// **'Quel médicament ?'**
  String get entryWhichDrug;

  /// No description provided for @entrySearchHint.
  ///
  /// In fr, this message translates to:
  /// **'Le nom écrit sur la boîte, ou la molécule'**
  String get entrySearchHint;

  /// No description provided for @entryUseFree.
  ///
  /// In fr, this message translates to:
  /// **'Utiliser « {name} »'**
  String entryUseFree(String name);

  /// No description provided for @entryUseFreeHint.
  ///
  /// In fr, this message translates to:
  /// **'Pas dans la liste : saisie libre'**
  String get entryUseFreeHint;

  /// No description provided for @entryWhichForm.
  ///
  /// In fr, this message translates to:
  /// **'Sous quelle forme ?'**
  String get entryWhichForm;

  /// No description provided for @entryWhichBoxes.
  ///
  /// In fr, this message translates to:
  /// **'Quelles boîtes {elision, select, yes{d’} other{de }}{name} avez-vous ?'**
  String entryWhichBoxes(String elision, String name);

  /// No description provided for @entryBoxesHelp.
  ///
  /// In fr, this message translates to:
  /// **'Touchez chaque boîte de votre ordonnance : regardez le chiffre écrit après le nom.'**
  String get entryBoxesHelp;

  /// No description provided for @entryOtherBox.
  ///
  /// In fr, this message translates to:
  /// **'Autre boîte'**
  String get entryOtherBox;

  /// No description provided for @entryWrittenOnBox.
  ///
  /// In fr, this message translates to:
  /// **'Écrit sur la boîte'**
  String get entryWrittenOnBox;

  /// No description provided for @entryWrittenOnBoxHint.
  ///
  /// In fr, this message translates to:
  /// **'ex. 5'**
  String get entryWrittenOnBoxHint;

  /// No description provided for @entryHowMany.
  ///
  /// In fr, this message translates to:
  /// **'Combien {elision, select, yes{d’} other{de }}{units} dans la boîte ?'**
  String entryHowMany(String elision, String units);

  /// No description provided for @entryUsualSizes.
  ///
  /// In fr, this message translates to:
  /// **'Formats courants pour cette boîte'**
  String get entryUsualSizes;

  /// No description provided for @entryCheck.
  ///
  /// In fr, this message translates to:
  /// **'Tout est juste ?'**
  String get entryCheck;

  /// No description provided for @entryStepBoxes.
  ///
  /// In fr, this message translates to:
  /// **'Vos boîtes'**
  String get entryStepBoxes;

  /// No description provided for @entryStepCheck.
  ///
  /// In fr, this message translates to:
  /// **'Vérifier'**
  String get entryStepCheck;

  /// No description provided for @entryModify.
  ///
  /// In fr, this message translates to:
  /// **'Modifier'**
  String get entryModify;

  /// No description provided for @entryContinue.
  ///
  /// In fr, this message translates to:
  /// **'Continuer'**
  String get entryContinue;

  /// No description provided for @entryBack.
  ///
  /// In fr, this message translates to:
  /// **'Retour'**
  String get entryBack;

  /// No description provided for @entryIntakesLater.
  ///
  /// In fr, this message translates to:
  /// **'Les prises de médicaments (heure, quantité à prendre) se règlent ensuite dans Traitement › Planning.'**
  String get entryIntakesLater;

  /// No description provided for @listAnd.
  ///
  /// In fr, this message translates to:
  /// **' et '**
  String get listAnd;

  /// No description provided for @boxOf.
  ///
  /// In fr, this message translates to:
  /// **'boîte de {size}'**
  String boxOf(int size);

  /// No description provided for @openedOn.
  ///
  /// In fr, this message translates to:
  /// **'ouverte le {date}'**
  String openedOn(String date);

  /// No description provided for @estimatedEnd.
  ///
  /// In fr, this message translates to:
  /// **'fin estimée le {date}'**
  String estimatedEnd(String date);

  /// No description provided for @todayDate.
  ///
  /// In fr, this message translates to:
  /// **'Aujourd’hui, {date}'**
  String todayDate(String date);

  /// No description provided for @drugSheetTitle.
  ///
  /// In fr, this message translates to:
  /// **'Fiche du médicament'**
  String get drugSheetTitle;

  /// No description provided for @drugSheetHint.
  ///
  /// In fr, this message translates to:
  /// **'Touchez une ligne ou une boîte pour la corriger.'**
  String get drugSheetHint;

  /// No description provided for @drugSheetDrug.
  ///
  /// In fr, this message translates to:
  /// **'Médicament'**
  String get drugSheetDrug;

  /// No description provided for @drugSheetBoxes.
  ///
  /// In fr, this message translates to:
  /// **'Vos boîtes'**
  String get drugSheetBoxes;

  /// No description provided for @drugSheetNoIntake.
  ///
  /// In fr, this message translates to:
  /// **'Dans aucune prise de médicaments'**
  String get drugSheetNoIntake;

  /// No description provided for @doseAtTime.
  ///
  /// In fr, this message translates to:
  /// **'{dose} à {time}'**
  String doseAtTime(String dose, String time);

  /// No description provided for @drugSheetIntakesHint.
  ///
  /// In fr, this message translates to:
  /// **'Les prises de médicaments se règlent dans Traitement › Planning.'**
  String get drugSheetIntakesHint;

  /// No description provided for @otherActions.
  ///
  /// In fr, this message translates to:
  /// **'Autres actions'**
  String get otherActions;

  /// No description provided for @stopDrugDetail.
  ///
  /// In fr, this message translates to:
  /// **'Il reste dans l’historique.'**
  String get stopDrugDetail;

  /// No description provided for @addNote.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter une note'**
  String get addNote;

  /// No description provided for @addNoteDetail.
  ///
  /// In fr, this message translates to:
  /// **'Une remarque à garder sur ce médicament.'**
  String get addNoteDetail;

  /// No description provided for @deleteDrugDetail.
  ///
  /// In fr, this message translates to:
  /// **'Retiré de vos listes. L’historique des prises de médicaments est conservé.'**
  String get deleteDrugDetail;

  /// No description provided for @boxOpenedStep.
  ///
  /// In fr, this message translates to:
  /// **'Ouverte le {date}'**
  String boxOpenedStep(String date);

  /// No description provided for @today.
  ///
  /// In fr, this message translates to:
  /// **'Aujourd’hui'**
  String get today;

  /// No description provided for @unitsLeft.
  ///
  /// In fr, this message translates to:
  /// **'reste environ {count} {units}'**
  String unitsLeft(int count, String units);

  /// No description provided for @estimatedEndStep.
  ///
  /// In fr, this message translates to:
  /// **'Fin estimée le {date}'**
  String estimatedEndStep(String date);

  /// No description provided for @inDays.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{aujourd’hui} =1{demain} other{dans {count} jours}}'**
  String inDays(int count);

  /// No description provided for @reserveStep.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{Puis la boîte en réserve} other{Puis les {count} boîtes en réserve}}'**
  String reserveStep(int count);

  /// No description provided for @untilDate.
  ///
  /// In fr, this message translates to:
  /// **'jusqu’au {date}'**
  String untilDate(String date);

  /// No description provided for @toRenewTag.
  ///
  /// In fr, this message translates to:
  /// **'À renouveler'**
  String get toRenewTag;

  /// No description provided for @intakeTitle.
  ///
  /// In fr, this message translates to:
  /// **'Prise de médicaments : {label}'**
  String intakeTitle(String label);

  /// No description provided for @questionOf.
  ///
  /// In fr, this message translates to:
  /// **'Question {index} sur {count} · {name}'**
  String questionOf(int index, int count, String name);

  /// No description provided for @intakeQTime.
  ///
  /// In fr, this message translates to:
  /// **'l’heure'**
  String get intakeQTime;

  /// No description provided for @intakeQDrugs.
  ///
  /// In fr, this message translates to:
  /// **'les médicaments'**
  String get intakeQDrugs;

  /// No description provided for @intakeWhatTime.
  ///
  /// In fr, this message translates to:
  /// **'À quelle heure prenez-vous vos médicaments ?'**
  String get intakeWhatTime;

  /// No description provided for @minus15.
  ///
  /// In fr, this message translates to:
  /// **'15 minutes plus tôt'**
  String get minus15;

  /// No description provided for @decrease.
  ///
  /// In fr, this message translates to:
  /// **'Diminuer'**
  String get decrease;

  /// No description provided for @increase.
  ///
  /// In fr, this message translates to:
  /// **'Augmenter'**
  String get increase;

  /// No description provided for @typeNumber.
  ///
  /// In fr, this message translates to:
  /// **'Saisir le nombre'**
  String get typeNumber;

  /// No description provided for @plus15.
  ///
  /// In fr, this message translates to:
  /// **'15 minutes plus tard'**
  String get plus15;

  /// No description provided for @byQuarter.
  ///
  /// In fr, this message translates to:
  /// **'Par pas de 15 min. Touchez l’heure pour la choisir.'**
  String get byQuarter;

  /// No description provided for @labelMorning.
  ///
  /// In fr, this message translates to:
  /// **'Matin'**
  String get labelMorning;

  /// No description provided for @labelNoon.
  ///
  /// In fr, this message translates to:
  /// **'Midi'**
  String get labelNoon;

  /// No description provided for @labelEvening.
  ///
  /// In fr, this message translates to:
  /// **'Soir'**
  String get labelEvening;

  /// No description provided for @labelBedtime.
  ///
  /// In fr, this message translates to:
  /// **'Coucher'**
  String get labelBedtime;

  /// No description provided for @whichDays.
  ///
  /// In fr, this message translates to:
  /// **'Quels jours ?'**
  String get whichDays;

  /// No description provided for @intakeWhichDrugs.
  ///
  /// In fr, this message translates to:
  /// **'Quels médicaments prenez-vous à {time} ?'**
  String intakeWhichDrugs(String time);

  /// No description provided for @intakeWhichDrugsHelp.
  ///
  /// In fr, this message translates to:
  /// **'Cochez tout ce que vous prenez à ce moment-là.'**
  String get intakeWhichDrugsHelp;

  /// No description provided for @alsoAt.
  ///
  /// In fr, this message translates to:
  /// **'aussi prévu à {times}'**
  String alsoAt(String times);

  /// No description provided for @drugNotInList.
  ///
  /// In fr, this message translates to:
  /// **'Médicament absent de la liste'**
  String get drugNotInList;

  /// No description provided for @drugNotInListHint.
  ///
  /// In fr, this message translates to:
  /// **'Il sera ajouté à l’onglet Médicaments.'**
  String get drugNotInListHint;

  /// No description provided for @intakeHowMuch.
  ///
  /// In fr, this message translates to:
  /// **'Combien {elision, select, yes{d’} other{de }}{drug} prenez-vous à {time} ?'**
  String intakeHowMuch(String elision, String drug, String time);

  /// No description provided for @asOnPrescription.
  ///
  /// In fr, this message translates to:
  /// **'Comme écrit sur votre ordonnance.'**
  String get asOnPrescription;

  /// No description provided for @howManyPerBox.
  ///
  /// In fr, this message translates to:
  /// **'Combien {elision, select, yes{d’} other{de }}{units} de chaque boîte ?'**
  String howManyPerBox(String elision, String units);

  /// No description provided for @toTake.
  ///
  /// In fr, this message translates to:
  /// **'À prendre : {dose}'**
  String toTake(String dose);

  /// No description provided for @typedDoseNoFit.
  ///
  /// In fr, this message translates to:
  /// **'Cette dose ne tombe pas juste avec vos boîtes. Vérifiez la dose ou réglez boîte par boîte ci-dessous.'**
  String get typedDoseNoFit;

  /// No description provided for @halfNotConfirmed.
  ///
  /// In fr, this message translates to:
  /// **'Cette dose demande de couper un comprimé en deux. Vérifiez qu’il porte une barre de sécabilité, ou demandez à votre pharmacien.'**
  String get halfNotConfirmed;

  /// No description provided for @thatIs.
  ///
  /// In fr, this message translates to:
  /// **'soit {detail}'**
  String thatIs(String detail);

  /// No description provided for @nothingToTake.
  ///
  /// In fr, this message translates to:
  /// **'Ajoutez au moins une unité'**
  String get nothingToTake;

  /// No description provided for @touchToFix.
  ///
  /// In fr, this message translates to:
  /// **'Touchez une ligne pour la corriger.'**
  String get touchToFix;

  /// No description provided for @ficheModified.
  ///
  /// In fr, this message translates to:
  /// **'modifié'**
  String get ficheModified;

  /// No description provided for @ficheNew.
  ///
  /// In fr, this message translates to:
  /// **'nouveau'**
  String get ficheNew;

  /// No description provided for @ficheEveryDay.
  ///
  /// In fr, this message translates to:
  /// **'Tous les jours'**
  String get ficheEveryDay;

  /// No description provided for @ficheSteps.
  ///
  /// In fr, this message translates to:
  /// **'Paliers de dose'**
  String get ficheSteps;

  /// No description provided for @ficheNoSteps.
  ///
  /// In fr, this message translates to:
  /// **'Aucun'**
  String get ficheNoSteps;

  /// No description provided for @ficheDeleteIntake.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer cette prise de médicaments'**
  String get ficheDeleteIntake;

  /// No description provided for @ficheDrugCount.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 médicament} other{{count} médicaments}}'**
  String ficheDrugCount(int count);

  /// No description provided for @ficheAppliesFrom.
  ///
  /// In fr, this message translates to:
  /// **'Les changements s’appliquent à partir de la prise de médicaments de {when}. Les précédentes ne changent pas.'**
  String ficheAppliesFrom(String when);

  /// No description provided for @whenToday.
  ///
  /// In fr, this message translates to:
  /// **'aujourd’hui {time}'**
  String whenToday(String time);

  /// No description provided for @whenTomorrow.
  ///
  /// In fr, this message translates to:
  /// **'demain {time}'**
  String whenTomorrow(String time);

  /// No description provided for @shortBloodPressure.
  ///
  /// In fr, this message translates to:
  /// **'Tension'**
  String get shortBloodPressure;

  /// No description provided for @shortFluidIntake.
  ///
  /// In fr, this message translates to:
  /// **'Boissons'**
  String get shortFluidIntake;

  /// No description provided for @shortUrineOutput.
  ///
  /// In fr, this message translates to:
  /// **'Diurèse'**
  String get shortUrineOutput;

  /// No description provided for @goalShort.
  ///
  /// In fr, this message translates to:
  /// **'objectif {amount}'**
  String goalShort(String amount);

  /// No description provided for @drinksSamePeriod.
  ///
  /// In fr, this message translates to:
  /// **'Boissons sur la même période : {amount}'**
  String drinksSamePeriod(String amount);

  /// No description provided for @onDate.
  ///
  /// In fr, this message translates to:
  /// **'le {date}'**
  String onDate(String date);

  /// No description provided for @trendSince.
  ///
  /// In fr, this message translates to:
  /// **'{delta} depuis le {date}'**
  String trendSince(String delta, String date);

  /// No description provided for @whatToNote.
  ///
  /// In fr, this message translates to:
  /// **'Que voulez-vous noter ?'**
  String get whatToNote;

  /// No description provided for @bloodTestResults.
  ///
  /// In fr, this message translates to:
  /// **'Résultats d’une prise de sang'**
  String get bloodTestResults;

  /// No description provided for @todayMeasures.
  ///
  /// In fr, this message translates to:
  /// **'Mesures du jour'**
  String get todayMeasures;

  /// No description provided for @over24h.
  ///
  /// In fr, this message translates to:
  /// **'sur 24 h'**
  String get over24h;

  /// No description provided for @twoNumbers.
  ///
  /// In fr, this message translates to:
  /// **'2 chiffres'**
  String get twoNumbers;

  /// No description provided for @upcomingShort.
  ///
  /// In fr, this message translates to:
  /// **'À venir'**
  String get upcomingShort;

  /// No description provided for @measureOfDay.
  ///
  /// In fr, this message translates to:
  /// **'{name} du jour'**
  String measureOfDay(String name);

  /// No description provided for @bigNumber.
  ///
  /// In fr, this message translates to:
  /// **'Le grand chiffre'**
  String get bigNumber;

  /// No description provided for @smallNumber.
  ///
  /// In fr, this message translates to:
  /// **'Le petit chiffre'**
  String get smallNumber;

  /// No description provided for @todayAt.
  ///
  /// In fr, this message translates to:
  /// **'aujourd’hui {time}'**
  String todayAt(String time);

  /// No description provided for @teamGoalTitle.
  ///
  /// In fr, this message translates to:
  /// **'Objectif de boissons'**
  String get teamGoalTitle;

  /// No description provided for @teamGoalHelp.
  ///
  /// In fr, this message translates to:
  /// **'Donné par votre équipe, par 24 h'**
  String get teamGoalHelp;

  /// No description provided for @addTeamGoal.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter l’objectif donné par votre équipe'**
  String get addTeamGoal;

  /// No description provided for @teamGoal.
  ///
  /// In fr, this message translates to:
  /// **'Objectif donné par votre équipe : {amount}'**
  String teamGoal(String amount);

  /// No description provided for @drinksLast24h.
  ///
  /// In fr, this message translates to:
  /// **'Boissons des dernières 24 h'**
  String get drinksLast24h;

  /// No description provided for @urineLast24h.
  ///
  /// In fr, this message translates to:
  /// **'Diurèse des dernières 24 h'**
  String get urineLast24h;

  /// No description provided for @drunkBetween.
  ///
  /// In fr, this message translates to:
  /// **'Total bu de {start} à {end} (même période que la diurèse)'**
  String drunkBetween(String start, String end);

  /// No description provided for @collectedBetween.
  ///
  /// In fr, this message translates to:
  /// **'Total recueilli de {start} à {end}'**
  String collectedBetween(String start, String end);

  /// No description provided for @litres.
  ///
  /// In fr, this message translates to:
  /// **'litres'**
  String get litres;

  /// No description provided for @drinksSamePeriodTitle.
  ///
  /// In fr, this message translates to:
  /// **'Boissons sur la même période'**
  String get drinksSamePeriodTitle;

  /// No description provided for @notEnteredYet.
  ///
  /// In fr, this message translates to:
  /// **'Pas encore saisies'**
  String get notEnteredYet;

  /// No description provided for @last7Days.
  ///
  /// In fr, this message translates to:
  /// **'7 derniers jours'**
  String get last7Days;

  /// No description provided for @dailyBarsSemantics.
  ///
  /// In fr, this message translates to:
  /// **'7 derniers jours : {values}'**
  String dailyBarsSemantics(String values);

  /// No description provided for @inOut7Days.
  ///
  /// In fr, this message translates to:
  /// **'Entrées et sorties, 7 jours'**
  String get inOut7Days;

  /// No description provided for @labHistory.
  ///
  /// In fr, this message translates to:
  /// **'Historique des bilans'**
  String get labHistory;

  /// No description provided for @panelOf.
  ///
  /// In fr, this message translates to:
  /// **'Bilan du {date}'**
  String panelOf(String date);

  /// No description provided for @noLabPanelYet.
  ///
  /// In fr, this message translates to:
  /// **'Aucun bilan pour l’instant'**
  String get noLabPanelYet;

  /// No description provided for @labPanelsSince.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 bilan depuis le {date}} other{{count} bilans depuis le {date}}}'**
  String labPanelsSince(int count, String date);

  /// No description provided for @bloodTest.
  ///
  /// In fr, this message translates to:
  /// **'Prise de sang'**
  String get bloodTest;

  /// No description provided for @otherLab.
  ///
  /// In fr, this message translates to:
  /// **'Autre analyse'**
  String get otherLab;

  /// No description provided for @otherLabHint.
  ///
  /// In fr, this message translates to:
  /// **'Une analyse ajoutée ici reste dans la liste pour les prochains bilans.'**
  String get otherLabHint;

  /// No description provided for @roleNephrologist.
  ///
  /// In fr, this message translates to:
  /// **'Néphrologue'**
  String get roleNephrologist;

  /// No description provided for @roleNurse.
  ///
  /// In fr, this message translates to:
  /// **'Infirmier/ère'**
  String get roleNurse;

  /// No description provided for @roleDietitian.
  ///
  /// In fr, this message translates to:
  /// **'Diététicien/ne'**
  String get roleDietitian;

  /// No description provided for @rolePharmacy.
  ///
  /// In fr, this message translates to:
  /// **'Pharmacie'**
  String get rolePharmacy;

  /// No description provided for @roleLaboratory.
  ///
  /// In fr, this message translates to:
  /// **'Laboratoire'**
  String get roleLaboratory;

  /// No description provided for @rolePsychologist.
  ///
  /// In fr, this message translates to:
  /// **'Psychologue'**
  String get rolePsychologist;

  /// No description provided for @roleGp.
  ///
  /// In fr, this message translates to:
  /// **'Médecin traitant'**
  String get roleGp;

  /// No description provided for @roleSocialWorker.
  ///
  /// In fr, this message translates to:
  /// **'Assistant/e social/e'**
  String get roleSocialWorker;

  /// No description provided for @roleOther.
  ///
  /// In fr, this message translates to:
  /// **'Autre'**
  String get roleOther;

  /// No description provided for @call.
  ///
  /// In fr, this message translates to:
  /// **'Appeler'**
  String get call;

  /// No description provided for @callPharmacy.
  ///
  /// In fr, this message translates to:
  /// **'Appeler la pharmacie'**
  String get callPharmacy;

  /// No description provided for @myTeam.
  ///
  /// In fr, this message translates to:
  /// **'Équipe médicale référente'**
  String get myTeam;

  /// No description provided for @teamAndContacts.
  ///
  /// In fr, this message translates to:
  /// **'Équipe médicale et contacts'**
  String get teamAndContacts;

  /// No description provided for @teamAndContactsShort.
  ///
  /// In fr, this message translates to:
  /// **'Contacts'**
  String get teamAndContactsShort;

  /// No description provided for @teamAndContactsDetail.
  ///
  /// In fr, this message translates to:
  /// **'Centre de greffe, médecin traitant, pharmacie'**
  String get teamAndContactsDetail;

  /// No description provided for @addContact.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter un contact'**
  String get addContact;

  /// No description provided for @editContact.
  ///
  /// In fr, this message translates to:
  /// **'Modifier le contact'**
  String get editContact;

  /// No description provided for @mainContact.
  ///
  /// In fr, this message translates to:
  /// **'Contact principal'**
  String get mainContact;

  /// No description provided for @editMainContact.
  ///
  /// In fr, this message translates to:
  /// **'Modifier le contact principal'**
  String get editMainContact;

  /// No description provided for @fillMainContact.
  ///
  /// In fr, this message translates to:
  /// **'Renseigner le contact principal'**
  String get fillMainContact;

  /// No description provided for @openingHours.
  ///
  /// In fr, this message translates to:
  /// **'Heures ouvrables'**
  String get openingHours;

  /// No description provided for @afterHours.
  ///
  /// In fr, this message translates to:
  /// **'En dehors des heures ouvrables'**
  String get afterHours;

  /// No description provided for @afterHoursDetail.
  ///
  /// In fr, this message translates to:
  /// **'Nuit, week-end, jours fériés'**
  String get afterHoursDetail;

  /// No description provided for @otherContacts.
  ///
  /// In fr, this message translates to:
  /// **'Autres contacts'**
  String get otherContacts;

  /// No description provided for @usualPharmacy.
  ///
  /// In fr, this message translates to:
  /// **'Ma pharmacie habituelle'**
  String get usualPharmacy;

  /// No description provided for @usualPharmacyDetail.
  ///
  /// In fr, this message translates to:
  /// **'Proposée avec le bouton « Appeler la pharmacie » sur les écrans de stock.'**
  String get usualPharmacyDetail;

  /// No description provided for @teamPlace.
  ///
  /// In fr, this message translates to:
  /// **'Lieu (facultatif)'**
  String get teamPlace;

  /// No description provided for @teamPlaceHint.
  ///
  /// In fr, this message translates to:
  /// **'Ex. : CHU · consultation greffe'**
  String get teamPlaceHint;

  /// No description provided for @openingDays.
  ///
  /// In fr, this message translates to:
  /// **'Du lundi au vendredi'**
  String get openingDays;

  /// Switch on the team sheet: reachable at any time, hides opening hours and after-hours number.
  ///
  /// In fr, this message translates to:
  /// **'Joignable 24 h/24, 7 j/7'**
  String get teamAlwaysOpen;

  /// No description provided for @whoIsIt.
  ///
  /// In fr, this message translates to:
  /// **'Qui est-ce ?'**
  String get whoIsIt;

  /// No description provided for @contactName.
  ///
  /// In fr, this message translates to:
  /// **'Nom'**
  String get contactName;

  /// No description provided for @afterHoursShort.
  ///
  /// In fr, this message translates to:
  /// **'en dehors des heures'**
  String get afterHoursShort;

  /// No description provided for @openingHoursShort.
  ///
  /// In fr, this message translates to:
  /// **'heures ouvrables'**
  String get openingHoursShort;

  /// No description provided for @settingsGroupIntakes.
  ///
  /// In fr, this message translates to:
  /// **'Mes prises de médicaments'**
  String get settingsGroupIntakes;

  /// No description provided for @settingsGroupTracking.
  ///
  /// In fr, this message translates to:
  /// **'Mon suivi'**
  String get settingsGroupTracking;

  /// No description provided for @settingsGroupApp.
  ///
  /// In fr, this message translates to:
  /// **'L’application'**
  String get settingsGroupApp;

  /// No description provided for @display.
  ///
  /// In fr, this message translates to:
  /// **'Affichage'**
  String get display;

  /// No description provided for @largeTextOn.
  ///
  /// In fr, this message translates to:
  /// **'Grand texte : activé'**
  String get largeTextOn;

  /// No description provided for @largeTextOff.
  ///
  /// In fr, this message translates to:
  /// **'Grand texte : désactivé'**
  String get largeTextOff;

  /// No description provided for @myPharmacy.
  ///
  /// In fr, this message translates to:
  /// **'Ma pharmacie'**
  String get myPharmacy;

  /// No description provided for @noPharmacy.
  ///
  /// In fr, this message translates to:
  /// **'Ajoutez-la dans Équipe médicale référente (type Pharmacie)'**
  String get noPharmacy;

  /// No description provided for @tierPlanned.
  ///
  /// In fr, this message translates to:
  /// **'Heure prévue'**
  String get tierPlanned;

  /// No description provided for @lateState.
  ///
  /// In fr, this message translates to:
  /// **'En retard'**
  String get lateState;

  /// No description provided for @tierMissed.
  ///
  /// In fr, this message translates to:
  /// **'Prise de médicaments oubliée'**
  String get tierMissed;

  /// No description provided for @lateNoted.
  ///
  /// In fr, this message translates to:
  /// **'Le retard est noté dans votre historique.'**
  String get lateNoted;

  /// No description provided for @lateRepeat.
  ///
  /// In fr, this message translates to:
  /// **'Si les retards se répètent, vous pouvez en parler à votre équipe médicale référente.'**
  String get lateRepeat;

  /// No description provided for @lateCount.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{C’est votre 1er retard en 7 jours.} other{C’est votre {count}e retard en 7 jours.}}'**
  String lateCount(int count);

  /// No description provided for @veryLateReport.
  ///
  /// In fr, this message translates to:
  /// **'Signalez ce retard à votre équipe médicale référente lors de votre prochain rendez-vous de suivi.'**
  String get veryLateReport;

  /// No description provided for @veryLateReportOn.
  ///
  /// In fr, this message translates to:
  /// **'Signalez ce retard à votre équipe médicale référente lors de votre prochain rendez-vous de suivi ({date}).'**
  String veryLateReportOn(String date);

  /// No description provided for @veryLateRepeated.
  ///
  /// In fr, this message translates to:
  /// **'{count}e retard important en 7 jours : prévenez votre équipe rapidement.'**
  String veryLateRepeated(int count);

  /// No description provided for @forgottenAfterValidated.
  ///
  /// In fr, this message translates to:
  /// **'Validée après {time}, au-delà de la moitié du temps avant la prise de médicaments suivante.'**
  String forgottenAfterValidated(String time);

  /// No description provided for @missedAdvice.
  ///
  /// In fr, this message translates to:
  /// **'En cas de doute, appelez votre équipe. Ne doublez pas la dose et ne décalez pas la prise de médicaments suivante sans son avis.'**
  String get missedAdvice;

  /// No description provided for @followProtocol.
  ///
  /// In fr, this message translates to:
  /// **'Suivez les consignes de votre équipe en cas d’oubli :'**
  String get followProtocol;

  /// No description provided for @protocolNotYet.
  ///
  /// In fr, this message translates to:
  /// **'Vous n’avez pas encore enregistré les consignes de votre équipe.'**
  String get protocolNotYet;

  /// No description provided for @protocolEnter.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer les consignes'**
  String get protocolEnter;

  /// No description provided for @callTeam.
  ///
  /// In fr, this message translates to:
  /// **'Appeler l’équipe'**
  String get callTeam;

  /// No description provided for @aboutBrief.
  ///
  /// In fr, this message translates to:
  /// **'Néovie en bref'**
  String get aboutBrief;

  /// No description provided for @aboutBriefDoes.
  ///
  /// In fr, this message translates to:
  /// **'Vous aide à suivre vos prises de médicaments, vos rendez-vous et vos résultats.'**
  String get aboutBriefDoes;

  /// No description provided for @aboutBriefNoDose.
  ///
  /// In fr, this message translates to:
  /// **'Ne donne jamais de conseil de dose.'**
  String get aboutBriefNoDose;

  /// No description provided for @aboutData.
  ///
  /// In fr, this message translates to:
  /// **'Vos données'**
  String get aboutData;

  /// No description provided for @aboutDataText.
  ///
  /// In fr, this message translates to:
  /// **'Elles restent sur votre téléphone, chiffrées. Rien n’est envoyé.'**
  String get aboutDataText;

  /// No description provided for @aboutBackup.
  ///
  /// In fr, this message translates to:
  /// **'Sauvegarder mes données'**
  String get aboutBackup;

  /// No description provided for @aboutSources.
  ///
  /// In fr, this message translates to:
  /// **'Sources'**
  String get aboutSources;

  /// No description provided for @aboutSourcesText.
  ///
  /// In fr, this message translates to:
  /// **'Données issues de la base de données publique des médicaments (base-donnees-publique.​medicaments.​gouv.fr), mise à jour du {date}. Cette mention ne vaut pas caution de l’ANSM, de la HAS ou de l’UNCAM.'**
  String aboutSourcesText(String date);

  /// No description provided for @aboutPrivacy.
  ///
  /// In fr, this message translates to:
  /// **'Confidentialité'**
  String get aboutPrivacy;

  /// No description provided for @aboutPrivacyText.
  ///
  /// In fr, this message translates to:
  /// **'Néovie ne collecte aucune donnée. Tout ce que vous saisissez reste sur votre téléphone, dans une base chiffrée. Aucun compte, aucun serveur, aucune publicité, aucun suivi.\n\nLes photos et documents lus pour remplir l’application sont analysés sur le téléphone ; rien n’est envoyé. Une sauvegarde n’est créée que si vous la demandez, à l’endroit que vous choisissez, protégée par votre mot de passe.\n\nLes notifications n’affichent jamais le nom d’un médicament.\n\nSupprimer l’application efface toutes ses données du téléphone. Vos sauvegardes restent là où vous les avez mises.'**
  String get aboutPrivacyText;

  /// No description provided for @aboutLegal.
  ///
  /// In fr, this message translates to:
  /// **'Mentions légales'**
  String get aboutLegal;

  /// No description provided for @aboutLegalText.
  ///
  /// In fr, this message translates to:
  /// **'Néovie est une application de suivi personnel. Elle n’est pas un dispositif médical, ne pose pas de diagnostic et ne donne jamais de conseil de dose. Suivez toujours les consignes de votre équipe médicale référente.\n\nÉditeur : Clebam\nContact : https://github.com/Clebam/neovie\n\nHébergeur de la page de présentation : GitHub, Inc., 88 Colin P. Kelly Jr. Street, San Francisco, CA 94107, États-Unis.'**
  String get aboutLegalText;

  /// No description provided for @aboutLicences.
  ///
  /// In fr, this message translates to:
  /// **'Licences des logiciels libres'**
  String get aboutLicences;

  /// No description provided for @aboutVersion.
  ///
  /// In fr, this message translates to:
  /// **'Version {version} (build {build}) · {commit}'**
  String aboutVersion(String version, String build, String commit);

  /// No description provided for @pillTab.
  ///
  /// In fr, this message translates to:
  /// **'Pilulier'**
  String get pillTab;

  /// No description provided for @pillPrepareTitle.
  ///
  /// In fr, this message translates to:
  /// **'Préparer mon pilulier de la semaine'**
  String get pillPrepareTitle;

  /// No description provided for @pillPrepareTitleShort.
  ///
  /// In fr, this message translates to:
  /// **'Préparer mon pilulier'**
  String get pillPrepareTitleShort;

  /// No description provided for @pillWeek.
  ///
  /// In fr, this message translates to:
  /// **'Semaine du {start} au {end}'**
  String pillWeek(String start, String end);

  /// No description provided for @pillChangesOn.
  ///
  /// In fr, this message translates to:
  /// **'{drug} change le {date}'**
  String pillChangesOn(String drug, String date);

  /// No description provided for @pillCurrent.
  ///
  /// In fr, this message translates to:
  /// **'Pilulier en cours'**
  String get pillCurrent;

  /// No description provided for @pillCurrentWeek.
  ///
  /// In fr, this message translates to:
  /// **'du {start} au {end}, préparé le {prepared}'**
  String pillCurrentWeek(String start, String end, String prepared);

  /// No description provided for @pillLastCell.
  ///
  /// In fr, this message translates to:
  /// **'dernière case : {day} {slot}'**
  String pillLastCell(String day, String slot);

  /// No description provided for @pillToCheck.
  ///
  /// In fr, this message translates to:
  /// **'Vérifiez votre pilulier'**
  String get pillToCheck;

  /// No description provided for @pillToCheckChanged.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{{drugs} a été modifié} other{{drugs} ont été modifiés}} depuis sa préparation.'**
  String pillToCheckChanged(int count, String drugs);

  /// No description provided for @pillToCheckAdded.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{{drugs} a été ajouté} other{{drugs} ont été ajoutés}} depuis sa préparation.'**
  String pillToCheckAdded(int count, String drugs);

  /// No description provided for @pillToCheckStopped.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{{drugs} a été arrêté} other{{drugs} ont été arrêtés}} depuis sa préparation.'**
  String pillToCheckStopped(int count, String drugs);

  /// No description provided for @pillToCheckDone.
  ///
  /// In fr, this message translates to:
  /// **'C’est vérifié'**
  String get pillToCheckDone;

  /// No description provided for @pillFromToday.
  ///
  /// In fr, this message translates to:
  /// **'À partir d’aujourd’hui : les jours passés ne sont pas comptés.'**
  String get pillFromToday;

  /// No description provided for @pillReminder.
  ///
  /// In fr, this message translates to:
  /// **'Rappel en fin de pilulier'**
  String get pillReminder;

  /// No description provided for @pillReminderDetail.
  ///
  /// In fr, this message translates to:
  /// **'Une notification pour préparer le suivant'**
  String get pillReminderDetail;

  /// No description provided for @pillReminderNeedsOne.
  ///
  /// In fr, this message translates to:
  /// **'Disponible après la préparation d’un premier pilulier'**
  String get pillReminderNeedsOne;

  /// No description provided for @pillReminderWhen.
  ///
  /// In fr, this message translates to:
  /// **'Quand'**
  String get pillReminderWhen;

  /// No description provided for @pillReminderWhenValue.
  ///
  /// In fr, this message translates to:
  /// **'Le jour de la dernière case, à {time}'**
  String pillReminderWhenValue(String time);

  /// No description provided for @pillFormatUnset.
  ///
  /// In fr, this message translates to:
  /// **'Format : à choisir à la première préparation'**
  String get pillFormatUnset;

  /// No description provided for @pillFormatValue.
  ///
  /// In fr, this message translates to:
  /// **'Format · 7 jours, {slots}'**
  String pillFormatValue(String slots);

  /// No description provided for @pillFormatTwo.
  ///
  /// In fr, this message translates to:
  /// **'Matin et Soir'**
  String get pillFormatTwo;

  /// No description provided for @pillFormatFour.
  ///
  /// In fr, this message translates to:
  /// **'Matin, Midi, Soir et Coucher'**
  String get pillFormatFour;

  /// No description provided for @pillFormatTitle.
  ///
  /// In fr, this message translates to:
  /// **'Format du pilulier'**
  String get pillFormatTitle;

  /// No description provided for @pillFormatQuestion.
  ///
  /// In fr, this message translates to:
  /// **'Combien de cases par jour ?'**
  String get pillFormatQuestion;

  /// No description provided for @pillDirectionQuestion.
  ///
  /// In fr, this message translates to:
  /// **'Dans quel sens ?'**
  String get pillDirectionQuestion;

  /// No description provided for @pillDaysAcross.
  ///
  /// In fr, this message translates to:
  /// **'Les jours en colonnes (L M M J V S D en haut)'**
  String get pillDaysAcross;

  /// No description provided for @pillDaysDown.
  ///
  /// In fr, this message translates to:
  /// **'Les jours en lignes'**
  String get pillDaysDown;

  /// No description provided for @pillDayLetters.
  ///
  /// In fr, this message translates to:
  /// **'L M M J V S D'**
  String get pillDayLetters;

  /// No description provided for @pillSlotMorning.
  ///
  /// In fr, this message translates to:
  /// **'Matin'**
  String get pillSlotMorning;

  /// No description provided for @pillSlotMorningShort.
  ///
  /// In fr, this message translates to:
  /// **'Mat.'**
  String get pillSlotMorningShort;

  /// No description provided for @pillSlotNoon.
  ///
  /// In fr, this message translates to:
  /// **'Midi'**
  String get pillSlotNoon;

  /// No description provided for @pillSlotEvening.
  ///
  /// In fr, this message translates to:
  /// **'Soir'**
  String get pillSlotEvening;

  /// No description provided for @pillSlotNight.
  ///
  /// In fr, this message translates to:
  /// **'Coucher'**
  String get pillSlotNight;

  /// No description provided for @pillSlotNightShort.
  ///
  /// In fr, this message translates to:
  /// **'Couch.'**
  String get pillSlotNightShort;

  /// No description provided for @pillTipCalm.
  ///
  /// In fr, this message translates to:
  /// **'Préparez au calme, avec votre ordonnance sous les yeux.'**
  String get pillTipCalm;

  /// No description provided for @pillTipBlister.
  ///
  /// In fr, this message translates to:
  /// **'Avant de sortir un médicament de sa plaquette à l’avance, vérifiez avec votre pharmacien que c’est possible. Selon votre pilulier, une plaquette découpée à la bonne taille peut y entrer.'**
  String get pillTipBlister;

  /// No description provided for @pillTipDrawings.
  ///
  /// In fr, this message translates to:
  /// **'Les dessins des médicaments ne correspondent pas forcément à leur forme ou à leur couleur réelles.'**
  String get pillTipDrawings;

  /// No description provided for @pillToTakeOut.
  ///
  /// In fr, this message translates to:
  /// **'À sortir pour la semaine'**
  String get pillToTakeOut;

  /// No description provided for @pillNothing.
  ///
  /// In fr, this message translates to:
  /// **'Aucun médicament à mettre dans le pilulier cette semaine.'**
  String get pillNothing;

  /// No description provided for @pillStockShort.
  ///
  /// In fr, this message translates to:
  /// **'stock : {stock}, il en manque {missing}'**
  String pillStockShort(int stock, String missing);

  /// No description provided for @pillOutside.
  ///
  /// In fr, this message translates to:
  /// **'Hors pilulier (liquide, injection ou sachet) : {drugs}'**
  String pillOutside(String drugs);

  /// No description provided for @pillWrongParts.
  ///
  /// In fr, this message translates to:
  /// **'Attention : pour {drugs}, les boîtes enregistrées ne donnent pas la dose prévue (une boîte a peut-être été supprimée). Vérifiez la répartition dans Traitement › Planning avant de préparer le pilulier.'**
  String pillWrongParts(String drugs);

  /// No description provided for @pillNoParts.
  ///
  /// In fr, this message translates to:
  /// **'Attention : {drugs} n’est pas dans le pilulier, Néovie ne sait pas quelles boîtes utiliser pour la dose. Ajoutez sa boîte ou vérifiez la répartition dans Traitement › Planning.'**
  String pillNoParts(String drugs);

  /// No description provided for @pillLineWrongParts.
  ///
  /// In fr, this message translates to:
  /// **'Les boîtes ne donnent que {total} : vérifiez la répartition.'**
  String pillLineWrongParts(String total);

  /// No description provided for @pillStart.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{Commencer (1 médicament)} other{Commencer ({count} médicaments)}}'**
  String pillStart(int count);

  /// No description provided for @pillAlreadyDone.
  ///
  /// In fr, this message translates to:
  /// **'Déjà fait'**
  String get pillAlreadyDone;

  /// No description provided for @pillDrugOf.
  ///
  /// In fr, this message translates to:
  /// **'Médicament {index} sur {count}'**
  String pillDrugOf(int index, int count);

  /// No description provided for @pillPerCell.
  ///
  /// In fr, this message translates to:
  /// **'{count} {unit} de {strength} par case'**
  String pillPerCell(String count, String unit, String strength);

  /// No description provided for @pillCellRead.
  ///
  /// In fr, this message translates to:
  /// **'{cell} : {units}'**
  String pillCellRead(String cell, String units);

  /// No description provided for @pillCellReadPlaced.
  ///
  /// In fr, this message translates to:
  /// **'{cell} : {placed} déjà dans la case'**
  String pillCellReadPlaced(String cell, String placed);

  /// No description provided for @pillCellReadBoth.
  ///
  /// In fr, this message translates to:
  /// **'{cell} : {placed} déjà dans la case, {units} à ajouter'**
  String pillCellReadBoth(String cell, String placed, String units);

  /// No description provided for @pillCellReadChecked.
  ///
  /// In fr, this message translates to:
  /// **'{cell}, vérifiée'**
  String pillCellReadChecked(String cell);

  /// No description provided for @pillPerCellVaries.
  ///
  /// In fr, this message translates to:
  /// **'Le nombre change selon la case : suivez les dessins.'**
  String get pillPerCellVaries;

  /// No description provided for @pillAlreadyIn.
  ///
  /// In fr, this message translates to:
  /// **'déjà dans la case ({strengths})'**
  String pillAlreadyIn(String strengths);

  /// No description provided for @pillToAdd.
  ///
  /// In fr, this message translates to:
  /// **'à ajouter ({strength})'**
  String pillToAdd(String strength);

  /// No description provided for @pillBoxDoneNextBox.
  ///
  /// In fr, this message translates to:
  /// **'{strength} fait · Dosage suivant'**
  String pillBoxDoneNextBox(String strength);

  /// No description provided for @pillBoxDoneNextDrug.
  ///
  /// In fr, this message translates to:
  /// **'{strength} fait · Médicament suivant'**
  String pillBoxDoneNextDrug(String strength);

  /// No description provided for @pillBoxDoneCheck.
  ///
  /// In fr, this message translates to:
  /// **'{strength} fait · vérifier le pilulier'**
  String pillBoxDoneCheck(String strength);

  /// No description provided for @pillCheckTitle.
  ///
  /// In fr, this message translates to:
  /// **'Vérifier mon pilulier'**
  String get pillCheckTitle;

  /// No description provided for @pillCellsOf.
  ///
  /// In fr, this message translates to:
  /// **'{done, plural, one{{done} case} other{{done} cases}} sur {count}'**
  String pillCellsOf(int done, int count);

  /// No description provided for @pillChanges.
  ///
  /// In fr, this message translates to:
  /// **'change'**
  String get pillChanges;

  /// No description provided for @pillInsteadOf.
  ///
  /// In fr, this message translates to:
  /// **'au lieu de {dose}'**
  String pillInsteadOf(String dose);

  /// No description provided for @pillInsteadOfStep.
  ///
  /// In fr, this message translates to:
  /// **'au lieu de {dose} (palier du {date})'**
  String pillInsteadOfStep(String dose, String date);

  /// No description provided for @pillCellChecked.
  ///
  /// In fr, this message translates to:
  /// **'Case vérifiée · suivante'**
  String get pillCellChecked;

  /// No description provided for @pillDone.
  ///
  /// In fr, this message translates to:
  /// **'Case vérifiée · terminer'**
  String get pillDone;

  /// No description provided for @pillAllChecked.
  ///
  /// In fr, this message translates to:
  /// **'Tout est vérifié · terminer'**
  String get pillAllChecked;

  /// No description provided for @pillPrepared.
  ///
  /// In fr, this message translates to:
  /// **'Pilulier préparé : {week}'**
  String pillPrepared(String week);

  /// No description provided for @pillNotifTitle.
  ///
  /// In fr, this message translates to:
  /// **'Votre pilulier se termine'**
  String get pillNotifTitle;

  /// No description provided for @pillNotifBody.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrez Néovie pour préparer la semaine suivante.'**
  String get pillNotifBody;

  /// No description provided for @pillNotifPrepare.
  ///
  /// In fr, this message translates to:
  /// **'Préparer'**
  String get pillNotifPrepare;

  /// No description provided for @pillNotifLater.
  ///
  /// In fr, this message translates to:
  /// **'Plus tard'**
  String get pillNotifLater;

  /// No description provided for @pillChannel.
  ///
  /// In fr, this message translates to:
  /// **'Pilulier'**
  String get pillChannel;

  /// No description provided for @instructionsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Consignes de votre équipe'**
  String get instructionsTitle;

  /// No description provided for @instructionsEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Recopiez ou importez les consignes remises par votre équipe médicale référente. Elles s’affichent quand une prise de médicaments est en retard important ou oubliée.'**
  String get instructionsEmpty;

  /// No description provided for @instructionsType.
  ///
  /// In fr, this message translates to:
  /// **'Saisir'**
  String get instructionsType;

  /// No description provided for @instructionsModify.
  ///
  /// In fr, this message translates to:
  /// **'Modifier'**
  String get instructionsModify;

  /// No description provided for @instructionsImport.
  ///
  /// In fr, this message translates to:
  /// **'Importer'**
  String get instructionsImport;

  /// No description provided for @instructionsImportTitle.
  ///
  /// In fr, this message translates to:
  /// **'Importer les consignes'**
  String get instructionsImportTitle;

  /// No description provided for @instructionsCheckRead.
  ///
  /// In fr, this message translates to:
  /// **'Voici le texte lu sur le document. Relisez-le et corrigez-le si besoin avant de l’enregistrer.'**
  String get instructionsCheckRead;

  /// No description provided for @pdfUnreadable.
  ///
  /// In fr, this message translates to:
  /// **'Ce PDF ne s’ouvre pas : il est abîmé ou protégé par un mot de passe. Vous pouvez photographier le document à la place.'**
  String get pdfUnreadable;

  /// No description provided for @backupTooLarge.
  ///
  /// In fr, this message translates to:
  /// **'Ce fichier est trop gros pour être une sauvegarde Néovie.'**
  String get backupTooLarge;

  /// No description provided for @noPhoneApp.
  ///
  /// In fr, this message translates to:
  /// **'Aucune appli Téléphone n’a pu s’ouvrir. Numéro à composer : {phone}'**
  String noPhoneApp(String phone);

  /// No description provided for @noEmailApp.
  ///
  /// In fr, this message translates to:
  /// **'Aucune appli d’e-mail n’a pu s’ouvrir. Adresse : {email}'**
  String noEmailApp(String email);

  /// No description provided for @drugGone.
  ///
  /// In fr, this message translates to:
  /// **'Ce médicament a été supprimé.'**
  String get drugGone;

  /// No description provided for @intakeGone.
  ///
  /// In fr, this message translates to:
  /// **'Cette prise de médicaments a été supprimée.'**
  String get intakeGone;

  /// No description provided for @importAccessFailed.
  ///
  /// In fr, this message translates to:
  /// **'Néovie n’a pas pu ouvrir l’appareil photo ou le fichier. Vérifiez ses autorisations dans les réglages du téléphone, ou saisissez les consignes.'**
  String get importAccessFailed;

  /// No description provided for @documentAccessFailed.
  ///
  /// In fr, this message translates to:
  /// **'Néovie n’a pas pu ouvrir l’appareil photo ou le fichier. Vérifiez ses autorisations dans les réglages du téléphone.'**
  String get documentAccessFailed;

  /// No description provided for @instructionsNothingRead.
  ///
  /// In fr, this message translates to:
  /// **'Aucun texte n’a pu être lu sur ce document. Vous pouvez saisir les consignes.'**
  String get instructionsNothingRead;

  /// No description provided for @instructionsTooLong.
  ///
  /// In fr, this message translates to:
  /// **'{count} caractères sur {max}. Gardez seulement les consignes utiles.'**
  String instructionsTooLong(int count, int max);

  /// No description provided for @documentMorePages.
  ///
  /// In fr, this message translates to:
  /// **'Seules les {count} premières pages du document ont été lues.'**
  String documentMorePages(int count);

  /// No description provided for @importTakePhoto.
  ///
  /// In fr, this message translates to:
  /// **'Prendre une photo'**
  String get importTakePhoto;

  /// No description provided for @importTakePhotoDetail.
  ///
  /// In fr, this message translates to:
  /// **'de la feuille papier'**
  String get importTakePhotoDetail;

  /// No description provided for @importPickImage.
  ///
  /// In fr, this message translates to:
  /// **'Choisir une image'**
  String get importPickImage;

  /// No description provided for @importPickImageDetail.
  ///
  /// In fr, this message translates to:
  /// **'photo déjà prise'**
  String get importPickImageDetail;

  /// No description provided for @importPickPdf.
  ///
  /// In fr, this message translates to:
  /// **'Choisir un PDF'**
  String get importPickPdf;

  /// No description provided for @importPickPdfDetail.
  ///
  /// In fr, this message translates to:
  /// **'reçu par e-mail ou scanné'**
  String get importPickPdfDetail;

  /// No description provided for @readOnPhone.
  ///
  /// In fr, this message translates to:
  /// **'Le texte est lu sur le téléphone, rien n’est envoyé.'**
  String get readOnPhone;

  /// No description provided for @delaysTitle.
  ///
  /// In fr, this message translates to:
  /// **'Délais'**
  String get delaysTitle;

  /// No description provided for @delaysToValidate.
  ///
  /// In fr, this message translates to:
  /// **'À valider'**
  String get delaysToValidate;

  /// No description provided for @delaysValidatedOn.
  ///
  /// In fr, this message translates to:
  /// **'Validés le {date}'**
  String delaysValidatedOn(String date);

  /// No description provided for @delaysChangedOn.
  ///
  /// In fr, this message translates to:
  /// **'Modifiés le {date}'**
  String delaysChangedOn(String date);

  /// No description provided for @delaysCheckWithTeam.
  ///
  /// In fr, this message translates to:
  /// **'Ces délais sont des valeurs de départ. Vérifiez-les avec votre équipe médicale, qui peut vous en indiquer d’autres, puis validez-les ou modifiez-les avec le crayon.'**
  String get delaysCheckWithTeam;

  /// No description provided for @delaysConfirm.
  ///
  /// In fr, this message translates to:
  /// **'Valider ces délais'**
  String get delaysConfirm;

  /// No description provided for @delaysHelp.
  ///
  /// In fr, this message translates to:
  /// **'Que font ces délais ?'**
  String get delaysHelp;

  /// No description provided for @delaysHelpNote.
  ///
  /// In fr, this message translates to:
  /// **'Ces délais changent seulement l’affichage et les messages de Néovie, jamais votre traitement.'**
  String get delaysHelpNote;

  /// No description provided for @delaysReset.
  ///
  /// In fr, this message translates to:
  /// **'Revenir aux seuils standards'**
  String get delaysReset;

  /// No description provided for @missedAfterLabel.
  ///
  /// In fr, this message translates to:
  /// **'Oubliée après'**
  String get missedAfterLabel;

  /// No description provided for @missedAfterValue.
  ///
  /// In fr, this message translates to:
  /// **'la moitié du temps jusqu’à la suivante (12 h au plus)'**
  String get missedAfterValue;

  /// No description provided for @levelsExampleTitle.
  ///
  /// In fr, this message translates to:
  /// **'Voir un exemple et le rôle de chaque niveau'**
  String get levelsExampleTitle;

  /// No description provided for @roleLate.
  ///
  /// In fr, this message translates to:
  /// **'Noté dans votre historique. Si les retards se répètent, vous pouvez en parler à votre équipe.'**
  String get roleLate;

  /// No description provided for @roleVeryLate.
  ///
  /// In fr, this message translates to:
  /// **'Les consignes de votre équipe sont rappelées. À signaler lors de votre prochain rendez-vous de suivi.'**
  String get roleVeryLate;

  /// No description provided for @roleMissed.
  ///
  /// In fr, this message translates to:
  /// **'Les consignes de votre équipe sont rappelées. Ne la prenez pas sans l’avis de votre équipe.'**
  String get roleMissed;

  /// No description provided for @lateAfter.
  ///
  /// In fr, this message translates to:
  /// **'« En retard » après'**
  String get lateAfter;

  /// No description provided for @veryLateAfter.
  ///
  /// In fr, this message translates to:
  /// **'« Retard important » après'**
  String get veryLateAfter;

  /// No description provided for @largeText.
  ///
  /// In fr, this message translates to:
  /// **'Grand texte'**
  String get largeText;

  /// No description provided for @largeTextDetail.
  ///
  /// In fr, this message translates to:
  /// **'Agrandit les textes et les boutons de l’application'**
  String get largeTextDetail;

  /// No description provided for @preview.
  ///
  /// In fr, this message translates to:
  /// **'Aperçu'**
  String get preview;

  /// No description provided for @previewIntake.
  ///
  /// In fr, this message translates to:
  /// **'08:00 · Matin'**
  String get previewIntake;

  /// No description provided for @previewDrug.
  ///
  /// In fr, this message translates to:
  /// **'Médicament 5 mg'**
  String get previewDrug;

  /// No description provided for @previewDetail.
  ///
  /// In fr, this message translates to:
  /// **'soit 1 gélule de 5 mg'**
  String get previewDetail;

  /// No description provided for @textSize.
  ///
  /// In fr, this message translates to:
  /// **'Taille du texte'**
  String get textSize;

  /// No description provided for @phoneSizeAdds.
  ///
  /// In fr, this message translates to:
  /// **'Le réglage du téléphone s’ajoute à celui-ci'**
  String get phoneSizeAdds;

  /// No description provided for @largeTextAskTitle.
  ///
  /// In fr, this message translates to:
  /// **'Agrandir le texte ?'**
  String get largeTextAskTitle;

  /// No description provided for @largeTextAskText.
  ///
  /// In fr, this message translates to:
  /// **'Le texte de votre téléphone est déjà agrandi. Voulez-vous aussi agrandir celui de l’application ? Vous pourrez changer cela dans Réglages > Affichage.'**
  String get largeTextAskText;

  /// No description provided for @openingHoursRange.
  ///
  /// In fr, this message translates to:
  /// **'lun.–ven. {opens}–{closes}'**
  String openingHoursRange(String opens, String closes);

  /// Opening hours shown when the team is reachable at any time.
  ///
  /// In fr, this message translates to:
  /// **'24 h/24, 7 j/7'**
  String get openingAlways;

  /// No description provided for @lateDelaysSummary.
  ///
  /// In fr, this message translates to:
  /// **'En retard après {late}, retard important après {veryLate}'**
  String lateDelaysSummary(String late, String veryLate);

  /// No description provided for @exampleIntake.
  ///
  /// In fr, this message translates to:
  /// **'Exemple : prise de médicaments de {time}'**
  String exampleIntake(String time);

  /// No description provided for @rhythmWeekdays.
  ///
  /// In fr, this message translates to:
  /// **'Certains jours de la semaine'**
  String get rhythmWeekdays;

  /// Rhythm choice: every day (shortcut, all weekdays).
  ///
  /// In fr, this message translates to:
  /// **'Tous les jours'**
  String get rhythmEveryDay;

  /// No description provided for @rhythmDays.
  ///
  /// In fr, this message translates to:
  /// **'Tous les … jours'**
  String get rhythmDays;

  /// No description provided for @rhythmMonths.
  ///
  /// In fr, this message translates to:
  /// **'Tous les … mois'**
  String get rhythmMonths;

  /// No description provided for @rhythmParity.
  ///
  /// In fr, this message translates to:
  /// **'Les jours pairs ou impairs du mois'**
  String get rhythmParity;

  /// No description provided for @rhythmOddDays.
  ///
  /// In fr, this message translates to:
  /// **'Les jours impairs (1, 3, 5…)'**
  String get rhythmOddDays;

  /// No description provided for @rhythmEvenDays.
  ///
  /// In fr, this message translates to:
  /// **'Les jours pairs (2, 4, 6…)'**
  String get rhythmEvenDays;

  /// No description provided for @parityHint.
  ///
  /// In fr, this message translates to:
  /// **'Le 31 et le 1er sont deux jours impairs de suite. Deux médicaments pris l’un les jours pairs, l’autre les jours impairs ne tombent jamais le même jour.'**
  String get parityHint;

  /// No description provided for @everyNDays.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{Tous les jours} =2{Un jour sur deux} other{Tous les {count} jours}}'**
  String everyNDays(int count);

  /// No description provided for @everyNMonths.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{Tous les mois, le {day}} other{Tous les {count} mois, le {day}}}'**
  String everyNMonths(int count, int day);

  /// No description provided for @daysWord.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{jour} other{jours}}'**
  String daysWord(int count);

  /// No description provided for @monthsWord.
  ///
  /// In fr, this message translates to:
  /// **'mois'**
  String get monthsWord;

  /// No description provided for @firstDay.
  ///
  /// In fr, this message translates to:
  /// **'Premier jour'**
  String get firstDay;

  /// No description provided for @fromDate.
  ///
  /// In fr, this message translates to:
  /// **'à partir du {date}'**
  String fromDate(String date);

  /// No description provided for @monthDayHint.
  ///
  /// In fr, this message translates to:
  /// **'Le même jour chaque mois (le dernier jour du mois s’il est plus court).'**
  String get monthDayHint;

  /// No description provided for @untilWhen.
  ///
  /// In fr, this message translates to:
  /// **'Jusqu’à quand ?'**
  String get untilWhen;

  /// No description provided for @noEndDate.
  ///
  /// In fr, this message translates to:
  /// **'Sans date de fin'**
  String get noEndDate;

  /// No description provided for @endOnChoice.
  ///
  /// In fr, this message translates to:
  /// **'Jusqu’à une date'**
  String get endOnChoice;

  /// No description provided for @lastDay.
  ///
  /// In fr, this message translates to:
  /// **'Dernier jour'**
  String get lastDay;

  /// No description provided for @lastDayHelp.
  ///
  /// In fr, this message translates to:
  /// **'Pour un traitement de durée limitée. Après ce jour, ce médicament n’est plus à prendre et ses rappels s’arrêtent.'**
  String get lastDayHelp;

  /// No description provided for @endBeforeStart.
  ///
  /// In fr, this message translates to:
  /// **'Le dernier jour est avant le premier jour.'**
  String get endBeforeStart;

  /// No description provided for @endInPast.
  ///
  /// In fr, this message translates to:
  /// **'Ce jour est déjà passé.'**
  String get endInPast;

  /// No description provided for @chooseDate.
  ///
  /// In fr, this message translates to:
  /// **'Choisir la date'**
  String get chooseDate;

  /// Title of the rhythm screen
  ///
  /// In fr, this message translates to:
  /// **'Rythme'**
  String get rhythmTitle;

  /// No description provided for @rhythmTitleOf.
  ///
  /// In fr, this message translates to:
  /// **'Rythme {elision, select, yes{d’} other{de }}{name}'**
  String rhythmTitleOf(String elision, String name);

  /// No description provided for @rhythmLine.
  ///
  /// In fr, this message translates to:
  /// **'Rythme : {rhythm}'**
  String rhythmLine(String rhythm);

  /// Button that confirms a choice
  ///
  /// In fr, this message translates to:
  /// **'Valider'**
  String get validate;

  /// No description provided for @intakeEnded.
  ///
  /// In fr, this message translates to:
  /// **'Terminé le {date}'**
  String intakeEnded(String date);

  /// No description provided for @taperTitle.
  ///
  /// In fr, this message translates to:
  /// **'Plan dégressif'**
  String get taperTitle;

  /// No description provided for @taperEntry.
  ///
  /// In fr, this message translates to:
  /// **'Dose qui change par paliers'**
  String get taperEntry;

  /// No description provided for @taperEntryHelp.
  ///
  /// In fr, this message translates to:
  /// **'Par exemple une dose qui baisse chaque semaine, selon votre ordonnance.'**
  String get taperEntryHelp;

  /// No description provided for @taperEdit.
  ///
  /// In fr, this message translates to:
  /// **'Modifier le plan'**
  String get taperEdit;

  /// No description provided for @taperIntro.
  ///
  /// In fr, this message translates to:
  /// **'Notez les paliers de votre ordonnance.'**
  String get taperIntro;

  /// No description provided for @taperBefore.
  ///
  /// In fr, this message translates to:
  /// **'Avant le premier palier, la dose reste {dose}.'**
  String taperBefore(String dose);

  /// No description provided for @taperFirstDay.
  ///
  /// In fr, this message translates to:
  /// **'Premier jour du plan'**
  String get taperFirstDay;

  /// No description provided for @taperStep.
  ///
  /// In fr, this message translates to:
  /// **'Palier {n}'**
  String taperStep(int n);

  /// No description provided for @taperDuring.
  ///
  /// In fr, this message translates to:
  /// **'Pendant'**
  String get taperDuring;

  /// No description provided for @taperFromOn.
  ///
  /// In fr, this message translates to:
  /// **'à partir du {date}'**
  String taperFromOn(String date);

  /// No description provided for @taperStepWithDose.
  ///
  /// In fr, this message translates to:
  /// **'Palier {n} · {dose}'**
  String taperStepWithDose(int n, String dose);

  /// No description provided for @taperSince.
  ///
  /// In fr, this message translates to:
  /// **'depuis le {date}'**
  String taperSince(String date);

  /// No description provided for @taperUntil.
  ///
  /// In fr, this message translates to:
  /// **'jusqu’au {date}'**
  String taperUntil(String date);

  /// No description provided for @taperAddStep.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter un palier'**
  String get taperAddStep;

  /// No description provided for @taperRemoveStep.
  ///
  /// In fr, this message translates to:
  /// **'Retirer ce palier'**
  String get taperRemoveStep;

  /// No description provided for @taperAfter.
  ///
  /// In fr, this message translates to:
  /// **'Après le dernier palier'**
  String get taperAfter;

  /// No description provided for @taperKeep.
  ///
  /// In fr, this message translates to:
  /// **'Garder la dernière dose'**
  String get taperKeep;

  /// No description provided for @taperStop.
  ///
  /// In fr, this message translates to:
  /// **'Arrêter ce médicament'**
  String get taperStop;

  /// No description provided for @taperStopOn.
  ///
  /// In fr, this message translates to:
  /// **'Arrêt le {date}'**
  String taperStopOn(String date);

  /// No description provided for @taperDelete.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer le plan'**
  String get taperDelete;

  /// No description provided for @taperDone.
  ///
  /// In fr, this message translates to:
  /// **'Valider le plan'**
  String get taperDone;

  /// No description provided for @taperDoseMissing.
  ///
  /// In fr, this message translates to:
  /// **'Indiquez la dose de chaque palier.'**
  String get taperDoseMissing;

  /// No description provided for @taperStepLine.
  ///
  /// In fr, this message translates to:
  /// **'dès le {date} : {dose}'**
  String taperStepLine(String date, String dose);

  /// No description provided for @taperStopLine.
  ///
  /// In fr, this message translates to:
  /// **'dès le {date} : arrêt'**
  String taperStopLine(String date);

  /// No description provided for @taperBadge.
  ///
  /// In fr, this message translates to:
  /// **'Plan dégressif'**
  String get taperBadge;

  /// No description provided for @taperCurrent.
  ///
  /// In fr, this message translates to:
  /// **'Palier {n} sur {total}'**
  String taperCurrent(int n, int total);

  /// No description provided for @asNeededSection.
  ///
  /// In fr, this message translates to:
  /// **'Si besoin'**
  String get asNeededSection;

  /// No description provided for @fixedTimesSection.
  ///
  /// In fr, this message translates to:
  /// **'À heures fixes'**
  String get fixedTimesSection;

  /// No description provided for @stoppedSection.
  ///
  /// In fr, this message translates to:
  /// **'Arrêtés ({count})'**
  String stoppedSection(int count);

  /// No description provided for @stoppedTag.
  ///
  /// In fr, this message translates to:
  /// **'Arrêté'**
  String get stoppedTag;

  /// No description provided for @planNext.
  ///
  /// In fr, this message translates to:
  /// **'Planifier le suivant'**
  String get planNext;

  /// No description provided for @planNextDateHint.
  ///
  /// In fr, this message translates to:
  /// **'Date proposée d’après les rendez-vous précédents : vérifiez-la avec votre convocation.'**
  String get planNextDateHint;

  /// No description provided for @clearStopped.
  ///
  /// In fr, this message translates to:
  /// **'Vider la liste'**
  String get clearStopped;

  /// No description provided for @clearStoppedTitle.
  ///
  /// In fr, this message translates to:
  /// **'Vider la liste des médicaments arrêtés ?'**
  String get clearStoppedTitle;

  /// No description provided for @clearStoppedText.
  ///
  /// In fr, this message translates to:
  /// **'Ils n’apparaîtront plus ici, et on ne peut pas revenir en arrière. Les prises de médicaments déjà notées restent dans l’historique.'**
  String get clearStoppedText;

  /// No description provided for @clearStoppedConfirm.
  ///
  /// In fr, this message translates to:
  /// **'Vider'**
  String get clearStoppedConfirm;

  /// No description provided for @resumeDrug.
  ///
  /// In fr, this message translates to:
  /// **'Reprendre ce médicament'**
  String get resumeDrug;

  /// No description provided for @resumeDrugDetail.
  ///
  /// In fr, this message translates to:
  /// **'Il revient dans la liste ; vous choisirez ensuite ses horaires.'**
  String get resumeDrugDetail;

  /// No description provided for @asNeededTaken.
  ///
  /// In fr, this message translates to:
  /// **'J’en ai pris'**
  String get asNeededTaken;

  /// No description provided for @asNeededLogTitle.
  ///
  /// In fr, this message translates to:
  /// **'Prise {elision, select, yes{d’} other{de }}{drug}'**
  String asNeededLogTitle(String elision, String drug);

  /// No description provided for @asNeededNone.
  ///
  /// In fr, this message translates to:
  /// **'Aucune prise de médicaments ce jour.'**
  String get asNeededNone;

  /// No description provided for @asNeededDoseAt.
  ///
  /// In fr, this message translates to:
  /// **'{dose} à {time}'**
  String asNeededDoseAt(String dose, String time);

  /// No description provided for @asNeededDayList.
  ///
  /// In fr, this message translates to:
  /// **'Ce jour : {list}'**
  String asNeededDayList(String list);

  /// No description provided for @asNeededNoteHint.
  ///
  /// In fr, this message translates to:
  /// **'Ex. : 1 comprimé, 3 par jour au maximum'**
  String get asNeededNoteHint;

  /// No description provided for @asNeededTime.
  ///
  /// In fr, this message translates to:
  /// **'Pris à'**
  String get asNeededTime;

  /// No description provided for @asNeededSaved.
  ///
  /// In fr, this message translates to:
  /// **'{drug} : pris à {time}, c’est noté.'**
  String asNeededSaved(String drug, String time);

  /// No description provided for @asNeededDeleteTitle.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer cette prise de médicaments ?'**
  String get asNeededDeleteTitle;

  /// No description provided for @asNeededRecent.
  ///
  /// In fr, this message translates to:
  /// **'Pris récemment'**
  String get asNeededRecent;

  /// No description provided for @asNeededRecentNone.
  ///
  /// In fr, this message translates to:
  /// **'Aucune prise de médicaments notée.'**
  String get asNeededRecentNone;

  /// No description provided for @asNeededDayDate.
  ///
  /// In fr, this message translates to:
  /// **'{date}, {time}'**
  String asNeededDayDate(String date, String time);

  /// No description provided for @howTaken.
  ///
  /// In fr, this message translates to:
  /// **'Comment le prenez-vous ?'**
  String get howTaken;

  /// No description provided for @takenScheduled.
  ///
  /// In fr, this message translates to:
  /// **'À heures fixes'**
  String get takenScheduled;

  /// No description provided for @takenScheduledDetail.
  ///
  /// In fr, this message translates to:
  /// **'Vous l’ajouterez ensuite à vos prises de médicaments, avec des rappels.'**
  String get takenScheduledDetail;

  /// No description provided for @takenAsNeeded.
  ///
  /// In fr, this message translates to:
  /// **'Seulement si besoin'**
  String get takenAsNeeded;

  /// No description provided for @takenAsNeededDetail.
  ///
  /// In fr, this message translates to:
  /// **'Pas de rappel. Vous notez chaque prise de ce médicament sur l’écran du jour.'**
  String get takenAsNeededDetail;

  /// No description provided for @whichBox.
  ///
  /// In fr, this message translates to:
  /// **'Quelle boîte ?'**
  String get whichBox;

  /// No description provided for @howMany.
  ///
  /// In fr, this message translates to:
  /// **'Combien ?'**
  String get howMany;

  /// No description provided for @stockCovers.
  ///
  /// In fr, this message translates to:
  /// **'Le stock suffit jusqu’à la fin du traitement, le {date}.'**
  String stockCovers(String date);

  /// No description provided for @splitQuestion.
  ///
  /// In fr, this message translates to:
  /// **'Les comprimés {elision, select, yes{d’} other{de }}{drug} peuvent-ils être coupés en deux ?'**
  String splitQuestion(String elision, String drug);

  /// No description provided for @splitHelp.
  ///
  /// In fr, this message translates to:
  /// **'Vérifiez sur votre ordonnance ou demandez à votre pharmacien. Avec « Non », chaque dose est faite de comprimés entiers.'**
  String get splitHelp;

  /// No description provided for @endedIntakes.
  ///
  /// In fr, this message translates to:
  /// **'Prises de médicaments terminées'**
  String get endedIntakes;

  /// No description provided for @endedIntakesCount.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 prise de médicaments terminée depuis plus d’un mois} other{{count} prises de médicaments terminées depuis plus d’un mois}}'**
  String endedIntakesCount(int count);

  /// No description provided for @splitScored.
  ///
  /// In fr, this message translates to:
  /// **'D’après la base des médicaments, ces comprimés sont sécables. Vérifiez sur votre ordonnance ou demandez à votre pharmacien.'**
  String get splitScored;

  /// No description provided for @instructionQuestion.
  ///
  /// In fr, this message translates to:
  /// **'Consigne spécifique ?'**
  String get instructionQuestion;

  /// No description provided for @instructionInfo.
  ///
  /// In fr, this message translates to:
  /// **'À titre informatif : Néovie l’affiche telle quelle, sans la vérifier ni rien calculer.'**
  String get instructionInfo;

  /// No description provided for @instructionLabel.
  ///
  /// In fr, this message translates to:
  /// **'Consigne (facultative)'**
  String get instructionLabel;

  /// No description provided for @instructionLabelShort.
  ///
  /// In fr, this message translates to:
  /// **'Consigne'**
  String get instructionLabelShort;

  /// No description provided for @instructionHint.
  ///
  /// In fr, this message translates to:
  /// **'Ex. : pendant le repas'**
  String get instructionHint;

  /// No description provided for @notifLastBody.
  ///
  /// In fr, this message translates to:
  /// **'Dernier rappel programmé : ouvrez Néovie pour la valider et programmer les suivants.'**
  String get notifLastBody;

  /// No description provided for @edit.
  ///
  /// In fr, this message translates to:
  /// **'Modifier'**
  String get edit;

  /// No description provided for @notSet.
  ///
  /// In fr, this message translates to:
  /// **'Non renseigné'**
  String get notSet;

  /// No description provided for @clear.
  ///
  /// In fr, this message translates to:
  /// **'Effacer'**
  String get clear;

  /// No description provided for @drugIntakesTitle.
  ///
  /// In fr, this message translates to:
  /// **'Quand prenez-vous {drug} ?'**
  String drugIntakesTitle(String drug);

  /// No description provided for @drugIntakesHelp.
  ///
  /// In fr, this message translates to:
  /// **'Cochez vos prises de médicaments et indiquez la dose prescrite : Néovie calcule combien en prendre dans chaque boîte.'**
  String get drugIntakesHelp;

  /// No description provided for @drugIntakesHelpNoBox.
  ///
  /// In fr, this message translates to:
  /// **'Cochez vos prises de médicaments et indiquez la dose prescrite.'**
  String get drugIntakesHelpNoBox;

  /// No description provided for @proposedDoseEach.
  ///
  /// In fr, this message translates to:
  /// **'Dose proposée : {form, select, tablet{un comprimé} gelcap{une gélule} capsule{une capsule} sachet{un sachet} other{une unité}} de chaque dosage. Corrigez-la selon votre ordonnance et relisez bien.'**
  String proposedDoseEach(String form);

  /// No description provided for @proposedDoseOne.
  ///
  /// In fr, this message translates to:
  /// **'Dose proposée : {form, select, tablet{un comprimé} gelcap{une gélule} capsule{une capsule} sachet{un sachet} other{une unité}}. Corrigez-la selon votre ordonnance et relisez bien.'**
  String proposedDoseOne(String form);

  /// No description provided for @differentRhythm.
  ///
  /// In fr, this message translates to:
  /// **'Rythme différent selon la prise de médicaments'**
  String get differentRhythm;

  /// No description provided for @sameRhythm.
  ///
  /// In fr, this message translates to:
  /// **'Même rythme pour toutes les prises de médicaments'**
  String get sameRhythm;

  /// No description provided for @addIntakeTime.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter une prise de médicaments'**
  String get addIntakeTime;

  /// No description provided for @noIntakeYet.
  ///
  /// In fr, this message translates to:
  /// **'Pas encore de prise de médicaments : ajoutez-en une.'**
  String get noIntakeYet;

  /// No description provided for @noBreakdownFound.
  ///
  /// In fr, this message translates to:
  /// **'Néovie ne trouve pas comment faire cette dose avec vos boîtes. Vérifiez-la.'**
  String get noBreakdownFound;

  /// No description provided for @countDoseHint.
  ///
  /// In fr, this message translates to:
  /// **'Pas de dosage en mg sur la boîte : la dose se compte en {form, select, tablet{comprimés} gelcap{gélules} capsule{capsules} sachet{sachets} other{unités}}.'**
  String countDoseHint(String form);

  /// No description provided for @later.
  ///
  /// In fr, this message translates to:
  /// **'Plus tard'**
  String get later;

  /// No description provided for @hide.
  ///
  /// In fr, this message translates to:
  /// **'Masquer'**
  String get hide;

  /// No description provided for @navAppointments.
  ///
  /// In fr, this message translates to:
  /// **'Rendez-vous'**
  String get navAppointments;

  /// No description provided for @flStart.
  ///
  /// In fr, this message translates to:
  /// **'Démarrer avec Néovie'**
  String get flStart;

  /// No description provided for @flSkipPresentation.
  ///
  /// In fr, this message translates to:
  /// **'Passer la présentation'**
  String get flSkipPresentation;

  /// No description provided for @flSkipSetup.
  ///
  /// In fr, this message translates to:
  /// **'Passer la configuration'**
  String get flSkipSetup;

  /// No description provided for @flSkipHandsOn.
  ///
  /// In fr, this message translates to:
  /// **'Passer la prise en main'**
  String get flSkipHandsOn;

  /// No description provided for @flSetupNeovie.
  ///
  /// In fr, this message translates to:
  /// **'Configurer Néovie'**
  String get flSetupNeovie;

  /// No description provided for @flLetsGo.
  ///
  /// In fr, this message translates to:
  /// **'C’est parti'**
  String get flLetsGo;

  /// No description provided for @flShowHow.
  ///
  /// In fr, this message translates to:
  /// **'Voir comment'**
  String get flShowHow;

  /// No description provided for @flP1Title.
  ///
  /// In fr, this message translates to:
  /// **'Tout d’abord, qu’est-ce que Néovie ?'**
  String get flP1Title;

  /// No description provided for @flP1Text.
  ///
  /// In fr, this message translates to:
  /// **'Un carnet de suivi pour la vie après une greffe.\nIl vous accompagne au quotidien, sur votre téléphone.\nPensé pour les patients, avec ce qui compte pour vous.'**
  String get flP1Text;

  /// No description provided for @flP2Title.
  ///
  /// In fr, this message translates to:
  /// **'Des rappels pour ne plus oublier'**
  String get flP2Title;

  /// No description provided for @flP2Text.
  ///
  /// In fr, this message translates to:
  /// **'Néovie vous prévient à l’heure de chaque prise de médicaments.\nTant que vous ne l’avez pas validée, le rappel revient.\nNotification discrète ou alarme : vous choisissez.'**
  String get flP2Text;

  /// No description provided for @flP3Title.
  ///
  /// In fr, this message translates to:
  /// **'Votre traitement du jour, d’un coup d’œil'**
  String get flP3Title;

  /// No description provided for @flP3Text.
  ///
  /// In fr, this message translates to:
  /// **'Chaque prise de médicaments, avec ce qu’il faut prendre.\nUn geste pour dire « Pris ».\nNéovie garde la trace, utile pour en parler avec votre équipe médicale.'**
  String get flP3Text;

  /// No description provided for @flP4Title.
  ///
  /// In fr, this message translates to:
  /// **'Votre traitement en quelques secondes'**
  String get flP4Title;

  /// No description provided for @flP4Text.
  ///
  /// In fr, this message translates to:
  /// **'Scannez la boîte ou photographiez l’ordonnance.\nOu saisissez-le à la main.\nNéovie calcule combien en prendre dans chaque boîte pour la dose prescrite.'**
  String get flP4Text;

  /// No description provided for @flP5Title.
  ///
  /// In fr, this message translates to:
  /// **'Plus de panne de médicaments'**
  String get flP5Title;

  /// No description provided for @flP5Text.
  ///
  /// In fr, this message translates to:
  /// **'Néovie suit votre stock de boîtes.\nIl vous prévient quand il est temps d’aller à la pharmacie.\nDe retour de la pharmacie, un geste met votre stock à jour.'**
  String get flP5Text;

  /// No description provided for @flP6Title.
  ///
  /// In fr, this message translates to:
  /// **'Vos résultats et vos rendez-vous au même endroit'**
  String get flP6Title;

  /// No description provided for @flP6Text.
  ///
  /// In fr, this message translates to:
  /// **'Les mesures qui comptent pour votre greffe : créatinine, tension, poids…\nVos rendez-vous et prises de sang, avec leurs rappels.\nVous activez seulement ce dont vous avez besoin.'**
  String get flP6Text;

  /// No description provided for @flP7Title.
  ///
  /// In fr, this message translates to:
  /// **'Vos données restent chez vous'**
  String get flP7Title;

  /// No description provided for @flP7Text.
  ///
  /// In fr, this message translates to:
  /// **'Tout est chiffré sur votre téléphone. Rien n’est envoyé.\nVos sauvegardes sont protégées par un mot de passe.\nNéovie ne donne pas de conseil médical : votre équipe médicale reste votre interlocuteur.'**
  String get flP7Text;

  /// No description provided for @flT1Title.
  ///
  /// In fr, this message translates to:
  /// **'Maintenant, préparons Néovie pour vous'**
  String get flT1Title;

  /// No description provided for @flT1Text.
  ///
  /// In fr, this message translates to:
  /// **'Quelques questions, environ 2 minutes.\nTout reste modifiable ensuite.'**
  String get flT1Text;

  /// No description provided for @flTimesTitle.
  ///
  /// In fr, this message translates to:
  /// **'Vos horaires de prises de médicaments'**
  String get flTimesTitle;

  /// No description provided for @flTimesDetail.
  ///
  /// In fr, this message translates to:
  /// **'Néovie prépare 4 prises de médicaments. Touchez un horaire pour le changer.'**
  String get flTimesDetail;

  /// No description provided for @flTimesNote.
  ///
  /// In fr, this message translates to:
  /// **'Si aucun médicament n’y est lié, la prise de médicaments n’apparaît pas dans « Aujourd’hui ».'**
  String get flTimesNote;

  /// No description provided for @flRemindersText.
  ///
  /// In fr, this message translates to:
  /// **'Pour vous prévenir à l’heure exacte de chaque prise de médicaments, Néovie a besoin de deux autorisations d’Android.\nTouchez « Activer les rappels » : Android vous les demande l’une après l’autre.\nLes notifications ne montrent jamais le nom de vos médicaments.'**
  String get flRemindersText;

  /// No description provided for @flT2Title.
  ///
  /// In fr, this message translates to:
  /// **'Prise en main'**
  String get flT2Title;

  /// No description provided for @flT2Text.
  ///
  /// In fr, this message translates to:
  /// **'Néovie est configuré.\nVoyons maintenant comment ajouter votre traitement, puis à vous de jouer.'**
  String get flT2Text;

  /// No description provided for @flStepsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter votre traitement, en 3 étapes'**
  String get flStepsTitle;

  /// No description provided for @flStepsDetail.
  ///
  /// In fr, this message translates to:
  /// **'Le plus simple : avoir l’ordonnance sous la main.'**
  String get flStepsDetail;

  /// No description provided for @flStep1.
  ///
  /// In fr, this message translates to:
  /// **'1. Photographier l’ordonnance'**
  String get flStep1;

  /// No description provided for @flStep1Detail.
  ///
  /// In fr, this message translates to:
  /// **'Néovie lit les médicaments, les doses et la durée.'**
  String get flStep1Detail;

  /// No description provided for @flStep2.
  ///
  /// In fr, this message translates to:
  /// **'2. Vérifier et compter vos boîtes'**
  String get flStep2;

  /// No description provided for @flStep2Detail.
  ///
  /// In fr, this message translates to:
  /// **'Vous validez chaque ligne, puis votre stock.'**
  String get flStep2Detail;

  /// No description provided for @flStep3.
  ///
  /// In fr, this message translates to:
  /// **'3. Cocher quand vous les prenez'**
  String get flStep3;

  /// No description provided for @flStep3Detail.
  ///
  /// In fr, this message translates to:
  /// **'Néovie vous le rappelle à l’heure.'**
  String get flStep3Detail;

  /// No description provided for @flStepsNote.
  ///
  /// In fr, this message translates to:
  /// **'Pas d’ordonnance sous la main ? Vous pourrez aussi scanner une boîte ou saisir à la main.'**
  String get flStepsNote;

  /// No description provided for @discoveryMode.
  ///
  /// In fr, this message translates to:
  /// **'Mode découverte'**
  String get discoveryMode;

  /// No description provided for @discoveryNothingSaved.
  ///
  /// In fr, this message translates to:
  /// **'Exemple : essayez les boutons, rien n’est enregistré.'**
  String get discoveryNothingSaved;

  /// No description provided for @flSampleDoctor.
  ///
  /// In fr, this message translates to:
  /// **'Dr Exemple – ordonnance du 01/12'**
  String get flSampleDoctor;

  /// No description provided for @flSampleLine1.
  ///
  /// In fr, this message translates to:
  /// **'Exemplium 5 mg : 1 gélule matin et soir'**
  String get flSampleLine1;

  /// No description provided for @flSampleLine2.
  ///
  /// In fr, this message translates to:
  /// **'Démoprax 500 mg : 2 comprimés matin et soir'**
  String get flSampleLine2;

  /// No description provided for @flSampleDuration.
  ///
  /// In fr, this message translates to:
  /// **'QSP 3 mois'**
  String get flSampleDuration;

  /// No description provided for @flSampleDrug1.
  ///
  /// In fr, this message translates to:
  /// **'Exemplium 5 mg'**
  String get flSampleDrug1;

  /// No description provided for @flSampleDose1.
  ///
  /// In fr, this message translates to:
  /// **'1 gélule matin et soir'**
  String get flSampleDose1;

  /// No description provided for @flSampleDrug2.
  ///
  /// In fr, this message translates to:
  /// **'Démoprax 500 mg'**
  String get flSampleDrug2;

  /// No description provided for @flSampleDose2.
  ///
  /// In fr, this message translates to:
  /// **'2 comprimés matin et soir'**
  String get flSampleDose2;

  /// No description provided for @flPhotoTitle.
  ///
  /// In fr, this message translates to:
  /// **'1. Photographiez l’ordonnance'**
  String get flPhotoTitle;

  /// No description provided for @flPhotoButton.
  ///
  /// In fr, this message translates to:
  /// **'Prendre la photo'**
  String get flPhotoButton;

  /// No description provided for @flPhotoExplain.
  ///
  /// In fr, this message translates to:
  /// **'Dans l’appli, ce bouton prend la photo. Vous pouvez aussi choisir une photo déjà prise ou un PDF.'**
  String get flPhotoExplain;

  /// No description provided for @flPhotoText.
  ///
  /// In fr, this message translates to:
  /// **'Posez l’ordonnance à plat, bien éclairée.\nToute la page dans le cadre, sans reflet.'**
  String get flPhotoText;

  /// No description provided for @flReadTitle.
  ///
  /// In fr, this message translates to:
  /// **'2. Néovie lit l’ordonnance'**
  String get flReadTitle;

  /// No description provided for @flReadText.
  ///
  /// In fr, this message translates to:
  /// **'La lecture se fait sur votre téléphone. Rien n’est envoyé.\nLa photo est effacée après la lecture.\nNéovie repère chaque médicament, son dosage, les moments où le prendre et la durée (« QSP 3 mois »).'**
  String get flReadText;

  /// No description provided for @flCheckTitle.
  ///
  /// In fr, this message translates to:
  /// **'3. Vérifiez chaque ligne'**
  String get flCheckTitle;

  /// No description provided for @flCheckExplain.
  ///
  /// In fr, this message translates to:
  /// **'Dans l’appli, « Valider » confirme cette ligne. Vous pouvez aussi corriger le texte lu avant de valider.'**
  String get flCheckExplain;

  /// No description provided for @flCheckExplainFlag.
  ///
  /// In fr, this message translates to:
  /// **'Quand un nombre ou une unité mérite un second regard, Néovie l’indique ici. Relisez avec l’ordonnance, corrigez si besoin, puis validez.'**
  String get flCheckExplainFlag;

  /// No description provided for @flCheckText.
  ///
  /// In fr, this message translates to:
  /// **'L’ordonnance reste affichée à côté de ce que Néovie a lu.\nSeules les lignes que vous validez sont enregistrées.'**
  String get flCheckText;

  /// No description provided for @flBoxesTitle.
  ///
  /// In fr, this message translates to:
  /// **'4. Vos boîtes'**
  String get flBoxesTitle;

  /// No description provided for @flBoxesLess.
  ///
  /// In fr, this message translates to:
  /// **'Une boîte de moins'**
  String get flBoxesLess;

  /// No description provided for @flBoxesMore.
  ///
  /// In fr, this message translates to:
  /// **'Une boîte de plus'**
  String get flBoxesMore;

  /// No description provided for @flBoxesProposed.
  ///
  /// In fr, this message translates to:
  /// **'Proposé d’après « QSP 3 mois »'**
  String get flBoxesProposed;

  /// No description provided for @flBoxesExplainMore.
  ///
  /// In fr, this message translates to:
  /// **'Dans l’appli, ce bouton ajoute une boîte à votre stock.'**
  String get flBoxesExplainMore;

  /// No description provided for @flBoxesExplainLess.
  ///
  /// In fr, this message translates to:
  /// **'Dans l’appli, ce bouton retire une boîte de votre stock.'**
  String get flBoxesExplainLess;

  /// No description provided for @flBoxesExplainScan.
  ///
  /// In fr, this message translates to:
  /// **'Dans l’appli, ce bouton lit le code carré de la boîte : le nom et le dosage se remplissent seuls.'**
  String get flBoxesExplainScan;

  /// No description provided for @flBoxesText.
  ///
  /// In fr, this message translates to:
  /// **'Néovie propose un nombre de boîtes d’après la durée de l’ordonnance.\nCorrigez-le selon les boîtes que vous avez.\nUne boîte d’un autre dosage ? Scannez-la.'**
  String get flBoxesText;

  /// No description provided for @flTickTitle.
  ///
  /// In fr, this message translates to:
  /// **'5. Cochez quand vous les prenez'**
  String get flTickTitle;

  /// No description provided for @flTickTaken.
  ///
  /// In fr, this message translates to:
  /// **'Validée à 08:00'**
  String get flTickTaken;

  /// No description provided for @flTickExplain.
  ///
  /// In fr, this message translates to:
  /// **'Dans l’appli, ce bouton note l’heure de la prise de médicaments.'**
  String get flTickExplain;

  /// No description provided for @flTickText.
  ///
  /// In fr, this message translates to:
  /// **'À l’heure prévue, Néovie vous le rappelle.\nTouchez « J’ai pris mes médicaments » quand c’est fait.'**
  String get flTickText;

  /// No description provided for @flFirstTitle.
  ///
  /// In fr, this message translates to:
  /// **'À vous : ajoutons votre premier médicament'**
  String get flFirstTitle;

  /// No description provided for @flFirstDetail.
  ///
  /// In fr, this message translates to:
  /// **'Prenez une boîte ou votre ordonnance.'**
  String get flFirstDetail;

  /// No description provided for @flWayScan.
  ///
  /// In fr, this message translates to:
  /// **'Scanner une boîte'**
  String get flWayScan;

  /// No description provided for @flWayScanDetail.
  ///
  /// In fr, this message translates to:
  /// **'Un médicament à la fois'**
  String get flWayScanDetail;

  /// No description provided for @flWayPrescription.
  ///
  /// In fr, this message translates to:
  /// **'Photographier l’ordonnance'**
  String get flWayPrescription;

  /// No description provided for @flWayPrescriptionDetail.
  ///
  /// In fr, this message translates to:
  /// **'Plusieurs médicaments d’un coup'**
  String get flWayPrescriptionDetail;

  /// No description provided for @flWayManual.
  ///
  /// In fr, this message translates to:
  /// **'Saisir à la main'**
  String get flWayManual;

  /// No description provided for @flDayAdded.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{{drugs} est ajouté.} other{{drugs} sont ajoutés.}}'**
  String flDayAdded(int count, String drugs);

  /// No description provided for @flDayTitle.
  ///
  /// In fr, this message translates to:
  /// **'Vérifiez votre traitement'**
  String get flDayTitle;

  /// No description provided for @flDayDetail.
  ///
  /// In fr, this message translates to:
  /// **'Relisez-le avant que les rappels démarrent. Touchez une carte pour corriger.'**
  String get flDayDetail;

  /// No description provided for @flDayHidden.
  ///
  /// In fr, this message translates to:
  /// **'{names} n’apparaissent pas : aucun médicament n’y est lié.'**
  String flDayHidden(String names);

  /// No description provided for @flDayHiddenOne.
  ///
  /// In fr, this message translates to:
  /// **'{name} n’apparaît pas : aucun médicament n’y est lié.'**
  String flDayHiddenOne(String name);

  /// No description provided for @flAddAnother.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter un autre médicament'**
  String get flAddAnother;

  /// No description provided for @flContactsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Vos contacts utiles'**
  String get flContactsTitle;

  /// No description provided for @flContactsDetail.
  ///
  /// In fr, this message translates to:
  /// **'Pour les appeler en un geste depuis Néovie.'**
  String get flContactsDetail;

  /// No description provided for @flContactTeamDetail.
  ///
  /// In fr, this message translates to:
  /// **'Centre de greffe, jour et nuit'**
  String get flContactTeamDetail;

  /// No description provided for @flContactPharmacyDetail.
  ///
  /// In fr, this message translates to:
  /// **'Pour vérifier qu’un médicament est en stock'**
  String get flContactPharmacyDetail;

  /// No description provided for @flContactsNote.
  ///
  /// In fr, this message translates to:
  /// **'Médecin traitant, personne à prévenir et infos d’urgence : à compléter quand vous voulez dans Réglages > Mon suivi.'**
  String get flContactsNote;

  /// No description provided for @flAdd.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter'**
  String get flAdd;

  /// No description provided for @onboardingNext.
  ///
  /// In fr, this message translates to:
  /// **'Suivant'**
  String get onboardingNext;

  /// No description provided for @onboardingSkip.
  ///
  /// In fr, this message translates to:
  /// **'Passer'**
  String get onboardingSkip;

  /// No description provided for @onboardingWelcomeText.
  ///
  /// In fr, this message translates to:
  /// **'Néovie vous aide à suivre votre traitement après votre greffe, jour après jour.'**
  String get onboardingWelcomeText;

  /// No description provided for @onboardingProgress.
  ///
  /// In fr, this message translates to:
  /// **'Étape {current} sur {total}'**
  String onboardingProgress(int current, int total);

  /// No description provided for @modulesTitle.
  ///
  /// In fr, this message translates to:
  /// **'Ce que vous voulez utiliser'**
  String get modulesTitle;

  /// No description provided for @modulesDetail.
  ///
  /// In fr, this message translates to:
  /// **'Vous pourrez changer d’avis à tout moment dans Réglages > Modules.'**
  String get modulesDetail;

  /// No description provided for @moduleIntakes.
  ///
  /// In fr, this message translates to:
  /// **'Prises de médicaments'**
  String get moduleIntakes;

  /// No description provided for @moduleIntakesDetail.
  ///
  /// In fr, this message translates to:
  /// **'Vos médicaments et leurs rappels. Toujours actif.'**
  String get moduleIntakesDetail;

  /// No description provided for @moduleTracking.
  ///
  /// In fr, this message translates to:
  /// **'Suivi'**
  String get moduleTracking;

  /// No description provided for @moduleTrackingDetail.
  ///
  /// In fr, this message translates to:
  /// **'Résultats d’analyses et constantes (poids, tension…).'**
  String get moduleTrackingDetail;

  /// No description provided for @moduleAppointments.
  ///
  /// In fr, this message translates to:
  /// **'Rendez-vous'**
  String get moduleAppointments;

  /// No description provided for @moduleAppointmentsDetail.
  ///
  /// In fr, this message translates to:
  /// **'Consultations et prises de sang, avec leurs rappels.'**
  String get moduleAppointmentsDetail;

  /// No description provided for @moduleBoxes.
  ///
  /// In fr, this message translates to:
  /// **'Boîtes et renouvellement'**
  String get moduleBoxes;

  /// No description provided for @moduleBoxesDetail.
  ///
  /// In fr, this message translates to:
  /// **'Stock de vos boîtes et rappel avant d’aller à la pharmacie.'**
  String get moduleBoxesDetail;

  /// No description provided for @modulesOffNote.
  ///
  /// In fr, this message translates to:
  /// **'Désactiver un module masque ses écrans et ses rappels. Vos données sont gardées.'**
  String get modulesOffNote;

  /// No description provided for @onboardingRemindersTitle.
  ///
  /// In fr, this message translates to:
  /// **'Rappels de prises de médicaments'**
  String get onboardingRemindersTitle;

  /// No description provided for @onboardingEnableReminders.
  ///
  /// In fr, this message translates to:
  /// **'Activer les rappels'**
  String get onboardingEnableReminders;

  /// No description provided for @stepTreatment.
  ///
  /// In fr, this message translates to:
  /// **'Mon traitement'**
  String get stepTreatment;

  /// No description provided for @stepTreatmentDetail.
  ///
  /// In fr, this message translates to:
  /// **'Ajoutez un premier médicament, puis ses horaires.'**
  String get stepTreatmentDetail;

  /// No description provided for @stepTeam.
  ///
  /// In fr, this message translates to:
  /// **'Équipe médicale référente'**
  String get stepTeam;

  /// No description provided for @stepTeamDetail.
  ///
  /// In fr, this message translates to:
  /// **'Pour l’appeler en un geste en cas de besoin.'**
  String get stepTeamDetail;

  /// No description provided for @stepPharmacy.
  ///
  /// In fr, this message translates to:
  /// **'Ma pharmacie'**
  String get stepPharmacy;

  /// No description provided for @stepPharmacyDetail.
  ///
  /// In fr, this message translates to:
  /// **'Pour l’appeler en cas de besoin, par exemple pour vérifier qu’un médicament est en stock.'**
  String get stepPharmacyDetail;

  /// No description provided for @stepEmergency.
  ///
  /// In fr, this message translates to:
  /// **'En cas d’urgence'**
  String get stepEmergency;

  /// No description provided for @stepEmergencyDetail.
  ///
  /// In fr, this message translates to:
  /// **'Greffe, allergies, personne à prévenir.'**
  String get stepEmergencyDetail;

  /// No description provided for @stepDone.
  ///
  /// In fr, this message translates to:
  /// **'Fait'**
  String get stepDone;

  /// No description provided for @addIntakeNow.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter un horaire'**
  String get addIntakeNow;

  /// No description provided for @noIntakeTag.
  ///
  /// In fr, this message translates to:
  /// **'Pas encore d’horaire · Ajouter'**
  String get noIntakeTag;

  /// No description provided for @drugsWithoutIntakeTitle.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 médicament sans horaire} other{{count} médicaments sans horaire}}'**
  String drugsWithoutIntakeTitle(int count);

  /// No description provided for @drugsWithoutIntakeText.
  ///
  /// In fr, this message translates to:
  /// **'Sans horaire : pas de rappel, ni de ligne sur cet écran.'**
  String get drugsWithoutIntakeText;

  /// No description provided for @toCompleteTitle.
  ///
  /// In fr, this message translates to:
  /// **'À compléter'**
  String get toCompleteTitle;

  /// No description provided for @settingsModules.
  ///
  /// In fr, this message translates to:
  /// **'Modules'**
  String get settingsModules;

  /// No description provided for @replayIntro.
  ///
  /// In fr, this message translates to:
  /// **'Relancer le premier lancement'**
  String get replayIntro;

  /// No description provided for @emergencyTitle.
  ///
  /// In fr, this message translates to:
  /// **'En cas d’urgence'**
  String get emergencyTitle;

  /// No description provided for @emergencyTransplanted.
  ///
  /// In fr, this message translates to:
  /// **'Greffe'**
  String get emergencyTransplanted;

  /// No description provided for @emergencyTransplantedOrgan.
  ///
  /// In fr, this message translates to:
  /// **'Greffe de {organs}'**
  String emergencyTransplantedOrgan(String organs);

  /// No description provided for @emergencySince.
  ///
  /// In fr, this message translates to:
  /// **'depuis le {date}'**
  String emergencySince(String date);

  /// No description provided for @emergencyEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Rien n’est encore renseigné. Le traitement et l’équipe médicale référente sont repris automatiquement.'**
  String get emergencyEmpty;

  /// No description provided for @emergencyFill.
  ///
  /// In fr, this message translates to:
  /// **'Remplir'**
  String get emergencyFill;

  /// No description provided for @emergencyTreatment.
  ///
  /// In fr, this message translates to:
  /// **'Traitement actuel'**
  String get emergencyTreatment;

  /// No description provided for @emergencyNoTreatment.
  ///
  /// In fr, this message translates to:
  /// **'Aucune prise de médicaments programmée'**
  String get emergencyNoTreatment;

  /// No description provided for @emergencyAllergies.
  ///
  /// In fr, this message translates to:
  /// **'Allergies et intolérances'**
  String get emergencyAllergies;

  /// No description provided for @emergencyAllergiesHint.
  ///
  /// In fr, this message translates to:
  /// **'Exemple : pénicilline'**
  String get emergencyAllergiesHint;

  /// No description provided for @emergencyBloodGroup.
  ///
  /// In fr, this message translates to:
  /// **'Groupe sanguin'**
  String get emergencyBloodGroup;

  /// No description provided for @emergencyInstructions.
  ///
  /// In fr, this message translates to:
  /// **'Consignes de mon centre'**
  String get emergencyInstructions;

  /// No description provided for @emergencyInstructionsHint.
  ///
  /// In fr, this message translates to:
  /// **'Recopiez ce que votre centre de greffe vous a remis'**
  String get emergencyInstructionsHint;

  /// No description provided for @emergencyContact.
  ///
  /// In fr, this message translates to:
  /// **'Personne à prévenir'**
  String get emergencyContact;

  /// No description provided for @emergencyContactName.
  ///
  /// In fr, this message translates to:
  /// **'Personne à prévenir (nom)'**
  String get emergencyContactName;

  /// No description provided for @emergencyContactPhone.
  ///
  /// In fr, this message translates to:
  /// **'Téléphone de la personne à prévenir'**
  String get emergencyContactPhone;

  /// No description provided for @emergencyUpdated.
  ///
  /// In fr, this message translates to:
  /// **'Mis à jour le {date}'**
  String emergencyUpdated(String date);

  /// No description provided for @emergencyOpenAndroid.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrir Android'**
  String get emergencyOpenAndroid;

  /// No description provided for @emergencyAndroidPath.
  ///
  /// In fr, this message translates to:
  /// **'Dans Android : Paramètres > Sécurité et urgence > Informations médicales (le chemin varie selon le téléphone).'**
  String get emergencyAndroidPath;

  /// No description provided for @emergencyTeamLine.
  ///
  /// In fr, this message translates to:
  /// **'Équipe médicale référente : {phone}'**
  String emergencyTeamLine(String phone);

  /// No description provided for @emergencyEditHint.
  ///
  /// In fr, this message translates to:
  /// **'Tout est facultatif. Le traitement et l’équipe médicale référente sont repris de l’application.'**
  String get emergencyEditHint;

  /// No description provided for @emergencyTransplantDate.
  ///
  /// In fr, this message translates to:
  /// **'Date de la greffe'**
  String get emergencyTransplantDate;

  /// No description provided for @emergencyCentre.
  ///
  /// In fr, this message translates to:
  /// **'Centre de greffe'**
  String get emergencyCentre;

  /// No description provided for @emergencyCentreHint.
  ///
  /// In fr, this message translates to:
  /// **'Hôpital et service'**
  String get emergencyCentreHint;

  /// Settings row and title of the practical tips sheet.
  ///
  /// In fr, this message translates to:
  /// **'Conseils pratiques'**
  String get settingsAdvice;

  /// Summary under the practical tips row.
  ///
  /// In fr, this message translates to:
  /// **'Imprévus, pharmacie, voyage'**
  String get adviceSummary;

  /// Intro of the practical tips sheet.
  ///
  /// In fr, this message translates to:
  /// **'Quelques habitudes simples pour ne jamais manquer une prise de médicaments.'**
  String get adviceIntro;

  /// Practical tips section title.
  ///
  /// In fr, this message translates to:
  /// **'Au quotidien'**
  String get adviceDailyTitle;

  /// Practical tips of the section, one per line.
  ///
  /// In fr, this message translates to:
  /// **'Prenez vos médicaments à heure fixe.\nAssociez chaque prise de médicaments à un geste habituel, comme le petit-déjeuner.\nGardez quelques doses sur vous, dans leur boîte d’origine.\nRangez vos médicaments au sec et au frais.\nUn pilulier aide une fois le traitement stable.\nDemandez conseil avant tout autre médicament ou complément.\nVoyez avec votre équipe médicale les aliments déconseillés, voire interdits, avec vos médicaments.\nLavez-vous souvent les mains.'**
  String get adviceDailyTips;

  /// Practical tips section title.
  ///
  /// In fr, this message translates to:
  /// **'Pharmacie et ordonnance'**
  String get advicePharmacyTitle;

  /// Practical tips of the section, one per line.
  ///
  /// In fr, this message translates to:
  /// **'Renouvelez quelques jours avant la fin du stock.\nChoisissez une pharmacie habituelle et présentez-lui votre traitement.\nGardez une photo de votre ordonnance en cours.\nDemandez la nouvelle ordonnance avant qu’elle expire.\nUne boîte manque ? Appelez la pharmacie le jour même.'**
  String get advicePharmacyTips;

  /// Practical tips section title.
  ///
  /// In fr, this message translates to:
  /// **'En voyage'**
  String get adviceTravelTitle;

  /// Practical tips of the section, one per line.
  ///
  /// In fr, this message translates to:
  /// **'Emportez le double de médicaments nécessaires.\nEn avion, gardez-les en cabine, répartis dans deux sacs.\nEmportez l’ordonnance et la liste de vos médicaments.\nRepérez un centre de greffe près de votre destination.\nDécalage horaire : demandez à votre équipe comment décaler vos prises de médicaments.\nVérifiez que votre assurance couvre les soins et le rapatriement.\nParlez de votre voyage à votre équipe avant de partir.'**
  String get adviceTravelTips;

  /// Practical tips section title.
  ///
  /// In fr, this message translates to:
  /// **'Être prêt en cas d’imprévu'**
  String get adviceReadyTitle;

  /// Footer of the practical tips sheet.
  ///
  /// In fr, this message translates to:
  /// **'Ces conseils sont généraux. Les consignes de votre équipe médicale référente passent toujours en premier.'**
  String get adviceFooter;

  /// No description provided for @scanCountTitle.
  ///
  /// In fr, this message translates to:
  /// **'Combien de boîtes avez-vous ?'**
  String get scanCountTitle;

  /// No description provided for @scanBoxesTitle.
  ///
  /// In fr, this message translates to:
  /// **'Vos boîtes {elision, select, yes{d’} other{de }}{drug}'**
  String scanBoxesTitle(String elision, String drug);

  /// No description provided for @scanBoxesHelp.
  ///
  /// In fr, this message translates to:
  /// **'Vous pouvez scanner d’autres dosages ou continuer.'**
  String get scanBoxesHelp;

  /// No description provided for @scanAnother.
  ///
  /// In fr, this message translates to:
  /// **'Scanner un autre dosage'**
  String get scanAnother;

  /// No description provided for @scanOtherDrug.
  ///
  /// In fr, this message translates to:
  /// **'Cette boîte est un autre médicament ({drug}). Ajoutez-le ensuite, séparément.'**
  String scanOtherDrug(String drug);

  /// No description provided for @boxOfUnits.
  ///
  /// In fr, this message translates to:
  /// **'boîte de {size} {units}'**
  String boxOfUnits(int size, String units);

  /// No description provided for @boxesWord.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{boîte} other{boîtes}}'**
  String boxesWord(int count);

  /// No description provided for @boxesCount.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 boîte} other{{count} boîtes}}'**
  String boxesCount(int count);

  /// No description provided for @stockSummary.
  ///
  /// In fr, this message translates to:
  /// **'{boxes} {elision, select, yes{d’} other{de }}{drug} de {size} {sizeUnits} = {total} {totalUnits} en stock'**
  String stockSummary(
    String boxes,
    String elision,
    String drug,
    int size,
    String sizeUnits,
    int total,
    String totalUnits,
  );

  /// No description provided for @proposedDoseNext.
  ///
  /// In fr, this message translates to:
  /// **'Au prochain écran, Néovie propose {form, select, tablet{un comprimé} gelcap{une gélule} capsule{une capsule} sachet{un sachet} other{une unité}} de chaque dosage : à corriger selon votre ordonnance.'**
  String proposedDoseNext(String form);

  /// No description provided for @scanBox.
  ///
  /// In fr, this message translates to:
  /// **'Scanner la boîte'**
  String get scanBox;

  /// No description provided for @scanBoxShort.
  ///
  /// In fr, this message translates to:
  /// **'Scanner'**
  String get scanBoxShort;

  /// No description provided for @scanTitle.
  ///
  /// In fr, this message translates to:
  /// **'Scanner une boîte'**
  String get scanTitle;

  /// No description provided for @scanTorch.
  ///
  /// In fr, this message translates to:
  /// **'Lampe'**
  String get scanTorch;

  /// No description provided for @scanHint.
  ///
  /// In fr, this message translates to:
  /// **'Placez le petit carré noir et blanc ou le code-barres de la boîte dans le cadre.'**
  String get scanHint;

  /// No description provided for @scanUnknown.
  ///
  /// In fr, this message translates to:
  /// **'Ce produit n’est pas dans la base des médicaments (complément alimentaire, parapharmacie…). Associez-le à un produit de votre liste.'**
  String get scanUnknown;

  /// No description provided for @scanGaveUp.
  ///
  /// In fr, this message translates to:
  /// **'Le code n’a pas pu être lu. Rapprochez-vous, allumez la lampe, ou saisissez le médicament à la main (nom et dosage).'**
  String get scanGaveUp;

  /// No description provided for @scanRetry.
  ///
  /// In fr, this message translates to:
  /// **'Réessayer'**
  String get scanRetry;

  /// No description provided for @scanTypeInstead.
  ///
  /// In fr, this message translates to:
  /// **'Saisir à la main'**
  String get scanTypeInstead;

  /// No description provided for @scanNoCamera.
  ///
  /// In fr, this message translates to:
  /// **'Néovie n’a pas accès à l’appareil photo. Autorisez-le dans les paramètres d’Android, ou saisissez le médicament à la main (nom et dosage).'**
  String get scanNoCamera;

  /// No description provided for @scanCameraError.
  ///
  /// In fr, this message translates to:
  /// **'L’appareil photo n’a pas pu s’ouvrir. Saisissez le médicament à la main (nom et dosage).'**
  String get scanCameraError;

  /// No description provided for @scanFoundTitle.
  ///
  /// In fr, this message translates to:
  /// **'Boîte reconnue'**
  String get scanFoundTitle;

  /// No description provided for @scanExpiry.
  ///
  /// In fr, this message translates to:
  /// **'Péremption indiquée sur la boîte : {date}'**
  String scanExpiry(String date);

  /// No description provided for @scanCheck.
  ///
  /// In fr, this message translates to:
  /// **'Vérifiez que c’est bien la boîte en main.'**
  String get scanCheck;

  /// No description provided for @scanUse.
  ///
  /// In fr, this message translates to:
  /// **'Utiliser'**
  String get scanUse;

  /// No description provided for @scanMismatchTitle.
  ///
  /// In fr, this message translates to:
  /// **'Ce n’est pas la même boîte'**
  String get scanMismatchTitle;

  /// No description provided for @scanMismatchText.
  ///
  /// In fr, this message translates to:
  /// **'La boîte scannée est {scanned}, pas {expected}. Vérifiez sur votre ordonnance ou demandez à votre pharmacien.'**
  String scanMismatchText(String scanned, String expected);

  /// No description provided for @scanMismatchKeep.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter quand même'**
  String get scanMismatchKeep;

  /// No description provided for @readPrescription.
  ///
  /// In fr, this message translates to:
  /// **'Lire une ordonnance'**
  String get readPrescription;

  /// No description provided for @readLabReport.
  ///
  /// In fr, this message translates to:
  /// **'Lire un compte rendu d’analyses'**
  String get readLabReport;

  /// No description provided for @readAppointment.
  ///
  /// In fr, this message translates to:
  /// **'Scanner une convocation'**
  String get readAppointment;

  /// No description provided for @reviewNeedTime.
  ///
  /// In fr, this message translates to:
  /// **'Indiquez l’heure du rendez-vous.'**
  String get reviewNeedTime;

  /// No description provided for @reviewPastDate.
  ///
  /// In fr, this message translates to:
  /// **'Date passée : corrigez-la avec le document.'**
  String get reviewPastDate;

  /// No description provided for @reportProblem.
  ///
  /// In fr, this message translates to:
  /// **'Signaler un problème'**
  String get reportProblem;

  /// No description provided for @reportHint.
  ///
  /// In fr, this message translates to:
  /// **'Que s’est-il passé ? Qu’attendiez-vous ?'**
  String get reportHint;

  /// No description provided for @reportAttachScreen.
  ///
  /// In fr, this message translates to:
  /// **'Joindre une capture de cet écran'**
  String get reportAttachScreen;

  /// No description provided for @reportSaved.
  ///
  /// In fr, this message translates to:
  /// **'Signalement enregistré. Envoyez-le depuis Réglages › Signaler un problème.'**
  String get reportSaved;

  /// No description provided for @reportsSummary.
  ///
  /// In fr, this message translates to:
  /// **'Décrire un souci et l’envoyer au développeur'**
  String get reportsSummary;

  /// No description provided for @reportsHelp.
  ///
  /// In fr, this message translates to:
  /// **'Chaque signalement est gardé sur ce téléphone. Envoyez-les quand vous voulez avec le bouton ci-dessous (e-mail, messagerie…). Une capture peut montrer vos données de santé : choisissez à qui vous l’envoyez.'**
  String get reportsHelp;

  /// No description provided for @reportButtonSetting.
  ///
  /// In fr, this message translates to:
  /// **'Bouton sur tous les écrans'**
  String get reportButtonSetting;

  /// No description provided for @reportButtonSettingDetail.
  ///
  /// In fr, this message translates to:
  /// **'Petit bouton à gauche de l’écran pour signaler sur le moment'**
  String get reportButtonSettingDetail;

  /// No description provided for @reportsCount.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Aucun signalement à envoyer} =1{1 signalement à envoyer} other{{count} signalements à envoyer}}'**
  String reportsCount(int count);

  /// No description provided for @reportsShare.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer les signalements'**
  String get reportsShare;

  /// No description provided for @reportsShareSubject.
  ///
  /// In fr, this message translates to:
  /// **'Néovie – signalements'**
  String get reportsShareSubject;

  /// No description provided for @reportsDelete.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer tous les signalements'**
  String get reportsDelete;

  /// No description provided for @flagRelativeDate.
  ///
  /// In fr, this message translates to:
  /// **'Date écrite « demain » ou « aujourd’hui » : comptée à partir d’aujourd’hui, vérifiez-la'**
  String get flagRelativeDate;

  /// No description provided for @flagFarFuture.
  ///
  /// In fr, this message translates to:
  /// **'Date dans plus de deux ans'**
  String get flagFarFuture;

  /// No description provided for @fastingNote.
  ///
  /// In fr, this message translates to:
  /// **'À jeun (lu sur la convocation)'**
  String get fastingNote;

  /// No description provided for @readDocumentPrivacy.
  ///
  /// In fr, this message translates to:
  /// **'La lecture se fait sur votre téléphone. Rien n’est envoyé.'**
  String get readDocumentPrivacy;

  /// No description provided for @readTakePhoto.
  ///
  /// In fr, this message translates to:
  /// **'Prendre une photo'**
  String get readTakePhoto;

  /// No description provided for @readPickPhoto.
  ///
  /// In fr, this message translates to:
  /// **'Choisir une photo'**
  String get readPickPhoto;

  /// No description provided for @readPickPdf.
  ///
  /// In fr, this message translates to:
  /// **'Importer un PDF'**
  String get readPickPdf;

  /// No description provided for @reviewReading.
  ///
  /// In fr, this message translates to:
  /// **'Lecture du document…'**
  String get reviewReading;

  /// No description provided for @reviewReadFailed.
  ///
  /// In fr, this message translates to:
  /// **'Le document n’a pas pu être lu. Essayez une photo plus nette, bien éclairée, document à plat.'**
  String get reviewReadFailed;

  /// No description provided for @reviewWarning.
  ///
  /// In fr, this message translates to:
  /// **'Vérifiez chaque valeur avec le document : la lecture automatique peut se tromper.'**
  String get reviewWarning;

  /// No description provided for @reviewHideDocument.
  ///
  /// In fr, this message translates to:
  /// **'Masquer le document'**
  String get reviewHideDocument;

  /// No description provided for @reviewShowDocument.
  ///
  /// In fr, this message translates to:
  /// **'Afficher le document'**
  String get reviewShowDocument;

  /// No description provided for @reviewSampleDate.
  ///
  /// In fr, this message translates to:
  /// **'Date du prélèvement'**
  String get reviewSampleDate;

  /// No description provided for @reviewPrescriptionDate.
  ///
  /// In fr, this message translates to:
  /// **'Date de l’ordonnance'**
  String get reviewPrescriptionDate;

  /// No description provided for @reviewNothingFound.
  ///
  /// In fr, this message translates to:
  /// **'Rien n’a été reconnu. Les lignes lues sont ci-dessous ; vous pouvez saisir les valeurs à la main.'**
  String get reviewNothingFound;

  /// No description provided for @reviewNothingRead.
  ///
  /// In fr, this message translates to:
  /// **'Rien n’a été reconnu. Vous pouvez saisir les valeurs à la main.'**
  String get reviewNothingRead;

  /// No description provided for @reviewUnread.
  ///
  /// In fr, this message translates to:
  /// **'Lignes non comprises ({count})'**
  String reviewUnread(int count);

  /// No description provided for @reviewValidateAll.
  ///
  /// In fr, this message translates to:
  /// **'Tout valider'**
  String get reviewValidateAll;

  /// No description provided for @reviewValidateAllTitle.
  ///
  /// In fr, this message translates to:
  /// **'Tout valider ?'**
  String get reviewValidateAllTitle;

  /// No description provided for @reviewValidateAllText.
  ///
  /// In fr, this message translates to:
  /// **'Avez-vous comparé chaque valeur au document ?'**
  String get reviewValidateAllText;

  /// No description provided for @reviewValidateAllBlocked.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 valeur reste à corriger avant de pouvoir la valider.} other{{count} valeurs restent à corriger avant de pouvoir les valider.}}'**
  String reviewValidateAllBlocked(int count);

  /// No description provided for @reviewSave.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Enregistrer} other{Enregistrer ({count})}}'**
  String reviewSave(int count);

  /// No description provided for @reviewSaved.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 élément enregistré} other{{count} éléments enregistrés}}'**
  String reviewSaved(int count);

  /// No description provided for @reviewAsRead.
  ///
  /// In fr, this message translates to:
  /// **'Lu : {text}'**
  String reviewAsRead(String text);

  /// No description provided for @reviewUseHint.
  ///
  /// In fr, this message translates to:
  /// **'Corriger en {value} ?'**
  String reviewUseHint(String value);

  /// No description provided for @reviewValidated.
  ///
  /// In fr, this message translates to:
  /// **'Validé'**
  String get reviewValidated;

  /// No description provided for @reviewValidate.
  ///
  /// In fr, this message translates to:
  /// **'Valider'**
  String get reviewValidate;

  /// No description provided for @reviewValue.
  ///
  /// In fr, this message translates to:
  /// **'Valeur'**
  String get reviewValue;

  /// No description provided for @reviewUnit.
  ///
  /// In fr, this message translates to:
  /// **'Unité'**
  String get reviewUnit;

  /// No description provided for @reviewDrugName.
  ///
  /// In fr, this message translates to:
  /// **'Médicament'**
  String get reviewDrugName;

  /// No description provided for @reviewStrength.
  ///
  /// In fr, this message translates to:
  /// **'Dosage de la boîte'**
  String get reviewStrength;

  /// No description provided for @reviewDrugOnly.
  ///
  /// In fr, this message translates to:
  /// **'Ajouté sans horaire : créez ses prises de médicaments dans Traitement › Planning.'**
  String get reviewDrugOnly;

  /// No description provided for @reviewDuration.
  ///
  /// In fr, this message translates to:
  /// **'Durée lue : {days} jours (pour information)'**
  String reviewDuration(int days);

  /// No description provided for @reviewNeedValue.
  ///
  /// In fr, this message translates to:
  /// **'Saisissez la valeur.'**
  String get reviewNeedValue;

  /// No description provided for @reviewNeedUnit.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez l’unité.'**
  String get reviewNeedUnit;

  /// No description provided for @reviewImpossible.
  ///
  /// In fr, this message translates to:
  /// **'Valeur impossible : corrigez-la avec le document.'**
  String get reviewImpossible;

  /// No description provided for @reviewNeedName.
  ///
  /// In fr, this message translates to:
  /// **'Saisissez le nom.'**
  String get reviewNeedName;

  /// No description provided for @momentMorning.
  ///
  /// In fr, this message translates to:
  /// **'Matin'**
  String get momentMorning;

  /// No description provided for @momentNoon.
  ///
  /// In fr, this message translates to:
  /// **'Midi'**
  String get momentNoon;

  /// No description provided for @momentEvening.
  ///
  /// In fr, this message translates to:
  /// **'Soir'**
  String get momentEvening;

  /// No description provided for @momentBedtime.
  ///
  /// In fr, this message translates to:
  /// **'Coucher'**
  String get momentBedtime;

  /// No description provided for @flagUnknownUnit.
  ///
  /// In fr, this message translates to:
  /// **'Unité non lue ou inconnue pour cette analyse'**
  String get flagUnknownUnit;

  /// No description provided for @flagImpossible.
  ///
  /// In fr, this message translates to:
  /// **'Valeur impossible pour cette analyse : virgule perdue ou chiffre en trop ?'**
  String get flagImpossible;

  /// No description provided for @flagConfusable.
  ///
  /// In fr, this message translates to:
  /// **'Un caractère a pu être mal lu (0/O, 1/l, 5/S)'**
  String get flagConfusable;

  /// No description provided for @flagFutureDate.
  ///
  /// In fr, this message translates to:
  /// **'date dans le futur'**
  String get flagFutureDate;

  /// No description provided for @flagOldDate.
  ///
  /// In fr, this message translates to:
  /// **'ordonnance de plus d’un an'**
  String get flagOldDate;

  /// No description provided for @flagNotInDatabase.
  ///
  /// In fr, this message translates to:
  /// **'Médicament absent de la base'**
  String get flagNotInDatabase;

  /// No description provided for @flagApproximateName.
  ///
  /// In fr, this message translates to:
  /// **'Nom approché : vérifiez l’orthographe'**
  String get flagApproximateName;

  /// No description provided for @flagUnknownStrength.
  ///
  /// In fr, this message translates to:
  /// **'Ce dosage n’existe pas pour ce médicament'**
  String get flagUnknownStrength;

  /// No description provided for @flagFormMismatch.
  ///
  /// In fr, this message translates to:
  /// **'Forme différente de celle de la base'**
  String get flagFormMismatch;

  /// No description provided for @flagUnusualDose.
  ///
  /// In fr, this message translates to:
  /// **'Vérifiez le nombre et l’unité'**
  String get flagUnusualDose;

  /// No description provided for @flagNotWholeUnits.
  ///
  /// In fr, this message translates to:
  /// **'La dose ne tombe pas en unités entières (ou en demis pour un comprimé sécable)'**
  String get flagNotWholeUnits;

  /// No description provided for @flagTooManyIntakes.
  ///
  /// In fr, this message translates to:
  /// **'Plus de 6 prises de médicaments par jour'**
  String get flagTooManyIntakes;

  /// No description provided for @flagImpossibleTime.
  ///
  /// In fr, this message translates to:
  /// **'Heure impossible'**
  String get flagImpossibleTime;

  /// No description provided for @flagLongDuration.
  ///
  /// In fr, this message translates to:
  /// **'Durée de plus d’un an'**
  String get flagLongDuration;

  /// No description provided for @flagTimesMissing.
  ///
  /// In fr, this message translates to:
  /// **'Horaires non indiqués'**
  String get flagTimesMissing;

  /// No description provided for @flagSomeDaysOnly.
  ///
  /// In fr, this message translates to:
  /// **'Seulement certains jours'**
  String get flagSomeDaysOnly;

  /// No description provided for @flagConflict.
  ///
  /// In fr, this message translates to:
  /// **'Cette ligne de l’ordonnance se contredit : choisissez ce qui correspond à votre ordonnance.'**
  String get flagConflict;

  /// No description provided for @flagTapering.
  ///
  /// In fr, this message translates to:
  /// **'La dose change dans le temps (paliers) : vous pourrez saisir les paliers après l’enregistrement.'**
  String get flagTapering;

  /// No description provided for @reviewChoose.
  ///
  /// In fr, this message translates to:
  /// **'Propositions :'**
  String get reviewChoose;

  /// No description provided for @reviewNeedChoice.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez une proposition'**
  String get reviewNeedChoice;

  /// No description provided for @reviewAsNeeded.
  ///
  /// In fr, this message translates to:
  /// **'Pris si besoin : pas de rappel, vous le notez quand vous le prenez.'**
  String get reviewAsNeeded;

  /// No description provided for @reviewAnnounced.
  ///
  /// In fr, this message translates to:
  /// **'{announced} médicaments annoncés sur l’ordonnance, {read} lus : vérifiez qu’aucun ne manque.'**
  String reviewAnnounced(int announced, int read);

  /// No description provided for @taperAskTitle.
  ///
  /// In fr, this message translates to:
  /// **'Dose par paliers'**
  String get taperAskTitle;

  /// No description provided for @taperAskText.
  ///
  /// In fr, this message translates to:
  /// **'La dose {elision, select, yes{d’} other{de }}{drug} change dans le temps (paliers). Voulez-vous saisir les paliers maintenant ? Néovie ne les lit pas sur l’ordonnance.'**
  String taperAskText(String elision, String drug);

  /// No description provided for @taperAskEnter.
  ///
  /// In fr, this message translates to:
  /// **'Saisir les paliers'**
  String get taperAskEnter;

  /// No description provided for @prescriptionBoxesTitle.
  ///
  /// In fr, this message translates to:
  /// **'Vos boîtes'**
  String get prescriptionBoxesTitle;

  /// No description provided for @boxSizeMissing.
  ///
  /// In fr, this message translates to:
  /// **'À compléter : sans ce nombre, cette boîte n’est pas comptée.'**
  String get boxSizeMissing;

  /// No description provided for @boxSizeMissingTitle.
  ///
  /// In fr, this message translates to:
  /// **'Unités par boîte à compléter'**
  String get boxSizeMissingTitle;

  /// No description provided for @boxSizeMissingText.
  ///
  /// In fr, this message translates to:
  /// **'{boxes} : sans le nombre d’unités par boîte, Néovie ne peut pas suivre ce qu’il vous reste.'**
  String boxSizeMissingText(String boxes);

  /// No description provided for @boxSizeMissingFill.
  ///
  /// In fr, this message translates to:
  /// **'Compléter'**
  String get boxSizeMissingFill;

  /// No description provided for @boxSizeMissingSkip.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer sans'**
  String get boxSizeMissingSkip;

  /// No description provided for @daysAskTitle.
  ///
  /// In fr, this message translates to:
  /// **'Pour combien de temps ?'**
  String get daysAskTitle;

  /// No description provided for @daysAskText.
  ///
  /// In fr, this message translates to:
  /// **'Néovie n’a pas trouvé la durée sur l’ordonnance (« QSP… »). Elle sert à estimer vos boîtes. Pour combien de temps est-elle faite ?'**
  String get daysAskText;

  /// No description provided for @daysAskOneMonth.
  ///
  /// In fr, this message translates to:
  /// **'1 mois'**
  String get daysAskOneMonth;

  /// No description provided for @daysAskThreeMonths.
  ///
  /// In fr, this message translates to:
  /// **'3 mois'**
  String get daysAskThreeMonths;

  /// No description provided for @daysAskSixMonths.
  ///
  /// In fr, this message translates to:
  /// **'6 mois'**
  String get daysAskSixMonths;

  /// No description provided for @daysAskUnknown.
  ///
  /// In fr, this message translates to:
  /// **'Je ne sais pas (je compterai mes boîtes)'**
  String get daysAskUnknown;

  /// No description provided for @prescriptionBoxesCountHelp.
  ///
  /// In fr, this message translates to:
  /// **'Comptez les boîtes que vous avez chez vous et indiquez-les ci-dessous, ou scannez une boîte.'**
  String get prescriptionBoxesCountHelp;

  /// No description provided for @prescriptionBoxesHelp.
  ///
  /// In fr, this message translates to:
  /// **'Néovie propose un nombre de boîtes d’après l’ordonnance ({days} jours de traitement). Corrigez-le selon les boîtes que vous avez, ou scannez une boîte.'**
  String prescriptionBoxesHelp(int days);

  /// No description provided for @flTreatmentOk.
  ///
  /// In fr, this message translates to:
  /// **'C’est bon, mon traitement est juste'**
  String get flTreatmentOk;

  /// No description provided for @planDay.
  ///
  /// In fr, this message translates to:
  /// **'Jour'**
  String get planDay;

  /// No description provided for @planWeek.
  ///
  /// In fr, this message translates to:
  /// **'Semaine'**
  String get planWeek;

  /// No description provided for @planMonth.
  ///
  /// In fr, this message translates to:
  /// **'30 jours'**
  String get planMonth;

  /// No description provided for @planPreviousPeriod.
  ///
  /// In fr, this message translates to:
  /// **'Période précédente'**
  String get planPreviousPeriod;

  /// No description provided for @planNextPeriod.
  ///
  /// In fr, this message translates to:
  /// **'Période suivante'**
  String get planNextPeriod;

  /// No description provided for @planRange.
  ///
  /// In fr, this message translates to:
  /// **'Du {from} au {to}'**
  String planRange(String from, String to);

  /// No description provided for @planNoFixedTime.
  ///
  /// In fr, this message translates to:
  /// **'Sans heure fixe'**
  String get planNoFixedTime;

  /// No description provided for @planAsNeeded.
  ///
  /// In fr, this message translates to:
  /// **'si besoin'**
  String get planAsNeeded;

  /// No description provided for @planNothing.
  ///
  /// In fr, this message translates to:
  /// **'Aucun médicament à prendre ce jour-là.'**
  String get planNothing;

  /// No description provided for @planEveryDay.
  ///
  /// In fr, this message translates to:
  /// **'tous les jours'**
  String get planEveryDay;

  /// No description provided for @planChangeOn.
  ///
  /// In fr, this message translates to:
  /// **'{date} → {dose}'**
  String planChangeOn(String date, String dose);

  /// No description provided for @planDoseDown.
  ///
  /// In fr, this message translates to:
  /// **'Dose en baisse'**
  String get planDoseDown;

  /// No description provided for @planDoseUp.
  ///
  /// In fr, this message translates to:
  /// **'Dose en hausse'**
  String get planDoseUp;

  /// No description provided for @historyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Historique'**
  String get historyTitle;

  /// No description provided for @historyCalendar.
  ///
  /// In fr, this message translates to:
  /// **'Calendrier'**
  String get historyCalendar;

  /// No description provided for @historyEvents.
  ///
  /// In fr, this message translates to:
  /// **'Événements notables'**
  String get historyEvents;

  /// No description provided for @historyShowAsNeeded.
  ///
  /// In fr, this message translates to:
  /// **'Afficher les prises de médicaments si besoin'**
  String get historyShowAsNeeded;

  /// No description provided for @historyPreviousMonth.
  ///
  /// In fr, this message translates to:
  /// **'Mois précédent'**
  String get historyPreviousMonth;

  /// No description provided for @historyNextMonth.
  ///
  /// In fr, this message translates to:
  /// **'Mois suivant'**
  String get historyNextMonth;

  /// No description provided for @historyLegendOk.
  ///
  /// In fr, this message translates to:
  /// **'Tout à l’heure'**
  String get historyLegendOk;

  /// No description provided for @historyLegendLate.
  ///
  /// In fr, this message translates to:
  /// **'Retard ou reporté'**
  String get historyLegendLate;

  /// No description provided for @historyLegendMissed.
  ///
  /// In fr, this message translates to:
  /// **'Oubli ou non validé'**
  String get historyLegendMissed;

  /// No description provided for @historyMonthSummary.
  ///
  /// In fr, this message translates to:
  /// **'{ok, plural, =0{Aucun jour} =1{1 jour} other{{ok} jours}} sur {total} sans souci'**
  String historyMonthSummary(int ok, int total);

  /// No description provided for @historyMissedCount.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 oubli} other{{count} oublis}}'**
  String historyMissedCount(int count);

  /// No description provided for @historyLateCount.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 retard} other{{count} retards}}'**
  String historyLateCount(int count);

  /// No description provided for @historyNothingDue.
  ///
  /// In fr, this message translates to:
  /// **'Aucune prise de médicaments prévue ce jour-là.'**
  String get historyNothingDue;

  /// No description provided for @historyNoEvent.
  ///
  /// In fr, this message translates to:
  /// **'Aucun événement notable pour l’instant.'**
  String get historyNoEvent;

  /// No description provided for @historyTakenLate.
  ///
  /// In fr, this message translates to:
  /// **'Validée à {time}, {delay} de retard'**
  String historyTakenLate(String time, String delay);

  /// No description provided for @historyAsNeeded.
  ///
  /// In fr, this message translates to:
  /// **'Si besoin · {dose} à {time}'**
  String historyAsNeeded(String dose, String time);

  /// No description provided for @adviceDailySummary.
  ///
  /// In fr, this message translates to:
  /// **'Heure fixe, geste habituel, doses sur vous…'**
  String get adviceDailySummary;

  /// No description provided for @advicePharmacySummary.
  ///
  /// In fr, this message translates to:
  /// **'Renouveler à temps, pharmacie habituelle…'**
  String get advicePharmacySummary;

  /// No description provided for @adviceTravelSummary.
  ///
  /// In fr, this message translates to:
  /// **'Le double de médicaments, en cabine…'**
  String get adviceTravelSummary;

  /// No description provided for @adviceReadyDone.
  ///
  /// In fr, this message translates to:
  /// **'{done} sur {total} faits'**
  String adviceReadyDone(int done, int total);

  /// No description provided for @adviceReadyEmergency.
  ///
  /// In fr, this message translates to:
  /// **'Vos infos d’urgence'**
  String get adviceReadyEmergency;

  /// No description provided for @adviceReadyNumbers.
  ///
  /// In fr, this message translates to:
  /// **'Les numéros de votre équipe et de votre pharmacie'**
  String get adviceReadyNumbers;

  /// No description provided for @adviceReadyReminders.
  ///
  /// In fr, this message translates to:
  /// **'Les rappels autorisés sur le téléphone'**
  String get adviceReadyReminders;

  /// No description provided for @adviceReadyBackup.
  ///
  /// In fr, this message translates to:
  /// **'Une sauvegarde de Néovie'**
  String get adviceReadyBackup;

  /// No description provided for @adviceReadyBackupOn.
  ///
  /// In fr, this message translates to:
  /// **'Dernière sauvegarde le {date}'**
  String adviceReadyBackupOn(String date);

  /// No description provided for @adviceReadyRelative.
  ///
  /// In fr, this message translates to:
  /// **'Dites à un proche où sont vos médicaments.'**
  String get adviceReadyRelative;

  /// No description provided for @adviceDone.
  ///
  /// In fr, this message translates to:
  /// **'Fait'**
  String get adviceDone;

  /// No description provided for @adviceFill.
  ///
  /// In fr, this message translates to:
  /// **'Remplir'**
  String get adviceFill;

  /// No description provided for @adviceAdd.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter'**
  String get adviceAdd;

  /// No description provided for @adviceCheck.
  ///
  /// In fr, this message translates to:
  /// **'Vérifier'**
  String get adviceCheck;

  /// No description provided for @adviceBackup.
  ///
  /// In fr, this message translates to:
  /// **'Sauvegarder'**
  String get adviceBackup;

  /// No description provided for @emergencyTransplantedOn.
  ///
  /// In fr, this message translates to:
  /// **'le {date}'**
  String emergencyTransplantedOn(String date);

  /// No description provided for @emergencyAndroidFill.
  ///
  /// In fr, this message translates to:
  /// **'Remplir les infos médicales d’Android'**
  String get emergencyAndroidFill;

  /// No description provided for @emergencyAndroidWhy.
  ///
  /// In fr, this message translates to:
  /// **'Les secours les lisent sans déverrouiller le téléphone. Néovie ne peut pas les écrire : copiez chaque champ, puis collez-le dans Android.'**
  String get emergencyAndroidWhy;

  /// No description provided for @emergencyFieldTreatment.
  ///
  /// In fr, this message translates to:
  /// **'Traitements médicamenteux'**
  String get emergencyFieldTreatment;

  /// No description provided for @emergencyFieldAllergies.
  ///
  /// In fr, this message translates to:
  /// **'Allergies'**
  String get emergencyFieldAllergies;

  /// No description provided for @emergencyFieldConditions.
  ///
  /// In fr, this message translates to:
  /// **'Maladies'**
  String get emergencyFieldConditions;

  /// No description provided for @emergencyFieldBlood.
  ///
  /// In fr, this message translates to:
  /// **'Groupe sanguin'**
  String get emergencyFieldBlood;

  /// No description provided for @emergencyCopyField.
  ///
  /// In fr, this message translates to:
  /// **'Copier'**
  String get emergencyCopyField;

  /// No description provided for @emergencyCopiedOn.
  ///
  /// In fr, this message translates to:
  /// **'Copié le {date}'**
  String emergencyCopiedOn(String date);

  /// No description provided for @emergencyToRecopy.
  ///
  /// In fr, this message translates to:
  /// **'Changé depuis la copie du {date} : à recopier'**
  String emergencyToRecopy(String date);

  /// No description provided for @emergencyConditionsOptional.
  ///
  /// In fr, this message translates to:
  /// **'Facultatif : ajoutez-le à ce que vous avez déjà écrit.'**
  String get emergencyConditionsOptional;

  /// No description provided for @emergencyBloodPick.
  ///
  /// In fr, this message translates to:
  /// **'{group} (à choisir dans la liste d’Android)'**
  String emergencyBloodPick(String group);

  /// No description provided for @emergencyLockScreen.
  ///
  /// In fr, this message translates to:
  /// **'Pour l’écran verrouillé : en bas de l’écran Android, « Modifier le paramètre ». N’y mettez que ce qui aide les secours.'**
  String get emergencyLockScreen;

  /// No description provided for @emergencyAfterHoursLabel.
  ///
  /// In fr, this message translates to:
  /// **'Nuit et week-end'**
  String get emergencyAfterHoursLabel;

  /// No description provided for @emergencyNotFilled.
  ///
  /// In fr, this message translates to:
  /// **'Non renseigné'**
  String get emergencyNotFilled;

  /// No description provided for @emergencyFieldCopied.
  ///
  /// In fr, this message translates to:
  /// **'{field} copié'**
  String emergencyFieldCopied(String field);

  /// No description provided for @flSnipBox5.
  ///
  /// In fr, this message translates to:
  /// **'2 gélules de 5 mg'**
  String get flSnipBox5;

  /// No description provided for @flSnipBox1.
  ///
  /// In fr, this message translates to:
  /// **'2 gélules de 1 mg'**
  String get flSnipBox1;

  /// No description provided for @flSnipScanned.
  ///
  /// In fr, this message translates to:
  /// **'Exemplium 5 mg · 30 gélules, reconnu'**
  String get flSnipScanned;

  /// No description provided for @flSnipRenewTitle.
  ///
  /// In fr, this message translates to:
  /// **'Boîte à renouveler'**
  String get flSnipRenewTitle;

  /// No description provided for @flSnipRenewLine.
  ///
  /// In fr, this message translates to:
  /// **'Exemplium 5 mg : il reste environ 5 jours'**
  String get flSnipRenewLine;

  /// No description provided for @flSnipCreatinine.
  ///
  /// In fr, this message translates to:
  /// **'Créatinine'**
  String get flSnipCreatinine;

  /// No description provided for @flSnipAppointment.
  ///
  /// In fr, this message translates to:
  /// **'Rendez-vous le 14/01/2027 à 09:30'**
  String get flSnipAppointment;

  /// No description provided for @flSnipEncrypted.
  ///
  /// In fr, this message translates to:
  /// **'Chiffré sur ce téléphone'**
  String get flSnipEncrypted;

  /// No description provided for @flSnipNothingSent.
  ///
  /// In fr, this message translates to:
  /// **'Rien n’est envoyé'**
  String get flSnipNothingSent;

  /// No description provided for @flSnipBackupPassword.
  ///
  /// In fr, this message translates to:
  /// **'Sauvegardes protégées par mot de passe'**
  String get flSnipBackupPassword;

  /// No description provided for @flSnipRenewNotif.
  ///
  /// In fr, this message translates to:
  /// **'Fin du stock estimée : 16/12. Pensez à l’ordonnance et à la pharmacie.'**
  String get flSnipRenewNotif;

  /// No description provided for @emergencyToCopyAgain.
  ///
  /// In fr, this message translates to:
  /// **'Infos d’urgence à recopier dans Android'**
  String get emergencyToCopyAgain;

  /// No description provided for @emergencyCopyAgain.
  ///
  /// In fr, this message translates to:
  /// **'Recopier'**
  String get emergencyCopyAgain;

  /// No description provided for @navTreatment.
  ///
  /// In fr, this message translates to:
  /// **'Traitement'**
  String get navTreatment;

  /// No description provided for @treatmentPlanning.
  ///
  /// In fr, this message translates to:
  /// **'Planning'**
  String get treatmentPlanning;

  /// No description provided for @planAsNeededLong.
  ///
  /// In fr, this message translates to:
  /// **'Si besoin'**
  String get planAsNeededLong;

  /// No description provided for @appointmentInDays.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Aujourd’hui} =1{Demain} other{Dans {count} jours}}'**
  String appointmentInDays(int count);

  /// No description provided for @pastAppointmentsCount.
  ///
  /// In fr, this message translates to:
  /// **'Rendez-vous passés ({count})'**
  String pastAppointmentsCount(int count);

  /// No description provided for @resultsDone.
  ///
  /// In fr, this message translates to:
  /// **'Résultats traités'**
  String get resultsDone;

  /// No description provided for @resultsToEnter.
  ///
  /// In fr, this message translates to:
  /// **'Saisir les résultats'**
  String get resultsToEnter;

  /// No description provided for @stepPlaces.
  ///
  /// In fr, this message translates to:
  /// **'Vos lieux de soins'**
  String get stepPlaces;

  /// No description provided for @stepPlacesDetail.
  ///
  /// In fr, this message translates to:
  /// **'Hôpital, laboratoire : à choisir en un geste pour un rendez-vous, avec l’itinéraire'**
  String get stepPlacesDetail;

  /// No description provided for @carePlaces.
  ///
  /// In fr, this message translates to:
  /// **'Mes lieux de soins'**
  String get carePlaces;

  /// No description provided for @carePlacesDetail.
  ///
  /// In fr, this message translates to:
  /// **'Hôpital, laboratoire, cabinet : proposés pour vos rendez-vous'**
  String get carePlacesDetail;

  /// No description provided for @carePlacesEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucun lieu pour l’instant. Les lieux tapés dans un rendez-vous s’ajoutent aussi ici.'**
  String get carePlacesEmpty;

  /// No description provided for @addCarePlace.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter un lieu'**
  String get addCarePlace;

  /// No description provided for @editCarePlace.
  ///
  /// In fr, this message translates to:
  /// **'Lieu de soins'**
  String get editCarePlace;

  /// No description provided for @carePlaceName.
  ///
  /// In fr, this message translates to:
  /// **'Nom (ex. CHU · Hôpital de jour)'**
  String get carePlaceName;

  /// No description provided for @carePlaceAddress.
  ///
  /// In fr, this message translates to:
  /// **'Adresse (facultatif)'**
  String get carePlaceAddress;

  /// No description provided for @carePlaceAddressHint.
  ///
  /// In fr, this message translates to:
  /// **'Pour « Itinéraire » : l’adresse est envoyée à l’appli de cartes seulement quand vous touchez le bouton.'**
  String get carePlaceAddressHint;

  /// No description provided for @directions.
  ///
  /// In fr, this message translates to:
  /// **'Itinéraire'**
  String get directions;

  /// No description provided for @directionsFailed.
  ///
  /// In fr, this message translates to:
  /// **'Aucune appli de cartes n’a pu s’ouvrir.'**
  String get directionsFailed;

  /// No description provided for @appointmentSheet.
  ///
  /// In fr, this message translates to:
  /// **'Rendez-vous'**
  String get appointmentSheet;

  /// No description provided for @appointmentGone.
  ///
  /// In fr, this message translates to:
  /// **'Ce rendez-vous n’existe plus.'**
  String get appointmentGone;

  /// No description provided for @appointmentNote.
  ///
  /// In fr, this message translates to:
  /// **'Note'**
  String get appointmentNote;

  /// No description provided for @appointmentHasNote.
  ///
  /// In fr, this message translates to:
  /// **'Avec une note'**
  String get appointmentHasNote;

  /// No description provided for @intakeOfDay.
  ///
  /// In fr, this message translates to:
  /// **'Prise de médicaments du {day}'**
  String intakeOfDay(String day);

  /// No description provided for @intakeOfYesterday.
  ///
  /// In fr, this message translates to:
  /// **'Prise de médicaments d’hier, {day}'**
  String intakeOfYesterday(String day);

  /// No description provided for @intakeOfTomorrow.
  ///
  /// In fr, this message translates to:
  /// **'Prise de médicaments de demain, {day}'**
  String intakeOfTomorrow(String day);

  /// No description provided for @yesterday.
  ///
  /// In fr, this message translates to:
  /// **'Hier'**
  String get yesterday;

  /// No description provided for @dayBeforeYesterday.
  ///
  /// In fr, this message translates to:
  /// **'Avant-hier'**
  String get dayBeforeYesterday;

  /// No description provided for @tomorrow.
  ///
  /// In fr, this message translates to:
  /// **'Demain'**
  String get tomorrow;

  /// No description provided for @dayAfterTomorrow.
  ///
  /// In fr, this message translates to:
  /// **'Après-demain'**
  String get dayAfterTomorrow;

  /// No description provided for @daysAgo.
  ///
  /// In fr, this message translates to:
  /// **'Il y a {count} jours'**
  String daysAgo(int count);

  /// No description provided for @relativeInDays.
  ///
  /// In fr, this message translates to:
  /// **'Dans {count} jours'**
  String relativeInDays(int count);

  /// No description provided for @appointmentToday.
  ///
  /// In fr, this message translates to:
  /// **'Rendez-vous aujourd’hui'**
  String get appointmentToday;

  /// No description provided for @pulseOptional.
  ///
  /// In fr, this message translates to:
  /// **'Pouls (facultatif)'**
  String get pulseOptional;

  /// No description provided for @notifView.
  ///
  /// In fr, this message translates to:
  /// **'Voir'**
  String get notifView;

  /// No description provided for @reportsSentCount.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 déjà envoyé} other{{count} déjà envoyés}}'**
  String reportsSentCount(int count);

  /// No description provided for @reportsShareDetail.
  ///
  /// In fr, this message translates to:
  /// **'En un seul fichier zip'**
  String get reportsShareDetail;

  /// No description provided for @reportsSave.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer sur le téléphone'**
  String get reportsSave;

  /// No description provided for @reportsSaveDetail.
  ///
  /// In fr, this message translates to:
  /// **'Tous les signalements en un fichier zip, dans le dossier de votre choix (par exemple Download)'**
  String get reportsSaveDetail;

  /// No description provided for @reportsSaved.
  ///
  /// In fr, this message translates to:
  /// **'Fichier enregistré'**
  String get reportsSaved;

  /// No description provided for @reportsResend.
  ///
  /// In fr, this message translates to:
  /// **'Renvoyer les signalements déjà envoyés'**
  String get reportsResend;

  /// No description provided for @reportsDeleteSent.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer les signalements envoyés'**
  String get reportsDeleteSent;

  /// No description provided for @timeWithHome.
  ///
  /// In fr, this message translates to:
  /// **'{time} ({homeTime} {city})'**
  String timeWithHome(String time, String homeTime, String city);

  /// No description provided for @ofCity.
  ///
  /// In fr, this message translates to:
  /// **'{form, select, vowel{d’{city}} masculine{du {city}} islands{des {city}} feminine{de la {city}} region{de la {city}} island{de l’{city}} other{de {city}}}'**
  String ofCity(String form, String city);

  /// No description provided for @atCity.
  ///
  /// In fr, this message translates to:
  /// **'{form, select, masculine{au {city}} islands{aux {city}} feminine{à la {city}} region{en {city}} island{à l’{city}} other{à {city}}}'**
  String atCity(String form, String city);

  /// No description provided for @zoneNoticeTitle.
  ///
  /// In fr, this message translates to:
  /// **'Vous avez changé de fuseau horaire'**
  String get zoneNoticeTitle;

  /// No description provided for @zoneNoticeText.
  ///
  /// In fr, this message translates to:
  /// **'Vos rappels restent à l’heure {ofCity}. Touchez pour choisir.'**
  String zoneNoticeText(String ofCity);

  /// No description provided for @zoneChannel.
  ///
  /// In fr, this message translates to:
  /// **'Changement de fuseau horaire'**
  String get zoneChannel;

  /// No description provided for @zoneBanner.
  ///
  /// In fr, this message translates to:
  /// **'Rappels à l’heure {ofCity}.'**
  String zoneBanner(String ofCity);

  /// No description provided for @zoneChange.
  ///
  /// In fr, this message translates to:
  /// **'Changer'**
  String get zoneChange;

  /// No description provided for @zoneQuestion.
  ///
  /// In fr, this message translates to:
  /// **'À quelle heure voulez-vous vos rappels ?'**
  String get zoneQuestion;

  /// No description provided for @zoneKeep.
  ///
  /// In fr, this message translates to:
  /// **'Garder l’heure {ofCity}'**
  String zoneKeep(String ofCity);

  /// No description provided for @zoneLocal.
  ///
  /// In fr, this message translates to:
  /// **'Prendre l’heure locale'**
  String get zoneLocal;

  /// No description provided for @zoneTimesHere.
  ///
  /// In fr, this message translates to:
  /// **'{times} ici'**
  String zoneTimesHere(String times);

  /// No description provided for @zoneAlreadyPast.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{La prise de médicaments de {times} est déjà passée.} other{Les prises de médicaments de {times} sont déjà passées.}}'**
  String zoneAlreadyPast(int count, String times);

  /// No description provided for @lostPhotoTitle.
  ///
  /// In fr, this message translates to:
  /// **'Votre photo a été retrouvée'**
  String get lostPhotoTitle;

  /// No description provided for @lostPhotoText.
  ///
  /// In fr, this message translates to:
  /// **'{use, select, prescription{Néovie s’est fermée pendant la photo de votre ordonnance.} labReport{Néovie s’est fermée pendant la photo de votre compte rendu d’analyses.} appointment{Néovie s’est fermée pendant la photo de votre convocation.} other{Néovie s’est fermée pendant la photo des consignes de votre équipe.}}'**
  String lostPhotoText(String use);

  /// No description provided for @lostPhotoDelete.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer la photo'**
  String get lostPhotoDelete;

  /// No description provided for @zoneFollowTeam.
  ///
  /// In fr, this message translates to:
  /// **'Suivez les consignes de votre équipe.'**
  String get zoneFollowTeam;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
