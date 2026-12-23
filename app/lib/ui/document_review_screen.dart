import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart' show PlatformException;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart' show ImageSource;
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

import '../data/database.dart';
import '../data/providers.dart';
import '../domain/appointments.dart';
import '../domain/ocr/appointment_reading.dart';
import '../domain/ocr/lab_reading.dart';
import '../domain/ocr/layout.dart';
import '../domain/ocr/prescription_reading.dart';
import '../domain/parameters.dart';
import '../domain/photo_use.dart';
import '../domain/rhythm.dart';
import '../l10n/app_localizations.dart';
import '../ocr/document_reader.dart';
import '../ocr/photo.dart';
import 'appointments_screen.dart' show appointmentIcon;
import 'clear_button.dart';
import 'confirm_discard.dart';
import 'format.dart';
import 'prescription_boxes_screen.dart';
import 'screen_title.dart';
import 'stripe_banner.dart';
import 'taper_screen.dart';
import 'theme.dart';
import 'tracking_screen.dart' show pickDateTime;

enum DocumentKind { prescription, labReport, appointment }

enum _Source { manual, camera, gallery, pdf }

/// Photo, gallery or PDF, then the review screen. Read on the phone only.
Future<void> readDocument(BuildContext context, DocumentKind kind) =>
    oneReadAtATime(() => _readDocument(context, kind));

/// « Nouveau rendez-vous »: « Saisir », or scan a convocation, in one sheet.
Future<void> newAppointment(BuildContext context) => oneReadAtATime(
  () => _readDocument(context, DocumentKind.appointment, manual: true),
);

/// Review screen of [file], over the bottom bar.
Future<void> reviewDocument(
  BuildContext context,
  DocumentKind kind,
  File file, {
  bool pdf = false,
}) => Navigator.of(context, rootNavigator: true).push(
  MaterialPageRoute<void>(
    builder: (_) => DocumentReviewScreen(kind: kind, file: file, pdf: pdf),
  ),
);

Future<void> _readDocument(
  BuildContext context,
  DocumentKind kind, {
  bool manual = false,
}) async {
  final l10n = AppLocalizations.of(context);
  final source = await showModalBottomSheet<_Source>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (sheet) => SafeArea(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (manual) ...[
              ListTile(
                title: Text(
                  l10n.newAppointment,
                  style: Theme.of(sheet).textTheme.titleLarge,
                ),
              ),
              ListTile(
                key: const Key('appointmentManual'),
                leading: const Icon(Symbols.edit_rounded),
                title: Text(l10n.appointmentManual),
                onTap: () => Navigator.pop(sheet, _Source.manual),
              ),
              const Divider(),
            ],
            ListTile(
              title: Text(
                documentTitle(l10n, kind),
                style: Theme.of(sheet).textTheme.titleLarge,
              ),
              subtitle: Text(l10n.readDocumentPrivacy),
            ),
            ListTile(
              leading: const Icon(Symbols.photo_camera_rounded),
              title: Text(l10n.readTakePhoto),
              onTap: () => Navigator.pop(sheet, _Source.camera),
            ),
            ListTile(
              leading: const Icon(Symbols.photo_library_rounded),
              title: Text(l10n.readPickPhoto),
              onTap: () => Navigator.pop(sheet, _Source.gallery),
            ),
            ListTile(
              leading: const Icon(Symbols.picture_as_pdf_rounded),
              title: Text(l10n.readPickPdf),
              onTap: () => Navigator.pop(sheet, _Source.pdf),
            ),
          ],
        ),
      ),
    ),
  );
  if (source == null || !context.mounted) return;
  if (source == _Source.manual) {
    await GoRouter.of(context).push('/tracking/appointments/new');
    return;
  }
  final container = ProviderScope.containerOf(context, listen: false);
  final purge = container.read(documentCachePurgeProvider);
  File? file;
  try {
    switch (source) {
      case _Source.camera || _Source.gallery:
        file = await pickPhoto(
          container.read(photoPickerProvider),
          container.read(databaseProvider),
          switch (kind) {
            DocumentKind.prescription => PhotoUse.prescription,
            DocumentKind.labReport => PhotoUse.labReport,
            DocumentKind.appointment => PhotoUse.appointment,
          },
          source == _Source.camera ? ImageSource.camera : ImageSource.gallery,
        );
      case _Source.manual:
        file = null;
      case _Source.pdf:
        final picked = await FilePicker.pickFiles(
          type: FileType.custom,
          allowedExtensions: const ['pdf'],
        );
        if (picked.isEmpty) {
          file = null;
        } else {
          final copy = File(
            '${(await getTemporaryDirectory()).path}/neovie_document.pdf',
          );
          await copy.writeAsBytes(
            await picked.first.readAsBytes(),
            flush: true,
          );
          file = copy;
        }
    }
    if (file == null || !context.mounted) return;
    await reviewDocument(context, kind, file, pdf: source == _Source.pdf);
  } on PlatformException catch (error) {
    // Camera or file access refused: say so, instead of doing nothing.
    debugPrint('Document import: ${error.code}');
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.documentAccessFailed)));
    }
  } finally {
    await purge();
  }
}

