import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/database.dart';
import '../data/providers.dart';
import '../domain/contacts.dart';
import '../domain/setup.dart';
import '../l10n/app_localizations.dart';
import 'add_button.dart';
import 'care_places_screen.dart';
import 'clear_button.dart';
import 'format.dart';
import 'screen_title.dart';

/// Opens the dialer, or says that no app can call. See [dialable].
Future<void> callNumber(BuildContext context, String phone) => _launch(
  context,
  Uri(scheme: 'tel', path: dialable(phone)),
  AppLocalizations.of(context).noPhoneApp(phone),
);

/// Opens the mail app, or says that there is none.
Future<void> sendEmail(BuildContext context, String email) => _launch(
  context,
  Uri(scheme: 'mailto', path: email.trim()),
  AppLocalizations.of(context).noEmailApp(email.trim()),
);

/// The first number of [phone], digits and a leading + only:
/// « 01.23.45.67.89 poste 12 », « (+33) (0)1 … », « 01 … / 06 … ».
String dialable(String phone) {
  final flat = phone.replaceAllMapped(
    RegExp(r'\(\s*(\+?\s*\d+)\s*\)'),
    // « +33 (0)1 »: the 0 is not dialled from abroad.
    (m) => m[1] == '0' && phone.contains('+') ? '' : m[1]!,
  );
  final first = RegExp(r'(\+\s*)?\d[\d\s./–-]*').stringMatch(flat) ?? '';
  final digits = first.replaceAll(RegExp(r'\D'), '');
  // « 01 23 45 67 89 / 06 … »: a French number has 9 digits after 0 or +33.
  final (prefix, length) = first.startsWith('+33')
      ? ('+', 11)
      : first.startsWith('+')
      ? ('+', digits.length)
      : RegExp('^0[1-9]').hasMatch(digits)
      ? ('', 10)
      : ('', digits.length);
  return '$prefix${digits.length > length ? digits.substring(0, length) : digits}';
}

Future<void> _launch(BuildContext context, Uri uri, String failed) async {
  final messenger = ScaffoldMessenger.of(context);
  var opened = false;
  try {
    opened = await launchUrl(uri);
  } on PlatformException catch (error) {
    debugPrint('Cannot open ${uri.scheme}: ${error.code}');
  }
  if (!opened) messenger.showSnackBar(SnackBar(content: Text(failed)));
}

const _settings = MethodChannel('neovie/settings');

/// Android's contact picker: only the picked entry is shared with Néovie, no
/// permission on the whole address book. Null when cancelled.
Future<({String name, String phone})?> pickContact() async {
  try {
    final m = await _settings.invokeMapMethod<String, String>('pickContact');
    if (m == null) return null;
    return (name: m['name'] ?? '', phone: m['phone'] ?? '');
  } on MissingPluginException {
    return null;
  } on PlatformException {
    return null;
  }
}

/// « Choisir dans mes contacts »: fills the fields with the picked entry.
class PickContactButton extends StatelessWidget {
  const PickContactButton({super.key, required this.onPicked});
  final void Function(String name, String phone) onPicked;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerLeft,
    child: TextButton.icon(
      key: const Key('pickContact'),
      icon: const Icon(Symbols.contacts_rounded),
      label: Text(AppLocalizations.of(context).pickFromContacts),
      onPressed: () async {
        final c = await pickContact();
        if (c != null) onPicked(c.name, c.phone);
      },
    ),
  );
}

/// Shows [full] when it fits on one line, otherwise [short].
class FullOrShortText extends StatelessWidget {
  const FullOrShortText({super.key, required this.full, required this.short});

  final String full;
  final String short;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final painter = TextPainter(
        text: TextSpan(text: full, style: DefaultTextStyle.of(context).style),
        textScaler: MediaQuery.textScalerOf(context),
        textDirection: Directionality.of(context),
        maxLines: 1,
      )..layout(maxWidth: constraints.maxWidth);
      final fits = !painter.didExceedMaxLines;
      painter.dispose();
      return Text(
        fits ? full : short,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      );
    },
  );
}

String roleLabel(AppLocalizations l10n, ContactRole r) => switch (r) {
  ContactRole.nephrologist => l10n.roleNephrologist,
  ContactRole.nurse => l10n.roleNurse,
  ContactRole.dietitian => l10n.roleDietitian,
  ContactRole.pharmacy => l10n.rolePharmacy,
  ContactRole.laboratory => l10n.roleLaboratory,
  ContactRole.psychologist => l10n.rolePsychologist,
  ContactRole.gp => l10n.roleGp,
  ContactRole.socialWorker => l10n.roleSocialWorker,
  ContactRole.other => l10n.roleOther,
};

/// Name, number and a big « Appeler » button.
class CallCard extends StatelessWidget {
  const CallCard({
    super.key,
    required this.name,
    required this.phone,
    this.detail,
    this.primary = true,
  });

