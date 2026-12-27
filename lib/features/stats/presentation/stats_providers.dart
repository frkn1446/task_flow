import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:task_flow/core/backup/backup.dart';
import 'package:task_flow/core/clock/clock_providers.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/clock/today_provider.dart';
import 'package:task_flow/core/engines/day_boundary/day_boundary.dart';
import 'package:task_flow/core/engines/recurrence/recurrence.dart';
import 'package:task_flow/core/engines/stats/stats.dart';
import 'package:task_flow/core/engines/timer/timer.dart';
import 'package:task_flow/core/settings/settings.dart';
import 'package:task_flow/features/projects/domain/project.dart';
import 'package:task_flow/features/projects/presentation/project_providers.dart';
import 'package:task_flow/features/routines/domain/routine.dart';
import 'package:task_flow/features/routines/domain/routine_log.dart';
import 'package:task_flow/features/routines/presentation/routine_entries_provider.dart';
import 'package:task_flow/features/tasks/domain/task.dart';
import 'package:task_flow/features/tasks/presentation/task_providers.dart';
import 'package:task_flow/features/timer/presentation/timer_providers.dart';

part 'stats_providers.g.dart';

/// The chosen period (default: the last 7 days).
@riverpod
class StatsPeriodChoice extends _$StatsPeriodChoice {
  @override
  StatsPeriod build() => StatsPeriod.week;

  /// Picks [value].
  // ignore: use_setters_to_change_properties -- a Notifier method.
  void set(StatsPeriod value) => state = value;
}

/// The chosen project filter (`null` = all projects).
@riverpod
class StatsProjectChoice extends _$StatsProjectChoice {
  @override
  String? build() => null;

  /// Picks [value].
  // ignore: use_setters_to_change_properties -- a Notifier method.
  void set(String? value) => state = value;
}

@riverpod
StatsRange statsRangeNow(Ref ref) =>
    statsRange(ref.watch(statsPeriodChoiceProvider), ref.watch(todayProvider));

/// Every finished session as the statistics see it (project resolved from
/// the task, routine or project it ran on).
@riverpod
List<StatSession> statSessions(Ref ref) {
  final records = ref.watch(finishedSessionsProvider).value ?? const [];
  final tasks = {
    for (final t in ref.watch(allTasksProvider).value ?? const <Task>[])
      t.id: t,
  };
  final routines = {
    for (final e in ref.watch(routineEntriesProvider)) e.routine.id: e.routine,
  };
  final nowMs = ref.watch(clockProvider).now().toUtc().millisecondsSinceEpoch;
  return [
    for (final r in records)
      StatSession(
        date: r.date,
        startHour: DateTime.fromMillisecondsSinceEpoch(r.session.startedAt)
            .hour,
        minutes: (elapsedMs(r.session, nowMs) / minuteMs).round(),
        projectId: switch (r.targetType) {
          TimerTargetType.task => tasks[r.targetId]?.projectId,
          TimerTargetType.routine => routines[r.targetId]?.projectId,
          _ => null,
        },
      ),
  ];
}

/// The tasks done, with the time tracked on each.
@riverpod
List<StatTask> statTasks(Ref ref) {
  final records = ref.watch(finishedSessionsProvider).value ?? const [];
  final nowMs = ref.watch(clockProvider).now().toUtc().millisecondsSinceEpoch;
  final dayStart = ref.watch(settingProvider(AppSettings.dayStart));
  final minutes = <String, int>{};
  for (final r in records) {
    if (r.targetType == TimerTargetType.task && r.targetId != null) {
      minutes[r.targetId!] =
          (minutes[r.targetId!] ?? 0) +
          (elapsedMs(r.session, nowMs) / minuteMs).round();
    }
  }
  return [
    for (final t in ref.watch(allTasksProvider).value ?? const <Task>[])
      if (t.isDone && t.doneAt != null)
        StatTask(
          doneOn: logicalDateOfInstant(t.doneAt!, dayStartMinutes: dayStart),
          actualMin: minutes[t.id] ?? 0,
          projectId: t.projectId,
          estimateMin: t.estimateMin,
        ),
  ];
}

@riverpod
Overview statsOverview(Ref ref) => overview(
  range: ref.watch(statsRangeNowProvider),
  tasks: ref.watch(statTasksProvider),
  sessions: ref.watch(statSessionsProvider),
  projectId: ref.watch(statsProjectChoiceProvider),
);

@riverpod
Accuracy statsAccuracy(Ref ref) => estimateAccuracy(
  range: ref.watch(statsRangeNowProvider),
  tasks: ref.watch(statTasksProvider),
  projectId: ref.watch(statsProjectChoiceProvider),
);

@riverpod
List<({String? projectId, int minutes})> statsProjectTimes(Ref ref) =>
    projectTimes(
      range: ref.watch(statsRangeNowProvider),
      sessions: ref.watch(statSessionsProvider),
    );

@riverpod
List<RoutineRate> statsRoutineRates(Ref ref) => routineRates(
  range: ref.watch(statsRangeNowProvider),
  results: [
    for (final l
        in ref.watch(routineLogsProvider).value ?? const <RoutineLog>[])
      (routineId: l.routineId, date: l.date, outcome: l.outcome),
  ],
);

/// Active projects that have a pace target, for the pace charts.
@riverpod
List<String> statsPaceProjects(Ref ref) => [
  for (final p in ref.watch(projectsProvider).value ?? const <Project>[])
    if (p.status == ProjectStatus.active &&
        p.targetTotal != null &&
        p.deadline != null)
      p.id,
];

@riverpod
List<List<int>> statsHeat(Ref ref) => hourHeat(
  range: ref.watch(statsRangeNowProvider),
  sessions: ref.watch(statSessionsProvider),
);

@riverpod
({Overview current, Overview previous}) statsWeekCompare(Ref ref) =>
    weekCompare(
      today: ref.watch(todayProvider),
      tasks: ref.watch(statTasksProvider),
      sessions: ref.watch(statSessionsProvider),
      projectId: ref.watch(statsProjectChoiceProvider),
    );

@riverpod
List<Postponed> statsPostponed(Ref ref) => topPostponed([
  for (final t in ref.watch(activeTasksProvider))
    if (t.isOpen) (id: t.id, title: t.title, count: t.postponeCount),
]);

/// "About every N days" of each check item, by routine id (ROADMAP 3.4.4).
@riverpod
Map<String, double> statsCheckIntervals(Ref ref) {
  final checks = {
    for (final e in ref.watch(routineEntriesProvider))
      if (e.routine.kind == RoutineKind.check) e.routine.id,
  };
  final byRoutine = <String, List<LogicalDate>>{};
  for (final l
      in ref.watch(routineLogsProvider).value ?? const <RoutineLog>[]) {
    if (checks.contains(l.routineId) && l.outcome == RoutineOutcome.done) {
      byRoutine.putIfAbsent(l.routineId, () => []).add(l.date);
    }
  }
  return {
    for (final e in byRoutine.entries)
      if (averageIntervalDays(e.value) case final double days) e.key: days,
  };
}

/// The statistics as CSV text (ROADMAP 3.4.5).
@riverpod
String statsCsv(Ref ref) => csvText(
  const ['date', 'completed', 'focus_min'],
  statsCsvRows(
    range: ref.watch(statsRangeNowProvider),
    tasks: ref.watch(statTasksProvider),
    sessions: ref.watch(statSessionsProvider),
    projectId: ref.watch(statsProjectChoiceProvider),
  ),
);
