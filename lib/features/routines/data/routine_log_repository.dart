import 'package:drift/drift.dart';
import 'package:task_flow/core/clock/clock.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/db/app_database.dart';
import 'package:task_flow/core/db/session_closer.dart';
import 'package:task_flow/core/engines/recurrence/recurrence.dart';
import 'package:task_flow/core/ids/ids.dart';
import 'package:task_flow/features/routines/domain/routine_log.dart';

/// The explicit results of routines (`routine_logs`, ROADMAP 1.5.2). One row
/// per routine and day: undoing a result soft deletes the row, a later
/// result for the same day revives it (the unique index covers deleted rows
/// too).
class RoutineLogRepository {
  new(this._db, this._clock, this._ids, this._deviceId);

  final AppDatabase _db;
  final Clock _clock;
  final IdGenerator _ids;
  final Future<String> Function() _deviceId;

  int get _nowMs => _clock.now().toUtc().millisecondsSinceEpoch;

  /// Every live result from [from] to [to], both included.
  Stream<List<RoutineLog>> watchRange(LogicalDate from, LogicalDate to) =>
      (_db.select(_db.routineLogs)..where(
            (t) =>
                t.deletedAt.isNull() &
                t.date.isBiggerOrEqualValue(from.toIso()) &
                t.date.isSmallerOrEqualValue(to.toIso()),
          ))
          .watch()
          .map((rows) => rows.map(_toModel).toList());

  /// Every live result of one routine, from [from] on.
  Future<List<RoutineLog>> getFor(
    String routineId, {
    required LogicalDate from,
  }) async =>
      (await (_db.select(_db.routineLogs)..where(
                (t) =>
                    t.routineId.equals(routineId) &
                    t.deletedAt.isNull() &
                    t.date.isBiggerOrEqualValue(from.toIso()),
              ))
              .get())
          .map(_toModel)
          .toList();

  /// The live result of one routine on one day, or `null`.
  Future<RoutineLog?> get(String routineId, LogicalDate date) async {
    final row = await _row(routineId, date, onlyLive: true);
    return row == null ? null : _toModel(row);
  }

  /// Records the result of a day. An earlier result of that day is replaced.
  /// `done` and `not_needed` get a completion time. Its open timer ends in
  /// the same transaction (DNT-34), except for `missed`: that is written by
  /// the closing run while last night's timer may still count.
  Future<RoutineLog> setOutcome(
    String routineId,
    LogicalDate date,
    RoutineOutcome outcome, {
    StepProgress progress = StepProgress.empty,
  }) => _db.transaction(() async {
    final now = _nowMs;
    if (outcome != RoutineOutcome.missed) {
      await SessionCloser(_db, _deviceId).closeRoutines([routineId], now);
    }
    final completed =
        outcome == RoutineOutcome.done || outcome == RoutineOutcome.notNeeded
        ? now
        : null;
    final existing = await _row(routineId, date, onlyLive: false);
    if (existing == null) {
      await _db
          .into(_db.routineLogs)
          .insert(
            RoutineLogsCompanion.insert(
              id: _ids.newId(),
              createdAt: now,
              updatedAt: now,
              deviceId: await _deviceId(),
              routineId: routineId,
              date: date.toIso(),
              outcome: outcome.storageName,
              completedAt: Value(completed),
              stepProgress: Value(progress.isEmpty ? null : progress.encode()),
            ),
          );
    } else {
      await (_db.update(
        _db.routineLogs,
      )..where((t) => t.id.equals(existing.id))).write(
        RoutineLogsCompanion(
          updatedAt: Value(now),
          deviceId: Value(await _deviceId()),
          deletedAt: const Value(null),
          outcome: Value(outcome.storageName),
          completedAt: Value(completed),
          stepProgress: Value(progress.isEmpty ? null : progress.encode()),
        ),
      );
    }
    return (await get(routineId, date))!;
  });

  /// Takes the result of a day back (the day is open again). Does nothing
  /// when there is none.
  Future<void> clear(String routineId, LogicalDate date) async {
    final existing = await _row(routineId, date, onlyLive: true);
    if (existing == null) return;
    await (_db.update(
      _db.routineLogs,
    )..where((t) => t.id.equals(existing.id))).write(
      RoutineLogsCompanion(
        updatedAt: Value(_nowMs),
        deviceId: Value(await _deviceId()),
        deletedAt: Value(_nowMs),
      ),
    );
  }

  /// Removes the `missed` results from [from] to [to] (both included) of one
  /// routine, or of every routine when [routineId] is `null`. A pause set
  /// afterwards for those days makes them neutral (ENGINES §2). Returns how
  /// many results were removed.
  Future<List<String>> clearMissed({
    required LogicalDate from,
    required LogicalDate to,
    String? routineId,
  }) async {
    final stamp = RoutineLogsCompanion(
      updatedAt: Value(_nowMs),
      deviceId: Value(await _deviceId()),
      deletedAt: Value(_nowMs),
    );
    final matches = (_db.select(_db.routineLogs)
      ..where(
        (t) =>
            t.deletedAt.isNull() &
            t.outcome.equals(RoutineOutcome.missed.storageName) &
            t.date.isBiggerOrEqualValue(from.toIso()) &
            t.date.isSmallerOrEqualValue(to.toIso()) &
            (routineId == null
                ? const Constant(true)
                : t.routineId.equals(routineId)),
      ));
    final ids = [for (final row in await matches.get()) row.id];
    if (ids.isEmpty) return ids;
    await (_db.update(
      _db.routineLogs,
    )..where((t) => t.id.isIn(ids))).write(stamp);
    return ids;
  }

  /// Brings back the `missed` results that [clearMissed] removed (undo of a
  /// pause). A result whose day was closed again in the meantime is left
  /// alone. Returns how many results came back.
  Future<int> restoreMissed(List<String> ids) async {
    if (ids.isEmpty) return 0;
    return await (_db.update(_db.routineLogs)..where(
          (t) =>
              t.id.isIn(ids) &
              t.deletedAt.isNotNull() &
              t.outcome.equals(RoutineOutcome.missed.storageName),
        ))
        .write(
          RoutineLogsCompanion(
            updatedAt: Value(_nowMs),
            deviceId: Value(await _deviceId()),
            deletedAt: const Value(null),
          ),
        );
  }

  Future<RoutineLogRow?> _row(
    String routineId,
    LogicalDate date, {
    required bool onlyLive,
  }) =>
      (_db.select(_db.routineLogs)..where(
            (t) =>
                t.routineId.equals(routineId) &
                t.date.equals(date.toIso()) &
                (onlyLive ? t.deletedAt.isNull() : const Constant(true)),
          ))
          .getSingleOrNull();

  RoutineLog _toModel(RoutineLogRow row) => RoutineLog(
    id: row.id,
    routineId: row.routineId,
    date: LogicalDate.parse(row.date),
    outcome: RoutineOutcomeStorage.fromStorage(row.outcome),
    completedAt: row.completedAt == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch(row.completedAt!, isUtc: true),
    progress: StepProgress.parse(row.stepProgress),
  );
}
