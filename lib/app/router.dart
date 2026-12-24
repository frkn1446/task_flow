import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:task_flow/app/shell/app_tab.dart';
import 'package:task_flow/app/shell/shell.dart';
import 'package:task_flow/core/logging/logging.dart';
import 'package:task_flow/features/backup/presentation/backup_screen.dart';
import 'package:task_flow/features/backup/presentation/logs_screen.dart';
import 'package:task_flow/features/calendar/presentation/calendar_screen.dart';
import 'package:task_flow/features/gamification/presentation/achievements_screen.dart';
import 'package:task_flow/features/import/presentation/bulk_import_screen.dart';
import 'package:task_flow/features/inbox/presentation/inbox_screen.dart';
import 'package:task_flow/features/locked_days/presentation/locked_days_screen.dart';
import 'package:task_flow/features/logbook/presentation/logbook_screen.dart';
import 'package:task_flow/features/more/presentation/more_screen.dart';
import 'package:task_flow/features/onboarding/presentation/battery_guide_screen.dart';
import 'package:task_flow/features/onboarding/presentation/onboarding_screen.dart';
import 'package:task_flow/features/planning/presentation/plan_screen.dart';
import 'package:task_flow/features/projects/presentation/detail/project_detail_screen.dart';
import 'package:task_flow/features/projects/presentation/project_edit_screen.dart';
import 'package:task_flow/features/projects/presentation/projects_screen.dart';
import 'package:task_flow/features/routines/presentation/form/routine_edit_screen.dart';
import 'package:task_flow/features/routines/presentation/list/routines_screen.dart';
import 'package:task_flow/features/routines/presentation/run/routine_run_screen.dart';
import 'package:task_flow/features/search/presentation/search_screen.dart';
import 'package:task_flow/features/settings/presentation/advanced_settings_screen.dart';
import 'package:task_flow/features/settings/presentation/gallery/component_gallery_screen.dart';
import 'package:task_flow/features/settings/presentation/settings_screen.dart';
import 'package:task_flow/features/settings/presentation/theme_gallery_screen.dart';
import 'package:task_flow/features/stats/presentation/stats_screen.dart';
import 'package:task_flow/features/suggest/presentation/suggest_screen.dart';
import 'package:task_flow/features/tasks/presentation/attachments/attachment_viewer_screen.dart';
import 'package:task_flow/features/tasks/presentation/detail/task_detail_screen.dart';
import 'package:task_flow/features/timer/presentation/timer_screen.dart';
import 'package:task_flow/features/today/presentation/budget_screen.dart';
import 'package:task_flow/features/today/presentation/budget_strip.dart';
import 'package:task_flow/features/today/presentation/carryover_screen.dart';
import 'package:task_flow/features/today/presentation/timeline_screen.dart';
import 'package:task_flow/features/today/presentation/today_screen.dart';
import 'package:task_flow/features/trash/presentation/trash_screen.dart';
import 'package:task_flow/features/weekly_review/presentation/weekly_screen.dart';

part 'router.g.dart';

/// Custom URL scheme of the app (DESIGN §2.1): `taskflow://timer`,
/// `taskflow://suggest`, `taskflow://task/<id>`.
const deepLinkScheme = 'taskflow';

/// Maps an incoming `taskflow://…` link to an in-app location, or `null`
/// for ordinary locations that need no change. `taskflow://timer` and
/// `taskflow:///timer` both become `/timer`.
String? deepLinkLocation(Uri uri) {
  if (uri.scheme != deepLinkScheme) return null;
  final segments = [
    if (uri.host.isNotEmpty) uri.host,
    ...uri.pathSegments.where((s) => s.isNotEmpty),
  ];
  final path = '/${segments.join('/')}';
  return uri.hasQuery ? '$path?${uri.query}' : path;
}

