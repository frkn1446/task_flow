import 'package:drift/drift.dart';
import 'package:task_flow/core/clock/clock.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/db/app_database.dart';
import 'package:task_flow/core/engines/locked_days/locked_days.dart';
import 'package:task_flow/core/ids/ids.dart';
import 'package:task_flow/features/locked_days/domain/locked_day.dart';

/// Locked days (ROADMAP 2.2.1). Deleting is soft.
class LockedDayRepository {
  new(this._db, this._clock, this._ids, this._deviceId);

  final AppDatabase _db;
  final Clock _clock;
  final IdGenerator _ids;
  final Future<String> Function() _deviceId;

  int get _nowMs => _clock.now().toUtc().millisecondsSinceEpoch;

  SimpleSelectStatement<$LockedDaysTable, LockedDayRow> _live() =>
      _db.select(_db.lockedDays)
        ..where((t) => t.deletedAt.isNull())
        ..orderBy([(t) => OrderingTerm.asc(t.startDate)]);

  Future<List<LockedDay>> getAll() async =>
      (await _live().get()).map(_toModel).toList();

  Stream<List<LockedDay>> watchAll() =>
      _live().watch().map((rows) => rows.map(_toModel).toList());

  /// Locks [start]..[end]. A reduced day needs [availableMin]; a lock may
  /// reach back [maxLockLookbackDays] days at most.
  Future<LockedDay> add({
    required LogicalDate start,
    required LogicalDate end,
    required bool full,
    required LogicalDate today,
    int? availableMin,
    String? note,
  }) async {
    if (!isValidLockRange(start, end, today)) {
      throw ArgumentError('The range is empty or too far in the past');
    }
    if (!full && (availableMin == null || availableMin < 0)) {
      throw ArgumentError.value(
        availableMin,
        'availableMin',
        'a reduced day needs its available minutes',
      );
    }
    final id = _ids.newId();
    final now = _nowMs;
    final trimmed = note?.trim();
    await _db
        .into(_db.lockedDays)
        .insert(
          LockedDaysCompanion.insert(
            id: id,
            createdAt: now,
            updatedAt: now,
            deviceId: await _deviceId(),
            startDate: start.toIso(),
            endDate: end.toIso(),
            kind: full ? 'full' : 'partial',
            availableMin: Value(full ? null : availableMin),
            note: Value(trimmed == null || trimmed.isEmpty ? null : trimmed),
          ),
        );
    return _toModel(
      await (_db.select(
        _db.lockedDays,
      )..where((t) => t.id.equals(id))).getSingle(),
    );
  }

  Future<void> remove(String id) async {
    await (_db.update(_db.lockedDays)..where((t) => t.id.equals(id))).write(
      LockedDaysCompanion(
        updatedAt: Value(_nowMs),
        deviceId: Value(await _deviceId()),
        deletedAt: Value(_nowMs),
      ),
    );
  }

  LockedDay _toModel(LockedDayRow r) => LockedDay(
    id: r.id,
    start: LogicalDate.parse(r.startDate),
    end: LogicalDate.parse(r.endDate),
    full: r.kind == 'full',
    availableMin: r.availableMin,
    note: r.note,
  );
}
