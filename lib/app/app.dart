import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/app/early_link.dart';
import 'package:task_flow/app/locale.dart';
import 'package:task_flow/app/router.dart';
import 'package:task_flow/core/clock/clock_providers.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/clock/minute_provider.dart';
import 'package:task_flow/core/clock/today_provider.dart';
import 'package:task_flow/core/db/app_meta_store.dart';
import 'package:task_flow/core/engines/day_boundary/day_boundary.dart';
import 'package:task_flow/core/format/format.dart';
import 'package:task_flow/core/platform/device_bit_provider.dart';
import 'package:task_flow/core/settings/settings.dart';
import 'package:task_flow/core/theme/theme.dart';
import 'package:task_flow/core/widgets/undo_snackbar.dart';
import 'package:task_flow/features/backup/presentation/backup_providers.dart';
import 'package:task_flow/features/gamification/presentation/badge_labels.dart';
import 'package:task_flow/features/gamification/presentation/gamification_providers.dart';
import 'package:task_flow/features/onboarding/presentation/onboarding_providers.dart';
import 'package:task_flow/features/onboarding/presentation/onboarding_screen.dart';
import 'package:task_flow/features/planning/presentation/plan_sync_providers.dart';
import 'package:task_flow/features/share/presentation/share_providers.dart';
import 'package:task_flow/features/timer/presentation/timer_actions.dart';
import 'package:task_flow/features/timer/presentation/timer_providers.dart';
import 'package:task_flow/features/today/presentation/today_screen.dart';
import 'package:task_flow/features/trash/presentation/trash_providers.dart';
import 'package:task_flow/features/widgets/presentation/widget_providers.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// Root widget: MaterialApp.router, theme and localization wiring
/// (DESIGN §1.1). The theme (chosen theme, light/dark/system) comes from the
/// settings through the theme providers.
class TaskFlowApp extends ConsumerStatefulWidget {
  const new({this.earlyLink, super.key});

  /// Holds a link that came before the router was there.
  final EarlyLink? earlyLink;

  @override
  ConsumerState<TaskFlowApp> createState() => _TaskFlowAppState();
}

