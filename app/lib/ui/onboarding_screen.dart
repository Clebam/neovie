import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import '../data/providers.dart';
import '../domain/parameters.dart';
import '../domain/setup.dart';
import '../l10n/app_localizations.dart';
import '../reminders/providers.dart';
import 'add_drug_sheet.dart';
import 'day/banners.dart' show DrugsWithoutIntakeBanner;
import 'document_review_screen.dart';
import 'drug_entry_screen.dart';
import 'format.dart';
import 'intake_edit_screen.dart';
import 'large_text.dart';
import 'lost_photo.dart';
import 'missed_dose.dart';
import 'prescription_boxes_screen.dart';
import 'presentation_snippets.dart';
import 'progress_line.dart';
import 'setup_steps.dart';
import 'slot_icons.dart';
import 'theme.dart';
import 'treatment_overview.dart';
import 'wordmark.dart';

enum _Page {
  welcome,
  presentation,
  toSetup,
  organ,
  modules,
  times,
  reminders,
  toHandsOn,
  steps,
  tutoPhoto,
  tutoRead,
  tutoCheck,
  tutoBoxes,
  tutoTick,
  firstDrug,
  day,
  contacts,
  done,
}

const _presentationPages = 7;
const _setupPages = [_Page.organ, _Page.modules, _Page.times, _Page.reminders];

/// Points of the hands-on line; the box count (7) and the dose (8) are the
/// drug screens opened from « À vous ».
const _handsOnPoints = 11;
const _handsOnIndex = {
  _Page.steps: 0,
  _Page.tutoPhoto: 1,
  _Page.tutoRead: 2,
  _Page.tutoCheck: 3,
  _Page.tutoBoxes: 4,
  _Page.tutoTick: 5,
  _Page.firstDrug: 6,
  _Page.day: 9,
  _Page.contacts: 10,
};

/// A time of day offered on « Vos horaires »; [id] once it exists.
class _Time {
  _Time(this.label, this.minutes, [this.id]);
  final String label;
  int minutes;
  final int? id;
}

