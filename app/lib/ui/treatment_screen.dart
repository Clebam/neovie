import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import 'add_button.dart';
import 'appointments_screen.dart';
import 'document_review_screen.dart';
import 'drugs_screen.dart';
import 'intakes_screen.dart';
import 'pill_box_screen.dart';
import 'screen_title.dart';

/// « Traitement »: the drugs, then the planning of the day.
class TreatmentScreen extends StatelessWidget {
  const TreatmentScreen({super.key, this.tab = 0});

  /// Tab opened first: 0 « Médicaments », 1 « Planning », 2 « Pilulier ».
  final int tab;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return DefaultTabController(
      length: 3,
      initialIndex: tab,
      child: Scaffold(
        appBar: AppBar(
          title: ScreenTitle(l10n.navTreatment),
          bottom: TabBar(
            tabs: [
              Tab(
                icon: const Icon(Symbols.pill_rounded),
                child: _TabLabel(l10n.navDrugs),
              ),
              Tab(
                icon: const Icon(Symbols.schedule_rounded),
                child: _TabLabel(l10n.treatmentPlanning),
              ),
              Tab(
                icon: const Icon(Symbols.calendar_view_week_rounded),
                child: _TabLabel(l10n.pillTab),
              ),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            DrugsScreen(embedded: true),
            IntakesScreen(embedded: true),
            PillBoxTab(),
          ],
        ),
      ),
    );
  }
}

/// Tab label shrunk to fit with large text instead of being cut.
class _TabLabel extends StatelessWidget {
  const _TabLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) =>
      FittedBox(fit: BoxFit.scaleDown, child: Text(text, maxLines: 1));
}

/// « Rendez-vous » tab.
class AppointmentsTabScreen extends StatelessWidget {
  const AppointmentsTabScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: ScreenTitle(l10n.appointments)),
      floatingActionButton: AddButton(
        label: l10n.newAppointment,
        onPressed: () => newAppointment(context),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
        children: const [AppointmentList()],
      ),
    );
  }
}
