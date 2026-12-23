import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neovie/data/database.dart';
import 'package:neovie/domain/parameters.dart';
import 'package:neovie/l10n/app_localizations.dart';
import 'package:neovie/ui/measurement_chart.dart';

/// The two lines of blood pressure are told apart by more than their colour.
void main() {
  setUpAll(() => initializeDateFormatting('fr'));

  final now = DateTime(2026, 12, 22, 10);

  Measurement row(String key, int day, double value, [double? value2]) =>
      Measurement(
        id: day,
        parameter: key,
        measuredAt: DateTime(2026, 12, day, 8),
        recordedAt: now,
        value: value,
        value2: value2,
      );

  Future<LineChartData> show(
    WidgetTester tester,
    String key,
    List<Measurement> rows,
  ) async {
    final parameter = catalogParameter(key)!;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('fr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: MeasurementChart(
            parameter: parameter,
            unit: parameter.units.first,
            rows: rows,
            now: now,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return tester.widget<LineChart>(find.byType(LineChart)).data;
  }

  List<String> tooltip(LineChartData data, List<LineBarSpot> spots) => [
    for (final item in data.lineTouchData.touchTooltipData.getTooltipItems(
      spots,
    ))
      item!.text,
  ];

  testWidgets('blood pressure: dashed second line, legend, named values', (
    tester,
  ) async {
    final data = await show(tester, 'bloodPressure', [
      row('bloodPressure', 20, 128, 82),
      row('bloodPressure', 21, 124, 79),
    ]);
    expect(find.text('Systolique'), findsOneWidget);
    expect(find.text('Diastolique'), findsOneWidget);
    final [first, second] = data.lineBarsData;
    expect(first.dashArray, isNull);
    expect(second.dashArray, isNotNull);
    expect(
      tooltip(data, [
        LineBarSpot(first, 0, first.spots.last),
        LineBarSpot(second, 1, second.spots.last),
      ]),
      [
        'Systolique\u00a0: 124\u00a0mmHg',
        startsWith('Diastolique\u00a0: 79\u00a0mmHg\n21/12'),
      ],
    );
  });

  testWidgets('one value: no legend, the value alone', (tester) async {
    final data = await show(tester, 'weight', [
      row('weight', 20, 70),
      row('weight', 21, 71),
    ]);
    expect(find.text('Systolique'), findsNothing);
    final line = data.lineBarsData.single;
    expect(
      tooltip(data, [LineBarSpot(line, 0, line.spots.last)]).single,
      startsWith('71,0\u00a0kg\n21/12'),
    );
  });
}
