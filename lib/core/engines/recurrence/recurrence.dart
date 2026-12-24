// Value objects with final fields; the lint only wants `@immutable`, which
// would need an extra package (meta) for no gain.
// ignore_for_file: avoid_equals_and_hash_code_on_mutable_classes

import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/engines/recurrence/recurrence_rule.dart';

/// The explicit result of a routine on one day (DATA_MODEL
/// `routine_logs.outcome`, ENGINES §7). A day without an entry is open.
enum RoutineOutcome {
  done,

  /// A check item that did not need doing (neutral for streaks).
  notNeeded,
  skipped,

  /// Written at day close for a due day nobody closed.
  missed,
}

/// What the engine needs to know about a routine's schedule (ENGINES §2).
final class RoutineSchedule {
  const new({
    required this.rule,
    required this.startDate,
    this.endDate,
    this.carryOver = false,
    this.continueOnLocked = false,
  });

  final RecurrenceRule rule;
  final LogicalDate startDate;
  final LogicalDate? endDate;

  /// An open due day shows again on the following days.
  final bool carryOver;

  /// The routine also shows on locked days.
  final bool continueOnLocked;
}

/// A paused stretch, both ends included (`routine_pauses`).
final class PauseSpan {
  const new(this.start, this.end);

  final LogicalDate start;
  final LogicalDate end;

  bool contains(LogicalDate date) =>
      !date.isBefore(start) && !date.isAfter(end);
}

/// Whether and why a routine shows on a day.
enum DueState {
  notDue,
  due,

  /// Open from an earlier due day (the "from yesterday" label).
  carried,
}

/// The answer of [isDue].
final class DueResult {
  const new(this.state, [this.carriedFrom]);

  static const notDue = DueResult(DueState.notDue);
  static const due = DueResult(DueState.due);

  final DueState state;

  /// The due day the routine was left open on; only set when `carried`.
  final LogicalDate? carriedFrom;

  bool get isShown => state != DueState.notDue;

  @override
  bool operator ==(Object other) =>
      other is DueResult &&
      other.state == state &&
      other.carriedFrom == carriedFrom;

  @override
  int get hashCode => Object.hash(state, carriedFrom);

  @override
  String toString() => 'DueResult($state, $carriedFrom)';
}

/// How far back a carried-over day is looked for (a monthly routine's
/// previous day is up to 31 days away).
const _carryLookbackDays = 366;

/// How far ahead [nextOccurrences] searches.
const _searchLimitDays = 3660;

/// Whether the rule has [date] as a day, ignoring pauses and locks
/// (ENGINES §2). `times_per_week` has no fixed day: every day in range
/// counts.
bool isScheduled(
  RecurrenceRule rule,
  LogicalDate startDate,
  LogicalDate? endDate,
  LogicalDate date,
) {
  if (date.isBefore(startDate)) return false;
  if (endDate != null && date.isAfter(endDate)) return false;
  return switch (rule.type) {
    RuleType.daily || RuleType.timesPerWeek => true,
    RuleType.weekdays => date.weekday <= 5,
    RuleType.weekends => date.weekday >= 6,
    RuleType.weekly => rule.days.contains(date.weekday),
    RuleType.everyNDays => date.daysSince(startDate) % rule.n == 0,
    RuleType.monthlyDay =>
      date.day ==
          (rule.value < _daysInMonth(date) ? rule.value : _daysInMonth(date)),
  };
}

int _daysInMonth(LogicalDate date) =>
    DateTime.utc(date.year, date.month + 1, 0).day;

LogicalDate _weekStart(LogicalDate date) => date.addDays(1 - date.weekday);

/// Whether the routine shows on [date] (ENGINES §2): inside its dates, not
/// paused, not locked (unless it continues on locked days), and either
/// scheduled or carried over from an open earlier day.
///
/// [logs] holds the explicit results by day. A day with an entry (any
/// outcome) is closed. [lockedDays] are the locked days.
DueResult isDue(
  RoutineSchedule routine,
  LogicalDate date, {
  Map<LogicalDate, RoutineOutcome> logs = const {},
  Iterable<PauseSpan> pauses = const [],
  Set<LogicalDate> lockedDays = const {},
}) {
  bool shows(LogicalDate day) {
    if (!isScheduled(routine.rule, routine.startDate, routine.endDate, day)) {
      return false;
    }
    if (pauses.any((p) => p.contains(day))) return false;
    return routine.continueOnLocked || !lockedDays.contains(day);
  }

  if (routine.rule.type == RuleType.timesPerWeek) {
    if (!shows(date) || logs.containsKey(date)) return DueResult.notDue;
    final monday = _weekStart(date);
    var done = 0;
    for (var i = 0; i < 7; i++) {
      if (logs[monday.addDays(i)] == RoutineOutcome.done) done++;
    }
    return done < routine.rule.value ? DueResult.due : DueResult.notDue;
  }

  if (shows(date)) return DueResult.due;
  if (!routine.carryOver) return DueResult.notDue;
  if (routine.endDate != null && date.isAfter(routine.endDate!)) {
    return DueResult.notDue;
  }
  for (var i = 1; i <= _carryLookbackDays; i++) {
    final day = date.addDays(-i);
    if (day.isBefore(routine.startDate)) break;
    if (!isScheduled(routine.rule, routine.startDate, routine.endDate, day)) {
      // Closed on a day in between, while it was carried over: dealt with.
      if (logs.containsKey(day)) return DueResult.notDue;
      continue;
    }
    // The previous due day: carried only when it was a real, still open day.
    return shows(day) && !logs.containsKey(day)
        ? DueResult(DueState.carried, day)
        : DueResult.notDue;
  }
  return DueResult.notDue;
}

/// The next [count] days on or after [from] the rule is scheduled (pauses
/// and locks are not considered), for the calendar and reminders. A
/// `times_per_week` rule has no fixed days and gives an empty list.
List<LogicalDate> nextOccurrences(
  RecurrenceRule rule,
  LogicalDate from,
  int count, {
  required LogicalDate startDate,
  LogicalDate? endDate,
}) {
  final result = <LogicalDate>[];
  if (rule.type == RuleType.timesPerWeek) return result;
  for (var i = 0; i < _searchLimitDays && result.length < count; i++) {
    final day = from.addDays(i);
    if (endDate != null && day.isAfter(endDate)) break;
    if (isScheduled(rule, startDate, endDate, day)) result.add(day);
  }
  return result;
}
