import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/engines/calendar/calendar.dart';
import 'package:task_flow/features/calendar/domain/reminder.dart';
import 'package:task_flow/features/projects/domain/project.dart';
import 'package:task_flow/features/routines/domain/routine_entries.dart';
import 'package:task_flow/features/tasks/domain/task.dart';

/// How a day is locked.
enum DayLock { none, full, partial }

/// Everything the calendar shows about one day (DESIGN §3.7).
class DayInfo {
  const new({
    required this.date,
    required this.projectDeadlines,
    required this.taskDeadlines,
    required this.planned,
    required this.routines,
    required this.reminders,
    required this.lock,
    required this.plannedMin,
    required this.availableMin,
  });

  final LogicalDate date;

  /// Active projects whose deadline is this day.
  final List<Project> projectDeadlines;

  /// Open tasks whose deadline is this day.
  final List<Task> taskDeadlines;

  /// Open tasks planned for this day.
  final List<Task> planned;

  /// Routines scheduled this day.
  final List<RoutineEntry> routines;
  final List<Reminder> reminders;
  final DayLock lock;

  /// Estimated minutes of the planned tasks and the routines.
  final int plannedMin;
  final int availableMin;

  double get fill =>
      fillRatio(plannedMin: plannedMin, availableMin: availableMin);

  bool get hasDeadline =>
      projectDeadlines.isNotEmpty || taskDeadlines.isNotEmpty;
}
