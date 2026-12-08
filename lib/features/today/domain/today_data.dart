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
