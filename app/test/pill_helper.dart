import 'package:neovie/data/database.dart';
import 'package:neovie/domain/pill_box.dart';
import 'package:neovie/domain/pill_contents.dart';

/// Marks [monday]'s week as prepared on [at] with the current treatment.
Future<void> preparePillWeek(
  AppDatabase db,
  DateTime monday,
  DateTime at,
) async => db.markPillWeekPrepared(
  monday,
  at,
  pillContentsOf(
    await db.watchIntakes().first,
    monday,
    (await db.pillBox()).format ?? PillFormat.twoSlots,
  ),
);