/// First launch: welcome, a
/// presentation, the setup, then hands-on with the first drug and a final
/// screen. Each phase has its progress line, which never goes back. [replay]
/// (« Relancer le premier lancement ») keeps the data: answers are prefilled,
/// existing intakes are reused, permissions already granted are skipped.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key, this.replay = false});
  final bool replay;

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _history = <(_Page, int)>[];
  _Page _page = _Page.welcome;
  int _card = 0;
  Organ? _organ;
  Set<AppModule> _modules = AppModule.values.toSet();
  List<_Time>? _times;
  List<String> _addedDrugs = const [];

  /// Boxes of the drugs a prescription just added: a back press on the day
  /// page reopens them instead of the « À vous » choices.
  List<int> _prescribedDrugIds = const [];

  /// Furthest point reached per line: the line never goes back.
  final _reached = <LinePhase, int>{};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      await _adding(() => askLostPhoto(context, ref), prescription: true);
    });
    final db = ref.read(databaseProvider);
    Future.wait([db.tracking(), db.setup(), db.activeIntakes()]).then((r) {
      if (!mounted) return;
      final tracking = r[0] as Tracking;
      final setup = r[1] as AppSetup;
      final intakes = r[2] as List<IntakeWithDrugs>;
      setState(() {
        if (tracking.organChosen) _organ = tracking.organs.first;
        _modules = setup.modules;
        _times = intakes.isEmpty
            ? null
            : [
                for (final i in intakes)
                  _Time(i.intake.label, i.intake.minutes, i.intake.id),
              ];
      });
    });
  }

  List<_Time> _defaultTimes(AppLocalizations l10n) => [
    _Time(l10n.labelMorning, 8 * 60),
    _Time(l10n.labelNoon, 12 * 60),
    _Time(l10n.labelEvening, 20 * 60),
    _Time(l10n.labelBedtime, 22 * 60),
  ];

  void _go(_Page page, {int card = 0}) => setState(() {
    _history.add((_page, _card));
    _page = page;
    _card = card;
  });

  bool _back() {
    if (_page == _Page.day && _prescribedDrugIds.isNotEmpty) {
      _reviewBoxes();
      return true;
    }
    if (_history.isEmpty) return false;
    final (page, card) = _history.removeLast();
    setState(() {
      _page = page;
      _card = card;
    });
    return true;
  }

  Future<void> _chooseOrgan() async {
    final organ = _organ;
    if (organ != null) {
      final db = ref.read(databaseProvider);
      await db.transaction(() async {
        final first = !(await db.tracking()).organChosen;
        await db.setOrgans({organ});
        if (first) await db.setTrackedKeys(defaultTrackedKeys({organ}));
      });
    }
    if (mounted) _go(_Page.modules);
  }

  Future<void> _saveModules() async {
    await ref.read(databaseProvider).setModules(_modules);
    if (mounted) _go(_Page.times);
  }

  /// Creates the new times and moves the changed ones; never a duplicate.
  bool _saving = false;

  Future<void> _saveTimes() async {
    if (_saving) return;
    _saving = true;
    try {
      await _writeTimes();
    } finally {
      _saving = false;
    }
  }

  Future<void> _writeTimes() async {
    final db = ref.read(databaseProvider);
    final now = ref.read(clockProvider)();
    final times = _times ?? _defaultTimes(AppLocalizations.of(context));
    await db.transaction(() async {
      for (final t in times) {
        if (t.id == null) {
          await db.saveIntake(
            IntakesCompanion.insert(label: t.label, minutes: t.minutes),
            const [],
            now: now,
          );
          continue;
        }
        final p = await db.intake(t.id!);
        if (p == null || p.intake.minutes == t.minutes) continue;
        await db.saveIntake(
          IntakesCompanion(id: Value(t.id!), minutes: Value(t.minutes)),
          [
            for (final l in p.lines)
              (
                drugId: l.drug.id,
                dose: l.line.dose,
                parts: {for (final part in l.parts) part.box.id: part.units},
              ),
          ],
          now: now,
        );
      }
    });
    final intakes = await db.activeIntakes();
    if (!mounted) return;
    setState(
      () => _times = [
        for (final i in intakes)
          _Time(i.intake.label, i.intake.minutes, i.intake.id),
      ],
    );
    final permissions = await ref.read(remindersProvider).permissions();
    if (!mounted) return;
    _go(permissions.complete ? _Page.toHandsOn : _Page.reminders);
  }

  /// One button: notifications, then Android's exact alarms page when needed.
  Future<void> _enableReminders() async {
    final reminders = ref.read(remindersProvider);
    await reminders.requestNotifications();
    if (!(await reminders.permissions()).exactAlarms) {
      await reminders.requestExactAlarms();
    }
    ref.invalidate(permissionsProvider);
    if (mounted) _go(_Page.toHandsOn);
  }

  /// A drug added from « À vous » (box, prescription or by hand), then its
  /// intakes; the day preview follows when something is planned.
  Future<void> _addDrug({bool scan = false, bool prescription = false}) =>
      _adding(prescription: prescription, () async {
        if (prescription) {
          return readDocument(context, DocumentKind.prescription);
        }
        final id = await Navigator.of(context).push<int?>(
          MaterialPageRoute(builder: (_) => DrugEntryScreen(scanFirst: scan)),
        );
        if (id != null && mounted) await askIntakeFor(context, id);
      });

  /// Runs [add], then shows the page of the drugs it added.
  Future<void> _adding(
    Future<void> Function() add, {
    required bool prescription,
  }) async {
    final db = ref.read(databaseProvider);
    final before = {for (final d in await db.select(db.drugs).get()) d.id};
    if (!mounted) return;
    await add();
    final added = [
      for (final d in await db.select(db.drugs).get())
        if (!before.contains(d.id)) d,
    ];
    if (!mounted || added.isEmpty) return;
    setState(() {
      _addedDrugs = [for (final d in added) drugLabel(d)];
      _prescribedDrugIds = prescription
          ? [for (final d in added) d.id]
          : const [];
    });
    _go(_Page.day);
  }

  /// « Vos boîtes » again for the drugs of the prescription just read.
  Future<void> _reviewBoxes() async {
    final ids = _prescribedDrugIds;
    setState(() => _prescribedDrugIds = const []);
    final boxes = await prescribedBoxesOf(ref.read(databaseProvider), ids);
    if (!mounted || boxes.isEmpty) return;
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => PrescriptionBoxesScreen(boxes: boxes, days: null),
      ),
    );
    if (mounted) setState(() => _prescribedDrugIds = ids);
  }

  Future<void> _finish() async {
    final db = ref.read(databaseProvider);
    await db.setOnboardingDone();
    if (mounted) context.go('/day');
  }

  LinePhase? get _phase => switch (_page) {
    _Page.presentation => LinePhase.presentation,
    _ when _setupPages.contains(_page) => LinePhase.setup,
    _ when _handsOnIndex.containsKey(_page) => LinePhase.handsOn,
    _ => null,
  };

  /// Point shown on the line: the current one, or further when already reached.
  int _point(LinePhase phase) {
    final current = switch (phase) {
      LinePhase.presentation => _card,
      LinePhase.setup => _setupPages.indexOf(_page),
      LinePhase.handsOn => _handsOnIndex[_page]!,
    };
    final reached = (_reached[phase] ?? 0) > current
        ? _reached[phase]!
        : current;
    _reached[phase] = reached;
    return reached;
  }

  int _count(LinePhase phase) => switch (phase) {
    LinePhase.presentation => _presentationPages,
    LinePhase.setup => _setupPages.length,
    LinePhase.handsOn => _handsOnPoints,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    void toSetup() => _go(_Page.toSetup);
    void toHandsOn() => _go(_Page.toHandsOn);
    void toDone() => _go(_Page.done);
    final (
      Widget body,
      String? primary,
      VoidCallback? onPrimary,
      String? skip,
      VoidCallback? onSkip,
    ) = switch (_page) {
      _Page.welcome => (
        const _Welcome(),
        l10n.flStart,
        () => _go(_Page.presentation),
        l10n.flSkipPresentation,
        toSetup,
      ),
      _Page.presentation => (
        _PresentationPage(index: _card),
        _card < _presentationPages - 1
            ? l10n.onboardingNext
            : l10n.flSetupNeovie,
        () => _card < _presentationPages - 1
            ? _go(_Page.presentation, card: _card + 1)
            : toSetup(),
        l10n.flSkipPresentation,
        toSetup,
      ),
      _Page.toSetup => (
        _Transition(
          line: const ProgressLine(
            phase: LinePhase.presentation,
            index: _presentationPages - 1,
            count: _presentationPages,
            large: true,
          ),
          title: l10n.flT1Title,
          text: l10n.flT1Text,
        ),
        l10n.flLetsGo,
        () => _go(_Page.organ),
        null,
        null,
      ),
      _Page.organ => (
        OrganChoice(
          organ: _organ,
          onChanged: (o) => setState(() => _organ = o),
        ),
        l10n.entryContinue,
        _organ == null ? null : _chooseOrgan,
        l10n.flSkipSetup,
        toHandsOn,
      ),
      _Page.modules => (
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Title(l10n.modulesTitle, l10n.modulesDetail),
            ModuleSwitches(
              modules: _modules,
              onChanged: (m) => setState(() => _modules = m),
            ),
          ],
        ),
        l10n.entryContinue,
        _saveModules,
        l10n.flSkipSetup,
        toHandsOn,
      ),
      _Page.times => (
        _TimesPage(
          times: _times ?? (_times = _defaultTimes(l10n)),
          onChanged: () => setState(() {}),
        ),
        l10n.entryContinue,
        _saveTimes,
        l10n.flSkipSetup,
        toHandsOn,
      ),
      _Page.reminders => (
        const _RemindersPage(),
        l10n.onboardingEnableReminders,
        _enableReminders,
        l10n.later,
        toHandsOn,
      ),
      _Page.toHandsOn => (
        _Transition(
          line: ProgressLine(
            phase: LinePhase.setup,
            index: _setupPages.length - 1,
            count: _setupPages.length,
            large: true,
          ),
          title: l10n.flT2Title,
          text: l10n.flT2Text,
        ),
        l10n.flLetsGo,
        () => _go(_Page.steps),
        null,
        null,
      ),
      _Page.steps => (
        const _StepsPage(),
        l10n.flShowHow,
        () => _go(_Page.tutoPhoto),
        l10n.flSkipHandsOn,
        toDone,
      ),
      _Page.tutoPhoto => (
        const _TutoPhoto(),
        l10n.onboardingNext,
        () => _go(_Page.tutoRead),
        l10n.flSkipHandsOn,
        toDone,
      ),
      _Page.tutoRead => (
        const _TutoRead(),
        l10n.onboardingNext,
        () => _go(_Page.tutoCheck),
        l10n.flSkipHandsOn,
        toDone,
      ),
      _Page.tutoCheck => (
        const _TutoCheck(),
        l10n.onboardingNext,
        () => _go(_Page.tutoBoxes),
        l10n.flSkipHandsOn,
        toDone,
      ),
      _Page.tutoBoxes => (
        const _TutoBoxes(),
        l10n.onboardingNext,
        () => _go(_Page.tutoTick),
        l10n.flSkipHandsOn,
        toDone,
      ),
      _Page.tutoTick => (
        const _TutoTick(),
        l10n.onboardingNext,
        () => _go(_Page.firstDrug),
        l10n.flSkipHandsOn,
        toDone,
      ),
      _Page.firstDrug => (
        _FirstDrugPage(
          onScan: () => _addDrug(scan: true),
          onPrescription: () => _addDrug(prescription: true),
          onManual: _addDrug,
        ),
        null,
        null,
        l10n.later,
        () => _go(_Page.contacts),
      ),
      _Page.day => (
        _DayPage(added: _addedDrugs, onAddAnother: _addDrug),
        l10n.flTreatmentOk,
        () => _go(_Page.contacts),
        null,
        null,
      ),
      _Page.contacts => (
        const _ContactsPage(),
        l10n.entryContinue,
        // The late-dose delays are the user's choice: validated before going on.
        ref.watch(lateDelaysConfirmedProvider).value == null ? null : toDone,
        l10n.later,
        toDone,
      ),
      _Page.done => (const _Done(), l10n.flLetsGo, _finish, null, null),
    };
    final phase = _phase;
    final transition =
        _page == _Page.toSetup ||
        _page == _Page.toHandsOn ||
        _page == _Page.done;
    return PopScope(
      canPop: _history.isEmpty,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          leading: _history.isEmpty
              ? (widget.replay ? const CloseButton() : null)
              : _page == _Page.done
              ? null
              : BackButton(onPressed: _back),
          actions: [
            if (onSkip != null && skip != null)
              TextButton(
                key: const Key('onboardingSkip'),
                onPressed: onSkip,
                child: Text(skip),
              ),
          ],
        ),
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
                  child: transition ? Center(child: body) : body,
                ),
              ),
              if (primary != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
                  child: FilledButton(
                    key: const Key('onboardingNext'),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(56),
                    ),
                    onPressed: onPrimary,
                    child: Text(primary),
                  ),
                ),
              if (phase != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: ProgressLine(
                    phase: phase,
                    index: _point(phase),
                    count: _count(phase),
                    label: l10n.onboardingProgress(
                      _point(phase) + 1,
                      _count(phase),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Welcome extends StatelessWidget {
  const _Welcome();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Column(
      children: [
        const SizedBox(height: 48),
        const Wordmark(height: 72),
        const SizedBox(height: 40),
        Text(
          l10n.onboardingWelcomeText,
          style: text.bodyLarge,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 32),
        Text(
          l10n.medicalDisclaimer,
          style: text.bodySmall,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

/// Picture, title and short lines of a presentation or tutorial page.
class _Intro extends StatelessWidget {
  const _Intro({required this.image, required this.title, required this.text});
  final Widget image;
  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 24),
        Center(child: image),
        const SizedBox(height: 24),
        Semantics(
          header: true,
          child: Text(
            title,
            style: theme.textTheme.headlineSmall,
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: 16),
        for (final line in text.split('\n'))
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(
              line,
              style: theme.textTheme.bodyLarge,
              textAlign: TextAlign.center,
            ),
          ),
      ],
    );
  }
}

class _Icons extends StatelessWidget {
  const _Icons(this.icons);
  final List<IconData> icons;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (final i in icons)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Icon(
            i,
            size: 72,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
    ],
  );
}

class _PresentationPage extends StatelessWidget {
  const _PresentationPage({required this.index});
  final int index;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (title, text) = switch (index) {
      0 => (l10n.flP1Title, l10n.flP1Text),
      1 => (l10n.flP2Title, l10n.flP2Text),
      2 => (l10n.flP3Title, l10n.flP3Text),
      3 => (l10n.flP4Title, l10n.flP4Text),
      4 => (l10n.flP5Title, l10n.flP5Text),
      5 => (l10n.flP6Title, l10n.flP6Text),
      _ => (l10n.flP7Title, l10n.flP7Text),
    };
    final Widget image = index == 0
        ? const ProgressLineMark()
        : PresentationSnippet(index);
    return _Intro(image: image, title: title, text: text);
  }
}

class _Transition extends StatelessWidget {
  const _Transition({
    required this.line,
    required this.title,
    required this.text,
  });
  final Widget line;
  final String title;
  final String text;

  @override
  Widget build(BuildContext context) => _Intro(
    image: SizedBox(width: 320, child: line),
    title: title,
    text: text,
  );
}

class _Title extends StatelessWidget {
  const _Title(this.title, [this.subtitle]);
  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(title, style: text.headlineSmall),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 8),
            Text(subtitle!, style: text.bodyLarge),
          ],
        ],
      ),
    );
  }
}

