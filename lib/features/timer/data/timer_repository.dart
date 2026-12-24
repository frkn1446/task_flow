import 'package:drift/drift.dart';
import 'package:task_flow/core/clock/clock.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/db/app_database.dart';
import 'package:task_flow/core/db/session_closer.dart';
import 'package:task_flow/core/engines/timer/timer.dart';
import 'package:task_flow/core/ids/ids.dart';
import 'package:task_flow/features/timer/domain/timer_record.dart';

/// Reads and writes timer sessions (ROADMAP 1.8.2). Only one session runs at
/// a time: starting or resuming one pauses the other (H2).
class TimerRepository {
  new(this._db, this._clock, this._ids, this._deviceId);

  final AppDatabase _db;
  final Clock _clock;
  final IdGenerator _ids;
  final Future<String> Function() _deviceId;

  int get _nowMs => _clock.now().toUtc().millisecondsSinceEpoch;

  SimpleSelectStatement<$TimerSessionsTable, TimerSessionRow> _live() =>
      _db.select(_db.timerSessions)..where((t) => t.deletedAt.isNull());

  SimpleSelectStatement<$TimerSessionsTable, TimerSessionRow> _open() =>
      _live()..where((t) => t.state.isIn(['running', 'paused']));

  /// The open session that counts as "the" timer: the running one, else the
  /// most recently paused one; `null` when none is open.
  Future<TimerRecord?> active() async => _pick(await _open().get());

  /// [active] as a live query.
  Stream<TimerRecord?> watchActive() => _open().watch().map(_pick);

  /// Every open session (one running at most, the rest paused).
  Future<List<TimerRecord>> open() async =>
      (await _open().get()).map(_toRecord).toList();

  TimerRecord? _pick(List<TimerSessionRow> rows) {
    if (rows.isEmpty) return null;
    final running = rows.where((r) => r.state == 'running');
    if (running.isNotEmpty) return _toRecord(running.first);
    final latest = [...rows]..sort((a, b) => b.updatedAt - a.updatedAt);
    return _toRecord(latest.first);
  }

  Future<TimerRecord?> get(String id) async {
    final row = await (_live()..where((t) => t.id.equals(id)))
        .getSingleOrNull();
    return row == null ? null : _toRecord(row);
  }

  /// Finished sessions, newest first, of one target.
  Future<List<TimerRecord>> forTarget(
    TimerTargetType type,
    String targetId,
  ) async {
    final rows =
        await (_live()
              ..where(
                (t) =>
                    t.targetType.equals(_typeName(type)) &
                    t.targetId.equals(targetId) &
                    t.state.equals('finished'),
              )
              ..orderBy([(t) => OrderingTerm.desc(t.startedAt)]))
            .get();
    return rows.map(_toRecord).toList();
  }

  /// [forTarget] as a live query.
  Stream<List<TimerRecord>> watchForTarget(
    TimerTargetType type,
    String targetId,
  ) =>
      (_live()
            ..where(
              (t) =>
                  t.targetType.equals(_typeName(type)) &
                  t.targetId.equals(targetId) &
                  t.state.equals('finished'),
            )
            ..orderBy([(t) => OrderingTerm.desc(t.startedAt)]))
          .watch()
          .map((rows) => rows.map(_toRecord).toList());

  /// Every finished session, live (statistics, ROADMAP 3.3).
  Stream<List<TimerRecord>> watchFinished() =>
      (_live()..where((t) => t.state.equals('finished'))).watch().map(
        (rows) => rows.map(_toRecord).toList(),
      );

  /// Every session of the logical [date] except cancelled ones, live.
  Stream<List<TimerRecord>> watchDay(LogicalDate date) =>
      (_live()..where(
            (t) =>
                t.date.equals(date.toIso()) & t.state.equals('cancelled').not(),
          ))
          .watch()
          .map((rows) => rows.map(_toRecord).toList());

