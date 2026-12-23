import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import '../data/providers.dart';
import '../domain/setup.dart';
import '../l10n/app_localizations.dart';

/// Answer of the last-visit question: a day, « Je ne sais pas » (null day),
/// or dismissed (null record).
typedef _LastVisit = ({DateTime? day});

/// « Quand êtes-vous allé(e) à la pharmacie pour la dernière fois ? »: the
/// shortcuts give an approximate day; « Je ne sais pas » sets no minimum delay.
Future<_LastVisit?> _askLastVisit(BuildContext context, DateTime today) {
  final l10n = AppLocalizations.of(context);
  DateTime ago(int days) => DateTime(today.year, today.month, today.day - days);
  return showDialog<_LastVisit>(
    context: context,
    builder: (context) => AlertDialog(
      key: const Key('lastVisitAsk'),
      icon: const Icon(Symbols.local_pharmacy_rounded),
      title: Text(l10n.lastVisitAsk),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.lastVisitAskDetail),
            const SizedBox(height: 8),
            for (final (key, text, days) in [
              ('lastVisitThisWeek', l10n.lastVisitThisWeek, 3),
              ('lastVisit2to3', l10n.lastVisit2to3Weeks, 17),
              ('lastVisitOver', l10n.lastVisitOverMonth, 35),
            ])
              ListTile(
                key: Key(key),
                contentPadding: EdgeInsets.zero,
                title: Text(text),
                onTap: () => Navigator.pop(context, (day: ago(days))),
              ),
            ListTile(
              key: const Key('lastVisitPick'),
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.lastVisitPickDate),
              trailing: const Icon(Symbols.calendar_month_rounded),
              onTap: () async {
                final d = await showDatePicker(
                  context: context,
                  initialDate: today,
                  firstDate: DateTime(today.year - 1),
                  lastDate: today,
                );
                if (d != null && context.mounted) {
                  Navigator.pop(context, (day: d));
                }
              },
            ),
            ListTile(
              key: const Key('lastVisitDontKnow'),
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.lastVisitDontKnow),
              onTap: () => Navigator.pop(context, (day: null)),
            ),
          ],
        ),
      ),
    ),
  );
}

Future<void> _save(AppDatabase db, DateTime? day) async {
  final visit = await db.pharmacyVisit();
  await db.setPharmacyVisit(
    visit.copyWith(lastVisit: day, clearLastVisit: day == null, asked: true),
  );
}

/// From the settings: the same question, any time.
Future<void> pickLastVisit(BuildContext context, WidgetRef ref) async {
  final answer = await _askLastVisit(context, ref.read(clockProvider)());
  if (answer != null) await _save(ref.read(databaseProvider), answer.day);
}

/// Asked once, as soon as a box has stock, but never during the onboarding.
/// Closed without an answer, it is not asked again: « Pharmacie » shows it.
Future<void> askLastVisitOnce(BuildContext context) async {
  final container = ProviderScope.containerOf(context, listen: false);
  final db = container.read(databaseProvider);
  final setup = await db.setup();
  if (!setup.onboardingDone || !setup.has(AppModule.boxes)) return;
  if ((await db.pharmacyVisit()).asked || !await db.hasStock()) return;
  if (!context.mounted) return;
  final answer = await _askLastVisit(context, container.read(clockProvider)());
  await _save(db, answer?.day);
}