class _TimesPage extends StatelessWidget {
  const _TimesPage({required this.times, required this.onChanged});
  final List<_Time> times;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    Future<void> pick(_Time? t) async {
      final picked = await showTimePicker(
        context: context,
        initialTime: TimeOfDay(
          hour: (t?.minutes ?? 480) ~/ 60,
          minute: (t?.minutes ?? 480) % 60,
        ),
      );
      if (picked == null) return;
      final minutes = picked.hour * 60 + picked.minute;
      if (t != null) {
        if (times.any((x) => x != t && x.minutes == minutes)) return;
        t.minutes = minutes;
      } else if (!times.any((x) => x.minutes == minutes)) {
        times.add(_Time(momentLabel(l10n, minutes), minutes));
      }
      times.sort((a, b) => a.minutes - b.minutes);
      onChanged();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Title(l10n.flTimesTitle, l10n.flTimesDetail),
        for (final t in times)
          Card(
            key: ValueKey('time-${t.label}'),
            margin: const EdgeInsets.only(bottom: 8),
            color: theme.colorScheme.surfaceContainerHigh,
            child: EndTile(
              leading: Icon(
                slotIcon(t.minutes),
                color: theme.colorScheme.primary,
              ),
              title: Text(t.label),
              end: Text(hhmm(t.minutes), style: theme.textTheme.titleLarge),
              onTap: () => pick(t),
            ),
          ),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            icon: const Icon(Symbols.add_rounded),
            label: Text(l10n.addIntakeTime),
            onPressed: () => pick(null),
          ),
        ),
        Text(l10n.flTimesNote, style: theme.textTheme.bodyMedium),
      ],
    );
  }
}

