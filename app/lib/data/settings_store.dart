part of 'database.dart';

const _reminderLevelKey = 'reminder_level';
const _alarmSoundUriKey = 'alarm_sound_uri';
const _alarmSoundTitleKey = 'alarm_sound_title';
const _alarmSoundVersionKey = 'alarm_sound_version';
const _teamNameKey = 'team_name';
const _teamPhoneKey = 'team_phone';
const _teamPlaceKey = 'team_place';
const _teamAfterHoursKey = 'team_phone_after_hours';
const _teamOpensKey = 'team_opens';
const _teamClosesKey = 'team_closes';
const _teamAlwaysOpenKey = 'team_always_open';
const _teamEmailKey = 'team_email';
const _contactsKey = 'contacts';
const _rescueKitKey = 'rescue_kit';
const _carePlacesKey = 'care_places';
const _lateAfterKey = 'late_after_minutes';
const _veryLateAfterKey = 'very_late_after_minutes';
const _lateConfirmedKey = 'late_delays_confirmed';
const _textScaleKey = 'text_scale';
const _textScaleAskedKey = 'text_scale_asked';
const _reportButtonKey = 'report_button';
const _lastBackupKey = 'last_backup';
const _protocolKey = 'missed_dose_protocol';
const _homeTimeKey = 'reminder_zones';
const _unitKeyPrefix = 'unit.';
const _fluidGoalKey = 'fluid_goal_ml';
const _renewalDelayKey = 'renewal_delay_days';
const _pharmacyIntervalKey = 'pharmacy_interval_days';
const _pharmacyVisitKey = 'pharmacy_visit';
const _onboardingDoneKey = 'onboarding_done';
const _stageKey = 'transplant_stage';
const _moduleKeyPrefix = 'module.';
const _todoHiddenKey = 'todo_hidden';
const _emergencyKey = 'emergency_info';
const _pendingPhotoKey = 'pending_photo';

/// Settings, one row per key; a missing row means the default.
extension SettingsStore on AppDatabase {
  Selectable<String> _settingRow(String key) =>
      (select(settings)..where((r) => r.key.equals(key))).map((r) => r.value);

  Future<String?> _setting(String key) => _settingRow(key).getSingleOrNull();

  Stream<String?> _watchSetting(String key) =>
      _settingRow(key).watchSingleOrNull();

  Stream<Map<String, String>> _watchSettings(List<String> keys) =>
      (select(settings)..where((r) => r.key.isIn(keys))).watch().map(_byKey);

  Future<Map<String, String>> _settingsOf(List<String> keys) async =>
      _byKey(await (select(settings)..where((r) => r.key.isIn(keys))).get());

  static Map<String, String> _byKey(List<Setting> rows) => {
    for (final r in rows) r.key: r.value,
  };

  /// Saves [values] together; a null value removes its key.
  Future<void> _putSettings(Map<String, String?> values) => batch((b) {
    for (final MapEntry(:key, :value) in values.entries) {
      if (value == null) {
        b.deleteWhere(settings, (r) => r.key.equals(key));
      } else {
        b.insert(
          settings,
          SettingsCompanion.insert(key: key, value: value),
          onConflict: DoUpdate((_) => SettingsCompanion(value: Value(value))),
        );
      }
    }
  });

  Future<void> _putSetting(String key, String? value) => value == null
      ? (delete(settings)..where((r) => r.key.equals(key))).go()
      : into(settings).insertOnConflictUpdate(
          SettingsCompanion.insert(key: key, value: value),
        );

  // Reminders

  Stream<ReminderLevel> watchGlobalReminderLevel() => _watchSetting(
    _reminderLevelKey,
  ).map((v) => ReminderLevel.values.asNameMap()[v] ?? defaultReminderLevel);

  Future<void> setGlobalReminderLevel(ReminderLevel level) =>
      _putSetting(_reminderLevelKey, level.name);

  Stream<AlarmSound> watchAlarmSound() =>
      _watchSettings([
        _alarmSoundUriKey,
        _alarmSoundTitleKey,
        _alarmSoundVersionKey,
      ]).map(
        (m) => AlarmSound(
          uri: m[_alarmSoundUriKey],
          title: m[_alarmSoundTitleKey],
          version: int.tryParse(m[_alarmSoundVersionKey] ?? '') ?? 0,
        ),
      );

