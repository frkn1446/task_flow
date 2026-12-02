import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/app/router.dart';
import 'package:task_flow/core/clock/clock.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/db/db.dart';
import 'package:task_flow/core/engines/recurrence/recurrence.dart';
import 'package:task_flow/core/engines/recurrence/recurrence_rule.dart';
import 'package:task_flow/core/ids/ids.dart';
import 'package:task_flow/features/routines/data/routine_log_repository.dart';
import 'package:task_flow/features/routines/data/routine_repository.dart';
import 'package:task_flow/features/routines/data/workout_set_log_repository.dart';
import 'package:task_flow/features/routines/domain/routine.dart';
import 'package:task_flow/features/routines/presentation/routine_providers.dart';
import 'package:task_flow/features/tasks/data/task_repository.dart';

/// Routines for the screenshots and goldens: a streak of a single job, a
/// morning chain with five steps (the executor's subject), a check item
/// already closed, a weekly workout, a times-per-week routine and a monthly
/// job. Today is the fixed clock's 2026-12-01 (a Tuesday).
Future<String> seedRoutines(AppDatabase db, Clock clock) async {
  final ids = UuidV7Generator(clock);
  Future<String> device() async => 'device-1';
  final routines = RoutineRepository(db, clock, ids, device);
  final logs = RoutineLogRepository(db, clock, ids, device);
  final today = LogicalDate(2026, 12, 1);
  final start = today.addDays(-30);

  final water = await routines.create(
    title: 'Su iç',
    kind: RoutineKind.single,
    startDate: start,
    estimateMin: 2,
    color: 1,
  );
  for (var back = 1; back <= 4; back++) {
    await logs.setOutcome(water.id, today.addDays(-back), RoutineOutcome.done);
  }

  final morning = await routines.create(
    title: 'Sabah rutini',
    kind: RoutineKind.chain,
    startDate: start,
    timeMode: TimeMode.dayPart,
    dayPart: DayPart.morning,
    color: 2,
  );
  for (final (title, seconds) in [
    ('Yatağı topla', 120),
    ('Yüzünü yıka', 180),
    ('Bir bardak su iç', 60),
    ('Dişlerini fırçala', 180),
    ('Günün planına bak', 300),
  ]) {
    await routines.addStep(morning.id, title: title, durationSec: seconds);
  }

  final vitamin = await routines.create(
    title: 'Vitamin',
    kind: RoutineKind.check,
    startDate: start,
    timeMode: TimeMode.exact,
    exactTime: 8 * 60 + 30,
    estimateMin: 1,
  );
  await logs.setOutcome(vitamin.id, today, RoutineOutcome.notNeeded);

  await routines.create(
    title: 'Spor — tam vücut',
    kind: RoutineKind.workout,
    startDate: start,
    rule: RecurrenceRule.weekly([1, 3, 5]),
    timeMode: TimeMode.dayPart,
    dayPart: DayPart.evening,
    color: 3,
  );
  await routines.create(
    title: 'Koşu',
    kind: RoutineKind.single,
    startDate: start,
    rule: RecurrenceRule.timesPerWeek(3),
    estimateMin: 30,
  );
  await routines.create(
    title: 'Kira öde',
    kind: RoutineKind.check,
    startDate: start,
    rule: RecurrenceRule.monthlyDay(5),
  );
  return morning.id;
}

/// Shows the Rutinler view in every cell of pumpScreens and, for the
/// cells in [runCells], opens the executor of the morning chain instead.
Future<void> showRoutineScreens(
  WidgetTester tester, {
  Set<int> runCells = const {},
}) async {
  final containers = [
    for (final element in find.byType(MaterialApp).evaluate())
      ProviderScope.containerOf(element),
  ];
  // First the list cells (every tab is still on screen, so the index is the
  // cell), then the executor cells.
  final tabs = find.text('Rutinler');
  for (var i = 0; i < containers.length; i++) {
    if (runCells.contains(i)) continue;
    await tester.tap(tabs.at(i));
    await tester.pumpAndSettle();
  }
  for (final i in runCells) {
    final id = (await tester.runAsync(
      () => containers[i]
          .read(routineRepositoryProvider)
          .getAll()
          .then((all) => all.firstWhere((r) => r.title == 'Sabah rutini').id),
    ))!;
    containers[i].read(appRouterProvider).go('/routines/$id/run');
    await tester.pumpAndSettle();
  }
}

/// Gives the workout of [seedRoutines] its exercises, last week's sets and
/// one set done today (the executor's subject in the workout goldens).
/// Returns the routine id.
Future<String> seedWorkout(AppDatabase db, Clock clock) async {
  final ids = UuidV7Generator(clock);
  Future<String> device() async => 'device-1';
  final routines = RoutineRepository(db, clock, ids, device);
  final sets = WorkoutSetLogRepository(db, clock, ids, device);
  final workout = (await routines.getAll()).firstWhere(
    (r) => r.kind == RoutineKind.workout,
  );
  final bench = await routines.addStep(
    workout.id,
    title: 'Bench press',
    sets: 3,
    reps: 10,
    weight: 40,
    restSec: 90,
  );
  await routines.addStep(
    workout.id,
    title: 'Squat',
    sets: 4,
    reps: 8,
    weight: 60,
    restSec: 120,
  );
  final today = LogicalDate(2026, 12, 1);
  for (final (i, reps, kg) in [(1, 10, 37.5), (2, 9, 37.5), (3, 8, 37.5)]) {
    await sets.record(
      routineId: workout.id,
      stepId: bench.id,
      date: today.addDays(-5),
      setIndex: i,
      reps: reps,
      weight: kg,
    );
  }
  await sets.record(
    routineId: workout.id,
    stepId: bench.id,
    date: today,
    setIndex: 1,
    reps: 10,
    weight: 40,
  );
  return workout.id;
}

/// Opens the executor of the workout in every cell of pumpScreens.
Future<void> showWorkoutRun(WidgetTester tester) async {
  final containers = [
    for (final element in find.byType(MaterialApp).evaluate())
      ProviderScope.containerOf(element),
  ];
  for (final container in containers) {
    final id = (await tester.runAsync(
      () => container
          .read(routineRepositoryProvider)
          .getAll()
          .then(
            (all) => all.firstWhere((r) => r.kind == RoutineKind.workout).id,
          ),
    ))!;
    container.read(appRouterProvider).go('/routines/$id/run');
  }
  await tester.pumpAndSettle();
}

/// Adds to the sample day what Bugün shows besides routines and projects:
/// Inbox tasks planned for today (one with a passed deadline) and a task
/// done today. Today is the fixed clock's 2026-12-01.
Future<void> seedTodayExtras(AppDatabase db, Clock clock) async {
  final ids = UuidV7Generator(clock);
  Future<String> device() async => 'device-1';
  final tasks = TaskRepository(db, clock, ids, device);
  final today = LogicalDate(2026, 12, 1);
  await tasks.create(
    title: 'Faturayı öde',
    plannedDate: today,
    estimateMin: 10,
    deadline: today.addDays(-2),
  );
  await tasks.create(title: 'Kitabı iade et', plannedDate: today);
  final done = await tasks.create(title: 'Postaya git');
  await tasks.complete(done.id);
}