  final String name;
  final String phone;
  final String? detail;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final call = AppLocalizations.of(context).call;
    return Card(
      margin: EdgeInsets.zero,
      color: theme.colorScheme.surfaceContainerHigh,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: theme.textTheme.bodyMedium),
                  Text(
                    phone,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (detail != null)
                    Text(detail!, style: theme.textTheme.bodySmall),
                ],
              ),
            ),
            const SizedBox(width: 8),
            if (primary)
              FilledButton.icon(
                icon: const Icon(Symbols.call_rounded),
                label: Text(call),
                onPressed: () => callNumber(context, phone),
              )
            else
              FilledButton.tonalIcon(
                icon: const Icon(Symbols.call_rounded),
                label: Text(call),
                onPressed: () => callNumber(context, phone),
              ),
          ],
        ),
      ),
    );
  }
}

/// « Appeler la pharmacie » where stock is shown; nothing without a pharmacy number.
class CallPharmacyButton extends ConsumerWidget {
  const CallPharmacyButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pharmacy = usualPharmacy(
      ref.watch(contactsProvider).value ?? const [],
    );
    if (pharmacy == null) return const SizedBox.shrink();
    return TextButton.icon(
      key: const Key('callPharmacy'),
      icon: const Icon(Symbols.call_rounded),
      label: Text(AppLocalizations.of(context).callPharmacy),
      onPressed: () => callNumber(context, pharmacy.phone),
    );
  }
}

