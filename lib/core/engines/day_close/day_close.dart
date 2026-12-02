// Value objects with final fields; the lint only wants `@immutable`, which
// would need an extra package (meta) for no gain.
// ignore_for_file: avoid_equals_and_hash_code_on_mutable_classes

import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/engines/fractional_index/fractional_index.dart';
import 'package:task_flow/core/engines/recurrence/recurrence.dart';
import 'package:task_flow/core/engines/recurrence/recurrence_rule.dart';

/// How many days back a closing run looks at most: older days stay open.
const maxCloseLookbackDays = 14;

/// A routine as the closing run needs it.
final class CloseRoutine {
  const new({
    required this.id,
    required this.schedule,
    this.active = true,
    this.logs = const {},
    this.pauses = const [],
  });

  final String id;
  final RoutineSchedule schedule;
  final bool active;

  /// The explicit results by day.
  final Map<LogicalDate, RoutineOutcome> logs;

  /// The pauses that apply to this routine (its own and the global ones).
  final List<PauseSpan> pauses;
}

/// A `missed` result to write.
final class MissedEntry {
  const new(this.routineId, this.date);

  final String routineId;
  final LogicalDate date;

  @override
  bool operator ==(Object other) =>
      other is MissedEntry &&
      other.routineId == routineId &&
      other.date == date;

  @override
  int get hashCode => Object.hash(routineId, date);

  @override
  String toString() => 'MissedEntry($routineId, $date)';
}

/// The past days a closing run has to deal with (ENGINES §11): the days from
/// [earliest] (or [maxCloseLookbackDays] back, whichever is later) up to
/// yesterday that are not in [closedDays], oldest first.
List<LogicalDate> daysToClose({
  required LogicalDate today,
  required LogicalDate earliest,
  Set<LogicalDate> closedDays = const {},
}) {
  final limit = today.addDays(-maxCloseLookbackDays);
  var day = earliest.isBefore(limit) ? limit : earliest;
  final days = <LogicalDate>[];
  while (day.isBefore(today)) {
    if (!closedDays.contains(day)) days.add(day);
    day = day.addDays(1);
  }
  return days;
}

/// The `missed` results to write for [days]: routines that were due on a
/// day and have no result for it. Not written: routines that carry over
/// (they stay open), `times_per_week` routines (they have no fixed day),
/// switched-off routines, and paused or locked days. Running it again after
/// the results are written gives nothing (idempotent).
List<MissedEntry> missedToWrite({
  required Iterable<LogicalDate> days,
  required Iterable<CloseRoutine> routines,
  Set<LogicalDate> lockedDays = const {},
}) {
  final entries = <MissedEntry>[];
  for (final day in days) {
    for (final r in routines) {
      if (!r.active ||
          r.schedule.carryOver ||
          r.schedule.rule.type == RuleType.timesPerWeek ||
          r.logs.containsKey(day)) {
        continue;
      }
      final due = isDue(
        r.schedule,
        day,
        logs: r.logs,
        pauses: r.pauses,
        lockedDays: lockedDays,
      );
      if (due.state == DueState.due) entries.add(MissedEntry(r.id, day));
    }
  }
  return entries;
}

/// A task as the carry-over screen needs it.
final class CarryTask {
  const new({
    required this.id,
    required this.sortKey,
    required this.plannedDate,
    this.open = true,
  });

  final String id;
  final String sortKey;
  final LogicalDate? plannedDate;

  /// Open (not waiting, not done).
  final bool open;
}

/// The open tasks planned for a day before [today] ("dünden kalanlar",
/// DESIGN §3.2), the oldest plan first.
List<String> carryOverTaskIds(Iterable<CarryTask> tasks, LogicalDate today) {
  final left =
      [
        for (final t in tasks)
          if (t.open && t.plannedDate != null && t.plannedDate!.isBefore(today))
            t,
      ]..sort((a, b) {
        final byDay = a.plannedDate!.compareTo(b.plannedDate!);
        return byDay != 0
            ? byDay
            : compareOrder(a.sortKey, a.id, b.sortKey, b.id);
      });
  return [for (final t in left) t.id];
}

/// What can be done to a left-over task.
enum CarryChoice { carry, postpone, drop }

/// The new plan of a left-over task.
final class CarryResult {
  const new(this.plannedDate, this.postponeDelta);

  /// The new planned day, `null` when the plan is dropped.
  final LogicalDate? plannedDate;

  /// How much `postpone_count` grows.
  final int postponeDelta;

  @override
  bool operator ==(Object other) =>
      other is CarryResult &&
      other.plannedDate == plannedDate &&
      other.postponeDelta == postponeDelta;

  @override
  int get hashCode => Object.hash(plannedDate, postponeDelta);

  @override
  String toString() => 'CarryResult($plannedDate, $postponeDelta)';
}

/// Devret: planned for [today]. Ertele: planned for [postponeTo] and the
/// postponement counted. Bırak: no planned day.
CarryResult resolveCarry(
  CarryChoice choice, {
  required LogicalDate today,
  LogicalDate? postponeTo,
}) => switch (choice) {
  CarryChoice.carry => CarryResult(today, 0),
  CarryChoice.postpone => CarryResult(postponeTo ?? today.addDays(1), 1),
  CarryChoice.drop => const CarryResult(null, 0),
};
