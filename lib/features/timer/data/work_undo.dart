import 'package:drift/drift.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/db/app_database.dart';
import 'package:task_flow/core/db/session_closer.dart';
import 'package:task_flow/core/db/task_time.dart';
import 'package:task_flow/core/engines/timer/timer.dart';
import 'package:task_flow/features/routines/domain/routine_run.dart';

/// What an action may touch, so its "Geri al" can put it back.
class WorkScope {
  const new({
    this.taskIds = const {},
    this.projectIds = const {},
    this.routineIds = const {},
    this.day,
  });

  final Set<String> taskIds;

  /// Projects with all their tasks.
  final Set<String> projectIds;
  final Set<String> routineIds;

  /// The day whose routine results count; needed with [routineIds].
  final LogicalDate? day;
}

/// The rows an action may change, as they are at one instant.
class WorkSnapshot {
  const new _(
    this.tasks,
    this.projects,
    this.routines,
    this.logs,
    this.runs,
    this.sessions,
  );

  final Map<String, TaskRow> tasks;
  final Map<String, ProjectRow> projects;
  final Map<String, RoutineRow> routines;

  /// Results of [WorkScope.day] by routine, taken-back ones included.
  final Map<String, RoutineLogRow> logs;

  /// Unfinished runs of the day by their `ui_state` key.
  final Map<String, String> runs;

  /// Every open session, plus the ones asked for by id.
  final Map<String, TimerSessionRow> sessions;

  static Future<WorkSnapshot> take(
    AppDatabase db,
    WorkScope scope, {
    Set<String> sessionIds = const {},
  }) async {
    final asked =
        await (db.select(db.tasks)..where(
              (t) =>
                  t.id.isIn(scope.taskIds) | t.projectId.isIn(scope.projectIds),
            ))
            .get();
    // Skipping may give the whole list new order keys: its neighbours are
    // part of the picture.
    final lists = {for (final t in asked) t.projectId};
    final tasks =
        await (db.select(db.tasks)..where(
              (t) =>
                  t.id.isIn([for (final t in asked) t.id]) |
                  t.projectId.isIn(lists.nonNulls) |
                  (lists.contains(null)
                      ? t.projectId.isNull()
                      : const Constant(false)),
            ))
            .get();
    final projects = await (db.select(
      db.projects,
    )..where((t) => t.id.isIn(scope.projectIds))).get();
    final routines = await (db.select(
      db.routines,
    )..where((t) => t.id.isIn(scope.routineIds))).get();
    final logs = <String, RoutineLogRow>{};
    final runs = <String, String>{};
    final day = scope.day;
    if (day != null) {
      for (final l
          in await (db.select(db.routineLogs)..where(
                (t) =>
                    t.routineId.isIn(scope.routineIds) &
                    t.date.equals(day.toIso()),
              ))
              .get()) {
        logs[l.routineId] = l;
      }
      for (final r
          in await (db.select(db.uiState)..where(
                (t) => t.key.isIn([
                  for (final id in scope.routineIds) routineRunKey(id, day),
                ]),
              ))
              .get()) {
        runs[r.key] = r.value;
      }
    }
    final sessions =
        await (db.select(db.timerSessions)..where(
              (t) =>
                  t.deletedAt.isNull() & t.state.isIn(['running', 'paused']) |
                  t.id.isIn(sessionIds),
            ))
            .get();
    return WorkSnapshot._(
      {for (final t in tasks) t.id: t},
      {for (final p in projects) p.id: p},
      {for (final r in routines) r.id: r},
      logs,
      runs,
      {for (final s in sessions) s.id: s},
    );
  }