String documentTitle(AppLocalizations l10n, DocumentKind kind) =>
    switch (kind) {
      DocumentKind.prescription => l10n.readPrescription,
      DocumentKind.labReport => l10n.readLabReport,
      DocumentKind.appointment => l10n.readAppointment,
    };

/// One value to check, then validated by the user.
class _Item {
  _Item(this.lab, this.drug, [this.appointment]);
  final _LabDraft? lab;
  final _DrugDraft? drug;
  final _AppointmentDraft? appointment;
  bool validated = false;
}

class _AppointmentDraft {
  _AppointmentDraft(AppointmentReading r)
    : at = r.at,
      kind = r.kind,
      timeSet = !r.flags.contains(AppointmentFlag.timeMissing),
      title = TextEditingController(text: r.title ?? ''),
      place = TextEditingController(text: r.place ?? ''),
      note = TextEditingController(text: r.note ?? ''),
      reading = r;
  DateTime at;
  AppointmentKind kind;

  /// False until the user picks a time when none was printed.
  bool timeSet;
  final TextEditingController title;
  final TextEditingController place;
  final TextEditingController note;
  final AppointmentReading reading;
}

class _LabDraft {
  _LabDraft(LabReading r)
    : parameter = r.parameter,
      value = TextEditingController(text: _number(r.value)),
      unit = r.unit,
      reading = r;
  final Parameter parameter;
  final TextEditingController value;
  MeasureUnit? unit;
  final LabReading reading;

  double? get canonical {
    final v = parseDecimal(value.text);
    return v == null || unit == null ? null : unit!.toCanonical(v);
  }
}

class _DrugDraft {
  _DrugDraft(DrugReading r)
    : name = TextEditingController(
        text: r.choices.isNotEmpty ? '' : r.drug?.label ?? _title(r.name),
      ),
      strength = TextEditingController(
        text: r.choices.isNotEmpty ? '' : r.strength ?? '',
      ),
      moments = [...r.moments],
      reading = r;
  final TextEditingController name;
  final TextEditingController strength;
  final List<IntakeMoment> moments;
  final DrugReading reading;

  /// A proposal picked on a contradictory row (none to pick otherwise).
  DrugChoice? choice;

  bool get needsChoice => reading.choices.isNotEmpty && choice == null;

  /// Times are not reliable enough to plan reminders: the drug only.
  bool get drugOnly =>
      !reading.asNeeded &&
      (moments.isEmpty ||
          reading.flags.contains(DrugFlag.someDaysOnly) ||
          reading.flags.contains(DrugFlag.timesMissing));

  /// One strength per box: « 5 mg + 1 mg ».
  List<String> get strengths => [
    for (final s in strength.text.split(' + '))
      if (s.trim().isNotEmpty) s.trim(),
  ];
}

String _number(double v) =>
    v == v.roundToDouble() ? '${v.round()}' : '$v'.replaceAll('.', ',');

String _title(String s) => s.isEmpty
    ? s
    : s[0].toUpperCase() +
          (s == s.toUpperCase()
              ? s.substring(1).toLowerCase()
              : s.substring(1));

/// Shared review: warning, the document beside the values, each
/// value checked one by one or « Tout valider » after a confirmation. Only the
/// validated values are saved.
class DocumentReviewScreen extends ConsumerStatefulWidget {
  const DocumentReviewScreen({
    super.key,
    required this.kind,
    required this.file,
    required this.pdf,
  });
  final DocumentKind kind;
  final File file;
  final bool pdf;

  @override
  ConsumerState<DocumentReviewScreen> createState() =>
      _DocumentReviewScreenState();
}

class _DocumentReviewScreenState extends ConsumerState<DocumentReviewScreen> {
  ReadDocument? _document;
  Object? _error;
  final _items = <_Item>[];
  List<String> _unread = const [];
  DateTime? _date;
  Set<PrescriptionFlag> _prescriptionFlags = const {};

  /// « QSP 1 mois » for the whole prescription, and the printed drug count.
  int? _days;
  int? _announced;
  int _drugRows = 0;
  bool _showDocument = true;

  /// « Titre / Lieu / Note pour tous » when several appointments are read.
  final _allTitle = TextEditingController();
  final _allPlace = TextEditingController();
  final _allNote = TextEditingController();

