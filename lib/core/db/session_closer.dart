import 'package:drift/drift.dart';
import 'package:task_flow/core/db/app_database.dart';
import 'package:task_flow/core/engines/timer/timer.dart';

/// The engine value of a stored session row.
TimerSession sessionOfRow(TimerSessionRow r) => TimerSession(
  state: TimerState.values.byName(r.state),
  startedAt: r.startedAt,
  plannedMs: r.plannedMs,
  pauseStartedAt: r.pauseStartedAt,
  pausedTotalMs: r.pausedTotalMs,
  endedAt: r.endedAt,
  mode: TimerMode.values.byName(r.mode),
  pomodoroRound: r.pomodoroRound,
  manual: r.manual,
);

/// Ends the open timer sessions of a job that closes (DNT-34 B3).
///
/// Every repository that closes, moves away or deletes a job calls this
/// inside its own transaction, so no way of closing a job can leave its
/// timer running: not the tick, a swipe, a bulk action, the trash, a widget
/// or the notification.
class SessionCloser {
  const new(this._db, this._deviceId);

  final AppDatabase _db;
  final Future<String> Function() _deviceId;

  /// Finishes every open session of the tasks [ids] at [now].
  Future<void> closeTasks(Iterable<String> ids, int now) =>
      _close('task', ids, now);

  /// Finishes every open session of the routines [ids] at [now], sessions
  /// on single steps (written before DNT-34) included.
  Future<void> closeRoutines(Iterable<String> ids, int now) async {
    final list = ids.toList();
    if (list.isEmpty) return;
    await _close('routine', list, now);
    final steps = await (_db.select(
      _db.routineSteps,
    )..where((t) => t.routineId.isIn(list))).get();
    await _close('routine_step', [for (final s in steps) s.id], now);
  }

  Future<void> _close(String type, Iterable<String> ids, int now) async {
    final list = ids.toList();
    if (list.isEmpty) return;
    final rows =
        await (_db.select(_db.timerSessions)..where(
              (t) =>
                  t.deletedAt.isNull() &
                  t.state.isIn(['running', 'paused']) &
                  t.targetType.equals(type) &
                  t.targetId.isIn(list),
            ))
            .get();
    for (final row in rows) {
      final done = finishSession(sessionOfRow(row), now);
      await (_db.update(
        _db.timerSessions,
      )..where((t) => t.id.equals(row.id))).write(
        TimerSessionsCompanion(
          updatedAt: Value(now),
          deviceId: Value(await _deviceId()),
          state: Value(done.state.name),
          endedAt: Value(done.endedAt),
        ),
      );
    }
  }
}
