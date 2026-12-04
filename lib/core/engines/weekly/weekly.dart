import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/engines/calendar/calendar.dart';
import 'package:task_flow/core/engines/recurrence/recurrence.dart';

/// The week a review looks at: Monday to Sunday.
final class ReviewWeek {
  const new({required this.start, required this.end});

  final LogicalDate start;
  final LogicalDate end;

  List<LogicalDate> get days => [for (var i = 0; i < 7; i++) start.addDays(i)];

  bool contains(LogicalDate day) => !day.isBefore(start) && !day.isAfter(end);
}

/// The week to review: on a Sunday the week that is ending, else the last
/// full week (ROADMAP 2.7.1).
ReviewWeek reviewedWeek(LogicalDate today) {
  final monday = today.weekday == DateTime.sunday
      ? weekStart(today)
      : weekStart(today).addDays(-7);
  return ReviewWeek(start: monday, end: monday.addDays(6));
}

/// The numbers of a reviewed week.
final class WeekSummary {
  const new({
    required this.completedTasks,
    required this.focusMinutes,
    required this.focusPerDay,
    required this.routinesDone,
    required this.routinesTotal,
  });

  final int completedTasks;
  final int focusMinutes;

  /// Focus minutes of the seven days, Monday first.
  final List<int> focusPerDay;
  final int routinesDone;

  /// Closed routine days that count: done, skipped and missed ("not needed"
  /// days are left out, like in the completion rate of ENGINES §7).
  final int routinesTotal;

  /// Done over counted routine days; `null` when none counted.
  double? get routineRate =>
      routinesTotal == 0 ? null : routinesDone / routinesTotal;
}

/// Sums the facts that fall into [week] (ROADMAP 2.7.1).
WeekSummary summarizeWeek({
  required ReviewWeek week,
  required Iterable<LogicalDate> completedOn,
  required Map<LogicalDate, int> focusByDay,
  required Iterable<({LogicalDate date, RoutineOutcome outcome})> routines,
}) {
  final perDay = [for (final d in week.days) focusByDay[d] ?? 0];
  var done = 0;
  var total = 0;
  for (final r in routines) {
    if (!week.contains(r.date)) continue;
    if (r.outcome == RoutineOutcome.notNeeded) continue;
    total++;
    if (r.outcome == RoutineOutcome.done) done++;
  }
  return WeekSummary(
    completedTasks: completedOn.where(week.contains).length,
    focusMinutes: perDay.fold(0, (a, b) => a + b),
    focusPerDay: perDay,
    routinesDone: done,
    routinesTotal: total,
  );
}
