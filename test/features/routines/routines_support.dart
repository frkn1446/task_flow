import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/engines/recurrence/recurrence.dart';
import 'package:task_flow/core/engines/recurrence/recurrence_rule.dart';
import 'package:task_flow/features/routines/data/routine_log_repository.dart';
import 'package:task_flow/features/routines/data/routine_repository.dart';
import 'package:task_flow/features/routines/domain/routine.dart';
import 'package:task_flow/features/routines/presentation/routine_providers.dart';

import '../projects/projects_support.dart';

/// The test clock's "today" (see `AppHarness`): Tuesday 2026-12-01.
final LogicalDate testToday = LogicalDate(2026, 12, 1);

extension RoutinesTestApp on ProjectsApp {
  RoutineRepository get routines => container.read(routineRepositoryProvider);

  RoutineLogRepository get routineLogs =>
      container.read(routineLogRepositoryProvider);

  /// Creates a routine starting a month ago, so it is due from the start.
  Future<Routine> routine(
    String title, {
    RoutineKind kind = RoutineKind.single,
    RecurrenceRule rule = const RecurrenceRule.daily(),
    TimeMode timeMode = TimeMode.none,
    DayPart? dayPart,
    int? exactTime,
    int? estimateMin,
    AdvanceMode advance = AdvanceMode.manual,
    bool carry = false,
    String? projectId,
    LogicalDate? start,
  }) => run(
    () => routines.create(
      title: title,
      kind: kind,
      startDate: start ?? testToday.addDays(-30),
      rule: rule,
      timeMode: timeMode,
      dayPart: dayPart,
      exactTime: exactTime,
      estimateMin: estimateMin,
      advanceMode: advance,
      carryOver: carry,
      projectId: projectId,
    ),
  );

  /// Adds steps (title, seconds) to a chain.
  Future<void> steps(String routineId, List<(String, int?)> steps) =>
      run(() async {
        for (final (title, seconds) in steps) {
          await routines.addStep(routineId, title: title, durationSec: seconds);
        }
      });

  Future<void> outcome(
    String routineId,
    LogicalDate day,
    RoutineOutcome outcome,
  ) => run(() => routineLogs.setOutcome(routineId, day, outcome));

  Future<RoutineOutcome?> outcomeOf(String routineId, LogicalDate day) async =>
      (await run(() => routineLogs.get(routineId, day)))?.outcome;

  /// Opens the Rutinler view of the Projeler tab.
  Future<void> openRoutinesTab() async {
    await tester.tap(find.text('Rutinler').first);
    await tester.pumpAndSettle();
  }
}

/// Launches the app on the Projeler tab with the Rutinler view open.
Future<ProjectsApp> launchRoutines(
  WidgetTester tester, {
  Future<void> Function(ProjectsApp app)? seed,
  double textScale = 1,
  String theme = 'sade',
  bool dark = false,
  Size size = const Size(400, 800),
}) async {
  final app = await ProjectsApp.launch(
    tester,
    textScale: textScale,
    theme: theme,
    dark: dark,
    size: size,
  );
  if (seed != null) await seed(app);
  await app.openRoutinesTab();
  return app;
}
