import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'service.dart';

/// Overridden in main() with the Android implementation.
final remindersProvider = Provider<Reminders>((ref) => NoopReminders());

final permissionsProvider = FutureProvider<Permissions>(
  (ref) => ref.watch(remindersProvider).permissions(),
);

enum ReminderKind { intakes, appointments, renewals, pillBox, rescue }

/// The kinds of reminders whose last planning failed.
class ReminderFailures extends Notifier<Set<ReminderKind>> {
  @override
  Set<ReminderKind> build() => const {};

  void mark(ReminderKind kind, {required bool failed}) {
    if (state.contains(kind) == failed) return;
    state = failed ? {...state, kind} : state.difference({kind});
  }
}

final reminderFailuresProvider =
    NotifierProvider<ReminderFailures, Set<ReminderKind>>(ReminderFailures.new);
