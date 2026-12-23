import '../data/database.dart';
import 'day.dart';

/// Kind of appointment; details go in the title or the notes.
enum AppointmentKind { followUp, bloodTest, exam }

/// Reminder offsets before an appointment, in minutes: 7 days, 24 h, 1 h.
const defaultReminderOffsets = [7 * 24 * 60, 24 * 60, 60];

/// Appointment notification ids live above intake ids (intakeId * 1000 + …).
const appointmentIdBase = 1000000000;
const maxRemindersPerAppointment = 10;

int appointmentReminderId(int appointmentId, int index) =>
    appointmentIdBase + appointmentId * maxRemindersPerAppointment + index;

List<int> parseOffsets(String text) => [
  for (final p in text.split(','))
    if (int.tryParse(p.trim()) case final v? when v > 0) v,
]..sort((a, b) => b.compareTo(a));

String encodeOffsets(List<int> offsets) =>
    (offsets.toSet().toList()..sort((a, b) => b.compareTo(a))).join(',');

typedef AppointmentReminder = ({
  int id,
  DateTime fireAt,
  Appointment appointment,

  /// Later appointments of the same day at the same place: listed in the
  /// first one's reminders, which they don't get themselves.
  List<Appointment> following,

  /// Monthly reminder of a blood test without results.
  bool results,
});

/// Months during which a blood test without results is recalled.
const resultsReminderMonths = 6;
const _resultsReminderHour = 10;

String _place(Appointment a) => a.place?.trim().toLowerCase() ?? '';

bool _sameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

/// Appointments at the same place on the same day as [a] and after it, when
/// [a] is the first of them; null when [a] follows another one.
List<Appointment>? chainFrom(Appointment a, List<Appointment> all) {
  if (_place(a).isEmpty) return const [];
  final same = [
    for (final o in all)
      if (o.id != a.id && _place(o) == _place(a) && _sameDay(o.at, a.at)) o,
  ];
  bool before(Appointment o) =>
      o.at.isBefore(a.at) || (o.at == a.at && o.id < a.id);
  if (same.any(before)) return null;
  return same..sort((x, y) => x.at.compareTo(y.at));
}

/// Future reminders of every appointment, at most [maxRemindersPerAppointment]
/// each: a chain of the same day and place gets one series; a past blood test
/// without results is recalled each month.
List<AppointmentReminder> planAppointmentReminders(
  List<Appointment> appointments,
  DateTime now,
) {
  final plan = <AppointmentReminder>[];
  for (final a in appointments) {
    final following = chainFrom(a, appointments);
    if (following != null) {
      // The chain is recalled by the reminders of all its appointments.
      final offsets = parseOffsets(
        [a, ...following].map((o) => o.reminders).join(','),
      ).toSet().toList()..sort((x, y) => y.compareTo(x));
      for (final (i, minutes)
          in offsets.take(maxRemindersPerAppointment - 1).indexed) {
        final fireAt = a.at.subtract(Duration(minutes: minutes));
        if (fireAt.isAfter(now)) {
          plan.add((
            id: appointmentReminderId(a.id, i),
            fireAt: fireAt,
            appointment: a,
            following: following,
            results: false,
          ));
        }
      }
    }
    if (a.kind == AppointmentKind.bloodTest && !a.resultsHandled) {
      for (var n = 1; n <= resultsReminderMonths; n++) {
        final d = addMonths(a.at, n);
        final fireAt = DateTime(d.year, d.month, d.day, _resultsReminderHour);
        if (fireAt.isAfter(now)) {
          plan.add((
            id: appointmentReminderId(a.id, maxRemindersPerAppointment - 1),
            fireAt: fireAt,
            appointment: a,
            following: const [],
            results: true,
          ));
          break;
        }
      }
    }
  }
  return plan;
}

/// Blood tests of a previous day whose results are not entered yet (not on
/// the day itself, D3).
List<Appointment> resultsPending(
  List<Appointment> appointments,
  DateTime now,
) => [
  for (final a in appointments)
    if (a.kind == AppointmentKind.bloodTest &&
        !a.resultsHandled &&
        a.at.isBefore(DateTime(now.year, now.month, now.day)))
      a,
]..sort((a, b) => a.at.compareTo(b.at));

