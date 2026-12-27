import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/db/app_database.dart';
import 'package:task_flow/core/engines/recurrence/recurrence.dart';
import 'package:task_flow/core/engines/timer/timer.dart';
import 'package:task_flow/features/routines/data/routine_log_repository.dart';
import 'package:task_flow/features/timer/data/timer_repository.dart';
import 'package:task_flow/features/timer/domain/timer_record.dart';

/// Ends open sessions nobody will end any more. Each call says whether it
/// changed something.
class LeftoverSessions {
  const new(this._db, this._sessions, this._logs);

  final AppDatabase _db;
  final TimerRepository _sessions;
  final RoutineLogRepository _logs;

  /// The paused sessions left from the days before [today]; their time is
  /// kept.
  Future<bool> closeStale(LogicalDate today) async {
    final stale = [
      for (final r in await _sessions.open())
        if (!r.isRunning && r.date.isBefore(today)) r,
    ];
    if (stale.isEmpty) return false;
    await _db.transaction(() async {
      for (final r in stale) {
        await _sessions.leave(r.id);
      }
    });
    return true;
  }

  /// Sessions whose job is closed or gone, and the ones on single steps:
  /// leftovers of versions before DNT-34 (also in an old backup). Such a
  /// session ends when its job did, not [now].
  Future<bool> closeOrphans(int now) async {
    var changed = false;
    await _db.transaction(() async {
      for (final r in await _sessions.open()) {
        final end = await _orphanSince(r, now);
        if (end == null) continue;
        changed = true;
        final late = now - end;
        await _sessions.leave(r.id, earlierMs: late > 0 ? late : 0);
      }
    });
    return changed;
  }

  /// When the job of [r] closed (UTC epoch ms), or `null` while it is open.
  Future<int?> _orphanSince(TimerRecord r, int now) async {
    final id = r.targetId;
    if (r.targetType == TimerTargetType.free) return null;
    if (id == null) return r.session.startedAt;
    switch (r.targetType) {
      case TimerTargetType.task:
        final row = await (_db.select(
          _db.tasks,
        )..where((t) => t.id.equals(id))).getSingleOrNull();
        if (row != null && row.deletedAt == null && row.status != 'done') {
          return null;
        }
        return row?.deletedAt ?? row?.doneAt ?? r.session.startedAt;
      case TimerTargetType.routine:
        final row = await (_db.select(
          _db.routines,
        )..where((t) => t.id.equals(id))).getSingleOrNull();
        if (row == null) return r.session.startedAt;
        if (row.deletedAt != null) return row.deletedAt;
        final log = await _logs.get(id, r.date);
        if (log == null || log.outcome == RoutineOutcome.missed) return null;
        return log.completedAt?.millisecondsSinceEpoch ?? r.session.startedAt;
      case TimerTargetType.routineStep:
        // How long such a session really ran is unknown: its plan at most.
        final planned = r.session.startedAt + r.session.plannedMs;
        return planned < now ? planned : now;
      case TimerTargetType.free:
        return null;
    }
  }
}
