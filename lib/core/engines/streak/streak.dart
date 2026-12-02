// A value object with final fields; the lint only wants `@immutable`, which
// would need an extra package (meta) for no gain.
// ignore_for_file: avoid_equals_and_hash_code_on_mutable_classes

import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/engines/recurrence/recurrence.dart';
import 'package:task_flow/core/engines/recurrence/recurrence_rule.dart';

/// How many days back the streak looks at most.
const streakLookbackDays = 400;

/// The default number of missed days per ISO week that do not break a
/// streak (ENGINES §7, DESIGN §5).
const defaultAllowedMisses = 1;

/// A routine's streak (ENGINES §7). [weekly] streaks count weeks
/// (`times_per_week` routines); the others count done days.
final class StreakResult {
  const new({required this.current, required this.best, this.weekly = false});

  final int current;
  final int best;
  final bool weekly;

  @override
  bool operator ==(Object other) =>
      other is StreakResult &&
      other.current == current &&
      other.best == best &&
      other.weekly == weekly;

  @override
  int get hashCode => Object.hash(current, best, weekly);

  @override
  String toString() => 'StreakResult($current, best $best, weekly $weekly)';
}

LogicalDate _weekStart(LogicalDate date) => date.addDays(1 - date.weekday);

LogicalDate _windowStart(RoutineSchedule routine, LogicalDate today) {
  final earliest = today.addDays(-streakLookbackDays);
  return routine.startDate.isBefore(earliest) ? earliest : routine.startDate;
}

/// Whether [day] counts for the routine: scheduled, not paused, not locked
/// (unless the routine continues on locked days). Carry over does not
/// matter here: a streak is about the days the rule names.
bool _counts(
  RoutineSchedule routine,
  LogicalDate day,
  Iterable<PauseSpan> pauses,
  Set<LogicalDate> lockedDays,
) {
  if (!isScheduled(routine.rule, routine.startDate, routine.endDate, day)) {
    return false;
  }
  if (pauses.any((p) => p.contains(day))) return false;
  return routine.continueOnLocked || !lockedDays.contains(day);
}

/// The streak of [routine] up to [today] (ENGINES §7).
///
/// Day by day: `done` adds one; `not_needed`, days without a due date,
/// paused or locked days and today while still open are neutral;
/// `skipped`, `missed` and past due days nobody closed are misses. In every
/// ISO week the first [allowedMisses] misses are forgiven; the next one
/// ends the streak. `times_per_week` routines count whole weeks instead: a
/// finished week with enough `done` days adds one, a short one ends the
/// streak (a week with a paused or locked day, and the week of the start
/// date, that is still short stays neutral).
StreakResult computeStreak(
  RoutineSchedule routine, {
  required LogicalDate today,
  Map<LogicalDate, RoutineOutcome> logs = const {},
  Iterable<PauseSpan> pauses = const [],
  Set<LogicalDate> lockedDays = const {},
  int allowedMisses = defaultAllowedMisses,
}) {
  if (routine.rule.type == RuleType.timesPerWeek) {
    return _weeklyStreak(routine, today, logs, pauses, lockedDays);
  }
  var current = 0;
  var best = 0;
  final missesInWeek = <LogicalDate, int>{};
  final end = routine.endDate != null && routine.endDate!.isBefore(today)
      ? routine.endDate!
      : today;
  for (
    var day = _windowStart(routine, today);
    !day.isAfter(end);
    day = day.addDays(1)
  ) {
    if (!_counts(routine, day, pauses, lockedDays)) continue;
    final outcome = logs[day];
    switch (outcome) {
      case RoutineOutcome.done:
        current++;
        if (current > best) best = current;
      case RoutineOutcome.notNeeded:
        break;
      case RoutineOutcome.skipped || RoutineOutcome.missed:
        current = _miss(missesInWeek, day, current, allowedMisses);
      case null:
        if (day.isBefore(today)) {
          current = _miss(missesInWeek, day, current, allowedMisses);
        }
    }
  }
  return StreakResult(current: current, best: best);
}

int _miss(
  Map<LogicalDate, int> missesInWeek,
  LogicalDate day,
  int current,
  int allowedMisses,
) {
  final week = _weekStart(day);
  final count = (missesInWeek[week] ?? 0) + 1;
  missesInWeek[week] = count;
  return count > allowedMisses ? 0 : current;
}

StreakResult _weeklyStreak(
  RoutineSchedule routine,
  LogicalDate today,
  Map<LogicalDate, RoutineOutcome> logs,
  Iterable<PauseSpan> pauses,
  Set<LogicalDate> lockedDays,
) {
  final target = routine.rule.value;
  final firstWeek = _weekStart(_windowStart(routine, today));
  final thisWeek = _weekStart(today);
  var current = 0;
  var best = 0;
  for (var week = firstWeek; !week.isAfter(thisWeek); week = week.addDays(7)) {
    var done = 0;
    var interrupted = false;
    for (var i = 0; i < 7; i++) {
      final day = week.addDays(i);
      if (logs[day] == RoutineOutcome.done) done++;
      if (pauses.any((p) => p.contains(day)) ||
          (!routine.continueOnLocked && lockedDays.contains(day))) {
        interrupted = true;
      }
    }
    if (done >= target) {
      current++;
      if (current > best) best = current;
    } else if (week == thisWeek) {
      // The week is still running: neither a gain nor a loss yet.
    } else if (interrupted || week == _weekStart(routine.startDate)) {
      // A week that was cut short stays neutral.
    } else {
      current = 0;
    }
  }
  return StreakResult(current: current, best: best, weekly: true);
}

/// The share of due days (weeks for `times_per_week`) in `[from, to]` that
/// were done, from 0 to 1; `null` when nothing was due. `not_needed`, paused
/// and locked days and today while still open are left out.
double? completionRate(
  RoutineSchedule routine, {
  required LogicalDate from,
  required LogicalDate to,
  required LogicalDate today,
  Map<LogicalDate, RoutineOutcome> logs = const {},
  Iterable<PauseSpan> pauses = const [],
  Set<LogicalDate> lockedDays = const {},
}) {
  var done = 0;
  var due = 0;
  if (routine.rule.type == RuleType.timesPerWeek) {
    final target = routine.rule.value;
    for (
      var week = _weekStart(from);
      !week.isAfter(to);
      week = week.addDays(7)
    ) {
      if (!week.addDays(6).isBefore(today)) continue; // not finished yet
      var count = 0;
      var counts = false;
      for (var i = 0; i < 7; i++) {
        final day = week.addDays(i);
        if (day.isBefore(from) || day.isAfter(to)) continue;
        if (_counts(routine, day, pauses, lockedDays)) counts = true;
        if (logs[day] == RoutineOutcome.done) count++;
      }
      if (!counts) continue;
      done += count > target ? target : count;
      due += target;
    }
    return due == 0 ? null : done / due;
  }
  for (var day = from; !day.isAfter(to); day = day.addDays(1)) {
    if (!_counts(routine, day, pauses, lockedDays)) continue;
    switch (logs[day]) {
      case RoutineOutcome.done:
        done++;
        due++;
      case RoutineOutcome.notNeeded:
        break;
      case RoutineOutcome.skipped || RoutineOutcome.missed:
        due++;
      case null:
        if (day.isBefore(today)) due++;
    }
  }
  return due == 0 ? null : done / due;
}