class _RemindersPage extends StatelessWidget {
  const _RemindersPage();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _Intro(
      image: const _Icons([Symbols.alarm_rounded]),
      title: l10n.onboardingRemindersTitle,
      text: l10n.flRemindersText,
    );
  }
}

/// A numbered way with its icon: « 1. Scanner la boîte ».
class _Way extends StatelessWidget {
  const _Way(this.icon, this.title, this.detail);
  final IconData icon;
  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      color: theme.colorScheme.surfaceContainerHigh,
      child: ListTile(
        minVerticalPadding: 12,
        leading: Icon(icon, color: theme.colorScheme.primary, size: 32),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(detail),
      ),
    );
  }
}

class _StepsPage extends StatelessWidget {
  const _StepsPage();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Title(l10n.flStepsTitle, l10n.flStepsDetail),
        _Way(
          Symbols.document_scanner_rounded,
          l10n.flStep1,
          l10n.flStep1Detail,
        ),
        _Way(Symbols.inventory_2_rounded, l10n.flStep2, l10n.flStep2Detail),
        _Way(Symbols.checklist_rounded, l10n.flStep3, l10n.flStep3Detail),
        const SizedBox(height: 8),
        Text(l10n.flStepsNote, style: Theme.of(context).textTheme.bodyMedium),
      ],
    );
  }
}

