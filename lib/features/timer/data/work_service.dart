import 'package:task_flow/core/clock/clock.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/db/app_database.dart';
import 'package:task_flow/core/db/ui_state_store.dart';
import 'package:task_flow/core/engines/recurrence/recurrence.dart';
import 'package:task_flow/core/engines/timer/timer.dart';
import 'package:task_flow/features/projects/data/project_repository.dart';
import 'package:task_flow/features/routines/data/routine_log_repository.dart';
import 'package:task_flow/features/routines/data/routine_repository.dart';
import 'package:task_flow/features/routines/domain/routine.dart';
import 'package:task_flow/features/routines/domain/routine_log.dart';
import 'package:task_flow/features/routines/domain/routine_run.dart';
import 'package:task_flow/features/tasks/data/task_repository.dart';
import 'package:task_flow/features/timer/data/timer_repository.dart';
import 'package:task_flow/features/timer/data/timer_service.dart';
import 'package:task_flow/features/timer/data/work_undo.dart';
import 'package:task_flow/features/timer/domain/timer_record.dart';

/// `ui_state` key: a finished session whose amount ("Kaç sayfa?") is still to
/// be asked, because "Bitir" was pressed outside the app.
const pendingAmountKey = 'pending_amount_session';

/// Something that was done and can be taken back.
class WorkChange {
  const new(this._undo);

  final Future<void> Function() _undo;

  /// "Geri al": every value is as it was before.
  Future<void> undo() => _undo();
}

/// What to ask an amount for: a task or its project with a target.
typedef AmountOwner = ({String type, String id, String unit});

/// The one service behind starting, finishing, leaving, restarting and
/// closing jobs (DNT-34 B). The app, the notification, the widgets and the
/// tiles all go through it, so an action means the same everywhere. Each
/// action is one database transaction, brings the notification in step and
/// can be undone as a whole. Plain constructor dependencies, so a headless
/// engine can build one.
class WorkService {
  const new({
    required this._db,
    required this._clock,
    required this._deviceId,
    required this.timer,
    required this._tasks,
    required this._projects,
    required this._routines,
    required this._logs,
    required this._ui,
  });

  final AppDatabase _db;
  final Clock _clock;
  final Future<String> Function() _deviceId;

  /// Sessions and their notification.
  final TimerService timer;
  final TaskRepository _tasks;
  final ProjectRepository _projects;
  final RoutineRepository _routines;
  final RoutineLogRepository _logs;
  final UiStateStore _ui;

  TimerRepository get _sessions => timer.repository;
  int get _now => _clock.now().toUtc().millisecondsSinceEpoch;

  Future<WorkChange> _track(
    WorkScope scope,
    Future<void> Function() action,
  ) async {
    final actedAt = _now;
    late WorkSnapshot before;
    late WorkSnapshot after;
    await _db.transaction(() async {
      before = await WorkSnapshot.take(_db, scope);
      await action();
      after = await WorkSnapshot.take(
        _db,
        scope,
        sessionIds: before.sessions.keys.toSet(),
      );
    });
    await timer.sync();
    return WorkChange(() async {
      await before.restore(
        _db,
        after,
        now: _now,
        actedAt: actedAt,
        deviceId: await _deviceId(),
      );
      await timer.sync();
    });
  }

  // ---- tasks ----------------------------------------------------------

  Future<WorkChange> completeTask(String id) =>
      _track(WorkScope(taskIds: {id}), () => _tasks.complete(id));

  Future<WorkChange> reopenTask(String id) =>
      _track(WorkScope(taskIds: {id}), () => _tasks.reopen(id));

  /// "Atla": behind the next one; `null` when nothing follows.
  Future<WorkChange?> skipTask(String id) async {
    var moved = false;
    final change = await _track(WorkScope(taskIds: {id}), () async {
      moved = await _tasks.skip(id) != null;
    });
    return moved ? change : null;
  }

  Future<WorkChange> postponeTask(String id, LogicalDate date) =>
      _track(WorkScope(taskIds: {id}), () => _tasks.postpone(id, date));

  /// Plans the tasks for [date]; `null` takes them out of the plan.
  Future<WorkChange> planTasks(Set<String> ids, LogicalDate? date) =>
      _track(WorkScope(taskIds: ids), () async {
        for (final id in ids) {
          await _tasks.plan(id, date);
        }
      });

  Future<WorkChange> setWaiting(String id, {required bool waiting}) => _track(
    WorkScope(taskIds: {id}),
    () => _tasks.setWaiting(id, waiting: waiting),
  );