List<Appointment> upcoming(List<Appointment> appointments, DateTime now) => [
  for (final a in appointments)
    if (a.at.isAfter(now)) a,
]..sort((a, b) => a.at.compareTo(b.at));

List<Appointment> onDay(List<Appointment> appointments, DateTime day) => [
  for (final a in appointments)
    if (a.at.year == day.year && a.at.month == day.month && a.at.day == day.day)
      a,
]..sort((a, b) => a.at.compareTo(b.at));

/// Blood test to be drawn before the day's treatment (patient's choice).
bool isBeforeIntake(Appointment a) =>
    a.kind == AppointmentKind.bloodTest && a.beforeIntake;

/// Time of the first intake (with drugs) on [day], if any.
DateTime? firstIntakeTime(List<IntakeWithDrugs> intakes, DateTime day) {
  DateTime? first;
  for (final p in intakes) {
    for (final (day: _, at: t) in occurrencesOn(p, day)) {
      if (first == null || t.isBefore(first)) first = t;
    }
  }
  return first;
}

/// First intake of the appointment's day when it comes before the blood test
/// (the schedule doesn't allow drawing blood before the treatment).
IntakeWithDrugs? conflictingIntake(DateTime at, List<IntakeWithDrugs> intakes) {
  final day = DateTime(at.year, at.month, at.day);
  final first = firstIntakeTime(intakes, day);
  if (first == null || !first.isBefore(at)) return null;
  return intakes.firstWhere(
    (p) => occurrencesOn(p, day).any((o) => o.at == first),
  );
}

/// "Before treatment" blood test that concerns the intake at [scheduled]: same
/// day, and [scheduled] is the day's first intake.
Appointment? bloodTestBefore(
  DateTime scheduled,
  List<IntakeWithDrugs> intakes,
  List<Appointment> appointments,
) {
  final day = DateTime(scheduled.year, scheduled.month, scheduled.day);
  if (firstIntakeTime(intakes, day) != scheduled) return null;
  return onDay(appointments, day).where(isBeforeIntake).firstOrNull;
}

/// Same appointment repeated: same kind and same title.
bool sameSeries(Appointment a, Appointment b) =>
    a.kind == b.kind &&
    (a.title?.trim().toLowerCase() ?? '') ==
        (b.title?.trim().toLowerCase() ?? '');

/// Past appointment with nothing planned after it in its series: offers
/// « Planifier le suivant ».
bool needsNext(Appointment a, List<Appointment> all, DateTime now) =>
    !a.at.isAfter(now) &&
    !all.any((o) => o.id != a.id && sameSeries(o, a) && o.at.isAfter(a.at));

/// [date] moved by [months], the day kept within the month (31/01 → 28/02).
DateTime addMonths(DateTime date, int months) {
  final first = DateTime(date.year, date.month + months);
  final last = DateTime(first.year, first.month + 1, 0).day;
  return DateTime(
    first.year,
    first.month,
    date.day > last ? last : date.day,
    date.hour,
    date.minute,
  );
}

/// Proposed date of the appointment after [a], to be checked by the user: the
/// gap since the previous one of the series (in months when it is about whole
/// months), one month otherwise; moved forward until it is in the future.
DateTime suggestNextDate(Appointment a, List<Appointment> all, DateTime now) {
  final previous =
      (all
              .where(
                (o) => o.id != a.id && sameSeries(o, a) && o.at.isBefore(a.at),
              )
              .toList()
            ..sort((x, y) => x.at.compareTo(y.at)))
          .lastOrNull;
  var months = 1;
  int? days;
  if (previous != null) {
    final gap = daysBetween(previous.at, a.at);
    final m = (gap / 30.44).round();
    // Whole weeks up to 8 (« toutes les 4 semaines ») stay in days.
    if (gap % 7 == 0 && gap <= 56) {
      days = gap;
    } else if (m >= 1 && m <= 12 && (gap - m * 30.44).abs() <= 3) {
      months = m;
    } else if (gap >= 7 && gap <= 365) {
      days = gap;
    }
  }
  final d = a.at;
  DateTime nth(int n) => days != null
      ? DateTime(d.year, d.month, d.day + n * days, d.hour, d.minute)
      : addMonths(d, n * months);
  var n = 1;
  while (!nth(n).isAfter(now)) {
    n++;
  }
  return nth(n);
}