/// Title with its icon in front, for the three gesture pages.
class _IconTitle extends StatelessWidget {
  const _IconTitle(this.icon, this.title);
  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Icon(icon, color: theme.colorScheme.primary, size: 32),
          const SizedBox(width: 12),
          Expanded(
            child: Semantics(
              header: true,
              child: Text(title, style: theme.textTheme.headlineSmall),
            ),
          ),
        ],
      ),
    );
  }
}

List<Widget> _lines(BuildContext context, String text) => [
  for (final line in text.split('\n'))
    Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(line, style: Theme.of(context).textTheme.bodyLarge),
    ),
];

/// « Mode découverte »: the tutorial demo in a tinted frame. Its buttons work,
/// and each one says what it does in the app; nothing is saved.
class _Discovery extends StatefulWidget {
  const _Discovery({required this.builder});
  final Widget Function(BuildContext context, ValueChanged<String> explain)
  builder;

  @override
  State<_Discovery> createState() => _DiscoveryState();
}

class _DiscoveryState extends State<_Discovery> {
  String? _message;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      key: const Key('discovery'),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.secondaryContainer.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: scheme.secondaryContainer,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Symbols.school_rounded,
                    size: 20,
                    color: scheme.onSecondaryContainer,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    l10n.discoveryMode,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: scheme.onSecondaryContainer,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(l10n.discoveryNothingSaved, style: theme.textTheme.bodySmall),
          const SizedBox(height: 10),
          widget.builder(context, (m) => setState(() => _message = m)),
          AnimatedSize(
            duration: const Duration(milliseconds: 200),
            child: _message == null
                ? const SizedBox(width: double.infinity)
                : Container(
                    key: const Key('discoveryMessage'),
                    width: double.infinity,
                    margin: const EdgeInsets.only(top: 10),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: scheme.inverseSurface,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Symbols.info_rounded,
                          size: 20,
                          color: scheme.onInverseSurface,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _message!,
                            style: TextStyle(color: scheme.onInverseSurface),
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

/// The made-up prescription of the tutorial.
class _SamplePrescription extends StatelessWidget {
  const _SamplePrescription();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return ExcludeSemantics(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(4),
          boxShadow: const [BoxShadow(blurRadius: 4, color: Colors.black26)],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.flSampleDoctor, style: text.labelLarge),
            const SizedBox(height: 8),
            Text(l10n.flSampleLine1, style: text.bodyMedium),
            Text(l10n.flSampleLine2, style: text.bodyMedium),
            const SizedBox(height: 8),
            Text(l10n.flSampleDuration, style: text.bodySmall),
          ],
        ),
      ),
    );
  }
}

