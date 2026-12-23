import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import '../data/providers.dart';
import '../domain/contacts.dart';
import '../domain/day.dart';
import '../domain/emergency.dart';
import '../domain/parameters.dart';
import '../l10n/app_localizations.dart';
import 'clear_button.dart';
import 'contacts_ui.dart';
import 'format.dart';
import 'large_text.dart';
import 'screen_title.dart';
import 'theme.dart';
import 'whole_word_text.dart';

const _settings = MethodChannel('neovie/settings');

/// Current treatment per drug, from the intakes in force on [today] with the
/// dose of their tapering plan: « 8 mg à 09:00, un jour sur deux ».
List<TreatmentLine> treatmentLines(
  AppLocalizations l10n,
  List<IntakeWithDrugs> intakes,
  DateTime today,
) {
  final day = dateOf(today);
  final byDrug = <int, (Drug, List<(int, IntakeDrug)>)>{};
  for (final i in intakes) {
    if (!i.intake.active) continue;
    for (final l in i.withStepsOn(day).lines) {
      final start = l.line.startOn;
      if (!lineCurrent(l.line, day) ||
          (start != null && dateOf(start).isAfter(day))) {
        continue;
      }
      final entry = byDrug.putIfAbsent(l.drug.id, () => (l.drug, []));
      entry.$2.add((i.intake.minutes, l.line));
    }
  }
  return [
    for (final (drug, doses) in byDrug.values)
      (
        drug: drug.name,
        doses: [
          for (final (minutes, line) in doses..sort((a, b) => a.$1 - b.$1))
            doseWithRhythm(
              l10n,
              dose: doseLabel(l10n, line.dose, drug),
              minutes: minutes,
              line: line,
              today: day,
              several: doses.length > 1,
            ),
        ],
      ),
  ];
}

/// Copies [text] flagged sensitive on Android; plain copy elsewhere (tests).
Future<void> copySensitive(String text) async {
  try {
    await _settings.invokeMethod<void>('copySensitive', {'text': text});
  } on MissingPluginException {
    await Clipboard.setData(ClipboardData(text: text));
  }
}

/// « Greffe de rein », or « Greffe » without a chosen organ.
String transplantLabel(AppLocalizations l10n, Tracking? tracking) {
  final organs = {if (tracking?.organChosen ?? false) ...tracking!.organs}
    ..remove(Organ.other);
  return organs.isEmpty
      ? l10n.emergencyTransplanted
      : l10n.emergencyTransplantedOrgan(
          joinAnd(l10n, [
            for (final o in organs) organLabel(l10n, o).toLowerCase(),
          ]),
        );
}

/// Android fields copied once and changed since: to copy again.
List<AndroidField> watchOutdatedAndroidFields(
  WidgetRef ref,
  AppLocalizations l10n,
) {
  final info = ref.watch(emergencyInfoProvider).value;
  if (info == null || info.fieldCopies.isEmpty) return const [];
  final team = ref.watch(teamProvider).value;
  final tracking = ref.watch(trackingProvider).value;
  final treatment = treatmentLines(
    l10n,
    ref.watch(intakesProvider).value ?? const [],
    ref.watch(clockProvider)(),
  );
  return [
    for (final f in AndroidField.values)
      if (copyState(
            info,
            f,
            androidFieldText(l10n, f, info, treatment, team, tracking),
          ) ==
          CopyState.outdated)
        f,
  ];
}

/// Text of each Android field Néovie can fill.
String androidFieldText(
  AppLocalizations l10n,
  AndroidField field,
  EmergencyInfo info,
  List<TreatmentLine> treatment,
  Team? team,
  Tracking? tracking,
) => switch (field) {
  AndroidField.treatment => [
    for (final t in treatment) '${t.drug} ${t.doses.join(', ')}',
  ].join('\n'),
  AndroidField.allergies => info.allergies.trim(),
  AndroidField.conditions => [
    '${[transplantLabel(l10n, tracking), if (info.transplantDate case final d?) l10n.emergencyTransplantedOn(fullDate(d)), if (info.centre.trim().isNotEmpty) '(${info.centre.trim()})'].join(' ')}.',
    if (team != null && team.phone.trim().isNotEmpty)
      '${l10n.emergencyTeamLine(team.phone.trim())}.',
    if (info.centreInstructions.trim().isNotEmpty)
      info.centreInstructions.trim(),
  ].join(' '),
};