class _TaskFlowAppState extends ConsumerState<TaskFlowApp>
    with WidgetsBindingObserver {
  /// Fires when the logical day ends while the app stays open.
  Timer? _dayChange;

  /// Fires at every full minute while the app is open (DNT-34 C6).
  Timer? _minute;

  /// Waits for the game's inputs to stop changing (see [_syncGame]).
  Timer? _gameQuiet;

  /// Waits for the widgets' inputs to calm down (see [_syncWidgets]).
  Timer? _widgetQuiet;

  static const widgetQuietTime = Duration(milliseconds: 200);

  /// How long the game's inputs must stay unchanged before a
  /// reconciliation. A restore or a change of the day updates the queries
  /// one after the other within milliseconds; a run in between would see
  /// half of the new data and take lines back (DNT-33).
  static const gameQuietTime = Duration(seconds: 1);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _armDayChange();
    _armMinute();
    _resyncTimer();
    _housekeeping();
    unawaited(_firstStart());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _openEarlyLink();
      _measureDevice();
      _syncPlan();
      _syncGame();
      _syncWidgets();
      _takeShare();
    });
  }

  void _openEarlyLink() {
    final uri = widget.earlyLink?.take();
    if (uri == null || !mounted) return;
    ref.read(appRouterProvider).go(deepLinkLocation(uri) ?? '$uri');
  }

  @override
  void dispose() {
    _dayChange?.cancel();
    _minute?.cancel();
    _gameQuiet?.cancel();
    _widgetQuiet?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // A night may have passed while the app sat in the background.
      _refreshDay();
      _tickMinute();
      _resyncTimer();
      _housekeeping();
      // The clock moved on: the look-ahead window is worked out again.
      ref.invalidate(plannedNotificationsProvider);
      _syncPlan();
      _syncWidgets();
      _takeShare();
    }
  }

  /// Moves "today" on (ENGINES §1): every screen and engine hangs on it.
  void _refreshDay() {
    if (!mounted) return;
    ref.invalidate(todayProvider);
    _armDayChange();
  }

  /// Lets what depends on the time of day look at the clock again.
  void _tickMinute() {
    if (!mounted) return;
    ref.read(minuteTickProvider.notifier).tick();
    _armMinute();
  }

  void _armMinute() {
    _minute?.cancel();
    final now = ref.read(clockProvider).now();
    _minute = Timer(
      Duration(milliseconds: 60000 - (now.second * 1000 + now.millisecond)),
      _tickMinute,
    );
  }

  LogicalDate _today() => logicalDate(
    ref.read(clockProvider).now(),
    dayStartMinutes: ref.read(settingProvider(AppSettings.dayStart)),
  );

  void _armDayChange() {
    _dayChange?.cancel();
    final now = ref.read(clockProvider).now();
    final dayStart = ref.read(settingProvider(AppSettings.dayStart));
    final end = dayRange(
      logicalDate(now, dayStartMinutes: dayStart),
      dayStartMinutes: dayStart,
    ).end;
    _dayChange = Timer(end.difference(now), _refreshDay);
  }

  /// At start and when the app comes back to the front the notification, its
  /// alarms and the permission state are rebuilt from the database, so an
  /// action taken while the app was closed shows up and nothing is stale
  /// (ROADMAP 1.8.10, ENGINES §8 H9).
  void _resyncTimer() {
    if (!ref.read(timerResyncEnabledProvider)) return;
    unawaited(ref.read(timerServiceProvider).sync());
    ref.invalidate(notificationStatusProvider);
    WidgetsBinding.instance.addPostFrameCallback((_) => _askPendingAmount());
  }

  /// "Kaç sayfa?" for a session finished from the notification or a widget
  /// while the app was closed (DNT-34 B2).
  void _askPendingAmount() {
    if (!mounted) return;
    final context = ref
        .read(appRouterProvider)
        .routerDelegate
        .navigatorKey
        .currentContext;
    if (context == null) return;
    unawaited(ref.read(timerActionsProvider).askPendingAmount(context));
  }

  /// Keeps the planning, summary and reminder notifications in step with the
  /// data (ROADMAP 2.6.2).
  void _syncPlan() {
    if (!mounted || !ref.read(planSyncEnabledProvider)) return;
    unawaited(
      ref.read(planSyncProvider).apply(ref.read(plannedNotificationsProvider)),
    );
  }

  /// Hands the home screen widgets what they show (ROADMAP 4.4.8) once the
  /// queries have calmed down: one change of the data reaches them one after
  /// the other. Nothing is sent while the data still loads (DNT-34 F7).
  void _syncWidgets() {
    if (!mounted || !ref.read(widgetSyncEnabledProvider)) return;
    _widgetQuiet?.cancel();
    _widgetQuiet = Timer(widgetQuietTime, () {
      if (!mounted) return;
      // The timer that moves "today" on sleeps with the device; a snapshot
      // of yesterday must not reach the widgets.
      if (_today() != ref.read(todayProvider)) _refreshDay();
      final snapshot = ref.read(widgetSnapshotProvider);
      if (snapshot == null) return;
      unawaited(ref.read(widgetPortProvider).update(snapshot));
    });
  }

  /// Tells what has no screen (widgets, calendar, notifications) which kind
  /// of device this is.
  void _measureDevice() {
    if (!mounted) return;
    ref.read(deviceBitProvider.notifier).use(deviceVisibleBit(context));
  }

  @override
  void didChangeMetrics() =>
      WidgetsBinding.instance.addPostFrameCallback((_) => _measureDevice());

  /// Makes an Inbox task of what another app shared (ROADMAP 4.6.1).
  void _takeShare() {
    if (!mounted) return;
    unawaited(() async {
      ref.invalidate(shareImportProvider);
      final title = await ref.read(shareImportProvider.future);
      if (title == null || !mounted) return;
      final context = ref.read(rootContextKeyProvider).currentContext;
      if (context == null || !context.mounted) return;
      unawaited(
        ref
            .read(undoSnackbarServiceProvider)
            .show(AppLocalizations.of(context).shareAdded(title)),
      );
    }());
  }

  /// Keeps points and badges in line with the data (ROADMAP 3.5.1), once
  /// the inputs have been quiet for [gameQuietTime].
  void _syncGame() {
    if (!mounted || !ref.read(gameSyncEnabledProvider)) return;
    _gameQuiet?.cancel();
    _gameQuiet = Timer(gameQuietTime, _reconcileGame);
  }

  void _reconcileGame() {
    if (!mounted) return;
    // Half-loaded data would take every line back (DNT-33); the listener
    // runs this again once everything is in.
    if (!ref.read(gameInputsReadyProvider)) return;
    unawaited(() async {
      final fresh = await reconcileGame(
        repo: ref.read(gamificationRepositoryProvider),
        level: ref.read(gamificationLevelProvider),
        today: ref.read(todayProvider),
        entitled: ref.read(entitledLedgerProvider),
        facts: ref.read(badgeFactsProvider),
      );
      if (fresh.isEmpty || !mounted) return;
      final context = ref.read(rootContextKeyProvider).currentContext;
      if (context == null || !context.mounted) return;
      final l10n = AppLocalizations.of(context);
      for (final code in fresh) {
        unawaited(
          ref
              .read(undoSnackbarServiceProvider)
              .show(l10n.badgeEarned(badgeName(l10n, code))),
        );
      }
    }());
  }

  /// The first start shows the introduction (ROADMAP 1.10.1).
  Future<void> _firstStart() async {
    if (!ref.read(onboardingEnabledProvider)) return;
    final done = await ref
        .read(appMetaStoreProvider)
        .get(AppMetaKeys.onboardingDone);
    if (done == null && mounted) {
      ref.read(appRouterProvider).go(onboardingLocation);
    }
  }

  /// The trash is cleaned of what outlived its retention period when the app
  /// starts (ROADMAP 1.9.1).
  void _housekeeping() {
    if (!ref.read(maintenanceEnabledProvider)) return;
    unawaited(ref.read(trashCleanupProvider.future));
    unawaited(ref.read(autoBackupProvider).runIfDue());
  }

  @override
  Widget build(BuildContext context) {
    // Another day start moves the end of the day.
    ref.listen(
      settingProvider(AppSettings.dayStart),
      (_, _) => _armDayChange(),
    );
    if (ref.watch(planSyncEnabledProvider)) {
      ref.listen(plannedNotificationsProvider, (_, _) => _syncPlan());
    }
    if (ref.watch(widgetSyncEnabledProvider)) {
      ref.listen(widgetSnapshotProvider, (_, _) => _syncWidgets());
    }
    if (ref.watch(gameSyncEnabledProvider)) {
      ref
        ..listen(entitledLedgerProvider, (_, _) => _syncGame())
        ..listen(badgeFactsProvider, (_, _) => _syncGame())
        ..listen(gamificationLevelProvider, (_, _) => _syncGame())
        ..listen(gameInputsReadyProvider, (_, _) => _syncGame());
    }
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      routerConfig: ref.watch(appRouterProvider),
      scaffoldMessengerKey: ref.watch(rootMessengerKeyProvider),
      builder: (context, child) {
        // The in-app text size multiplies the system font scale.
        final media = MediaQuery.of(context);
        final factor = ref.watch(appTextScaleProvider);
        final sunday = ref.watch(settingProvider(AppSettings.weekStart));
        final clock = ref.watch(settingProvider(AppSettings.clockFormat));
        return MediaQuery(
          data: media.copyWith(
            textScaler: TextScaler.linear(media.textScaler.scale(1) * factor),
          ),
          // Above the navigator, so pages and sheets write dates alike.
          child: DisplayPrefs(
            firstWeekday: sunday == 'sunday'
                ? DateTime.sunday
                : DateTime.monday,
            clock12: clock == 'h12',
            // An Overlay above the navigator hosts full-screen effects such
            // as the confetti (ROADMAP 3.5.6).
            child: Overlay(
              initialEntries: [
                OverlayEntry(
                  builder: (_) => KeyedSubtree(
                    key: ref.watch(rootContextKeyProvider),
                    child: child!,
                  ),
                ),
              ],
            ),
          ),
        );
      },
      theme: ref.watch(lightThemeDataProvider),
      darkTheme: ref.watch(darkThemeDataProvider),
      themeMode: ref.watch(selectedThemeModeProvider),
      locale: appLocale,
      supportedLocales: AppLocalizations.supportedLocales,
      // material_ui ships its own Material/Cupertino/Widgets localizations;
      // the flutter_localizations delegates in
      // AppLocalizations.localizationsDelegates target package:flutter's
      // MaterialLocalizations type and are not found by material_ui widgets.
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
    );
  }
}
