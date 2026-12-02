import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/engines/today_builder/today_builder.dart';
import 'package:task_flow/features/projects/domain/project.dart';
import 'package:task_flow/features/routines/domain/routine.dart';
import 'package:task_flow/features/tasks/domain/task.dart';

/// The Today screen's data: the builder's view and the records its ids
/// point at.
final class TodayData {
  const new({
    required this.view,
    required this.tasks,
    required this.projects,
    required this.routines,
    required this.today,
  });

  final TodayView view;
  final Map<String, Task> tasks;
  final Map<String, Project> projects;
  final Map<String, Routine> routines;
  final LogicalDate today;

  /// Nothing to show in any section.
  bool get isEmpty =>
      view.routines.isEmpty &&
      view.checks.isEmpty &&
      view.projects.isEmpty &&
      view.inbox.isEmpty &&
      view.completed.isEmpty &&
      view.ifTimeAllows.taskIds.isEmpty;
}

/// The simple planned total of the day (ROADMAP 1.7.7): the estimates of the
/// open tasks (the tasks of each project block and the Inbox) plus
/// [routineMinutes] of the open routines and checks. Items without an
/// estimate count nothing; the full budget comes with phase 2.
int plannedMinutes(
  TodayView view,
  Map<String, Task> tasks,
  Map<String, int> routineMinutes,
) {
  var total = 0;
  for (final block in view.projects) {
    for (final id in block.taskIds) {
      total += tasks[id]?.estimateMin ?? 0;
    }
  }
  for (final id in view.inbox) {
    total += tasks[id]?.estimateMin ?? 0;
  }
  for (final group in view.routines) {
    for (final item in group.items) {
      total += routineMinutes[item.routineId] ?? 0;
    }
  }
  for (final item in view.checks) {
    total += routineMinutes[item.routineId] ?? 0;
  }
  return total;
}