  /// Saves the picked alarm sound ([uri] null: phone's default) under a new
  /// channel version, since Android keeps a channel's first sound.
  Future<void> setAlarmSound(String? uri, String? title) =>
      transaction(() async {
        final current = await watchAlarmSound().first;
        if (current.uri == uri) return;
        await _putSettings({
          _alarmSoundUriKey: uri,
          _alarmSoundTitleKey: uri == null ? null : title,
          _alarmSoundVersionKey: '${current.version + 1}',
        });
      });

  /// Late-dose tier bounds typed in Settings (PLAN « Délais de prise »).
  Stream<LateDelays> watchLateDelays() =>
      _watchSettings([_lateAfterKey, _veryLateAfterKey]).map((m) {
        Duration minutes(String key, Duration fallback) =>
            Duration(minutes: int.tryParse(m[key] ?? '') ?? fallback.inMinutes);
        return (
          late: minutes(_lateAfterKey, defaultLateDelays.late),
          veryLate: minutes(_veryLateAfterKey, defaultLateDelays.veryLate),
        );
      });

  /// Saving delays is the user's validation of them, at [at].
  Future<void> setLateDelays(LateDelays delays, {DateTime? at}) =>
      _putSettings({
        _lateAfterKey: '${delays.late.inMinutes}',
        _veryLateAfterKey: '${delays.veryLate.inMinutes}',
        _lateConfirmedKey: (at ?? DateTime.now()).toIso8601String(),
      });

  /// When the user validated the late-dose delays, null while they are the
  /// app's starting values nobody checked.
  Stream<DateTime?> watchLateDelaysConfirmed() =>
      _watchSetting(_lateConfirmedKey).map((v) => DateTime.tryParse(v ?? ''));

  /// Time zones the intake times follow; the phone's before the first [setHomeTime].
  Future<HomeTime> homeTime() async =>
      HomeTime.decode(await _setting(_homeTimeKey));

  Stream<HomeTime> watchHomeTime() =>
      _watchSetting(_homeTimeKey).map(HomeTime.decode);

  /// The intakes are read again with their new times.
  Future<void> setHomeTime(HomeTime home) async {
    await _putSetting(_homeTimeKey, home.encode());
    notifyUpdates({TableUpdate.onTable(intakes)});
  }

  // Care team, contacts, places

  static const _teamKeys = [
    _teamNameKey,
    _teamPhoneKey,
    _teamPlaceKey,
    _teamAfterHoursKey,
    _teamOpensKey,
    _teamClosesKey,
    _teamAlwaysOpenKey,
    _teamEmailKey,
  ];

  Stream<Team> watchTeam() => _watchSettings(_teamKeys).map(_team);

  Future<Team> team() async => _team(await _settingsOf(_teamKeys));

  static Team _team(Map<String, String> m) => (
    name: m[_teamNameKey] ?? '',
    place: m[_teamPlaceKey] ?? '',
    phone: m[_teamPhoneKey] ?? '',
    afterHoursPhone: m[_teamAfterHoursKey] ?? '',
    email: m[_teamEmailKey] ?? '',
    opens: int.tryParse(m[_teamOpensKey] ?? '') ?? defaultOpens,
    closes: int.tryParse(m[_teamClosesKey] ?? '') ?? defaultCloses,
    alwaysOpen: m[_teamAlwaysOpenKey] == '1',
  );

  Future<void> setTeam({
    required String name,
    required String phone,
    String place = '',
    String afterHoursPhone = '',
    String email = '',
    int opens = defaultOpens,
    int closes = defaultCloses,
    bool alwaysOpen = false,
  }) => _putSettings({
    _teamNameKey: name.trim(),
    _teamPhoneKey: phone.trim(),
    _teamPlaceKey: place.trim(),
    _teamAfterHoursKey: afterHoursPhone.trim(),
    _teamEmailKey: email.trim(),
    _teamOpensKey: '$opens',
    _teamClosesKey: '$closes',
    _teamAlwaysOpenKey: alwaysOpen ? '1' : '0',
  });

  Stream<List<Contact>> watchContacts() =>
      _watchSetting(_contactsKey).map(decodeContacts);

  Future<List<Contact>> contacts() async =>
      decodeContacts(await _setting(_contactsKey));

