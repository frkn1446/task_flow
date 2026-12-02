import 'package:drift/drift.dart';
import 'package:task_flow/core/clock/clock.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/db/app_database.dart';
import 'package:task_flow/core/ids/ids.dart';
import 'package:task_flow/features/routines/domain/routine_pause.dart';

/// How many days back a pause may start (DATA_MODEL §4, DESIGN §3.6).
const maxPauseBackDays = 7;

/// Paused stretches of routines (`routine_pauses`, ROADMAP 1.5.7).
class RoutinePauseRepository {
  new(this._db, this._clock, this._ids, this._deviceId);

  final AppDatabase _db;
  final Clock _clock;
  final IdGenerator _ids;
  final Future<String> Function() _deviceId;

  int get _nowMs => _clock.now().toUtc().millisecondsSinceEpoch;

  SimpleSelectStatement<$RoutinePausesTable, RoutinePauseRow> _live() =>
      _db.select(_db.routinePauses)
        ..where((t) => t.deletedAt.isNull())
        ..orderBy([
          (t) => OrderingTerm.asc(t.startDate),
          (t) => OrderingTerm.asc(t.id),
        ]);

  /// Every live pause, by start date.
  Stream<List<RoutinePause>> watchAll() =>
      _live().watch().map((rows) => rows.map(_toModel).toList());

  Future<List<RoutinePause>> getAll() async =>
      (await _live().get()).map(_toModel).toList();

  /// Pauses that apply to [routineId]: its own and the ones for all.
  Future<List<RoutinePause>> getFor(String routineId) async => [
    for (final pause in await getAll())
      if (pause.routineId == null || pause.routineId == routineId) pause,
  ];

  /// Pauses one routine ([routineId]) or all of them (`null`) from
  /// [startDate] to [endDate]. Going back is limited to [maxPauseBackDays]
  /// days before [today]; going forward is not limited.
  Future<RoutinePause> add({
    required LogicalDate startDate,
    required LogicalDate endDate,
    required LogicalDate today,
    String? routineId,
    String? note,
  }) async {
    if (endDate.isBefore(startDate)) {
      throw ArgumentError.value(endDate, 'endDate', 'is before the start');
    }
    if (startDate.isBefore(today.addDays(-maxPauseBackDays))) {
      throw ArgumentError.value(
        startDate,
        'startDate',
        'is more than $maxPauseBackDays days back',
      );
    }
    final now = _nowMs;
    final id = _ids.newId();
    final trimmed = note?.trim();
    await _db
        .into(_db.routinePauses)
        .insert(
          RoutinePausesCompanion.insert(
            id: id,
            createdAt: now,
            updatedAt: now,
            deviceId: await _deviceId(),
            startDate: startDate.toIso(),
            endDate: endDate.toIso(),
            routineId: Value(routineId),
            note: Value(trimmed == null || trimmed.isEmpty ? null : trimmed),
          ),
        );
    return (await getAll()).firstWhere((p) => p.id == id);
  }

  /// Ends a pause by removing it (the days count again).
  Future<void> delete(String id) async {
    final changed =
        await (_db.update(
          _db.routinePauses,
        )..where((t) => t.id.equals(id) & t.deletedAt.isNull())).write(
          RoutinePausesCompanion(
            updatedAt: Value(_nowMs),
            deviceId: Value(await _deviceId()),
            deletedAt: Value(_nowMs),
          ),
        );
    if (changed == 0) throw StateError('Pause $id does not exist');
  }

  RoutinePause _toModel(RoutinePauseRow row) => RoutinePause(
    id: row.id,
    routineId: row.routineId,
    startDate: LogicalDate.parse(row.startDate),
    endDate: LogicalDate.parse(row.endDate),
    note: row.note,
  );
}