  /// Starts a running session; the session that ran is paused first.
  Future<TimerRecord> start({
    required TimerTargetType targetType,
    required int plannedMs,
    required int dayStartMinutes,
    String? targetId,
    TimerMode mode = TimerMode.normal,
  }) => _db.transaction(() async {
    final now = _nowMs;
    await _pauseRunning(now);
    final session = startSession(now: now, plannedMs: plannedMs, mode: mode);
    final id = _ids.newId();
    await _db
        .into(_db.timerSessions)
        .insert(
          TimerSessionsCompanion.insert(
            id: id,
            createdAt: now,
            updatedAt: now,
            deviceId: await _deviceId(),
            targetType: _typeName(targetType),
            targetId: Value(targetId),
            state: 'running',
            startedAt: session.startedAt,
            plannedMs: plannedMs,
            mode: Value(mode.name),
            pomodoroRound: Value(session.pomodoroRound),
            date: sessionDate(now, dayStartMinutes: dayStartMinutes).toIso(),
          ),
        );
    return (await get(id))!;
  });

  Future<void> _pauseRunning(int now) async {
    final running = await (_live()..where((t) => t.state.equals('running')))
        .get();
    for (final row in running) {
      await _write(row.id, pauseSession(sessionOfRow(row), now));
    }
  }

  /// Pauses session [id] (no-op unless running).
  Future<TimerRecord?> pause(String id) => _change(id, pauseSession);

  /// Resumes [id]; another running session is paused first.
  Future<TimerRecord?> resume(String id) => _db.transaction(() async {
    final now = _nowMs;
    final row = await _row(id);
    if (row == null) return null;
    if (row.state == 'paused') {
      await _pauseRunning(now);
      await _write(id, resumeSession(sessionOfRow(row), now));
    }
    return await get(id);
  });

  /// Pauses a running session, resumes a paused one.
  Future<TimerRecord?> togglePause(String id) async {
    final record = await get(id);
    if (record == null) return null;
    return await (record.isRunning ? pause(id) : resume(id));
  }

  Future<TimerRecord?> plusFiveMinutes(String id) =>
      _change(id, (s, now) => plusFive(s));

  /// Ends the session, [earlierMs] before now when it is noticed late.
  Future<TimerRecord?> finish(String id, {int earlierMs = 0}) =>
      _change(id, (s, now) => finishSession(s, now - earlierMs));

  Future<TimerRecord?> cancel(String id) => _change(id, cancelSession);

  /// A hand-typed finished session (H8).
  Future<TimerRecord> addManual({
    required TimerTargetType targetType,
    required DateTime startedAt,
    required DateTime endedAt,
    required int dayStartMinutes,
    String? targetId,
  }) async {
    final now = _nowMs;
    final session = manualSession(
      startedAt: startedAt.toUtc().millisecondsSinceEpoch,
      endedAt: endedAt.toUtc().millisecondsSinceEpoch,
    );
    final id = _ids.newId();
    await _db
        .into(_db.timerSessions)
        .insert(
          TimerSessionsCompanion.insert(
            id: id,
            createdAt: now,
            updatedAt: now,
            deviceId: await _deviceId(),
            targetType: _typeName(targetType),
            targetId: Value(targetId),
            state: 'finished',
            startedAt: session.startedAt,
            plannedMs: session.plannedMs,
            endedAt: Value(session.endedAt),
            manual: const Value(true),
            date: sessionDate(
              session.startedAt,
              dayStartMinutes: dayStartMinutes,
            ).toIso(),
          ),
        );
    return (await get(id))!;
  }

  /// Edits the bounds of a finished session; it becomes `manual`.
  Future<TimerRecord?> editBounds(
    String id, {
    required DateTime startedAt,
    required DateTime endedAt,
    required int dayStartMinutes,
  }) async {
    final row = await _row(id);
    if (row == null) return null;
    final session = manualSession(
      startedAt: startedAt.toUtc().millisecondsSinceEpoch,
      endedAt: endedAt.toUtc().millisecondsSinceEpoch,
    );
    await (_db.update(_db.timerSessions)..where((t) => t.id.equals(id))).write(
      TimerSessionsCompanion(
        updatedAt: Value(_nowMs),
        deviceId: Value(await _deviceId()),
        state: const Value('finished'),
        startedAt: Value(session.startedAt),
        endedAt: Value(session.endedAt),
        plannedMs: Value(session.plannedMs),
        pauseStartedAt: const Value(null),
        pausedTotalMs: const Value(0),
        manual: const Value(true),
        date: Value(
          sessionDate(
            session.startedAt,
            dayStartMinutes: dayStartMinutes,
          ).toIso(),
        ),
      ),
    );
    return await get(id);
  }