/// « Mon équipe de greffe »: main contact (opening hours + HNO), then the others.
class TeamScreen extends ConsumerWidget {
  const TeamScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final team = ref.watch(teamProvider).value;
    final contacts = ref.watch(contactsProvider).value ?? const <Contact>[];
    final hasTeam =
        team != null &&
        (team.phone.isNotEmpty ||
            afterHoursOf(team).isNotEmpty ||
            team.email.isNotEmpty);
    return Scaffold(
      appBar: AppBar(
        title: FullOrShortText(
          full: l10n.teamAndContacts,
          short: l10n.teamAndContactsShort,
        ),
      ),
      floatingActionButton: AddButton(
        label: l10n.addContact,
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const ContactEditScreen()),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
        children: [
          Card(
            margin: EdgeInsets.zero,
            color: scheme.surfaceContainerLowest,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: scheme.primary, width: 2),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: scheme.primaryContainer,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          l10n.mainContact,
                          style: theme.textTheme.labelMedium,
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        tooltip: l10n.editMainContact,
                        icon: const Icon(Symbols.edit_rounded),
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const TeamEditScreen(),
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (!hasTeam) ...[
                    Text(l10n.settingsTeamUnset),
                    const SizedBox(height: 8),
                    FilledButton(
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const TeamEditScreen(),
                        ),
                      ),
                      child: Text(l10n.fillMainContact),
                    ),
                  ] else ...[
                    Text(
                      team.name.isEmpty ? l10n.defaultTeam : team.name,
                      style: theme.textTheme.titleLarge,
                    ),
                    if (team.place.isNotEmpty) Text(team.place),
                    const SizedBox(height: 12),
                    if (team.phone.isNotEmpty)
                      CallCard(
                        name: team.alwaysOpen
                            ? l10n.teamPhone
                            : l10n.openingHours,
                        phone: team.phone,
                        detail: team.alwaysOpen
                            ? l10n.openingAlways
                            : l10n.openingHoursRange(
                                hhmm(team.opens),
                                hhmm(team.closes),
                              ),
                      ),
                    if (afterHoursOf(team).isNotEmpty) ...[
                      const SizedBox(height: 8),
                      CallCard(
                        name: l10n.afterHours,
                        phone: afterHoursOf(team),
                        detail: l10n.afterHoursDetail,
                        primary: false,
                      ),
                    ],
                    if (team.email.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: OutlinedButton.icon(
                          key: const Key('teamSendEmail'),
                          icon: const Icon(Symbols.mail_rounded),
                          label: Text(team.email),
                          onPressed: () => sendEmail(context, team.email),
                        ),
                      ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (contacts.isNotEmpty)
            Text(l10n.otherContacts, style: theme.textTheme.titleMedium),
          for (final c in contacts)
            Card(
              margin: const EdgeInsets.only(top: 8),
              color: scheme.surfaceContainerHigh,
              child: ListTile(
                key: ValueKey('contact${c.id}'),
                title: Text(
                  c.name,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  [
                    roleLabel(l10n, c.role) +
                        (c.usual ? ' · ${l10n.usualPharmacy}' : ''),
                    [c.phone, c.email].where((s) => s.isNotEmpty).join(' · '),
                  ].join('\n'),
                ),
                isThreeLine: true,
                trailing: c.phone.isEmpty && c.email.isEmpty
                    ? const Icon(Symbols.chevron_right_rounded)
                    : Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (c.email.isNotEmpty)
                            IconButton(
                              tooltip: l10n.sendEmail,
                              icon: const Icon(Symbols.mail_rounded),
                              onPressed: () => sendEmail(context, c.email),
                            ),
                          if (c.phone.isNotEmpty)
                            IconButton.filledTonal(
                              tooltip: l10n.call,
                              icon: const Icon(Symbols.call_rounded),
                              onPressed: () => callNumber(context, c.phone),
                            ),
                        ],
                      ),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => ContactEditScreen(contact: c),
                  ),
                ),
              ),
            ),
          if (moduleOn(ref, AppModule.appointments))
            Card(
              margin: const EdgeInsets.only(top: 16),
              color: scheme.surfaceContainerHigh,
              child: ListTile(
                key: const Key('carePlaces'),
                leading: const Icon(Symbols.location_on_rounded),
                title: Text(
                  l10n.carePlaces,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(l10n.carePlacesDetail),
                trailing: const Icon(Symbols.chevron_right_rounded),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const CarePlacesScreen(),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Optional e-mail, with the reason under it when it is not one.
class EmailField extends StatelessWidget {
  const EmailField({
    super.key,
    required this.controller,
    required this.label,
    required this.onChanged,
    this.border,
  });
  final TextEditingController controller;
  final String label;
  final VoidCallback onChanged;
  final InputBorder? border;

  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    keyboardType: TextInputType.emailAddress,
    autocorrect: false,
    onChanged: (_) => onChanged(),
    decoration: InputDecoration(
      suffixIcon: ClearButton(controller: controller, onCleared: onChanged),
      labelText: label,
      border: border,
      errorText: validEmail(controller.text)
          ? null
          : AppLocalizations.of(context).emailInvalid,
      errorMaxLines: 3,
    ),
  );
}

/// Main contact: name, place, opening-hours number and HNO number.
class TeamEditScreen extends ConsumerStatefulWidget {
  const TeamEditScreen({super.key});

  @override
  ConsumerState<TeamEditScreen> createState() => _TeamEditScreenState();
}

class _TeamEditScreenState extends ConsumerState<TeamEditScreen> {
  late final Team? _team = ref.read(teamProvider).value;
  late final _name = TextEditingController(text: _team?.name);
  late final _place = TextEditingController(text: _team?.place);
  late final _phone = TextEditingController(text: _team?.phone);
  late final _night = TextEditingController(text: _team?.afterHoursPhone);
  late final _email = TextEditingController(text: _team?.email);
  late int _opens = _team?.opens ?? defaultOpens;
  late int _closes = _team?.closes ?? defaultCloses;
  late bool _alwaysOpen = _team?.alwaysOpen ?? false;

  @override
  void dispose() {
    for (final c in [_name, _place, _phone, _night, _email]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    await ref
        .read(databaseProvider)
        .setTeam(
          name: _name.text,
          phone: _phone.text,
          place: _place.text,
          afterHoursPhone: _night.text,
          email: _email.text,
          opens: _opens,
          closes: _closes,
          alwaysOpen: _alwaysOpen,
        );
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _pick(bool opens) async {
    final current = opens ? _opens : _closes;
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: current ~/ 60, minute: current % 60),
    );
    if (t == null) return;
    setState(() {
      if (opens) {
        _opens = t.hour * 60 + t.minute;
      } else {
        _closes = t.hour * 60 + t.minute;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: ScreenTitle(l10n.mainContact)),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: FilledButton(
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
            ),
            onPressed: validEmail(_email.text) ? _save : null,
            child: Text(l10n.save),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _name,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              suffixIcon: ClearButton(controller: _name),
              labelText: l10n.teamName,
              hintText: l10n.teamNameHint,
            ),
          ),
          TextField(
            controller: _place,
            textCapitalization: TextCapitalization.sentences,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              suffixIcon: ClearButton(controller: _place),
              labelText: l10n.teamPlace,
              hintText: l10n.teamPlaceHint,
            ),
          ),
          PlaceChips(
            selected: _place.text,
            onPick: (name) => setState(() => _place.text = name),
          ),
          const SizedBox(height: 16),
          Text(
            _alwaysOpen ? l10n.teamPhone : l10n.openingHours,
            style: theme.textTheme.titleMedium,
          ),
          PickContactButton(
            onPicked: (name, phone) => setState(() {
              if (_name.text.trim().isEmpty) _name.text = name;
              if (phone.isNotEmpty) _phone.text = phone;
            }),
          ),
          TextField(
            controller: _phone,
            keyboardType: TextInputType.phone,
            decoration: InputDecoration(
              suffixIcon: ClearButton(controller: _phone),
              labelText: l10n.teamPhone,
            ),
          ),
          SwitchListTile(
            key: const Key('teamAlwaysOpen'),
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.teamAlwaysOpen),
            value: _alwaysOpen,
            onChanged: (v) => setState(() => _alwaysOpen = v),
          ),
          if (!_alwaysOpen) ...[
            Row(
              children: [
                Expanded(child: Text(l10n.openingDays)),
                TextButton(
                  onPressed: () => _pick(true),
                  child: Text(hhmm(_opens)),
                ),
                const Text('–'),
                TextButton(
                  onPressed: () => _pick(false),
                  child: Text(hhmm(_closes)),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(l10n.afterHours, style: theme.textTheme.titleMedium),
            TextField(
              key: const Key('afterHoursPhone'),
              controller: _night,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                suffixIcon: ClearButton(controller: _night),
                labelText: l10n.teamPhone,
                helperText: l10n.afterHoursDetail,
              ),
            ),
          ],
          const SizedBox(height: 16),
          EmailField(
            key: const Key('teamEmail'),
            controller: _email,
            label: l10n.contactEmail,
            onChanged: () => setState(() {}),
          ),
        ],
      ),
    );
  }
}

