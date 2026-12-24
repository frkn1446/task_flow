import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/engines/budget/budget.dart';
import 'package:task_flow/core/format/format.dart';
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
    required this.budget,
    required this.minutes,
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

  /// The time of the day (ENGINES §5): for today what is left now, for
  /// another day all of it.
  final BudgetResult budget;

  /// How long each of [routines] takes on this day; `null` = not known.
  final Map<String, int?> minutes;

  /// "Kitap oku · 20 dk".
  String routineLine(RoutineEntry entry) {
    final min = minutes[entry.routine.id];
    return min == null
        ? entry.routine.title
        : '${entry.routine.title} · ${formatMinutes(Minutes(min))}';
  }

  bool get hasDeadline =>
      projectDeadlines.isNotEmpty || taskDeadlines.isNotEmpty;
}
