import 'package:drift/drift.dart';

import '../domain/appointments.dart';
import '../domain/parameters.dart';

/// Reminder intensity, from the most discreet to the most insistent.
enum ReminderLevel { simple, repeat, alarm }

const defaultReminderLevel = ReminderLevel.repeat;

enum IntakeStatus { taken, notTaken, postponed }

/// A day without a time, stored as midnight UTC: the same day in every time zone.
class CalendarDay extends TypeConverter<DateTime, DateTime> {
  const CalendarDay();

  @override
  DateTime fromSql(DateTime fromDb) {
    final d = fromDb.toUtc();
    return DateTime(d.year, d.month, d.day);
  }

  @override
  DateTime toSql(DateTime value) =>
      DateTime.utc(value.year, value.month, value.day);
}

/// A drug as the prescription names it ("Prograf"); its strengths are its [DrugBoxes].
class Drugs extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 100)();
  TextColumn get form => text().withLength(max: 50).nullable()();
  TextColumn get notes => text().nullable()();

  /// Soft delete: history keeps pointing to archived drugs.
  BoolColumn get active => boolean().withDefault(const Constant(true))();

  /// Archived drug taken out of the « Arrêtés » list (deleted or list cleared).
  BoolColumn get cleared => boolean().withDefault(const Constant(false))();

  /// Taken only when needed (paracetamol…): no schedule, doses logged one by one.
  BoolColumn get asNeeded => boolean().withDefault(const Constant(false))();

  /// Specific instruction typed by the user (« pendant le repas », « 3 par jour au
  /// maximum »), for information only: shown as is, never checked or computed.
  TextColumn get instruction => text().withLength(max: 200).nullable()();
}

/// One strength of a drug and the box in use ("Prograf 5 mg, 50 gélules, opened on…").
@DataClassName('DrugBox')
class DrugBoxes extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get drugId =>
      integer().references(Drugs, #id, onDelete: KeyAction.cascade)();
  TextColumn get strength => text().withLength(max: 50).nullable()();

  /// Units (tablets, capsules…) in a box, for the renewal reminder.
  IntColumn get size => integer().nullable()();

  /// Day the current box was opened.
  DateTimeColumn get openedOn =>
      dateTime().map(const CalendarDay()).nullable()();

  /// Units of each box in reserve, in order ("30,90"); the next one takes over
  /// when the current box ends.
  TextColumn get reserve => text().nullable()();

  /// Tablets can be cut in half: from the drug database when they are not
  /// scored (false), otherwise the user's answer; null = not asked yet.
  BoolColumn get splittable => boolean().nullable()();
}

/// A time of day with a name (« Matin », 08:00); each drug line has its own rhythm.
class Intakes extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get label => text().withLength(min: 1, max: 50)();

  /// Minutes since midnight, local time.
  // ignore: recursive_getters
  IntColumn get minutes => integer().check(minutes.isBetweenValues(0, 1439))();

  /// Times before the changes of [minutes], see `minutesOn`; null = none.
  TextColumn get formerTimes => text().nullable()();

  /// Occurrences before this are ignored; set by `saveIntake`.
  DateTimeColumn get createdAt => dateTime().nullable()();

  /// Null = use the global reminder level.
  TextColumn get reminderLevel => textEnum<ReminderLevel>().nullable()();
  BoolColumn get active => boolean().withDefault(const Constant(true))();
}