  Future<WorkChange> deleteTasks(Set<String> ids) =>
      _track(WorkScope(taskIds: ids), () => _tasks.softDeleteMany(ids));

  Future<WorkChange> deleteProject(String id) =>
      _track(WorkScope(projectIds: {id}), () => _projects.softDelete(id));

  // ---- routines -------------------------------------------------------

  /// Closes routines on [day] with [outcome], all in one step. How far a
  /// stepped routine got is kept with the result.
  Future<WorkChange> closeRoutines(
    Set<String> ids,
    LogicalDate day,
    RoutineOutcome outcome,
  ) => _track(WorkScope(routineIds: ids, day: day), () async {
    for (final id in ids) {
      await _closeRoutine(id, day, outcome);
    }
  });

  /// "Bugün atla" / "Kalanları atla": closes routines without doing them. A
  /// check item was simply not needed, which a streak does not mind.
  Future<WorkChange> skipRoutines(Set<String> ids, LogicalDate day) =>
      _track(WorkScope(routineIds: ids, day: day), () async {
        for (final id in ids) {
          final routine = await _routines.get(id);
          if (routine == null) continue;
          await _closeRoutine(
            id,
            day,
            routine.kind == RoutineKind.check
                ? RoutineOutcome.notNeeded
                : RoutineOutcome.skipped,
          );
        }
      });

  Future<void> _closeRoutine(
    String id,
    LogicalDate day,
    RoutineOutcome outcome,
  ) async {
    final key = routineRunKey(id, day);
    final progress = StepProgress.parse(await _ui.get(key));
    await _logs.setOutcome(id, day, outcome, progress: progress);
    await _ui.set(key, null);
  }

  /// Opens a closed routine again; a stepped one goes on where it was.
  Future<WorkChange> reopenRoutine(String id, LogicalDate day) =>
      _track(WorkScope(routineIds: {id}, day: day), () async {
        final log = await _logs.get(id, day);
        if (log == null) return;
        await _logs.clear(id, day);
        if (!log.progress.isEmpty) {
          await _ui.set(routineRunKey(id, day), log.progress.encode());
        }
      });

  Future<WorkChange> deleteRoutine(String id) =>
      _track(WorkScope(routineIds: {id}), () => _routines.softDelete(id));

  /// Saves how far a stepped routine got. When every step is dealt with
  /// ([finished]) the routine is done; its session ends [overrunMs] before
  /// now, at the instant the last step ended.
  Future<WorkChange?> saveRun(
    String id,
    LogicalDate day,
    StepProgress progress, {
    required bool finished,
    int overrunMs = 0,
  }) async {
    final key = routineRunKey(id, day);
    if (!finished) {
      await _ui.set(key, progress.encode());
      return null;
    }
    return await _track(WorkScope(routineIds: {id}, day: day), () async {
      await _ui.set(key, progress.encode());
      final open = await _sessions.openFor(TimerTargetType.routine, id);
      if (open != null) await _sessions.finish(open.id, earlierMs: overrunMs);
      await _closeRoutine(id, day, RoutineOutcome.done);
    });
  }

  // ---- the timer ------------------------------------------------------

  /// ▶: resumes the target's own open timer, else starts one. A job that is
  /// closed or gone (a widget may be behind) is left alone: `null`.
  Future<TimerRecord?> start(TimerTargetType type, String? targetId) async {
    if (targetId != null && !await isOpen(type, targetId)) return null;
    return await timer.start(type, targetId: targetId);
  }

  /// Whether the job is there and still to be done (a routine: today).
  Future<bool> isOpen(TimerTargetType type, String id) async {
    switch (type) {
      case TimerTargetType.task:
        final task = await _tasks.get(id);
        return task != null && !task.isDone;
      case TimerTargetType.routine:
        if (await _routines.get(id) == null) return false;
        final log = await _logs.get(id, await timer.today());
        return log == null || log.outcome == RoutineOutcome.missed;
      case TimerTargetType.routineStep || TimerTargetType.free:
        return true;
    }
  }

  /// What a session works on. A routine session that began last night
  /// belongs to last night's routine.
  WorkScope _scopeOf(TimerTargetType type, String? id, LogicalDate day) =>
      switch (type) {
        TimerTargetType.task => WorkScope(taskIds: {?id}),
        TimerTargetType.routine => WorkScope(routineIds: {?id}, day: day),
        TimerTargetType.routineStep ||
        TimerTargetType.free => const WorkScope(),
      };