class _TutoPhoto extends StatelessWidget {
  const _TutoPhoto();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _IconTitle(Symbols.document_scanner_rounded, l10n.flPhotoTitle),
        _Discovery(
          builder: (context, explain) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const _SamplePrescription(),
              const SizedBox(height: 12),
              FilledButton.icon(
                key: const Key('tutoTakePhoto'),
                icon: const Icon(Symbols.photo_camera_rounded),
                label: Text(l10n.flPhotoButton),
                onPressed: () => explain(l10n.flPhotoExplain),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        ..._lines(context, l10n.flPhotoText),
      ],
    );
  }
}

class _TutoRead extends StatelessWidget {
  const _TutoRead();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    Icon big(IconData i) => Icon(i, size: 48, color: scheme.primary);
    Icon arrow() =>
        Icon(Symbols.arrow_forward_rounded, color: scheme.onSurfaceVariant);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _IconTitle(Symbols.document_search_rounded, l10n.flReadTitle),
        ExcludeSemantics(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                big(Symbols.description_rounded),
                arrow(),
                big(Symbols.smartphone_rounded),
                arrow(),
                big(Symbols.pill_rounded),
              ],
            ),
          ),
        ),
        ..._lines(context, l10n.flReadText),
      ],
    );
  }
}

class _TutoCheck extends StatelessWidget {
  const _TutoCheck();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    Widget line(
      String name,
      String dose, {
      String? flag,
      required VoidCallback onValidate,
    }) => Card(
      margin: const EdgeInsets.only(bottom: 8),
      color: scheme.surface,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              name,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(dose),
            if (flag != null)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Row(
                  children: [
                    Icon(Symbols.error_rounded, size: 20, color: scheme.error),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(flag, style: TextStyle(color: scheme.error)),
                    ),
                  ],
                ),
              ),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton.tonal(
                onPressed: onValidate,
                child: Text(l10n.reviewValidate),
              ),
            ),
          ],
        ),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _IconTitle(Symbols.fact_check_rounded, l10n.flCheckTitle),
        _Discovery(
          builder: (context, explain) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              line(
                l10n.flSampleDrug1,
                l10n.flSampleDose1,
                onValidate: () => explain(l10n.flCheckExplain),
              ),
              line(
                l10n.flSampleDrug2,
                l10n.flSampleDose2,
                flag: l10n.flagUnusualDose,
                onValidate: () => explain(l10n.flCheckExplainFlag),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        ..._lines(context, l10n.flCheckText),
      ],
    );
  }
}

class _TutoBoxes extends StatefulWidget {
  const _TutoBoxes();

  @override
  State<_TutoBoxes> createState() => _TutoBoxesState();
}

