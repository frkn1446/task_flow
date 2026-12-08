import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:task_flow/core/clock/clock_providers.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/clock/today_provider.dart';
import 'package:task_flow/core/db/app_meta_store.dart';
import 'package:task_flow/core/db/db_providers.dart';
import 'package:task_flow/core/engines/day_boundary/day_boundary.dart';
import 'package:task_flow/core/engines/pace/pace.dart';
import 'package:task_flow/core/engines/stats/stats.dart';
import 'package:task_flow/core/engines/timer/timer.dart';
import 'package:task_flow/core/settings/settings.dart';
import 'package:task_flow/features/locked_days/presentation/locked_day_providers.dart';
import 'package:task_flow/features/pace/data/progress_log_repository.dart';
import 'package:task_flow/features/pace/domain/progress_log.dart';
import 'package:task_flow/features/projects/domain/project.dart';
import 'package:task_flow/features/projects/presentation/project_providers.dart';
import 'package:task_flow/features/tasks/domain/task.dart';
import 'package:task_flow/features/timer/presentation/timer_providers.dart';

part 'pace_providers.g.dart';

@Riverpod(keepAlive: true)
ProgressLogRepository progressLogRepository(Ref ref) {
  final db = ref.watch(appDatabaseProvider);
  final meta = AppMetaStore(db);
  return ProgressLogRepository(
    db,
    ref.watch(clockProvider),
    ref.watch(idGeneratorProvider),
    () async => await meta.get(AppMetaKeys.deviceId) ?? 'unknown-device',
  );
}

/// The logs of one project, live.
@riverpod
Stream<List<ProgressLog>> projectProgress(Ref ref, String projectId) =>
    ref.watch(progressLogRepositoryProvider).watchFor('project', projectId);

Future<double?> _learnedMinutes(Ref ref, List<ProgressLog> logs) async {
  final repo = ref.watch(timerRepositoryProvider);
  final samples = <({double minutes, double amount})>[];
  for (final l in logs) {
    final id = l.sessionId;
    if (id == null) continue;
    final session = await repo.get(id);
    if (session == null) continue;
    samples.add((
      minutes: elapsedMs(session.session, 0) / minuteMs,
      amount: l.amount,
    ));
  }
  return learnMinutesPerUnit(samples);
}

/// Minutes per unit learned from the sessions progress was entered for.
@riverpod
Future<double?> projectMinutesPerUnit(Ref ref, String projectId) =>
    _learnedMinutes(
      ref,
      ref.watch(projectProgressProvider(projectId)).value ?? const [],
    );

/// The logical day something stored at [instant] was made on.
LogicalDate _dayOf(Ref ref, DateTime instant) => logicalDateOfInstant(
  instant,
  dayStartMinutes: ref.watch(settingProvider(AppSettings.dayStart)),
);

/// The pace of a project with a target and a deadline, else `null`.
@riverpod
PaceResult? projectPace(Ref ref, Project project) {
  final total = project.targetTotal;
  final deadline = project.deadline;
  if (total == null || total <= 0 || deadline == null) return null;
  final logs = ref.watch(projectProgressProvider(project.id)).value ?? const [];
  final perUnit = ref.watch(projectMinutesPerUnitProvider(project.id)).value;
  return computePace(
    total: total,
    start: _dayOf(ref, project.createdAt),
    deadline: deadline,
    today: ref.watch(todayProvider),
    logs: [for (final l in logs) PaceLog(date: l.date, amount: l.amount)],
    locks: ref.watch(lockedRangesProvider),
    minutesPerUnit: perUnit,
  );
}

/// The logs of one task, live.
@riverpod
Stream<List<ProgressLog>> taskProgress(Ref ref, String taskId) =>
    ref.watch(progressLogRepositoryProvider).watchFor('task', taskId);

/// Minutes per unit learned from the sessions of a task.
@riverpod
Future<double?> taskMinutesPerUnit(Ref ref, String taskId) => _learnedMinutes(
  ref,
  ref.watch(taskProgressProvider(taskId)).value ?? const [],
);

/// The pace of a task with a target and a deadline (DNT-29): starts the
/// day the target was entered; without a deadline there is no pace.
@riverpod
PaceResult? taskPace(Ref ref, Task task) {
  final total = task.targetTotal;
  final deadline = task.deadline;
  if (total == null || total <= 0 || deadline == null) return null;
  final logs = ref.watch(taskProgressProvider(task.id)).value ?? const [];
  final perUnit = ref.watch(taskMinutesPerUnitProvider(task.id)).value;
  return computePace(
    total: total,
    start: task.targetStart ?? _dayOf(ref, task.createdAt),
    deadline: deadline,
    today: ref.watch(todayProvider),
    logs: [for (final l in logs) PaceLog(date: l.date, amount: l.amount)],
    locks: ref.watch(lockedRangesProvider),
    minutesPerUnit: perUnit,
  );
}

/// Expected against real progress of a project day by day (statistics,
/// ROADMAP 3.3.3); empty without a target and a deadline.
@riverpod
List<PacePoint> projectPaceSeries(Ref ref, Project project) {
  final total = project.targetTotal;
  final deadline = project.deadline;
  if (total == null || total <= 0 || deadline == null) return const [];
  final logs = ref.watch(projectProgressProvider(project.id)).value ?? const [];
  return paceSeries(
    total: total,
    start: _dayOf(ref, project.createdAt),
    deadline: deadline,
    today: ref.watch(todayProvider),
    logs: [for (final l in logs) (date: l.date, amount: l.amount)],
  );
}