  /// Removes a session (soft delete).
  Future<void> remove(String id) async {
    final now = _nowMs;
    await (_db.update(_db.timerSessions)..where((t) => t.id.equals(id))).write(
      TimerSessionsCompanion(
        updatedAt: Value(now),
        deviceId: Value(await _deviceId()),
        deletedAt: Value(now),
      ),
    );
  }

  Future<TimerSessionRow?> _row(String id) =>
      (_live()..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<TimerRecord?> _change(
    String id,
    TimerSession Function(TimerSession session, int now) apply,
  ) async {
    final row = await _row(id);
    if (row == null) return null;
    await _write(id, apply(sessionOfRow(row), _nowMs));
    return await get(id);
  }

  Future<void> _write(String id, TimerSession s) async {
    await (_db.update(_db.timerSessions)..where((t) => t.id.equals(id))).write(
      TimerSessionsCompanion(
        updatedAt: Value(_nowMs),
        deviceId: Value(await _deviceId()),
        state: Value(s.state.name),
        pauseStartedAt: Value(s.pauseStartedAt),
        pausedTotalMs: Value(s.pausedTotalMs),
        plannedMs: Value(s.plannedMs),
        endedAt: Value(s.endedAt),
        pomodoroRound: Value(s.pomodoroRound),
      ),
    );
  }

  /// Worked time of a target in ms, open sessions up to now included; only
  /// the sessions of the logical [date] when given. Cancelled ones do not
  /// count.
  Future<int> workedMs(
    TimerTargetType type,
    String targetId, {
    LogicalDate? date,
  }) async {
    final rows =
        await (_live()..where(
              (t) =>
                  t.targetType.equals(_typeName(type)) &
                  t.targetId.equals(targetId) &
                  t.state.equals('cancelled').not() &
                  (date == null
                      ? const Constant(true)
                      : t.date.equals(date.toIso())),
            ))
            .get();
    final now = _nowMs;
    return rows.fold<int>(0, (sum, r) => sum + elapsedMs(sessionOfRow(r), now));
  }

  /// The finished time of every task over all days, by task id, live.
  Stream<Map<String, int>> watchFinishedTaskWork() {
    final s = _db.timerSessions;
    final worked = s.endedAt - s.startedAt - s.pausedTotalMs;
    final sum = worked.sum();
    final query = _db.selectOnly(s)
      ..addColumns([s.targetId, sum])
      ..where(
        s.deletedAt.isNull() &
            s.targetType.equals('task') &
            s.targetId.isNotNull() &
            s.state.equals('finished') &
            s.endedAt.isNotNull() &
            worked.isBiggerThanValue(0),
      )
      ..groupBy([s.targetId]);
    return query.watch().map(
      (rows) => {for (final r in rows) r.read(s.targetId)!: r.read(sum) ?? 0},
    );
  }

  /// The open session of a target, or `null`.
  Future<TimerRecord?> openFor(TimerTargetType type, String? targetId) async =>
      (await open())
          .where((r) => r.targetType == type && r.targetId == targetId)
          .firstOrNull;

  /// "Bırak" (DNT-34): ends the session and keeps its time; less than a
  /// minute is not worth a record and is thrown away.
  Future<TimerRecord?> leave(String id, {int earlierMs = 0}) =>
      _change(id, (s, now) => leaveSession(s, now - earlierMs));

  static String _typeName(TimerTargetType t) => switch (t) {
    TimerTargetType.task => 'task',
    TimerTargetType.routine => 'routine',
    TimerTargetType.routineStep => 'routine_step',
    TimerTargetType.free => 'free',
  };

  static TimerTargetType _typeOf(String s) => switch (s) {
    'routine' => TimerTargetType.routine,
    'routine_step' => TimerTargetType.routineStep,
    'free' => TimerTargetType.free,
    _ => TimerTargetType.task,
  };

  static TimerRecord _toRecord(TimerSessionRow r) => TimerRecord(
    id: r.id,
    targetType: _typeOf(r.targetType),
    targetId: r.targetId,
    date: LogicalDate.parse(r.date),
    session: sessionOfRow(r),
  );
}