  bool get _severalAppointments =>
      widget.kind == DocumentKind.appointment && _items.length > 1;

  @override
  void initState() {
    super.initState();
    _read();
  }

  @override
  void dispose() {
    _allTitle.dispose();
    _allPlace.dispose();
    _allNote.dispose();
    for (final i in _items) {
      i.appointment?.title.dispose();
      i.appointment?.place.dispose();
      i.appointment?.note.dispose();
    }
    super.dispose();
  }

  Future<void> _read() async {
    try {
      final reader = ref.read(documentReaderProvider);
      final document = widget.pdf
          ? await reader.readPdf(widget.file)
          : await reader.readImage(widget.file);
      final rows = rowsOf(document.lines);
      final now = ref.read(clockProvider)();
      if (!mounted) return;
      setState(() {
        _document = document;
        if (widget.kind == DocumentKind.appointment) {
          final sheet = readAppointmentSheet(rows, now: now);
          _unread = sheet.unread;
          _items.addAll([
            for (final a in sheet.appointments)
              _Item(null, null, _AppointmentDraft(a)),
          ]);
        } else if (widget.kind == DocumentKind.labReport) {
          final report = readLabReport(rows, now: now);
          _date = report.sampledAt;
          _unread = report.unread;
          _items.addAll([
            for (final r in report.readings) _Item(_LabDraft(r), null),
          ]);
        } else {
          final report = readPrescription(
            rows,
            ref.read(drugCatalogProvider),
            now: now,
          );
          _date = report.date;
          _prescriptionFlags = report.flags;
          _days = report.days;
          _announced = report.announced;
          _drugRows = report.drugRows;
          _unread = report.unread;
          _items.addAll([
            for (final d in report.drugs) _Item(null, _DrugDraft(d)),
          ]);
        }
      });
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  /// Why [item] cannot be validated yet, null when it can.
  String? _blocker(AppLocalizations l10n, _Item item) {
    if (item.lab case final lab?) {
      if (parseDecimal(lab.value.text) == null) return l10n.reviewNeedValue;
      if (lab.unit == null) return l10n.reviewNeedUnit;
      if (!isPlausible(lab.parameter.key, lab.canonical!)) {
        return l10n.reviewImpossible;
      }
    }
    if (item.drug case final d?) {
      if (d.needsChoice) return l10n.reviewNeedChoice;
      if (d.name.text.trim().isEmpty) return l10n.reviewNeedName;
    }
    if (item.appointment case final a?) {
      if (!a.timeSet) return l10n.reviewNeedTime;
      if (!a.at.isAfter(ref.read(clockProvider)())) return l10n.reviewPastDate;
    }
    return null;
  }

  Future<void> _validateAll() async {
    final l10n = AppLocalizations.of(context);
    final blocked = _items.where((i) => _blocker(l10n, i) != null).length;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.reviewValidateAllTitle),
        content: Text(
          blocked == 0
              ? l10n.reviewValidateAllText
              : '${l10n.reviewValidateAllText}\n\n${l10n.reviewValidateAllBlocked(blocked)}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.reviewValidateAll),
          ),
        ],
      ),
    );
    if (ok != true) return;
    setState(() {
      for (final i in _items) {
        if (_blocker(l10n, i) == null) i.validated = true;
      }
    });
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final db = ref.read(databaseProvider);
    final validated = [
      for (final i in _items)
        if (i.validated) i,
    ];
    if (widget.kind == DocumentKind.appointment) {
      await db.transaction(() async {
        for (final i in validated) {
          final a = i.appointment!;
          String? clean(TextEditingController c) =>
              c.text.trim().isEmpty ? null : c.text.trim();
          String? pick(TextEditingController all, TextEditingController own) =>
              _severalAppointments ? clean(all) ?? clean(own) : clean(own);
          final note = [
            ?pick(_allNote, a.note),
            if (a.reading.fasting) l10n.fastingNote,
          ].join('\n');
          await db.addAppointment(
            AppointmentsCompanion.insert(
              kind: a.kind,
              title: Value(pick(_allTitle, a.title)),
              at: a.at,
              place: Value(pick(_allPlace, a.place)),
              notes: Value(note.isEmpty ? null : note),
              reminders: encodeOffsets(defaultReminderOffsets),
            ),
          );
        }
      });
    } else if (widget.kind == DocumentKind.labReport) {
      var date = _date;
      if (date == null) {
        date = await _pickDate();
        if (date == null) return;
      }
      await db.addLabPanel(date, {
        for (final i in validated) i.lab!.parameter.key: i.lab!.canonical!,
      });
    } else {
      await _saveDrugs(db, l10n, [for (final i in validated) i.drug!]);
    }
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(l10n.reviewSaved(validated.length))));
    Navigator.of(context).pop();
  }

  Future<void> _saveDrugs(
    AppDatabase db,
    AppLocalizations l10n,
    List<_DrugDraft> drugs,
  ) async {
    final catalog = ref.read(drugCatalogProvider);
    final now = ref.read(clockProvider)();
    final existing = await db.select(db.drugs).get();
    // No « QSP » read: the patient says how long it lasts, or counts the boxes.
    final names = {for (final e in existing) e.name.toLowerCase()};
    final needsDays =
        _days == null &&
        drugs.any(
          (d) =>
              d.reading.durationDays == null &&
              !names.contains(d.name.text.trim().toLowerCase()),
        );
    final days = needsDays ? await _askDays() : _days;
    if (!mounted) return;
    final created = <PrescribedBox>[];
    final tapering = <(int, String)>[];
    await db.transaction(() async {
      for (final d in drugs) {
        final name = d.name.text.trim();
        final strengths = d.strengths;
        final known = existing
            .where((e) => e.name.toLowerCase() == name.toLowerCase())
            .firstOrNull;
        final suggestion = catalog.find(name);
        final form = d.reading.form ?? suggestion?.form;
        final int drugId;
        if (known != null) {
          drugId = known.id;
        } else {
          final read = {for (final b in d.reading.boxes) b.strength: b};
          drugId = await db.saveDrug(
            DrugsCompanion.insert(
              name: name,
              form: Value(form),
              asNeeded: Value(d.reading.asNeeded),
              instruction: Value(
                d.reading.asNeeded && d.reading.posology.isNotEmpty
                    ? d.reading.posology
                    : null,
              ),
            ),
            [
              for (final strength in strengths.isEmpty ? [''] : strengths)
                DrugBoxesCompanion.insert(
                  drugId: 0,
                  strength: Value(strength.isEmpty ? null : strength),
                  splittable: Value(
                    suggestion?.variant(strength)?.scored == false
                        ? false
                        : null,
                  ),
                ),
            ],
          );
          final drugDays = d.reading.durationDays ?? days;
          for (final box in await db.boxesOf(drugId)) {
            final strength = box.strength ?? '';
            final variant = suggestion?.variant(strength);
            final readBox = read[strength];
            final size =
                readBox?.size ??
                (variant?.boxSizes.length == 1
                    ? variant!.boxSizes.single
                    : null);
            created.add(
              PrescribedBox(
                boxId: box.id,
                drug: name,
                strength: strength,
                form: form,
                size: size,
                count: drugDays == null
                    ? 0
                    : proposedBoxes(
                        unitsPerDay: readBox?.unitsPerDay,
                        share: d.reading.parity == null ? 1 : 0.5,
                        size: size,
                        days: drugDays,
                      ),
              ),
            );
          }
        }
        if (d.drugOnly || d.reading.asNeeded) continue;
        final rhythm = d.reading.parity == null
            ? Rhythm.daily
            : Rhythm(parity: d.reading.parity);
        // A drug already in Néovie keeps its other intakes.
        final wanted = <int, ({String dose, Rhythm rhythm})>{
          for (final i in await db.activeIntakes())
            for (final l in i.lines)
              if (l.drug.id == drugId)
                i.intake.id: (dose: l.line.dose, rhythm: Rhythm.of(l.line)),
        };
        for (final m in d.moments) {
          final dose = m.doseMg != null
              ? '${_number(m.doseMg!)} mg'
              : m.units != null
              ? '${_number(m.units!)} ${unitsWord(l10n, form, m.units!)}'
              : null;
          if (dose == null) continue;
          final intakes = await db.activeIntakes();
          final same = intakes
              .where((i) => i.intake.minutes == m.minutes)
              .firstOrNull;
          final intakeId =
              same?.intake.id ??
              await db.saveIntake(
                IntakesCompanion.insert(
                  label: momentLabel(l10n, m.minutes),
                  minutes: m.minutes,
                ),
                const [],
                now: now,
              );
          wanted[intakeId] = (dose: dose, rhythm: rhythm);
        }
        if (wanted.isEmpty) continue;
        await db.setDrugIntakes(drugId, wanted, now: now);
        if (d.reading.flags.contains(DrugFlag.tapering)) {
          tapering.add((drugId, name));
        }
      }
    });
    for (final (drugId, name) in tapering) {
      if (!mounted) return;
      await _askSteps(db, drugId, name);
    }
    if (created.isNotEmpty && mounted) {
      await Navigator.of(context).push<void>(
        MaterialPageRoute(
          builder: (_) => PrescriptionBoxesScreen(boxes: created, days: days),
        ),
      );
    }
  }

  /// « La dose de … change dans le temps »: the steps are entered by the user,
  /// never filled from the reading.
  /// Days the prescription covers, asked when no « QSP » was read; null when
  /// the patient does not know (the boxes at hand are counted instead).
  Future<int?> _askDays() async {
    final l10n = AppLocalizations.of(context);
    return showDialog<int>(
      context: context,
      barrierDismissible: false,
      builder: (context) => SimpleDialog(
        key: const Key('daysAsk'),
        title: Text(l10n.daysAskTitle),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
            child: Text(l10n.daysAskText),
          ),
          for (final (key, label, value) in [
            ('days30', l10n.daysAskOneMonth, 30),
            ('days90', l10n.daysAskThreeMonths, 90),
            ('days180', l10n.daysAskSixMonths, 180),
          ])
            SimpleDialogOption(
              key: Key(key),
              onPressed: () => Navigator.pop(context, value),
              child: Text(label),
            ),
          SimpleDialogOption(
            key: const Key('daysUnknown'),
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.daysAskUnknown),
          ),
        ],
      ),
    );
  }

  Future<void> _askSteps(AppDatabase db, int drugId, String name) async {
    final l10n = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        key: const Key('taperAsk'),
        title: Text(l10n.taperAskTitle),
        content: Text(l10n.taperAskText(elision(name), name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.later),
          ),
          FilledButton(
            key: const Key('taperAskEnter'),
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.taperAskEnter),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final drug = (await db.drug(drugId))!;
    final boxes = await db.boxesOf(drugId);
    for (final i in await db.activeIntakes()) {
      final line = i.lines.where((l) => l.drug.id == drugId).firstOrNull;
      if (line == null || !mounted) continue;
      final steps = await Navigator.of(context).push<List<TaperStep>>(
        MaterialPageRoute(
          builder: (_) => TaperScreen(
            drug: drug,
            boxes: boxes,
            prescribedDose: line.line.dose,
            steps: const [],
            today: ref.read(clockProvider)(),
          ),
        ),
      );
      if (steps != null && steps.isNotEmpty) {
        await db.setDoseSteps(i.intake.id, drugId, steps);
      }
    }
  }

  Future<DateTime?> _pickDate() async {
    final now = ref.read(clockProvider)();
    final d = await showDatePicker(
      context: context,
      initialDate: _date ?? now,
      firstDate: DateTime(2000),
      lastDate: now,
    );
    if (d != null) setState(() => _date = d);
    return d;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final document = _document;
    final title = documentTitle(l10n, widget.kind);
    if (_error != null) {
      return Scaffold(
        appBar: AppBar(title: ScreenTitle(title)),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              _error is UnreadablePdf
                  ? l10n.pdfUnreadable
                  : l10n.reviewReadFailed,
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }
    if (document == null) {
      return Scaffold(
        appBar: AppBar(title: ScreenTitle(title)),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 16),
              Text(l10n.reviewReading),
            ],
          ),
        ),
      );
    }
    final validated = _items.where((i) => i.validated).length;
    return PopScope(
      canPop: validated == 0,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final navigator = Navigator.of(context);
        if (await confirmDiscard(context)) navigator.pop();
      },
      child: Scaffold(
        appBar: AppBar(
          title: ScreenTitle(title),
          actions: [
            IconButton(
              tooltip: _showDocument
                  ? l10n.reviewHideDocument
                  : l10n.reviewShowDocument,
              icon: Icon(
                _showDocument
                    ? Symbols.vertical_align_top_rounded
                    : Symbols.description_rounded,
              ),
              onPressed: () => setState(() => _showDocument = !_showDocument),
            ),
          ],
        ),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              key: const Key('reviewWarning'),
              // Charter: a warning is orange, like the late status.
              color: StatusColors.of(context).lateContainer,
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Icon(
                    Symbols.warning_rounded,
                    color: StatusColors.of(context).late,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l10n.reviewWarning,
                      style: TextStyle(color: StatusColors.of(context).late),
                    ),
                  ),
                ],
              ),
            ),
            if (_showDocument && document.pages.isNotEmpty)
              SizedBox(
                height: MediaQuery.sizeOf(context).height * 0.3,
                child: PageView(
                  children: [
                    for (final page in document.pages)
                      InteractiveViewer(
                        maxScale: 6,
                        child: Image.file(page, fit: BoxFit.contain),
                      ),
                  ],
                ),
              ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                children: [
                  if (document.morePages) const MorePagesNotice(),
                  if (widget.kind != DocumentKind.appointment)
                    ListTile(
                      key: const Key('reviewDate'),
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Symbols.event_rounded),
                      title: Text(
                        widget.kind == DocumentKind.labReport
                            ? l10n.reviewSampleDate
                            : l10n.reviewPrescriptionDate,
                      ),
                      subtitle: Text(
                        [
                          _date == null ? l10n.notSet : fullDate(_date!),
                          if (_prescriptionFlags.contains(
                            PrescriptionFlag.futureDate,
                          ))
                            l10n.flagFutureDate,
                          if (_prescriptionFlags.contains(
                            PrescriptionFlag.oldDate,
                          ))
                            l10n.flagOldDate,
                          if (_items.any(
                            (i) =>
                                i.lab?.reading.flags.contains(
                                  LabFlag.futureDate,
                                ) ??
                                false,
                          ))
                            l10n.flagFutureDate,
                        ].join(' · '),
                      ),
                      trailing: widget.kind == DocumentKind.labReport
                          ? const Icon(Symbols.edit_rounded)
                          : null,
                      onTap: widget.kind == DocumentKind.labReport
                          ? _pickDate
                          : null,
                    ),
                  if (_announced case final n? when n != _drugRows)
                    ListTile(
                      key: const Key('reviewAnnounced'),
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(
                        Symbols.error_rounded,
                        color: theme.colorScheme.error,
                      ),
                      title: Text(l10n.reviewAnnounced(n, _drugRows)),
                    ),
                  if (_items.isEmpty)
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        _unread.isEmpty
                            ? l10n.reviewNothingRead
                            : l10n.reviewNothingFound,
                      ),
                    ),
                  if (_severalAppointments) _sharedFields(context),
                  for (final (n, item) in _items.indexed)
                    _ItemCard(
                      key: ValueKey('reviewItem$n'),
                      item: item,
                      blocker: _blocker(l10n, item),
                      onChanged: () => setState(() {}),
                      shared: (
                        title: _filled(_allTitle),
                        place: _filled(_allPlace),
                        note: _filled(_allNote),
                      ),
                    ),
                  if (_unread.isNotEmpty)
                    ExpansionTile(
                      tilePadding: EdgeInsets.zero,
                      title: Text(l10n.reviewUnread(_unread.length)),
                      children: [
                        for (final r in _unread)
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Padding(
                              padding: const EdgeInsets.only(bottom: 4),
                              child: Text(r, style: theme.textTheme.bodySmall),
                            ),
                          ),
                      ],
                    ),
                ],
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        key: const Key('validateAll'),
                        onPressed: _items.every((i) => i.validated)
                            ? null
                            : _validateAll,
                        child: Text(l10n.reviewValidateAll),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: FilledButton(
                        key: const Key('reviewSave'),
                        onPressed: validated == 0 ? null : _save,
                        child: Text(l10n.reviewSave(validated)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// A shared field filled greys out the same field of every appointment.
  bool _filled(TextEditingController all) =>
      _severalAppointments && all.text.trim().isNotEmpty;

  Widget _sharedFields(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    Widget field(Key key, TextEditingController c, String label, int max) =>
        TextField(
          key: key,
          controller: c,
          maxLength: max,
          decoration: InputDecoration(
            labelText: label,
            border: const OutlineInputBorder(),
          ),
          onChanged: (_) => setState(() {}),
        );
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: theme.colorScheme.surfaceContainerHigh,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.forAllHelp, style: theme.textTheme.bodyMedium),
            const SizedBox(height: 12),
            field(const Key('allTitle'), _allTitle, l10n.allTitle, 100),
            field(const Key('allPlace'), _allPlace, l10n.allPlace, 200),
            field(const Key('allNote'), _allNote, l10n.allNote, 500),
          ],
        ),
      ),
    );
  }
}