String androidFieldLabel(AppLocalizations l10n, AndroidField f) => switch (f) {
  AndroidField.treatment => l10n.emergencyFieldTreatment,
  AndroidField.allergies => l10n.emergencyFieldAllergies,
  AndroidField.conditions => l10n.emergencyFieldConditions,
};

/// « En cas d'urgence » (urgence.html): on top the sheet to show (transplant,
/// three priority cards, centre instructions, contacts with a call button);
/// below, Android's medical info filled field by field with its copy state.
class EmergencyScreen extends ConsumerWidget {
  const EmergencyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final info =
        ref.watch(emergencyInfoProvider).value ?? const EmergencyInfo();
    final team = ref.watch(teamProvider).value;
    final tracking = ref.watch(trackingProvider).value;
    final treatment = treatmentLines(
      l10n,
      ref.watch(intakesProvider).value ?? const [],
      ref.watch(clockProvider)(),
    );
    void edit() => Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const EmergencyEditScreen()),
    );

    final hero = Card(
      margin: EdgeInsets.zero,
      color: scheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: scheme.error,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                Symbols.emergency_rounded,
                color: scheme.onError,
                size: 32,
                fill: 1,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    [
                      transplantLabel(l10n, tracking),
                      if (info.transplantDate case final d?)
                        l10n.emergencySince(fullDate(d)),
                    ].join(' '),
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: scheme.onPrimaryContainer,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (info.centre.trim().isNotEmpty)
                    Text(
                      info.centre.trim(),
                      style: TextStyle(color: scheme.onPrimaryContainer),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );

    Widget priority(
      IconData icon,
      String label,
      String value, {
      bool alert = false,
      Key? key,
    }) => Card(
      key: key,
      margin: const EdgeInsets.only(top: 8),
      color: scheme.surfaceContainerLowest,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: alert ? scheme.error : scheme.outlineVariant,
          width: alert ? 2 : 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: alert ? scheme.error : scheme.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: theme.textTheme.labelLarge),
                  const SizedBox(height: 2),
                  WholeWordText(
                    value,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );

    Widget contact(String label, String? name, String phone, {Key? key}) =>
        ListTile(
          key: key,
          contentPadding: EdgeInsets.zero,
          title: Text(label, style: theme.textTheme.labelLarge),
          subtitle: Text(
            [
              if (name != null && name.trim().isNotEmpty) name.trim(),
              phone,
            ].join('\n'),
            style: theme.textTheme.bodyLarge,
          ),
          trailing: IconButton.filledTonal(
            tooltip: l10n.call,
            icon: const Icon(Symbols.call_rounded),
            onPressed: () => callNumber(context, phone),
          ),
        );

    final afterHours = team == null ? '' : afterHoursOf(team).trim();
    return Scaffold(
      appBar: AppBar(
        title: ScreenTitle(l10n.emergencyTitle),
        actions: [
          IconButton(
            key: const Key('emergencyEdit'),
            tooltip: l10n.edit,
            icon: const Icon(Symbols.edit_rounded),
            onPressed: edit,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          hero,
          if (info.isEmpty) ...[
            const SizedBox(height: 16),
            Text(l10n.emergencyEmpty, style: theme.textTheme.bodyLarge),
            const SizedBox(height: 8),
            FilledButton.icon(
              icon: const Icon(Symbols.edit_rounded),
              label: Text(l10n.emergencyFill),
              onPressed: edit,
            ),
          ],
          priority(
            Symbols.pill_rounded,
            l10n.emergencyTreatment,
            treatment.isEmpty
                ? l10n.emergencyNoTreatment
                : [
                    for (final t in treatment)
                      '${t.drug} : ${t.doses.join(', ')}',
                  ].join('\n'),
          ),
          priority(
            Symbols.warning_rounded,
            l10n.emergencyAllergies,
            info.allergies.trim().isEmpty
                ? l10n.emergencyNotFilled
                : info.allergies.trim(),
            alert: info.allergies.trim().isNotEmpty,
            key: const Key('emergencyAllergiesCard'),
          ),
          priority(
            Symbols.bloodtype_rounded,
            l10n.emergencyBloodGroup,
            info.bloodGroup.trim().isEmpty
                ? l10n.emergencyNotFilled
                : info.bloodGroup.trim(),
          ),
          if (info.centreInstructions.trim().isNotEmpty)
            Card(
              margin: const EdgeInsets.only(top: 8),
              color: scheme.secondaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.emergencyInstructions,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: scheme.onSecondaryContainer,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      info.centreInstructions.trim(),
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: scheme.onSecondaryContainer,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 16),
          if (info.contactPhone.trim().isNotEmpty)
            contact(
              l10n.emergencyContact,
              info.contactName,
              info.contactPhone.trim(),
            ),
          if (team != null && team.phone.trim().isNotEmpty)
            contact(l10n.myTeam, team.name, team.phone.trim()),
          if (afterHours.isNotEmpty)
            contact(l10n.emergencyAfterHoursLabel, null, afterHours),
          if (info.contactEmail.trim().isNotEmpty)
            TextButton.icon(
              icon: const Icon(Symbols.mail_rounded),
              label: Text(info.contactEmail.trim()),
              onPressed: () => sendEmail(context, info.contactEmail),
            ),
          if (info.updatedAt case final u?)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                l10n.emergencyUpdated(fullDate(u)),
                style: theme.textTheme.bodySmall,
              ),
            ),
          const SizedBox(height: 16),
          _AndroidCard(info: info, treatment: treatment, team: team),
        ],
      ),
    );
  }
}