  /// Adds or replaces [contact] (same id); a usual pharmacy unmarks the others.
  Future<void> saveContact(Contact contact) => transaction(() async {
    final list = [
      for (final c in await contacts())
        if (c.id == contact.id)
          contact
        else if (contact.usual && c.role == ContactRole.pharmacy)
          c.notUsual
        else
          c,
    ];
    if (!list.contains(contact)) list.add(contact);
    await _putSetting(_contactsKey, encodeContacts(list));
  });

  Future<void> deleteContact(int id) => transaction(() async {
    final list = [...await contacts()]..removeWhere((c) => c.id == id);
    await _putSetting(_contactsKey, encodeContacts(list));
  });

  Stream<List<CarePlace>> watchCarePlaces() =>
      _watchSetting(_carePlacesKey).map(decodeCarePlaces);

  Future<List<CarePlace>> carePlaces() async =>
      decodeCarePlaces(await _setting(_carePlacesKey));

  /// Adds ([place] id 0) or replaces a care place.
  Future<void> saveCarePlace(CarePlace place) => transaction(() async {
    final list = [...await carePlaces()];
    final index = list.indexWhere((p) => p.id == place.id);
    if (place.id == 0 || index < 0) {
      final id = list.fold(0, (m, p) => p.id > m ? p.id : m) + 1;
      list.add(CarePlace(id: id, name: place.name, address: place.address));
    } else {
      list[index] = place;
    }
    await _putSetting(_carePlacesKey, encodeCarePlaces(list));
  });

  /// Keeps a place typed in an appointment, unless already saved.
  Future<void> rememberPlace(String? name) async {
    final n = name?.trim() ?? '';
    if (n.isEmpty || placeNamed(await carePlaces(), n) != null) return;
    await saveCarePlace(CarePlace(id: 0, name: n));
  }

  Future<void> deleteCarePlace(int id) => transaction(() async {
    final list = [...await carePlaces()]..removeWhere((p) => p.id == id);
    await _putSetting(_carePlacesKey, encodeCarePlaces(list));
  });

  // Instructions and emergency

  /// Missed-dose instructions copied by the patient from their transplant team ('' when none).
  Stream<String> watchMissedDoseProtocol() =>
      _watchSetting(_protocolKey).map((v) => v ?? '');

  Future<String> missedDoseProtocol() async =>
      await _setting(_protocolKey) ?? '';

  Future<void> setMissedDoseProtocol(String text) {
    final t = text.trim();
    return _putSetting(
      _protocolKey,
      t.length <= maxProtocolLength ? t : t.substring(0, maxProtocolLength),
    );
  }

  /// The rescue dose, null when none is set up.
  Stream<RescueKit?> watchRescueKit() =>
      _watchSetting(_rescueKitKey).map(decodeRescueKit);

  Future<void> saveRescueKit(RescueKit kit) =>
      _putSetting(_rescueKitKey, encodeRescueKit(kit));

  Future<void> deleteRescueKit() => _putSetting(_rescueKitKey, null);

  Stream<EmergencyInfo> watchEmergencyInfo() =>
      _watchSetting(_emergencyKey).map(decodeEmergencyInfo);

  Future<EmergencyInfo> emergencyInfo() async =>
      decodeEmergencyInfo(await _setting(_emergencyKey));

  Future<void> setEmergencyInfo(EmergencyInfo info) =>
      _putSetting(_emergencyKey, encodeEmergencyInfo(info));

  // Pharmacy

  /// Days before the estimated end of a box for the renewal reminder.
  Stream<int> watchRenewalDelay() =>
      _watchSetting(_renewalDelayKey)
          .map((v) => int.tryParse(v ?? '') ?? defaultRenewalDelayDays);

  Future<void> setRenewalDelay(int days) =>
      _putSetting(_renewalDelayKey, '$days');

  Stream<int> watchPharmacyInterval() =>
      _watchSetting(_pharmacyIntervalKey)
          .map((v) => int.tryParse(v ?? '') ?? defaultPharmacyIntervalDays);

  Future<void> setPharmacyInterval(int days) =>
      _putSetting(_pharmacyIntervalKey, '$days');

  Stream<PharmacyVisitSettings> watchPharmacyVisit() =>
      _watchSetting(_pharmacyVisitKey).map(PharmacyVisitSettings.decode);

  Future<PharmacyVisitSettings> pharmacyVisit() async =>
      PharmacyVisitSettings.decode(await _setting(_pharmacyVisitKey));

