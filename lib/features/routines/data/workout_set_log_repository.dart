import 'package:drift/drift.dart';
import 'package:task_flow/core/clock/clock.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/db/app_database.dart';
import 'package:task_flow/core/ids/ids.dart';
import 'package:task_flow/features/routines/domain/workout_set_log.dart';

/// The sets done in workout runs (`workout_set_logs`, ROADMAP 1.6.4).
class WorkoutSetLogRepository {
  new(this._db, this._clock, this._ids, this._deviceId);

  final AppDatabase _db;
  final Clock _clock;
  final IdGenerator _ids;
  final Future<String> Function() _deviceId;

  int get _nowMs => _clock.now().toUtc().millisecondsSinceEpoch;

  SimpleSelectStatement<$WorkoutSetLogsTable, WorkoutSetLogRow> _live() =>
      _db.select(_db.workoutSetLogs)..where((t) => t.deletedAt.isNull());

  /// Every live set of [routineId] on [date], by set number.
  Future<List<WorkoutSetLog>> getDay(String routineId, LogicalDate date) async {
    final rows =
        await (_live()
              ..where(
                (t) =>
                    t.routineId.equals(routineId) & t.date.equals(date.toIso()),
              )
              ..orderBy([(t) => OrderingTerm.asc(t.setIndex)]))
            .get();
    return rows.map(_toModel).toList();
  }

  /// Saves set [setIndex] of [stepId] on [date]; doing a set again replaces
  /// the earlier numbers.
  Future<WorkoutSetLog> record({
    required String routineId,
    required String stepId,
    required LogicalDate date,
    required int setIndex,
    required int reps,
    double? weight,
  }) async {
    if (setIndex < 1) {
      throw ArgumentError.value(setIndex, 'setIndex', 'counts from 1');
    }
    if (reps < 1) throw ArgumentError.value(reps, 'reps', 'must be positive');
    if (weight != null && weight < 0) {
      throw ArgumentError.value(weight, 'weight', 'must not be negative');
    }
    final now = _nowMs;
    final existing =
        await (_live()..where(
              (t) =>
                  t.stepId.equals(stepId) &
                  t.date.equals(date.toIso()) &
                  t.setIndex.equals(setIndex),
            ))
            .getSingleOrNull();
    final String id;
    if (existing == null) {
      id = _ids.newId();
      await _db
          .into(_db.workoutSetLogs)
          .insert(
            WorkoutSetLogsCompanion.insert(
              id: id,
              createdAt: now,
              updatedAt: now,
              deviceId: await _deviceId(),
              routineId: routineId,
              stepId: stepId,
              date: date.toIso(),
              setIndex: setIndex,
              reps: reps,
              weight: Value(weight),
              doneAt: now,
            ),
          );
    } else {
      id = existing.id;
      await (_db.update(
        _db.workoutSetLogs,
      )..where((t) => t.id.equals(id))).write(
        WorkoutSetLogsCompanion(
          updatedAt: Value(now),
          deviceId: Value(await _deviceId()),
          reps: Value(reps),
          weight: Value(weight),
          doneAt: Value(now),
        ),
      );
    }
    return _toModel(
      await (_db.select(
        _db.workoutSetLogs,
      )..where((t) => t.id.equals(id))).getSingle(),
    );
  }

  /// Removes one set (soft delete).
  Future<void> remove(String id) async {
    await (_db.update(
      _db.workoutSetLogs,
    )..where((t) => t.id.equals(id) & t.deletedAt.isNull())).write(
      WorkoutSetLogsCompanion(
        updatedAt: Value(_nowMs),
        deviceId: Value(await _deviceId()),
        deletedAt: Value(_nowMs),
      ),
    );
  }

  /// The sets of the latest day before [before] on which [stepId] was done
  /// ("last time"), or an empty list.
  Future<List<WorkoutSetLog>> lastTime(
    String stepId, {
    required LogicalDate before,
  }) async {
    final days = await history(stepId, before: before, limit: 1);
    return days.isEmpty ? const [] : days.first.sets;
  }

  /// The days [stepId] was done, newest first, each with its sets. With
  /// [before], only days earlier than that day; [limit] caps the days.
  Future<List<WorkoutSession>> history(
    String stepId, {
    LogicalDate? before,
    int? limit,
  }) async {
    final rows =
        await (_live()
              ..where(
                (t) =>
                    t.stepId.equals(stepId) &
                    (before == null
                        ? const Constant(true)
                        : t.date.isSmallerThanValue(before.toIso())),
              )
              ..orderBy([
                (t) => OrderingTerm.desc(t.date),
                (t) => OrderingTerm.asc(t.setIndex),
              ]))
            .get();
    final byDay = <String, List<WorkoutSetLog>>{};
    for (final row in rows) {
      (byDay[row.date] ??= []).add(_toModel(row));
    }
    final sessions = [
      for (final entry in byDay.entries)
        WorkoutSession(LogicalDate.parse(entry.key), entry.value),
    ];
    return limit == null ? sessions : sessions.take(limit).toList();
  }

  WorkoutSetLog _toModel(WorkoutSetLogRow row) => WorkoutSetLog(
    id: row.id,
    routineId: row.routineId,
    stepId: row.stepId,
    date: LogicalDate.parse(row.date),
    setIndex: row.setIndex,
    reps: row.reps,
    weight: row.weight,
    doneAt: DateTime.fromMillisecondsSinceEpoch(row.doneAt, isUtc: true),
  );
}
