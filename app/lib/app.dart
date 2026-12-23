import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

import 'data/providers.dart';
import 'domain/setup.dart';
import 'l10n/app_localizations.dart';
import 'ui/appointment_sheet_screen.dart';
import 'ui/appointments_screen.dart';
import 'ui/daily_total_screen.dart';
import 'ui/day_screen.dart';
import 'ui/drug_entry_screen.dart';
import 'ui/drug_sheet_screen.dart';
import 'ui/intake_edit_screen.dart';
import 'ui/lab_history_screen.dart';
import 'ui/lab_panel_screen.dart';
import 'ui/lost_photo.dart';
import 'ui/onboarding_screen.dart';
import 'ui/pharmacy_visit_ui.dart';
import 'ui/pill_box_screen.dart';
import 'ui/reminders_root.dart';
import 'ui/report_problem.dart';
import 'ui/rescue_kit_screen.dart';
import 'ui/settings_pages.dart';
import 'ui/settings_screen.dart';
import 'ui/theme.dart';
import 'ui/tracked_list_screen.dart';
import 'ui/tracking_screen.dart';
import 'ui/tracking_widgets.dart';
import 'ui/treatment_screen.dart';
import 'ui/unsaved_change.dart';

GoRouter createRouter({bool onboarding = false}) {
  final rootKey = GlobalKey<NavigatorState>();
  return GoRouter(
    navigatorKey: rootKey,
    observers: [PopupObserver()],
    initialLocation: onboarding ? '/welcome' : '/day',
    // A stale or unknown location (old notification, restored state) opens
    // the day instead of an error page.
    onException: (_, _, router) => router.go('/day'),
    routes: [
      GoRoute(
        path: '/welcome',
        builder: (_, state) => OnboardingScreen(
          replay: state.uri.queryParameters['replay'] == '1',
        ),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => _Shell(shell),
        branches: [
          StatefulShellBranch(
            observers: [PopupObserver()],
            routes: [
              GoRoute(path: '/day', builder: (_, _) => const DayScreen()),
            ],
          ),
          StatefulShellBranch(
            observers: [PopupObserver()],
            routes: [
              GoRoute(
                path: '/drugs',
                builder: (_, _) => const TreatmentScreen(),
                routes: [
                  GoRoute(
                    path: 'new',
                    parentNavigatorKey: rootKey,
                    builder: (_, _) => const DrugEntryScreen(),
                  ),
                  GoRoute(
                    path: 'rescue',
                    parentNavigatorKey: rootKey,
                    builder: (_, _) => const RescueKitScreen(),
                  ),
                  GoRoute(
                    path: ':id',
                    parentNavigatorKey: rootKey,
                    redirect: (_, state) => _idOrParent(state, '/drugs'),
                    builder: (_, state) => DrugSheetScreen(
                      drugId: int.parse(state.pathParameters['id']!),
                    ),
                  ),
                ],
              ),
              GoRoute(
                path: '/intakes',
                builder: (_, _) => const TreatmentScreen(tab: 1),
                routes: [
                  GoRoute(
                    path: 'new',
                    parentNavigatorKey: rootKey,
                    builder: (_, _) => const IntakeEditScreen(),
                  ),
                  GoRoute(
                    path: ':id',
                    parentNavigatorKey: rootKey,
                    redirect: (_, state) => _idOrParent(state, '/intakes'),
                    builder: (_, state) => IntakeEditScreen(
                      intakeId: int.parse(state.pathParameters['id']!),
                    ),
                  ),
                ],
              ),
              GoRoute(
                path: '/pillbox',
                builder: (_, _) => const TreatmentScreen(tab: 2),
                routes: [
                  GoRoute(
                    path: 'prepare',
                    parentNavigatorKey: rootKey,
                    builder: (_, _) => const PillPrepareScreen(),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            observers: [PopupObserver()],
            routes: [
              GoRoute(
                path: '/appointments',
                builder: (_, _) => const AppointmentsTabScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            observers: [PopupObserver()],
            routes: [
              GoRoute(
                path: '/tracking',
                builder: (_, _) => const TrackingScreen(),
                routes: [
                  GoRoute(
                    path: 'panel',
                    parentNavigatorKey: rootKey,
                    builder: (_, state) => LabPanelScreen(
                      appointmentId: int.tryParse(
                        state.uri.queryParameters['appointment'] ?? '',
                      ),
                    ),
                  ),
                  GoRoute(
                    path: 'appointments',
                    parentNavigatorKey: rootKey,
                    builder: (_, _) => const AppointmentsScreen(),
                    routes: [
                      GoRoute(
                        path: 'new',
                        parentNavigatorKey: rootKey,
                        builder: (_, state) => AppointmentEditScreen(
                          template: switch (state.extra) {
                            final AppointmentTemplate t => t,
                            _ => null,
                          },
                        ),
                      ),
                      GoRoute(
                        path: ':id',
                        parentNavigatorKey: rootKey,
                        redirect: (_, state) =>
                            _idOrParent(state, '/tracking/appointments'),
                        builder: (_, state) => AppointmentSheetScreen(
                          appointmentId: int.parse(state.pathParameters['id']!),
                        ),
                        routes: [
                          GoRoute(
                            path: 'edit',
                            parentNavigatorKey: rootKey,
                            builder: (_, state) => AppointmentEditScreen(
                              appointmentId: int.parse(
                                state.pathParameters['id']!,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  GoRoute(
                    path: 'edit',
                    parentNavigatorKey: rootKey,
                    builder: (_, _) => const TrackedListScreen(),
                  ),
                  GoRoute(
                    path: 'history',
                    parentNavigatorKey: rootKey,
                    builder: (_, _) => const LabHistoryScreen(),
                  ),
                  GoRoute(
                    path: 'daily/:key',
                    parentNavigatorKey: rootKey,
                    redirect: (_, state) =>
                        dailyTotalKeys.contains(state.pathParameters['key'])
                        ? null
                        : '/tracking',
                    builder: (_, state) => DailyTotalScreen(
                      parameterKey: state.pathParameters['key']!,
                    ),
                  ),
                  GoRoute(
                    path: ':key',
                    parentNavigatorKey: rootKey,
                    builder: (_, state) => ParameterRoute(
                      parameterKey: state.pathParameters['key']!,
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            observers: [PopupObserver()],
            routes: [
              GoRoute(
                path: '/settings',
                builder: (_, _) => const SettingsScreen(),
                routes: [
                  GoRoute(
                    path: ':category',
                    parentNavigatorKey: rootKey,
                    redirect: (_, state) =>
                        SettingsCategory.values.asNameMap().containsKey(
                          state.pathParameters['category'],
                        )
                        ? null
                        : '/settings',
                    builder: (_, state) => SettingsCategoryScreen(
                      SettingsCategory.values.byName(
                        state.pathParameters['category']!,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
}

/// Invalid ids (`/drugs/abc`) go back to the list.
String? _idOrParent(GoRouterState state, String parent) =>
    int.tryParse(state.pathParameters['id'] ?? '') == null ? parent : null;

class NeovieApp extends StatefulWidget {
  const NeovieApp({super.key, this.onboarding = false});

  /// First launch: starts on the onboarding instead of the day.
  final bool onboarding;

  @override
  State<NeovieApp> createState() => _NeovieAppState();
}

class _NeovieAppState extends State<NeovieApp> {
  late final _router = createRouter(onboarding: widget.onboarding);

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      routerConfig: _router,
      scaffoldMessengerKey: messengerKey,
      builder: (context, child) => AppTextScale(
        child: Stack(
          children: [
            RepaintBoundary(
              key: reportBoundaryKey,
              child: ColoredBox(
                color: Theme.of(context).scaffoldBackgroundColor,
                // Landscape: keeps the content clear of the camera cutout.
                child: SafeArea(
                  top: false,
                  bottom: false,
                  child: RemindersRoot(router: _router, child: child!),
                ),
              ),
            ),
            ReportButton(router: _router),
          ],
        ),
      ),
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('fr'),
      theme: buildTheme(),
    );
  }
}

class _Shell extends ConsumerStatefulWidget {
  const _Shell(this.shell);
  final StatefulNavigationShell shell;

  @override
  ConsumerState<_Shell> createState() => _ShellState();
}

class _ShellState extends ConsumerState<_Shell> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      await askLostPhoto(context, ref);
      if (!mounted) return;
      await askLargeText(context, ref);
      if (mounted) await askLastVisitOnce(context);
    });
  }

  StatefulNavigationShell get shell => widget.shell;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final setup = ref.watch(setupProvider).value ?? AppSetup.initial;
    final measures = setup.has(AppModule.tracking);
    // Rendez-vous (2) and Suivi (3) follow their modules.
    final branches = [
      0,
      1,
      if (setup.has(AppModule.appointments)) 2,
      if (measures) 3,
      4,
    ];
    final selected = branches.indexOf(shell.currentIndex);
    // System back on another tab goes to « Aujourd'hui »; from there it quits.
    return PopScope(
      canPop: shell.currentIndex == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) shell.goBranch(0);
      },
      child: _shellScaffold(context, l10n, shell, branches, selected, measures),
    );
  }

  Widget _shellScaffold(
    BuildContext context,
    AppLocalizations l10n,
    StatefulNavigationShell shell,
    List<int> branches,
    int selected,
    bool measures,
  ) {
    return Scaffold(
      body: shell,
      // Larger labels would break mid-word on five tabs: icons carry the size.
      bottomNavigationBar: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1,
        child: _FittedLabels(
          labels: [
            l10n.navToday,
            l10n.navTreatment,
            if (branches.contains(2)) l10n.navAppointments,
            if (branches.contains(3)) l10n.navTracking,
            l10n.navSettings,
          ],
          child: NavigationBar(
            selectedIndex: selected < 0 ? 0 : selected,
            onDestinationSelected: (i) {
              if (branches[i] == 0 && shell.currentIndex == 0) {
                dayResetSignal.value++;
              }
              shell.goBranch(
                branches[i],
                initialLocation: branches[i] == shell.currentIndex,
              );
            },
            destinations: [
              NavigationDestination(
                icon: const Icon(Symbols.today_rounded),
                selectedIcon: const Icon(Symbols.today_rounded, fill: 1),
                label: l10n.navToday,
              ),
              NavigationDestination(
                icon: const Icon(Symbols.medication_rounded),
                selectedIcon: const Icon(Symbols.medication_rounded, fill: 1),
                label: l10n.navTreatment,
              ),
              if (branches.contains(2))
                NavigationDestination(
                  icon: const Icon(Symbols.event_rounded),
                  selectedIcon: const Icon(Symbols.event_rounded, fill: 1),
                  label: l10n.navAppointments,
                ),
              if (branches.contains(3))
                NavigationDestination(
                  icon: const Icon(Symbols.monitor_heart_rounded),
                  selectedIcon: const Icon(
                    Symbols.monitor_heart_rounded,
                    fill: 1,
                  ),
                  label: l10n.navTracking,
                ),
              NavigationDestination(
                icon: const Icon(Symbols.settings_rounded),
                selectedIcon: const Icon(Symbols.settings_rounded, fill: 1),
                label: l10n.navSettings,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Shrinks the tab labels just enough for the longest one (« Médicaments »)
/// to stay on one line, whatever the screen width.
class _FittedLabels extends StatelessWidget {
  const _FittedLabels({required this.labels, required this.child});
  final List<String> labels;
  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final theme = Theme.of(context);
      final scheme = theme.colorScheme;
      final base = theme.textTheme.labelMedium!.copyWith(letterSpacing: 0);
      var widest = 0.0;
      for (final l in labels) {
        final painter = TextPainter(
          text: TextSpan(text: l, style: base),
          textDirection: TextDirection.ltr,
          maxLines: 1,
        )..layout();
        if (painter.width > widest) widest = painter.width;
        painter.dispose();
      }
      final room = constraints.maxWidth / labels.length - 6;
      final factor = widest > room ? (room / widest).clamp(0.75, 1.0) : 1.0;
      final style = base.copyWith(fontSize: base.fontSize! * factor);
      return NavigationBarTheme(
        data: theme.navigationBarTheme.copyWith(
          labelTextStyle: WidgetStateProperty.resolveWith(
            (states) => style.copyWith(
              color: states.contains(WidgetState.selected)
                  ? scheme.onSurface
                  : scheme.onSurfaceVariant,
            ),
          ),
        ),
        child: child,
      );
    },
  );
}
