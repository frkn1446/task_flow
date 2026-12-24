import 'package:task_flow/core/engines/timer/timer.dart';
import 'package:task_flow/features/projects/data/project_repository.dart';
import 'package:task_flow/features/routines/data/routine_repository.dart';
import 'package:task_flow/features/routines/domain/routine_entries.dart';
import 'package:task_flow/features/tasks/data/task_repository.dart';
import 'package:task_flow/features/timer/domain/timer_target_info.dart';

/// Looks up the title of what a timer runs on.
class TimerTargetResolver {
  const new({
    required this.tasks,
    required this.projects,
    required this.routines,
  });

  final TaskRepository tasks;
  final ProjectRepository projects;
  final RoutineRepository routines;

  /// The estimate of a stepped routine is that of the steps of [weekday].
  /// `null` when the target is free or no longer exists.
  Future<TimerTargetInfo?> resolve(
    TimerTargetType type,
    String? targetId, {
    required int weekday,
  }) async {
    if (targetId == null) return null;
    switch (type) {
      case TimerTargetType.free:
        return null;
      case TimerTargetType.task:
        final task = await tasks.get(targetId);
        if (task == null) return null;
        final projectId = task.projectId;
        final project = projectId == null
            ? null
            : await projects.get(projectId);
        return TimerTargetInfo(
          title: task.title,
          subtitle: project?.name,
          estimateMin: task.estimateMin,
        );
      case TimerTargetType.routine:
        final routine = await routines.get(targetId);
        return routine == null
            ? null
            : TimerTargetInfo(
                title: routine.title,
                estimateMin: routineMinutes(
                  routine,
                  await routines.getSteps(routine.id),
                  weekday: weekday,
                ),
              );
      case TimerTargetType.routineStep:
        final step = await routines.getStep(targetId);
        if (step == null) return null;
        final routine = await routines.get(step.routineId);
        final seconds = step.durationSec;
        return TimerTargetInfo(
          title: step.title,
          subtitle: routine?.title,
          estimateMin: seconds == null ? null : (seconds / 60).ceil(),
        );
    }
  }
}
