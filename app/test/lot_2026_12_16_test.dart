import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neovie/l10n/app_localizations.dart';
import 'package:neovie/reminders/service.dart';
import 'package:neovie/ui/report_problem.dart';
import 'package:neovie/ui/steps.dart';

/// Small fixes of the 14-15/12 reports.
void main() {
  setUpAll(() => initializeDateFormatting('fr'));

  test('D1 an appointment notification opens the appointment', () {
    final tap = decodeNotification('a|12', null, DateTime(2026, 12, 16));
    expect(tap, isA<AppointmentTap>());
    expect((tap! as AppointmentTap).appointmentId, 12);
    expect(decodeNotification('a|x', null, DateTime(2026, 12, 16)), isNull);
  });

  Widget host(Widget child) => MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    locale: const Locale('fr'),
    home: Scaffold(body: Center(child: child)),
  );

  testWidgets('E3 the number of tablets can be typed', (tester) async {
    num? value = 30;
    await tester.pumpWidget(
      host(
        StatefulBuilder(
          builder: (context, setState) => CountStepper(
            value: value,
            unit: 'comprimés',
            onChanged: (v) => setState(() => value = v),
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('stepperValue')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('stepperField')), '0');
    await tester.pump();
    expect(
      tester.widget<FilledButton>(find.byKey(const Key('stepperOk'))).onPressed,
      isNull,
    );
    await tester.enterText(find.byKey(const Key('stepperField')), '84');
    await tester.pump();
    await tester.tap(find.byKey(const Key('stepperOk')));
    await tester.pumpAndSettle();
    expect(value, 84);
    expect(find.text('84'), findsOneWidget);
  });

  testWidgets('B the report button hides while a dialog or sheet is open', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        navigatorObservers: [PopupObserver()],
        home: Builder(
          builder: (context) => Scaffold(
            body: Column(
              children: [
                ValueListenableBuilder(
                  valueListenable: PopupObserver.open,
                  builder: (_, n, _) => Text('open $n'),
                ),
                TextButton(
                  onPressed: () => showDialog<void>(
                    context: context,
                    builder: (_) => const AlertDialog(title: Text('Dialog')),
                  ),
                  child: const Text('show'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    expect(find.text('open 0'), findsOneWidget);
    await tester.tap(find.text('show'));
    await tester.pumpAndSettle();
    expect(find.text('open 1'), findsOneWidget);
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect(find.text('open 0'), findsOneWidget);
  });
}