class _TutoBoxesState extends State<_TutoBoxes> {
  int _boxes = 6;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _IconTitle(Symbols.inventory_2_rounded, l10n.flBoxesTitle),
        _Discovery(
          builder: (context, explain) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                margin: EdgeInsets.zero,
                color: theme.colorScheme.surface,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    children: [
                      Text(
                        l10n.flSampleDrug1,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          IconButton.filledTonal(
                            key: const Key('tutoBoxMinus'),
                            tooltip: l10n.flBoxesLess,
                            onPressed: _boxes == 0
                                ? null
                                : () {
                                    setState(() => _boxes--);
                                    explain(l10n.flBoxesExplainLess);
                                  },
                            icon: const Icon(Symbols.remove_rounded),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 24),
                            child: Text(
                              '$_boxes',
                              key: const Key('tutoBoxCount'),
                              style: theme.textTheme.headlineMedium,
                            ),
                          ),
                          IconButton.filledTonal(
                            key: const Key('tutoBoxPlus'),
                            tooltip: l10n.flBoxesMore,
                            onPressed: () {
                              setState(() => _boxes++);
                              explain(l10n.flBoxesExplainMore);
                            },
                            icon: const Icon(Symbols.add_rounded),
                          ),
                        ],
                      ),
                      Text(
                        l10n.flBoxesProposed,
                        style: theme.textTheme.bodySmall,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () => explain(l10n.flBoxesExplainScan),
                icon: const Icon(Symbols.qr_code_scanner_rounded),
                label: Text(l10n.flWayScan),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        ..._lines(context, l10n.flBoxesText),
      ],
    );
  }
}

class _TutoTick extends StatefulWidget {
  const _TutoTick();

  @override
  State<_TutoTick> createState() => _TutoTickState();
}

class _TutoTickState extends State<_TutoTick> {
  bool _taken = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final status = StatusColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _IconTitle(Symbols.checklist_rounded, l10n.flTickTitle),
        _Discovery(
          builder: (context, explain) => Card(
            margin: EdgeInsets.zero,
            color: theme.colorScheme.surface,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Icon(
                        Symbols.wb_twilight_rounded,
                        color: theme.colorScheme.primary,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${l10n.labelMorning} · 08:00',
                        style: theme.textTheme.titleMedium,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text('${l10n.flSampleDrug1} · ${l10n.flSampleDrug2}'),
                  const SizedBox(height: 10),
                  if (_taken)
                    Row(
                      key: const Key('tutoTaken'),
                      children: [
                        Icon(
                          Symbols.check_circle_rounded,
                          color: status.taken,
                          fill: 1,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          l10n.flTickTaken,
                          style: TextStyle(
                            color: status.taken,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    )
                  else
                    FilledButton.icon(
                      key: const Key('tutoTake'),
                      icon: const Icon(Symbols.touch_app_rounded),
                      label: Text(l10n.validateIntake),
                      onPressed: () {
                        setState(() => _taken = true);
                        explain(l10n.flTickExplain);
                      },
                    ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        ..._lines(context, l10n.flTickText),
      ],
    );
  }
}

class _FirstDrugPage extends StatelessWidget {
  const _FirstDrugPage({
    required this.onScan,
    required this.onPrescription,
    required this.onManual,
  });
  final VoidCallback onScan;
  final VoidCallback onPrescription;
  final VoidCallback onManual;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Title(l10n.flFirstTitle, l10n.flFirstDetail),
        AddDrugWays(
          onPick: (way) => switch (way) {
            AddDrugWay.prescription => onPrescription(),
            AddDrugWay.scan => onScan(),
            AddDrugWay.manual => onManual(),
          },
        ),
      ],
    );
  }
}

/// « Voici votre journée type »: the intakes with a drug, as on « Aujourd'hui ».
class _DayPage extends ConsumerWidget {
  const _DayPage({required this.added, required this.onAddAnother});
  final List<String> added;
  final VoidCallback onAddAnother;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final intakes = ref.watch(intakesProvider).value ?? const [];
    final hidden = [
      for (final i in intakes)
        if (i.lines.isEmpty) i.intake.label,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (added.isNotEmpty)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(
              Symbols.check_circle_rounded,
              color: theme.colorScheme.primary,
            ),
            title: Text(l10n.flDayAdded(added.length, joinAnd(l10n, added))),
          ),
        _Title(l10n.flDayTitle, l10n.flDayDetail),
        const DrugsWithoutIntakeBanner(oneByOne: true),
        TreatmentOverview(
          onEdit: (id) => Navigator.of(context).push<void>(
            MaterialPageRoute(builder: (_) => IntakeEditScreen(intakeId: id)),
          ),
        ),
        if (hidden.length == 1)
          Text(l10n.flDayHiddenOne(hidden.single))
        else if (hidden.length > 1)
          Text(l10n.flDayHidden(joinAnd(l10n, hidden))),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            key: const Key('addAnotherDrug'),
            icon: const Icon(Symbols.add_rounded),
            label: Text(l10n.flAddAnother),
            onPressed: onAddAnother,
          ),
        ),
      ],
    );
  }
}