  /// Writes back everything that differs between this snapshot and [after]
  /// (taken right after the action), at [now]. Only the fields such actions
  /// change are written, so an edit made in between stays. A session that ran
  /// comes back paused at [actedAt] when another one runs by now.
  Future<void> restore(
    AppDatabase db,
    WorkSnapshot after, {
    required int now,
    required int actedAt,
    required String deviceId,
  }) => db.transaction(() async {
    for (final t in tasks.values) {
      final a = after.tasks[t.id];
      if (a == null || a == t) continue;
      await moveTaskTime(
        db,
        t.id,
        from: a.plannedDate,
        to: t.plannedDate,
        now: now,
        deviceId: deviceId,
      );
      await (db.update(db.tasks)..where((r) => r.id.equals(t.id))).write(
        TasksCompanion(
          updatedAt: Value(now),
          deviceId: Value(deviceId),
          status: Value(t.status),
          doneAt: Value(t.doneAt),
          sortKey: Value(t.sortKey),
          plannedDate: Value(t.plannedDate),
          postponeCount: Value(t.postponeCount),
          deletedAt: Value(t.deletedAt),
        ),
      );
    }
    for (final p in projects.values) {
      if (after.projects[p.id] == p) continue;
      await (db.update(db.projects)..where((r) => r.id.equals(p.id))).write(
        ProjectsCompanion(
          updatedAt: Value(now),
          deviceId: Value(deviceId),
          status: Value(p.status),
          deletedAt: Value(p.deletedAt),
        ),
      );
    }
    for (final r in routines.values) {
      if (after.routines[r.id] == r) continue;
      await (db.update(db.routines)..where((t) => t.id.equals(r.id))).write(
        RoutinesCompanion(
          updatedAt: Value(now),
          deviceId: Value(deviceId),
          deletedAt: Value(r.deletedAt),
        ),
      );
    }
    await _restoreLogs(db, after, now: now, deviceId: deviceId);
    await _restoreRuns(db, after);
    await _restoreSessions(
      db,
      after,
      now: now,
      actedAt: actedAt,
      deviceId: deviceId,
    );
  });

  Future<void> _restoreLogs(
    AppDatabase db,
    WorkSnapshot after, {
    required int now,
    required String deviceId,
  }) async {
    for (final a in after.logs.values) {
      final b = logs[a.routineId];
      if (a == b) continue;
      await (db.update(db.routineLogs)..where((t) => t.id.equals(a.id))).write(
        b == null
            ? RoutineLogsCompanion(
                updatedAt: Value(now),
                deviceId: Value(deviceId),
                deletedAt: Value(now),
              )
            : RoutineLogsCompanion(
                updatedAt: Value(now),
                deviceId: Value(deviceId),
                outcome: Value(b.outcome),
                completedAt: Value(b.completedAt),
                stepProgress: Value(b.stepProgress),
                deletedAt: Value(b.deletedAt),
              ),
      );
    }
  }

  Future<void> _restoreRuns(AppDatabase db, WorkSnapshot after) async {
    for (final key in {...runs.keys, ...after.runs.keys}) {
      final value = runs[key];
      if (after.runs[key] == value) continue;
      if (value == null) {
        await (db.delete(db.uiState)..where((t) => t.key.equals(key))).go();
      } else {
        await db
            .into(db.uiState)
            .insertOnConflictUpdate(
              UiStateCompanion.insert(key: key, value: value),
            );
      }
    }
  }

  Future<void> _restoreSessions(
    AppDatabase db,
    WorkSnapshot after, {
    required int now,
    required int actedAt,
    required String deviceId,
  }) async {
    final stamp = TimerSessionsCompanion(
      updatedAt: Value(now),
      deviceId: Value(deviceId),
    );
    // Started by the action: it never happened.
    for (final id in after.sessions.keys) {
      if (sessions.containsKey(id)) continue;
      await (db.update(db.timerSessions)..where((t) => t.id.equals(id))).write(
        stamp.copyWith(deletedAt: Value(now)),
      );
    }
    final changed = [
      for (final s in sessions.values)
        if (after.sessions[s.id] != s) s,
    ];
    if (changed.isEmpty) return;
    final ids = [for (final s in changed) s.id];
    // Amounts asked for after "Bitir" belong to the session that is back.
    await (db.update(db.progressLogs)..where(
          (t) =>
              t.sessionId.isIn(ids) &
              t.createdAt.isBiggerOrEqualValue(actedAt) &
              t.deletedAt.isNull(),
        ))
        .write(
          ProgressLogsCompanion(
            updatedAt: Value(now),
            deviceId: Value(deviceId),
            deletedAt: Value(now),
          ),
        );
    final running = await (db.select(
      db.timerSessions,
    )..where((t) => t.deletedAt.isNull() & t.state.equals('running'))).get();
    final busy = running.any((r) => !ids.contains(r.id));
    for (final s in changed) {
      final session = sessionOfRow(s);
      final back = busy ? pauseSession(session, actedAt) : session;
      await (db.update(
        db.timerSessions,
      )..where((t) => t.id.equals(s.id))).write(
        stamp.copyWith(
          state: Value(back.state.name),
          pauseStartedAt: Value(back.pauseStartedAt),
          pausedTotalMs: Value(back.pausedTotalMs),
          plannedMs: Value(back.plannedMs),
          endedAt: Value(back.endedAt),
          deletedAt: Value(s.deletedAt),
        ),
      );
    }
  }
}