class _AndroidCard extends ConsumerWidget {
  const _AndroidCard({
    required this.info,
    required this.treatment,
    required this.team,
  });
  final EmergencyInfo info;
  final List<TreatmentLine> treatment;
  final Team? team;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final status = StatusColors.of(context);
    final tracking = ref.watch(trackingProvider).value;

    Future<void> copy(AndroidField field, String text) async {
      await copySensitive(text);
      await ref
          .read(databaseProvider)
          .setEmergencyInfo(
            info.copyWith(
              fieldCopies: {
                ...info.fieldCopies,
                field.name: (at: ref.read(clockProvider)(), text: text),
              },
            ),
          );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              l10n.emergencyFieldCopied(androidFieldLabel(l10n, field)),
            ),
          ),
        );
      }
    }

    Widget field(AndroidField f) {
      final text = androidFieldText(l10n, f, info, treatment, team, tracking);
      final state = copyState(info, f, text);
      final at = info.fieldCopies[f.name]?.at;
      return Container(
        key: ValueKey('android-${f.name}'),
        margin: const EdgeInsets.only(top: 8),
        padding: const EdgeInsets.fromLTRB(12, 8, 8, 10),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            NameAndAction(
              name: WholeWordText(
                androidFieldLabel(l10n, f),
                style: theme.textTheme.titleSmall,
              ),
              action: OutlinedButton.icon(
                key: ValueKey('copy-${f.name}'),
                icon: const Icon(Symbols.content_copy_rounded, size: 18),
                label: Text(l10n.emergencyCopyField),
                onPressed: text.isEmpty ? null : () => copy(f, text),
              ),
            ),
            Text(
              text.isEmpty ? l10n.emergencyNotFilled : text,
              style: theme.textTheme.bodyMedium,
            ),
            if (f == AndroidField.conditions)
              Text(
                l10n.emergencyConditionsOptional,
                style: theme.textTheme.bodySmall,
              ),
            if (state == CopyState.upToDate && at != null)
              _State(
                key: ValueKey('copied-${f.name}'),
                icon: Symbols.check_rounded,
                text: l10n.emergencyCopiedOn(fullDate(at)),
                color: status.taken,
              ),
            if (state == CopyState.outdated && at != null)
              _State(
                key: ValueKey('outdated-${f.name}'),
                icon: Symbols.warning_rounded,
                text: l10n.emergencyToRecopy(fullDate(at)),
                color: status.late,
                background: status.lateContainer,
              ),
          ],
        ),
      );
    }

    return Card(
      margin: EdgeInsets.zero,
      color: scheme.surfaceContainerHigh,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Symbols.lock_rounded, color: scheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.emergencyAndroidFill,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(l10n.emergencyAndroidWhy),
            const SizedBox(height: 8),
            FilledButton.tonalIcon(
              key: const Key('emergencyOpenAndroid'),
              icon: const Icon(Symbols.open_in_new_rounded),
              label: Text(l10n.emergencyOpenAndroid),
              onPressed: () async {
                bool? editor;
                try {
                  editor = await _settings.invokeMethod<bool>(
                    'openEmergencyInfo',
                  );
                } on MissingPluginException {
                  editor = false;
                }
                if (editor != true && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(l10n.emergencyAndroidPath)),
                  );
                }
              },
            ),
            for (final f in AndroidField.values) field(f),
            Container(
              margin: const EdgeInsets.only(top: 8),
              padding: const EdgeInsets.all(12),
              width: double.infinity,
              decoration: BoxDecoration(
                color: scheme.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.emergencyFieldBlood,
                    style: theme.textTheme.titleSmall,
                  ),
                  Text(
                    info.bloodGroup.trim().isEmpty
                        ? l10n.emergencyNotFilled
                        : l10n.emergencyBloodPick(info.bloodGroup.trim()),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text(l10n.emergencyLockScreen, style: theme.textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}

/// Copy state of a field: always an icon and a text (colour charter).
class _State extends StatelessWidget {
  const _State({
    super.key,
    required this.icon,
    required this.text,
    required this.color,
    this.background,
  });
  final IconData icon;
  final String text;
  final Color color;
  final Color? background;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(top: 6),
    padding: background == null
        ? EdgeInsets.zero
        : const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: background == null
        ? null
        : BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(8),
          ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 4),
        Flexible(
          child: Text(text, style: TextStyle(color: color)),
        ),
      ],
    ),
  );
}