class _ContactsPage extends ConsumerWidget {
  const _ContactsPage();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final facts = watchSetupFacts(ref);
    Widget tile(SetupStep step, String detail) {
      final done = stepDone(step, facts);
      return Card(
        key: ValueKey('contact-${step.name}'),
        margin: const EdgeInsets.only(bottom: 8),
        color: theme.colorScheme.surfaceContainerHigh,
        child: EndTile(
          minVerticalPadding: 12,
          leading: Icon(
            done ? Symbols.check_circle_rounded : setupStepIcon(step),
            color: theme.colorScheme.primary,
          ),
          title: Text(
            setupStepTitle(l10n, step),
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          subtitle: Text(done ? l10n.stepDone : detail),
          end: done ? null : Text(l10n.flAdd),
          onTap: () => openSetupStep(context, step),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Title(l10n.flContactsTitle, l10n.flContactsDetail),
        tile(SetupStep.team, l10n.flContactTeamDetail),
        tile(SetupStep.pharmacy, l10n.flContactPharmacyDetail),
        const SizedBox(height: 8),
        const TeamInstructionsCard(),
        const SizedBox(height: 12),
        const LateDelaysCard(),
        const SizedBox(height: 12),
        Text(l10n.flContactsNote, style: theme.textTheme.bodyMedium),
      ],
    );
  }
}

/// Logo, the sprout alone, the slogan, the small flower.
class _Done extends StatelessWidget {
  const _Done();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Column(
      children: [
        const SizedBox(height: 32),
        const Wordmark(height: 64),
        const SizedBox(height: 32),
        const ExcludeSemantics(child: Sprout(size: 72)),
        const SizedBox(height: 24),
        Text(
          l10n.slogan,
          style: theme.textTheme.headlineMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),
        const ExcludeSemantics(child: SmallFlower(size: 32)),
      ],
    );
  }
}

/// One answer of a single-choice question: a card with a radio icon.
class ChoiceCard extends StatelessWidget {
  const ChoiceCard({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: selected ? scheme.primaryContainer : scheme.surfaceContainerHigh,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: selected ? scheme.primary : scheme.outlineVariant,
          width: selected ? 2 : 1,
        ),
      ),
      child: Semantics(
        inMutuallyExclusiveGroup: true,
        checked: selected,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(
                  selected
                      ? Symbols.radio_button_checked_rounded
                      : Symbols.radio_button_unchecked_rounded,
                  color: scheme.primary,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    label,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// « Quel organe vous a été greffé ? »
class OrganChoice extends StatelessWidget {
  const OrganChoice({super.key, required this.organ, required this.onChanged});
  final Organ? organ;
  final ValueChanged<Organ> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Title(l10n.organQuestion, l10n.organQuestionDetail),
        for (final o in Organ.values)
          ChoiceCard(
            key: ValueKey('organ-${o.name}'),
            label: organLabel(l10n, o),
            selected: organ == o,
            onTap: () => onChanged(o),
          ),
        if (organ == Organ.other)
          Text(
            l10n.organOtherHint,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
      ],
    );
  }
}

/// Asks the organ in a dialog (profiles that never answered); saved on « Valider ».
Future<void> askOrgan(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context);
  Organ? organ;
  final chosen = await showDialog<Organ>(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) => AlertDialog(
        content: SingleChildScrollView(
          child: OrganChoice(
            organ: organ,
            onChanged: (o) => setState(() => organ = o),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            key: const Key('organSave'),
            onPressed: organ == null
                ? null
                : () => Navigator.pop(context, organ),
            child: Text(l10n.confirm),
          ),
        ],
      ),
    ),
  );
  if (chosen != null) await ref.read(databaseProvider).setOrgans({chosen});
}