String momentLabel(AppLocalizations l10n, int minutes) => switch (minutes) {
  480 => l10n.momentMorning,
  720 => l10n.momentNoon,
  1200 => l10n.momentEvening,
  1320 => l10n.momentBedtime,
  _ => hhmm(minutes),
};

String labFlagText(AppLocalizations l10n, LabFlag f) => switch (f) {
  LabFlag.unknownUnit => l10n.flagUnknownUnit,
  LabFlag.impossible => l10n.flagImpossible,
  LabFlag.confusable => l10n.flagConfusable,
  LabFlag.futureDate => l10n.flagFutureDate,
};

String drugFlagText(AppLocalizations l10n, DrugFlag f) => switch (f) {
  DrugFlag.notInDatabase => l10n.flagNotInDatabase,
  DrugFlag.approximateName => l10n.flagApproximateName,
  DrugFlag.unknownStrength => l10n.flagUnknownStrength,
  DrugFlag.formMismatch => l10n.flagFormMismatch,
  DrugFlag.unusualDose => l10n.flagUnusualDose,
  DrugFlag.notWholeUnits => l10n.flagNotWholeUnits,
  DrugFlag.tooManyIntakes => l10n.flagTooManyIntakes,
  DrugFlag.impossibleTime => l10n.flagImpossibleTime,
  DrugFlag.longDuration => l10n.flagLongDuration,
  DrugFlag.confusable => l10n.flagConfusable,
  DrugFlag.timesMissing => l10n.flagTimesMissing,
  DrugFlag.someDaysOnly => l10n.flagSomeDaysOnly,
  DrugFlag.conflict => l10n.flagConflict,
  DrugFlag.tapering => l10n.flagTapering,
};