@DataClassName('IntakeDrug')
class IntakeDrugs extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get intakeId =>
      integer().references(Intakes, #id, onDelete: KeyAction.cascade)();
  IntColumn get drugId =>
      integer().references(Drugs, #id, onDelete: KeyAction.restrict)();
  TextColumn get dose => text().withLength(min: 1, max: 50)();

  /// Bit (weekday - 1) set when the drug is due that day; 127 = every day.
  IntColumn get weekdays => integer()
      .withDefault(const Constant(127))
      // ignore: recursive_getters
      .check(weekdays.isBetweenValues(1, 127))();

  /// Every N days from [startOn] instead of [weekdays].
  IntColumn get everyDays => integer().nullable()();

  /// Every N months on the day of month of [startOn] instead of [weekdays].
  IntColumn get everyMonths => integer().nullable()();

  /// Odd (1) or even (2) days of the month instead of [weekdays].
  IntColumn get dayParity => integer().nullable()();

  /// First day of the drug in this intake, and anchor of [everyDays] / [everyMonths].
  DateTimeColumn get startOn =>
      dateTime().map(const CalendarDay()).nullable()();

  /// Last day of the drug in this intake (a course), included.
  DateTimeColumn get endOn => dateTime().map(const CalendarDay()).nullable()();

  /// When the line started applying (drug joined or line edited); null = since
  /// the intake's creation. Earlier occurrences use the previous line, if any.
  DateTimeColumn get addedAt => dateTime().nullable()();

  /// When the line stopped applying (edited or removed); null = current.
  /// Occurrences scheduled before it keep this line.
  DateTimeColumn get removedAt => dateTime().nullable()();
}

/// Tapering plan of a drug in an intake: from [startOn], [dose] replaces the
/// prescribed one until the next step; a null [dose] stops the drug.
@DataClassName('DoseStep')
class DoseSteps extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get intakeId =>
      integer().references(Intakes, #id, onDelete: KeyAction.cascade)();
  IntColumn get drugId =>
      integer().references(Drugs, #id, onDelete: KeyAction.cascade)();
  DateTimeColumn get startOn => dateTime().map(const CalendarDay())();
  TextColumn get dose => text().withLength(max: 50).nullable()();

  /// Units per box ("12:1,13:2" = box id:units), suggested when the plan is saved.
  TextColumn get parts => text().nullable()();
}

/// A dose of an as-needed drug, logged when taken.
@DataClassName('AsNeededDose')
class AsNeededDoses extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get drugId =>
      integer().references(Drugs, #id, onDelete: KeyAction.cascade)();

  /// Box the units came from, for the stock; null for a drug without box.
  IntColumn get boxId => integer().nullable().references(
    DrugBoxes,
    #id,
    onDelete: KeyAction.setNull,
  )();
  RealColumn get units => real().nullable()();
  TextColumn get dose => text().withLength(min: 1, max: 50)();
  DateTimeColumn get takenAt => dateTime()();
  TextColumn get note => text().nullable()();
  DateTimeColumn get recordedAt => dateTime()();
}

/// Units taken from each box for an intake line: 8 mg = 1 × 5 mg + 3 × 1 mg.
@DataClassName('IntakeBox')
class IntakeBoxes extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get intakeDrugId =>
      integer().references(IntakeDrugs, #id, onDelete: KeyAction.cascade)();
  IntColumn get boxId =>
      integer().references(DrugBoxes, #id, onDelete: KeyAction.restrict)();
  RealColumn get units => real()();

  @override
  List<Set<Column>> get uniqueKeys => [
    {intakeDrugId, boxId},
  ];
}

/// One row per drug and per scheduled occurrence of an intake.
@TableIndex(name: 'history_scheduled_at', columns: {#scheduledAt})
@DataClassName('HistoryEntry')
class History extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get intakeId =>
      integer().references(Intakes, #id, onDelete: KeyAction.restrict)();
  IntColumn get drugId =>
      integer().references(Drugs, #id, onDelete: KeyAction.restrict)();

  /// Scheduled local date-time of the occurrence.
  DateTimeColumn get scheduledAt => dateTime()();

  /// Dose at the time of the occurrence, kept if the intake changes later.
  TextColumn get dose => text()();

  /// Units per box at that time ("1 × 5 mg + 2 × 1 mg"), null when not detailed.
  TextColumn get detail => text().nullable()();
  TextColumn get status => textEnum<IntakeStatus>()();

  /// Actual intake time when taken (may differ from [scheduledAt]).
  DateTimeColumn get takenAt => dateTime().nullable()();

  /// Optional free text entered when settling a missed intake.
  TextColumn get note => text().nullable()();
  DateTimeColumn get recordedAt => dateTime()();

  @override
  List<Set<Column>> get uniqueKeys => [
    {intakeId, drugId, scheduledAt},
  ];
}

/// Key-value app settings (e.g. global reminder level).
@DataClassName('Setting')
class Settings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

/// One lab result or vital sign; [value] is stored in the parameter's canonical unit.
@DataClassName('Measurement')
class Measurements extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// [Parameter.key]: catalog key or `custom.<id>`.
  TextColumn get parameter => text()();
  RealColumn get value => real()();

  /// Diastolic pressure for blood pressure, null otherwise.
  RealColumn get value2 => real().nullable()();
  DateTimeColumn get measuredAt => dateTime()();
  TextColumn get note => text().nullable()();
  DateTimeColumn get recordedAt => dateTime()();
}

/// Free entry created by the user (name and unit as typed, no conversion).
@DataClassName('CustomParameter')
class CustomParameters extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 60)();
  TextColumn get unit => text().withLength(max: 20)();
  TextColumn get kind => textEnum<ParameterKind>()();
  BoolColumn get twoValues => boolean().withDefault(const Constant(false))();
}

/// Medical appointment; blood tests ask for their results once passed.
@DataClassName('Appointment')
class Appointments extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get kind => textEnum<AppointmentKind>()();
  TextColumn get title => text().withLength(max: 100).nullable()();
  DateTimeColumn get at => dateTime()();
  TextColumn get place => text().withLength(max: 200).nullable()();
  TextColumn get notes => text().nullable()();

  /// Reminder offsets in minutes before [at], comma-separated.
  TextColumn get reminders => text()();

  /// Blood test to be drawn before the day's first intake.
  BoolColumn get beforeIntake => boolean().withDefault(const Constant(false))();

  /// Results entered, or dismissed by the user (blood tests).
  BoolColumn get resultsHandled =>
      boolean().withDefault(const Constant(false))();
}

/// Boxes ordered at the pharmacy (the pharmacist gives a slip, the boxes are
/// picked up a few days later). Not a new visit: the minimum delay keeps running.
@DataClassName('PharmacyOrder')
class PharmacyOrders extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get drugId =>
      integer().references(Drugs, #id, onDelete: KeyAction.cascade)();
  IntColumn get boxId =>
      integer().references(DrugBoxes, #id, onDelete: KeyAction.cascade)();
  IntColumn get count => integer()();

  /// Units per box, null when not known yet.
  IntColumn get size => integer().nullable()();

  /// Day of the visit the order was placed.
  DateTimeColumn get orderedOn => dateTime().map(const CalendarDay())();
}

/// A barcode the user linked to one of their products (food supplement,
/// parapharmacy…): kept on the phone only.
@DataClassName('ScannedCode')
class ScannedCodes extends Table {
  TextColumn get code => text().withLength(min: 1, max: 64)();
  IntColumn get drugId =>
      integer().references(Drugs, #id, onDelete: KeyAction.cascade)();
  IntColumn get boxId => integer().nullable().references(
    DrugBoxes,
    #id,
    onDelete: KeyAction.setNull,
  )();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {code};
}