/// « Nouveau contact »: role chips, name, phone, note.
class ContactEditScreen extends ConsumerStatefulWidget {
  const ContactEditScreen({super.key, this.contact, this.role});
  final Contact? contact;

  /// Role of a new contact (the onboarding opens a pharmacy).
  final ContactRole? role;

  @override
  ConsumerState<ContactEditScreen> createState() => _ContactEditScreenState();
}

class _ContactEditScreenState extends ConsumerState<ContactEditScreen> {
  late ContactRole _role =
      widget.contact?.role ?? widget.role ?? ContactRole.nephrologist;
  late bool _usual =
      widget.contact?.usual ?? widget.role == ContactRole.pharmacy;
  late final _name = TextEditingController(text: widget.contact?.name);
  late final _phone = TextEditingController(text: widget.contact?.phone);
  late final _note = TextEditingController(text: widget.contact?.note);
  late final _email = TextEditingController(text: widget.contact?.email);

  @override
  void dispose() {
    for (final c in [_name, _phone, _note, _email]) {
      c.dispose();
    }
    super.dispose();
  }

  bool get _valid => _name.text.trim().isNotEmpty && validEmail(_email.text);

  Future<void> _save() async {
    await ref
        .read(databaseProvider)
        .saveContact(
          Contact(
            id: widget.contact?.id ?? DateTime.now().microsecondsSinceEpoch,
            role: _role,
            name: _name.text.trim(),
            phone: _phone.text.trim(),
            note: _note.text.trim(),
            email: _email.text.trim(),
            usual: _role == ContactRole.pharmacy && _usual,
          ),
        );
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    await ref.read(databaseProvider).deleteContact(widget.contact!.id);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: ScreenTitle(
          widget.contact == null ? l10n.addContact : l10n.editContact,
        ),
        actions: [
          if (widget.contact != null)
            IconButton(
              tooltip: l10n.delete,
              icon: const Icon(Symbols.delete_rounded),
              onPressed: _delete,
            ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: FilledButton(
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
            ),
            onPressed: _valid ? _save : null,
            child: Text(l10n.save),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(l10n.whoIsIt, style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final r in ContactRole.values)
                ChoiceChip(
                  label: Text(roleLabel(l10n, r)),
                  selected: _role == r,
                  onSelected: (_) => setState(() => _role = r),
                ),
            ],
          ),
          if (_role == ContactRole.pharmacy)
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.usualPharmacy),
              subtitle: Text(l10n.usualPharmacyDetail),
              value: _usual,
              onChanged: (v) => setState(() => _usual = v),
            ),
          const SizedBox(height: 8),
          PickContactButton(
            onPicked: (name, phone) => setState(() {
              if (name.isNotEmpty) _name.text = name;
              if (phone.isNotEmpty) _phone.text = phone;
            }),
          ),
          TextField(
            key: const Key('contactName'),
            controller: _name,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(
              suffixIcon: ClearButton(
                controller: _name,
                onCleared: () => setState(() {}),
              ),
              labelText: l10n.contactName,
            ),
            onChanged: (_) => setState(() {}),
          ),
          TextField(
            key: const Key('contactPhone'),
            controller: _phone,
            keyboardType: TextInputType.phone,
            decoration: InputDecoration(
              suffixIcon: ClearButton(controller: _phone),
              labelText: l10n.teamPhone,
            ),
          ),
          EmailField(
            key: const Key('contactEmail'),
            controller: _email,
            label: l10n.contactEmail,
            onChanged: () => setState(() {}),
          ),
          TextField(
            controller: _note,
            maxLines: 2,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              suffixIcon: ClearButton(controller: _note),
              labelText: l10n.noteOptional,
            ),
          ),
        ],
      ),
    );
  }
}