/// Fields typed by the user; the treatment and the team come from the app.
class EmergencyEditScreen extends ConsumerStatefulWidget {
  const EmergencyEditScreen({super.key});

  @override
  ConsumerState<EmergencyEditScreen> createState() =>
      _EmergencyEditScreenState();
}

class _EmergencyEditScreenState extends ConsumerState<EmergencyEditScreen> {
  EmergencyInfo? _info;
  DateTime? _date;
  final _centre = TextEditingController();
  final _allergies = TextEditingController();
  final _blood = TextEditingController();
  final _instructions = TextEditingController();
  final _contactName = TextEditingController();
  final _contactPhone = TextEditingController();
  final _contactEmail = TextEditingController();

  @override
  void initState() {
    super.initState();
    ref.read(databaseProvider).emergencyInfo().then((info) {
      if (!mounted) return;
      setState(() {
        _info = info;
        _date = info.transplantDate;
        _centre.text = info.centre;
        _allergies.text = info.allergies;
        _blood.text = info.bloodGroup;
        _instructions.text = info.centreInstructions;
        _contactName.text = info.contactName;
        _contactPhone.text = info.contactPhone;
        _contactEmail.text = info.contactEmail;
      });
    });
  }

  @override
  void dispose() {
    for (final c in [
      _centre,
      _allergies,
      _blood,
      _instructions,
      _contactName,
      _contactPhone,
      _contactEmail,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    final info = (_info ?? const EmergencyInfo()).copyWith(
      transplantDate: () => _date,
      centre: _centre.text.trim(),
      allergies: _allergies.text.trim(),
      bloodGroup: _blood.text.trim(),
      centreInstructions: _instructions.text.trim(),
      contactName: _contactName.text.trim(),
      contactPhone: _contactPhone.text.trim(),
      contactEmail: _contactEmail.text.trim(),
      updatedAt: ref.read(clockProvider)(),
    );
    await ref.read(databaseProvider).setEmergencyInfo(info);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    Widget field(
      TextEditingController c,
      String label, {
      String? hint,
      TextInputType? type,
      int maxLines = 1,
      Key? key,
    }) {
      final above = largeText(context);
      final input = TextField(
        key: key,
        controller: c,
        keyboardType: type,
        minLines: 1,
        maxLines: maxLines,
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(
          suffixIcon: ClearButton(controller: c),
          labelText: above ? null : label,
          hintText: hint,
          border: const OutlineInputBorder(),
        ),
      );
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: above
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 4,
                children: [
                  ExcludeSemantics(child: Text(label)),
                  Semantics(label: label, child: input),
                ],
              )
            : input,
      );
    }

    return Scaffold(
      appBar: AppBar(title: ScreenTitle(l10n.emergencyTitle)),
      body: _info == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: [
                Text(l10n.emergencyEditHint),
                const SizedBox(height: 12),
                ListTile(
                  key: const Key('transplantDate'),
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Symbols.event_rounded),
                  title: Text(l10n.emergencyTransplantDate),
                  subtitle: Text(
                    _date == null ? l10n.notSet : fullDate(_date!),
                  ),
                  trailing: _date == null
                      ? null
                      : IconButton(
                          tooltip: l10n.clear,
                          icon: const Icon(Symbols.close_rounded),
                          onPressed: () => setState(() => _date = null),
                        ),
                  onTap: () async {
                    final now = ref.read(clockProvider)();
                    final d = await showDatePicker(
                      context: context,
                      initialDate: _date ?? now,
                      firstDate: DateTime(1960),
                      lastDate: now,
                    );
                    if (d != null) setState(() => _date = d);
                  },
                ),
                const SizedBox(height: 8),
                field(
                  _centre,
                  l10n.emergencyCentre,
                  hint: l10n.emergencyCentreHint,
                  key: const Key('emergencyCentre'),
                ),
                field(
                  _allergies,
                  l10n.emergencyAllergies,
                  hint: l10n.emergencyAllergiesHint,
                  maxLines: 3,
                  key: const Key('emergencyAllergies'),
                ),
                field(_blood, l10n.emergencyBloodGroup),
                field(
                  _instructions,
                  l10n.emergencyInstructions,
                  hint: l10n.emergencyInstructionsHint,
                  maxLines: 5,
                ),
                PickContactButton(
                  onPicked: (name, phone) => setState(() {
                    if (name.isNotEmpty) _contactName.text = name;
                    if (phone.isNotEmpty) _contactPhone.text = phone;
                  }),
                ),
                field(
                  _contactName,
                  l10n.emergencyContactName,
                  key: const Key('emergencyContactName'),
                ),
                field(
                  _contactPhone,
                  l10n.emergencyContactPhone,
                  type: TextInputType.phone,
                  key: const Key('emergencyContactPhone'),
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: EmailField(
                    key: const Key('emergencyContactEmail'),
                    controller: _contactEmail,
                    label: l10n.emergencyContactEmail,
                    border: const OutlineInputBorder(),
                    onChanged: () => setState(() {}),
                  ),
                ),
                const SizedBox(height: 8),
                FilledButton(
                  onPressed: validEmail(_contactEmail.text) ? _save : null,
                  child: Text(l10n.save),
                ),
              ],
            ),
    );
  }
}