  /// "Bitir": the session ends AND the job is done. `null` when the session
  /// is not open any more (a second tap).
  Future<WorkChange?> finish(String sessionId) async {
    final record = await _sessions.get(sessionId);
    if (record == null || !record.isOpen) return null;
    final id = record.targetId;
    final scope = _scopeOf(record.targetType, id, record.date);
    return await _track(scope, () async {
      await _sessions.finish(sessionId);
      if (id == null) return;
      switch (record.targetType) {
        case TimerTargetType.task:
          final task = await _tasks.get(id);
          if (task != null && !task.isDone) await _tasks.complete(id);
        case TimerTargetType.routine:
          if (await _routines.get(id) == null) return;
          final log = await _logs.get(id, record.date);
          if (log == null || log.outcome == RoutineOutcome.missed) {
            await _closeRoutine(id, record.date, RoutineOutcome.done);
          }
        case TimerTargetType.routineStep || TimerTargetType.free:
          break;
      }
    });
  }

  /// "Bırak": the time is kept (under a minute it is not), the job stays
  /// open.
  Future<WorkChange?> leave(String sessionId) async {
    final record = await _sessions.get(sessionId);
    if (record == null || !record.isOpen) return null;
    return await _track(
      _scopeOf(record.targetType, record.targetId, record.date),
      () => _sessions.leave(sessionId),
    );
  }

  /// "Baştan": the open session does not count and the same job starts from
  /// zero; a closed job is opened again first, a stepped routine starts at
  /// its first step.
  Future<WorkChange> restart(TimerTargetType type, String? targetId) async {
    final open = await _sessions.openFor(type, targetId);
    final day = open?.date ?? await timer.today();
    return await _track(_scopeOf(type, targetId, day), () async {
      if (open != null) await _sessions.cancel(open.id);
      if (targetId != null) {
        switch (type) {
          case TimerTargetType.task:
            final task = await _tasks.get(targetId);
            if (task != null && task.isDone) await _tasks.reopen(targetId);
          case TimerTargetType.routine:
            await _logs.clear(targetId, day);
            final worked = await _sessions.workedMs(type, targetId, date: day);
            await _ui.set(
              routineRunKey(targetId, day),
              worked == 0 ? null : StepProgress(markMs: worked).encode(),
            );
          case TimerTargetType.routineStep || TimerTargetType.free:
            break;
        }
      }
      await timer.begin(type, targetId: targetId);
    });
  }

  /// The target whose amount is asked after "Bitir" or "Bırak": the task's
  /// own, else its project's; `null` for every other job.
  Future<AmountOwner?> amountOwner(TimerRecord record) async {
    final id = record.targetId;
    if (record.targetType != TimerTargetType.task || id == null) return null;
    final task = await _tasks.get(id);
    if (task == null) return null;
    final unit = task.targetUnit;
    if (task.targetTotal != null && unit != null) {
      return (type: 'task', id: task.id, unit: unit);
    }
    final projectId = task.projectId;
    if (projectId == null) return null;
    final project = await _projects.get(projectId);
    final projectUnit = project?.targetUnit;
    if (project?.targetTotal == null || projectUnit == null) return null;
    return (type: 'project', id: projectId, unit: projectUnit);
  }

  // ---- clean-up -------------------------------------------------------

  /// Ends the paused sessions left from the days before [today]; their time
  /// is kept. A running one goes on over the day boundary.
  Future<void> closeStale(LogicalDate today) async {
    final stale = [
      for (final r in await _sessions.open())
        if (!r.isRunning && r.date.isBefore(today)) r,
    ];
    if (stale.isEmpty) return;
    await _db.transaction(() async {
      for (final r in stale) {
        await _sessions.leave(r.id);
      }
    });
    await timer.sync();
  }

  /// Ends open sessions whose job is closed or gone, and the ones on single
  /// steps: leftovers of versions before DNT-34 (also in an old backup).
  /// Such a session ends when its job did, not now.
  Future<void> cleanUp() async {
    var changed = false;
    await _db.transaction(() async {
      for (final r in await _sessions.open()) {
        final end = await _orphanSince(r);
        if (end == null) continue;
        changed = true;
        final late = _now - end;
        await _sessions.leave(r.id, earlierMs: late > 0 ? late : 0);
      }
    });
    if (changed) await timer.sync();
  }

  /// When the job of [r] closed (UTC epoch ms), or `null` while it is open.
  Future<int?> _orphanSince(TimerRecord r) async {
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
        return planned < _now ? planned : _now;
      case TimerTargetType.free:
        return null;
    }
  }
}