  Future<void> setPharmacyVisit(PharmacyVisitSettings visit) =>
      _putSetting(_pharmacyVisitKey, visit.encode());

  // Tracking

  /// Preferred unit symbol per parameter key.
  Stream<Map<String, String>> watchUnitPreferences() =>
      (select(
        settings,
      )..where((r) => r.key.like('$_unitKeyPrefix%'))).watch().map(
        (rows) => {
          for (final r in rows) r.key.substring(_unitKeyPrefix.length): r.value,
        },
      );

  Future<void> setUnitPreference(String parameter, String symbol) =>
      _putSetting('$_unitKeyPrefix$parameter', symbol);

  /// Daily fluid intake goal given by the team, in mL; null when unset.
  Stream<double?> watchFluidGoal() =>
      _watchSetting(_fluidGoalKey).map((v) => double.tryParse(v ?? ''));

  Future<void> setFluidGoal(double? ml) =>
      _putSetting(_fluidGoalKey, ml == null ? null : '$ml');

  // Application

  /// What the photo being taken is for; still set at start when Android closed
  /// the app meanwhile.
  Future<PhotoUse?> pendingPhoto() async =>
      PhotoUse.values.asNameMap()[await _setting(_pendingPhotoKey)];

  Future<void> setPendingPhoto(PhotoUse? use) =>
      _putSetting(_pendingPhotoKey, use?.name);

  /// « Signaler un problème » button on every screen (on by default).
  Stream<bool> watchReportButton() =>
      _watchSetting(_reportButtonKey).map((v) => v != 'false');

  Future<void> setReportButton(bool on) => _putSetting(_reportButtonKey, '$on');

  /// Day of the last backup saved or shared, null if never.
  Stream<DateTime?> watchLastBackup() =>
      _watchSetting(_lastBackupKey).map((v) => DateTime.tryParse(v ?? ''));

  Future<void> setLastBackup(DateTime at) =>
      _putSetting(_lastBackupKey, at.toIso8601String());

  /// App text size on top of the phone's (1 = phone size only).
  Stream<double> watchTextScale() =>
      _watchSetting(_textScaleKey).map((v) => double.tryParse(v ?? '') ?? 1);

  Future<void> setTextScale(double scale) =>
      _putSettings({_textScaleKey: '$scale', _textScaleAskedKey: 'true'});

  /// Whether the large-text question was already asked once.
  Future<bool> textScaleAsked() async =>
      await _setting(_textScaleAskedKey) != null;

  Future<void> setTextScaleAsked() => _putSetting(_textScaleAskedKey, 'true');

  SimpleSelectStatement<$SettingsTable, Setting> _setupQuery() =>
      select(settings)..where(
        (r) =>
            r.key.isIn([_onboardingDoneKey, _stageKey, _todoHiddenKey]) |
            r.key.like('$_moduleKeyPrefix%'),
      );

  static AppSetup _setup(List<Setting> rows) {
    final m = _byKey(rows);
    return AppSetup(
      onboardingDone: m[_onboardingDoneKey] == 'true',
      stage: TransplantStage.values.asNameMap()[m[_stageKey]],
      modules: {
        for (final module in AppModule.values)
          if (m['$_moduleKeyPrefix${module.name}'] != 'false') module,
      },
      todoHidden: m[_todoHiddenKey] == 'true',
    );
  }

  Stream<AppSetup> watchSetup() => _setupQuery().watch().map(_setup);

  Future<AppSetup> setup() async => _setup(await _setupQuery().get());

  /// First launch: true until the onboarding is finished or skipped. An app
  /// that already holds drugs (installed before the onboarding) skips it.
  Future<bool> onboardingNeeded() async {
    if ((await setup()).onboardingDone) return false;
    if (await (select(drugs)..limit(1)).getSingleOrNull() != null) {
      await setOnboardingDone();
      return false;
    }
    return true;
  }

  Future<void> setOnboardingDone() => _putSetting(_onboardingDoneKey, 'true');

  Future<void> setTransplantStage(TransplantStage stage) =>
      _putSetting(_stageKey, stage.name);

  Future<void> setModules(Set<AppModule> modules) => _putSettings({
    for (final module in AppModule.values)
      '$_moduleKeyPrefix${module.name}': '${modules.contains(module)}',
  });

  Future<void> setTodoHidden(bool hidden) =>
      _putSetting(_todoHiddenKey, '$hidden');
}