class _ItemCard extends StatelessWidget {
  const _ItemCard({
    super.key,
    required this.item,
    required this.blocker,
    required this.onChanged,
    this.shared = (title: false, place: false, note: false),
  });
  final _Item item;
  final String? blocker;
  final VoidCallback onChanged;

  /// Fields filled « pour tous »: greyed out here.
  final ({bool title, bool place, bool note}) shared;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final flags = [
      if (item.lab case final lab?)
        for (final f in lab.reading.flags)
          if (f != LabFlag.futureDate) labFlagText(l10n, f),
      if (item.drug case final d?)
        for (final f in d.reading.flags) drugFlagText(l10n, f),
      if (item.appointment case final a?)
        for (final f in a.reading.flags)
          if (f == AppointmentFlag.farFuture)
            l10n.flagFarFuture
          else if (f == AppointmentFlag.relativeDate)
            l10n.flagRelativeDate,
    ];
    final read =
        item.lab?.reading.row ??
        item.drug?.reading.posology ??
        item.appointment!.reading.row;
    final locked = item.validated;
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      color: locked ? scheme.secondaryContainer : scheme.surfaceContainerHigh,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 8, 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (item.lab case final lab?) _labFields(context, lab, locked),
            if (item.drug case final d?) _drugFields(context, d, locked),
            if (item.appointment case final a?)
              _appointmentFields(context, a, locked),
            const SizedBox(height: 4),
            Text(
              l10n.reviewAsRead(read.isEmpty ? '…' : read),
              style: theme.textTheme.bodySmall,
            ),
            for (final f in flags)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Symbols.error_rounded, size: 16, color: scheme.error),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(f, style: TextStyle(color: scheme.error)),
                    ),
                  ],
                ),
              ),
            if (item.lab?.reading.hint case final h? when !locked)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: () {
                    item.lab!.value.text = _number(h);
                    onChanged();
                  },
                  child: Text(l10n.reviewUseHint(_number(h))),
                ),
              ),
            Row(
              children: [
                if (blocker != null && !locked)
                  Expanded(
                    child: Text(blocker!, style: theme.textTheme.bodySmall),
                  )
                else
                  const Spacer(),
                if (locked)
                  TextButton.icon(
                    icon: const Icon(Symbols.check_circle_rounded),
                    label: Text(l10n.reviewValidated),
                    onPressed: () {
                      item.validated = false;
                      onChanged();
                    },
                  )
                else
                  FilledButton.tonal(
                    key: const Key('validateOne'),
                    onPressed: blocker != null
                        ? null
                        : () {
                            item.validated = true;
                            onChanged();
                          },
                    child: Text(l10n.reviewValidate),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _labFields(BuildContext context, _LabDraft lab, bool locked) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          parameterLabel(l10n, lab.parameter),
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: lab.value,
                enabled: !locked,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: l10n.reviewValue,
                  border: const OutlineInputBorder(),
                ),
                onChanged: (_) => onChanged(),
              ),
            ),
            const SizedBox(width: 8),
            DropdownButton<MeasureUnit>(
              value: lab.unit,
              hint: Text(l10n.reviewUnit),
              items: [
                for (final u in lab.parameter.units)
                  DropdownMenuItem(value: u, child: Text(u.symbol)),
              ],
              onChanged: locked
                  ? null
                  : (u) {
                      lab.unit = u;
                      onChanged();
                    },
            ),
          ],
        ),
      ],
    );
  }

  Widget _appointmentFields(
    BuildContext context,
    _AppointmentDraft a,
    bool locked,
  ) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DropdownButton<AppointmentKind>(
          value: a.kind,
          isExpanded: true,
          items: [
            for (final k in AppointmentKind.values)
              DropdownMenuItem(
                value: k,
                child: Row(
                  children: [
                    Icon(appointmentIcon(k)),
                    const SizedBox(width: 8),
                    Text(appointmentKindLabel(l10n, k)),
                  ],
                ),
              ),
          ],
          onChanged: locked
              ? null
              : (k) {
                  if (k != null) a.kind = k;
                  onChanged();
                },
        ),
        ListTile(
          key: const Key('reviewAppointmentAt'),
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Symbols.event_rounded),
          title: Text(
            a.timeSet ? appointmentWhen(a.at) : fullDate(a.at),
            style: Theme.of(context).textTheme.titleMedium,
          ),
          subtitle: a.timeSet ? null : Text(l10n.reviewNeedTime),
          trailing: locked ? null : const Icon(Symbols.edit_rounded),
          onTap: locked
              ? null
              : () async {
                  final d = await pickDateTime(context, a.at, future: true);
                  if (d == null) return;
                  a.at = d;
                  a.timeSet = true;
                  onChanged();
                },
        ),
        TextField(
          controller: a.title,
          enabled: !locked && !shared.title,
          maxLength: 100,
          decoration: InputDecoration(
            suffixIcon: ClearButton(
              controller: a.title,
              onCleared: () => onChanged(),
            ),
            labelText: l10n.appointmentTitle,
            border: const OutlineInputBorder(),
          ),
          onChanged: (_) => onChanged(),
        ),
        TextField(
          controller: a.place,
          enabled: !locked && !shared.place,
          maxLength: 200,
          decoration: InputDecoration(
            suffixIcon: ClearButton(
              controller: a.place,
              onCleared: () => onChanged(),
            ),
            labelText: l10n.appointmentPlace,
            border: const OutlineInputBorder(),
          ),
          onChanged: (_) => onChanged(),
        ),
        TextField(
          controller: a.note,
          enabled: !locked && !shared.note,
          maxLength: 500,
          decoration: InputDecoration(
            suffixIcon: ClearButton(
              controller: a.note,
              onCleared: () => onChanged(),
            ),
            labelText: l10n.appointmentNotes,
            border: const OutlineInputBorder(),
          ),
          onChanged: (_) => onChanged(),
        ),
        if (a.reading.fasting) Text(l10n.fastingNote),
      ],
    );
  }

  Widget _drugFields(BuildContext context, _DrugDraft d, bool locked) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (d.reading.choices.isNotEmpty) ...[
          Text(l10n.reviewChoose),
          Wrap(
            spacing: 8,
            children: [
              for (final (n, c) in d.reading.choices.indexed)
                ChoiceChip(
                  key: ValueKey('reviewChoice$n'),
                  label: Text(
                    [
                      c.name,
                      if (c.strength case final s?) nbspUnits(s),
                    ].join(' '),
                  ),
                  selected: d.choice == c,
                  onSelected: locked
                      ? null
                      : (_) {
                          d.choice = c;
                          d.name.text = c.name;
                          d.strength.text = c.strength ?? '';
                          onChanged();
                        },
                ),
            ],
          ),
          const SizedBox(height: 8),
        ],
        TextField(
          controller: d.name,
          enabled: !locked,
          decoration: InputDecoration(
            suffixIcon: ClearButton(
              controller: d.name,
              onCleared: () => onChanged(),
            ),
            labelText: l10n.reviewDrugName,
            border: const OutlineInputBorder(),
          ),
          onChanged: (_) => onChanged(),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: d.strength,
          enabled: !locked,
          decoration: InputDecoration(
            suffixIcon: ClearButton(
              controller: d.strength,
              onCleared: () => onChanged(),
            ),
            labelText: l10n.reviewStrength,
            border: const OutlineInputBorder(),
          ),
          onChanged: (_) => onChanged(),
        ),
        const SizedBox(height: 8),
        if (d.reading.asNeeded)
          Text(l10n.reviewAsNeeded)
        else if (d.drugOnly)
          Text(l10n.reviewDrugOnly)
        else
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final m in d.moments)
                InputChip(
                  label: Text(
                    '${hhmm(m.minutes)} · ${m.doseMg != null ? '${_number(m.doseMg!)} mg' : ''}'
                    '${m.doseMg != null && m.units != null ? ' = ' : ''}'
                    '${m.units != null ? '${_number(m.units!)} ${unitsWord(l10n, d.reading.form, m.units!)}' : ''}',
                  ),
                  onDeleted: locked
                      ? null
                      : () {
                          d.moments.remove(m);
                          onChanged();
                        },
                ),
            ],
          ),
        if (d.reading.parity case final p? when !d.drugOnly)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              p == DayParity.odd ? l10n.rhythmOddDays : l10n.rhythmEvenDays,
            ),
          ),
        if (d.reading.durationDays case final days?)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(l10n.reviewDuration(days)),
          ),
      ],
    );
  }
}
