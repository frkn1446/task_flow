import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/engines/day_close/day_close.dart';
import 'package:task_flow/core/engines/locked_days/locked_days.dart';
import 'package:task_flow/core/engines/recurrence/recurrence.dart';
import 'package:task_flow/features/locked_days/data/locked_day_repository.dart';
import 'package:task_flow/features/routines/data/routine_log_repository.dart';
import 'package:task_flow/features/routines/data/routine_pause_repository.dart';
import 'package:task_flow/features/routines/data/routine_repository.dart';
import 'package:task_flow/features/today/data/day_plan_repository.dart';

/// The closing run (ENGINES §11, ROADMAP 1.7.5): when the app opens or the
/// day changes, past days nobody closed get a `missed` result for every
/// routine that was due and has no result, and are marked closed so the next
/// run skips them.
class DayCloseService {
  new(this._routines, this._logs, this._pauses, this._plans, this._locked);

  final RoutineRepository _routines;
  final RoutineLogRepository _logs;
  final RoutinePauseRepository _pauses;
  final DayPlanRepository _plans;
  final LockedDayRepository _locked;

  /// Closes every open day before [today]. Returns the days it went
  /// through (empty when there was nothing to do).
  Future<List<LogicalDate>> run(LogicalDate today) async {
    final routines = await _routines.getAll();
    if (routines.isEmpty) {
      // Nothing can be missed. The days are not marked closed: a routine
      // added later only looks back from its own start date.
      return const [];
    }
    var earliest = today;
    for (final r in routines) {
      if (r.startDate.isBefore(earliest)) earliest = r.startDate;
    }
    final closed = await _plans.closedDays(
      today.addDays(-maxCloseLookbackDays),
      today.addDays(-1),
    );
    final days = daysToClose(
      today: today,
      earliest: earliest,
      closedDays: closed,
    );
    if (days.isEmpty) return days;

    final pauses = await _pauses.getAll();
    final close = <CloseRoutine>[];
    for (final r in routines) {
      final logs = await _logs.getFor(r.id, from: days.first);
      close.add(
        CloseRoutine(
          id: r.id,
          active: r.active,
          schedule: r.schedule,
          logs: {for (final log in logs) log.date: log.outcome},
          pauses: [
            for (final p in pauses)
              if (p.isForAll || p.routineId == r.id) p.span,
          ],
        ),
      );
    }
    final lockedDays = fullyLockedDays([
      for (final l in await _locked.getAll()) l.range,
    ]);
    for (final miss in missedToWrite(
      days: days,
      routines: close,
      lockedDays: lockedDays,
    )) {
      await _logs.setOutcome(miss.routineId, miss.date, RoutineOutcome.missed);
    }
    await _plans.markClosed(days);
    return days;
  }
}
