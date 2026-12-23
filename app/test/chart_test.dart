import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neovie/app.dart';
import 'package:neovie/data/database.dart';
import 'package:neovie/data/providers.dart';
import 'package:neovie/domain/parameters.dart';
import 'package:neovie/ui/measurement_chart.dart';

Measurement _m(DateTime at, double value, [double? value2]) => Measurement(
  id: 0,
  parameter: 'x',
  value: value,
  value2: value2,
  measuredAt: at,
  recordedAt: at,
);

void main() {
  test('points are oldest first, in the display unit, within the period', () {
    final now = DateTime(2026, 12, 8);
    final rows = [
      _m(DateTime(2026, 12, 1), 132.63),
      _m(DateTime(2026, 11, 1), 176.84),
      _m(DateTime(2026, 1, 1), 88.42),
    ];
    final mgDl = catalogParameter('creatinine')!.unit('mg/dL');
    final all = chartPoints(rows, mgDl, ChartPeriod.all, now);
    expect(all.map((p) => p.at.month), [1, 11, 12]);
    expect(all.last.value, closeTo(1.5, 0.001));
    expect(chartPoints(rows, mgDl, ChartPeriod.months3, now), hasLength(2));
    expect(chartPoints(rows, mgDl, ChartPeriod.year, now), hasLength(3));
  });

  group('parameter screen', () {
    late AppDatabase db;
    setUp(() {
      db = AppDatabase(
        DatabaseConnection(
          NativeDatabase.memory(),
          closeStreamsSynchronously: true,
        ),
      );
    });
    tearDown(() => db.close());

    Future<void> open(WidgetTester tester, String label) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
            clockProvider.overrideWithValue(() => DateTime(2026, 12, 8, 9)),
          ],
          child: const NeovieApp(),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Suivi'));
      await tester.pumpAndSettle();
      await showLabs(tester);
      if (find.text(label).evaluate().isEmpty) {
        await tester.tap(find.text('Constantes'));
        await tester.pumpAndSettle();
      }
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
    }

    testWidgets('one value: no chart yet', (tester) async {
      await db.addLabPanel(DateTime(2026, 12, 1), {'creatinine': 130});
      await open(tester, 'Créatinine');
      expect(find.byType(LineChart), findsNothing);
      expect(
        find.text(
          'Il faut au moins deux valeurs sur la période pour tracer la courbe.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('blood pressure draws two lines', (tester) async {
      for (final (day, s, d) in [(1, 130.0, 80.0), (5, 125.0, 78.0)]) {
        await db.addMeasurement(
          MeasurementsCompanion.insert(
            parameter: 'bloodPressure',
            value: s,
            value2: Value(d),
            measuredAt: DateTime(2026, 12, day),
            recordedAt: DateTime(2026, 12, day),
          ),
        );
      }
      await open(tester, 'Tension artérielle');
      final chart = tester.widget<LineChart>(find.byType(LineChart));
      expect(chart.data.lineBarsData, hasLength(2));
      expect(chart.data.lineBarsData.first.spots.map((s) => s.y), [130, 125]);
      await tester.tap(find.text('3 mois'));
      await tester.pumpAndSettle();
      expect(find.byType(LineChart), findsOneWidget);
    });
  });
}

/// Suivi opens on Rendez-vous: go to Analyses.
Future<void> showLabs(WidgetTester tester) async {
  if (find.text('Analyses').evaluate().isEmpty) return;
  await tester.tap(find.text('Analyses'));
  await tester.pumpAndSettle();
}
