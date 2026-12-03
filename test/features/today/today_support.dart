import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Size;
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/clock/today_provider.dart';
import 'package:task_flow/features/projects/domain/project.dart';
import 'package:task_flow/features/routines/data/routine_log_repository.dart';
import 'package:task_flow/features/routines/data/routine_repository.dart';
import 'package:task_flow/features/routines/presentation/routine_providers.dart';
import 'package:task_flow/features/tasks/data/task_repository.dart';
import 'package:task_flow/features/tasks/presentation/task_providers.dart';
import 'package:task_flow/features/today/presentation/today_providers.dart';

import '../projects/projects_support.dart';

/// The test clock's "today" (see `AppHarness`): Tuesday 2026-12-01.
final LogicalDate testDay = LogicalDate(2026, 12, 1);

/// The Bugün tab under test: seeded in real async time while no page with
/// live queries is open, then shown.
class TodayApp {
  const new _(this.app);

  final ProjectsApp app;

  WidgetTester get tester => app.tester;

  /// The location of the screen on top, pushed pages included.
  String get topLocation =>
      app.router.routerDelegate.currentConfiguration.last.matchedLocation;

  TaskRepository get tasks => app.container.read(taskRepositoryProvider);

  RoutineRepository get routines =>
      app.container.read(routineRepositoryProvider);

  RoutineLogRepository get logs =>
      app.container.read(routineLogRepositoryProvider);

  static Future<TodayApp> open(
    WidgetTester tester, {
    Future<void> Function(TodayApp app)? seed,
    String location = '/today',
    Size size = const Size(400, 800),
    String theme = 'sade',
    bool dark = false,
    double textScale = 1,
    List<Override> extraOverrides = const [],
  }) async {
    final app = await ProjectsApp.launch(
      tester,
      location: neutralLocation,
      size: size,
      theme: theme,
      dark: dark,
      textScale: textScale,
      extraOverrides: extraOverrides,
    );
    final today = TodayApp._(app);
    if (seed != null) await app.run(() => seed(today));
    app.router.go(location);
    await tester.pumpAndSettle();
    return today;
  }

  Future<Project> project(
    String name, {
    ProjectType type = ProjectType.sequential,
    ProjectStatus? status,
    PoolPick? pick,
  }) async {
    final created = await app.repo.create(
      name: name,
      type: type,
      poolPick: pick,
    );
    if (status != null && status != ProjectStatus.active) {
      await app.repo.setStatus(created.id, status);
    }
    return created;
  }

  Future<void> refreshDay() async {
    app.container.invalidate(todayProvider);
    await tester.pumpAndSettle();
  }

  Future<List<String>> missedDays(String routineId) async {
    final all = await app.run(
      () => logs.getFor(routineId, from: testDay.addDays(-30)),
    );
    return [
      for (final log in all)
        if (log.outcome.name == 'missed') log.date.toIso(),
    ]..sort();
  }

  Future<void> closeRun() =>
      app.run(() => app.container.read(dayCloseServiceProvider).run(testDay));
}
