import 'dart:io';
import 'dart:math';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neovie/app.dart';
import 'package:neovie/data/database.dart';
import 'package:neovie/data/providers.dart';
import 'package:neovie/data/suggestions.dart';
import 'package:neovie/domain/appointments.dart';
import 'package:neovie/domain/parameters.dart';
import 'package:neovie/reminders/providers.dart';
import 'package:neovie/reminders/service.dart';
import 'package:neovie/ui/settings_screen.dart';
import 'package:neovie/ui/theme.dart';

/// Every screen at text size 1.0 and 2.0: no overflow, tap targets of 48 dp
/// with a label.
void main() {
  late AppDatabase db;
  final now = DateTime(2026, 12, 7, 8, 40);

  setUpAll(() async {
    // The default test font is far wider than the phone's.
    final root = Platform.environment['FLUTTER_ROOT']!;
    final roboto = File(
      '$root/engine/src/flutter/txt/third_party/fonts/Roboto-Regular.ttf',
    ).readAsBytesSync();
    await (FontLoader(
      'Roboto',
    )..addFont(Future.value(ByteData.sublistView(roboto)))).load();
  });

  setUp(() async {
    db = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    await db.setOrgans(Organ.initial);
    await db.setTextScaleAsked();
    final a = await db.addDrug(
      DrugsCompanion.insert(name: 'Mycophénolate mofétil Arrow'),
      strength: '1 mg',
    );
    final b = await db.addDrug(
      DrugsCompanion.insert(
        name: 'Hydrochlorothiazide (triméthoprime + sulfaméthoxazole)',
      ),
      strength: '160 mg/800 mg',
    );
    for (final (drug, size) in [(a, 30), (b, 60)]) {
      final [box] = await db.boxesOf(drug);
      await db.setBoxStock(
        box.id,
        size: size,
        count: 3,
        openedOn: DateTime(2026, 12, 1),
      );
    }
    for (final (label, minutes) in [('Matin', 480), ('Soir', 1200)]) {
      await db.saveIntake(
        IntakesCompanion.insert(label: label, minutes: minutes),
        [
          (drugId: a, dose: '3 mg', parts: null),
          (drugId: b, dose: '1 comprimé', parts: null),
        ],
        now: DateTime(2026, 12, 1),
      );
    }
    await db.addAppointment(
      AppointmentsCompanion.insert(
        kind: AppointmentKind.followUp,
        title: const Value('Consultation de suivi de greffe'),
        reminders: '',
        at: DateTime(2026, 12, 15, 9, 30),
      ),
    );
    for (final (i, v) in [120.0, 135.0, 128.0].indexed) {
      await db.addMeasurement(
        MeasurementsCompanion.insert(
          parameter: 'creatinine',
          value: v,
          measuredAt: DateTime(2026, 11, 1 + 10 * i, 9),
          recordedAt: DateTime(2026, 11, 1 + 10 * i, 9),
        ),
      );
    }
  });
  tearDown(() => db.close());

  Future<void> open(
    WidgetTester tester,
    String route, {
    double scale = 1,
    double width = 412,
    double height = 915,
  }) async {
    tester.view.physicalSize = Size(width, height);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          remindersProvider.overrideWithValue(NoopReminders()),
          drugCatalogProvider.overrideWithValue(DrugCatalog.empty),
          clockProvider.overrideWithValue(() => now),
        ],
        child: const NeovieApp(),
      ),
    );
    await tester.pumpAndSettle();
    GoRouter.of(tester.element(find.byType(Scaffold).first)).go(route);
    await tester.pumpAndSettle();
  }

  final routes = [
    '/day',
    '/drugs',
    '/drugs/new',
    '/drugs/rescue',
    '/drugs/1',
    '/intakes',
    '/intakes/new',
    '/intakes/1',
    '/pillbox',
    '/pillbox/prepare',
    '/appointments',
    '/tracking',
    '/tracking/panel',
    '/tracking/appointments',
    '/tracking/appointments/new',
    '/tracking/appointments/1',
    '/tracking/edit',
    '/tracking/history',
    '/tracking/creatinine',
    '/settings',
    for (final c in SettingsCategory.values) '/settings/${c.name}',
  ];

  // Add buttons leaving the screen, and words cut in two.
  List<String> cutTexts(WidgetTester tester) {
    final width = tester.view.physicalSize.width;
    final buttons = find.byWidgetPredicate(
      (w) => w is ButtonStyleButton || w is FloatingActionButton,
    );
    return [
      for (final e in find.byType(FloatingActionButton).evaluate())
        if (tester.getRect(find.byWidget(e.widget)) case final r
            when r.left < 0 || r.right > width)
          'add button outside the screen: $r',
      for (final p in tester.renderObjectList<RenderParagraph>(
        find.descendant(of: buttons, matching: find.byType(RichText)),
      ))
        if (p.getMinIntrinsicWidth(double.infinity) > p.size.width + 0.5)
          'button cut: ${p.text.toPlainText()}',
      for (final p in tester.renderObjectList<RenderParagraph>(
        find.byType(RichText),
      ))
        ...wordsCut(p),
    ];
  }

  // Unmounts before failing: a mounted app would block db.close().
  Future<void> check(
    WidgetTester tester,
    List<AccessibilityGuideline> guidelines,
  ) async {
    final failures = <String>[];
    if (tester.takeException() case final Object e) failures.add('$e');
    failures.addAll(cutTexts(tester));
    for (final g in guidelines) {
      final result = await g.evaluate(tester);
      if (!result.passed) failures.add(result.reason ?? g.description);
    }
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
    expect(failures.join('\n'), isEmpty);
  }

  for (final route in routes) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('$route at text size $scale', (tester) async {
        final semantics = tester.ensureSemantics();
        await open(tester, route, scale: scale);
        await check(tester, [
          androidTapTargetGuideline,
          labeledTapTargetGuideline,
        ]);
        semantics.dispose();
      });
    }
  }

  // Tall enough to build the whole lists, not only their first screen.
  for (final route in routes) {
    testWidgets('$route, whole content at text size 2.0', (tester) async {
      await open(tester, route, scale: 2, width: 360, height: 6000);
      await check(tester, []);
    });
  }

  for (final route in routes) {
    testWidgets('$route in landscape, beside the camera cutout', (
      tester,
    ) async {
      const cutout = 52.0;
      tester.view.padding = const FakeViewPadding(left: cutout);
      tester.view.viewPadding = const FakeViewPadding(left: cutout);
      await open(tester, route, width: 914, height: 411);
      final hidden = [
        for (final e in find.byType(RichText).evaluate())
          if (tester.getRect(find.byWidget(e.widget)).left < cutout)
            (e.widget as RichText).text.toPlainText(),
      ];
      await check(tester, []);
      expect(hidden, isEmpty);
    });
  }

  // textContrastGuideline reads antialiased 1x pixels and is wrong on small text.
  test('text colours keep a contrast of 4.5', () {
    final theme = buildTheme();
    final s = theme.colorScheme;
    final c = theme.extension<StatusColors>()!;
    double ratio(Color a, Color b) {
      final (x, y) = (a.computeLuminance(), b.computeLuminance());
      return (max(x, y) + 0.05) / (min(x, y) + 0.05);
    }

    final surfaces = [
      s.surface,
      s.surfaceContainerLow,
      s.surfaceContainer,
      s.surfaceContainerHigh,
      s.surfaceContainerHighest,
    ];
    final pairs = [
      for (final text in [
        s.onSurface,
        s.onSurfaceVariant,
        s.primary,
        s.error,
        c.taken,
        c.late,
      ])
        for (final surface in surfaces) (text, surface),
      (s.onPrimary, s.primary),
      (s.onPrimaryContainer, s.primaryContainer),
      (s.onSecondaryContainer, s.secondaryContainer),
      (s.onTertiaryContainer, s.tertiaryContainer),
      (s.onErrorContainer, s.errorContainer),
      (s.onError, s.error),
      (c.late, c.lateContainer),
    ];
    for (final (text, background) in pairs) {
      expect(
        ratio(text, background),
        greaterThanOrEqualTo(4.5),
        reason: '$text on $background',
      );
    }
  });
}

/// Words split between two lines, for texts free to wrap.
Iterable<String> wordsCut(RenderParagraph p) sync* {
  var icons = false;
  p.text.visitChildren((span) => !(icons = span is PlaceholderSpan));
  if (icons || !p.softWrap || p.maxLines == 1) return;
  final text = p.text.toPlainText();
  final painter = TextPainter(
    text: p.text,
    textScaler: p.textScaler,
    textDirection: p.textDirection,
    maxLines: p.maxLines,
  )..layout(maxWidth: p.constraints.maxWidth);
  final letter = RegExp(r'[\p{L}\p{N}]', unicode: true);
  for (var i = 0; i < text.length;) {
    final end = painter.getLineBoundary(TextPosition(offset: i)).end;
    if (end <= i || end >= text.length) break;
    if (letter.hasMatch(text[end - 1]) && letter.hasMatch(text[end])) {
      yield 'cut mid-word: $text';
      break;
    }
    i = text[end] == '\n' ? end + 1 : end;
  }
  painter.dispose();
}