/// Builds the app router: four tabs inside a [StatefulShellRoute] (each tab
/// keeps its own navigation stack) plus the deep-link destinations.
GoRouter buildRouter({
  String initialLocation = '/today',
  VoidCallback? onAdd,
  AppLogger? logger,
}) {
  return GoRouter(
    initialLocation: initialLocation,
    redirect: (context, state) => deepLinkLocation(state.uri),
    onException: (context, state, router) {
      logger?.warning('router', 'Unknown location ${state.uri}; going home');
      router.go(AppTab.today.path);
    },
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) =>
            AppShell(navigationShell: shell, onAdd: onAdd),
        branches: [
          for (final tab in AppTab.values)
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: tab.path,
                  builder: (context, state) => switch (tab) {
                    AppTab.today => const TodayScreen(),
                    AppTab.routines => const RoutinesScreen(),
                    AppTab.projects => const ProjectsScreen(),
                    AppTab.more => const MoreScreen(),
                  },
                ),
              ],
            ),
        ],
      ),
      // Tabs until DNT-34; now pages of "Diğer" under their old paths, so
      // every link to them keeps working.
      GoRoute(
        path: calendarLocation,
        builder: (context, state) => const CalendarScreen(),
      ),
      GoRoute(
        path: statsLocation,
        builder: (context, state) => const StatsScreen(),
      ),
      GoRoute(
        path: settingsLocation,
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: advancedSettingsLocation,
        builder: (context, state) => const AdvancedSettingsScreen(),
      ),
      GoRoute(
        path: inboxLocation,
        builder: (context, state) => const InboxScreen(),
      ),
      GoRoute(
        path: timelineLocation,
        builder: (context, state) => const TimelineScreen(),
      ),
      GoRoute(
        path: galleryLocation,
        builder: (context, state) => const ComponentGalleryScreen(),
      ),
      GoRoute(
        path: '/projects/:id',
        builder: (context, state) =>
            ProjectDetailScreen(projectId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/projects/:id/edit',
        builder: (context, state) =>
            ProjectEditScreen(projectId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/routines/:id/run',
        builder: (context, state) =>
            RoutineRunScreen(routineId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/routines/:id',
        builder: (context, state) =>
            RoutineEditScreen(routineId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: themeGalleryLocation,
        builder: (context, state) => const ThemeGalleryScreen(),
      ),
      GoRoute(
        path: achievementsLocation,
        builder: (context, state) => const AchievementsScreen(),
      ),
      GoRoute(
        path: weeklyLocation,
        builder: (context, state) => const WeeklyScreen(),
      ),
      GoRoute(
        path: planLocation,
        builder: (context, state) => PlanScreen(
          tomorrow: switch (state.uri.queryParameters['day']) {
            'tomorrow' => true,
            'today' => false,
            _ => null,
          },
        ),
      ),
      GoRoute(
        path: carryoverLocation,
        builder: (context, state) => const CarryoverScreen(),
      ),
      GoRoute(
        path: '/import',
        builder: (context, state) =>
            BulkImportScreen(projectId: state.uri.queryParameters['project']),
      ),
      GoRoute(path: '/timer', builder: (context, state) => const TimerScreen()),
      GoRoute(
        path: onboardingLocation,
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: batteryGuideLocation,
        builder: (context, state) => const BatteryGuideScreen(),
      ),
      GoRoute(
        path: backupLocation,
        builder: (context, state) => const BackupScreen(),
      ),
      GoRoute(
        path: logsLocation,
        builder: (context, state) => const LogsScreen(),
      ),
      GoRoute(
        path: budgetLocation,
        builder: (context, state) => const BudgetScreen(),
      ),
      GoRoute(
        path: lockedDaysLocation,
        builder: (context, state) => const LockedDaysScreen(),
      ),
      GoRoute(
        path: searchLocation,
        builder: (context, state) => const SearchScreen(),
      ),
      GoRoute(
        path: logbookLocation,
        builder: (context, state) => const LogbookScreen(),
      ),
      GoRoute(
        path: trashLocation,
        builder: (context, state) => const TrashScreen(),
      ),
      GoRoute(
        path: suggestLocation,
        builder: (context, state) => const SuggestScreen(),
      ),
      GoRoute(
        path: '/attachment/:id',
        builder: (context, state) =>
            AttachmentViewerScreen(attachmentId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/task/:id',
        builder: (context, state) => TaskDetailScreen(
          taskId: state.pathParameters['id']!,
          openChecklist: state.uri.queryParameters['open'] == 'checklist',
        ),
      ),
    ],
  );
}

/// The app router. `keepAlive` so tab stacks survive rebuilds of the app.
@Riverpod(keepAlive: true)
GoRouter appRouter(Ref ref) {
  final router = buildRouter(logger: ref.watch(appLoggerProvider));
  ref.onDispose(router.dispose);
  return router;
}
