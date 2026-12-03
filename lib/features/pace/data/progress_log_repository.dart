import 'package:drift/drift.dart';
import 'package:task_flow/core/clock/clock.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/db/app_database.dart';
import 'package:task_flow/core/ids/ids.dart';
import 'package:task_flow/features/pace/domain/progress_log.dart';

/// Progress logs (ROADMAP 2.3.2). Deleting is soft.
class ProgressLogRepository {
  new(this._db, this._clock, this._ids, this._deviceId);

  final AppDatabase _db;
  final Clock _clock;
  final IdGenerator _ids;
  final Future<String> Function() _deviceId;

  int get _nowMs => _clock.now().toUtc().millisecondsSinceEpoch;

  SimpleSelectStatement<$ProgressLogsTable, ProgressLogRow> _of(
    String type,
    String id,
  ) => _db.select(_db.progressLogs)
    ..where(
      (t) =>
          t.deletedAt.isNull() &
          t.ownerType.equals(type) &
          t.ownerId.equals(id),
    )
    ..orderBy([(t) => OrderingTerm.asc(t.date)]);

  Future<List<ProgressLog>> getFor(String type, String id) async =>
      (await _of(type, id).get()).map(_toModel).toList();

  Stream<List<ProgressLog>> watchFor(String type, String id) =>
      _of(type, id).watch().map((rows) => rows.map(_toModel).toList());

  /// Logs [amount] (positive) done on [date].
  Future<ProgressLog> add({
    required String ownerType,
    required String ownerId,
    required LogicalDate date,
    required double amount,
    String? sessionId,
  }) async {
    if (amount <= 0) {
      throw ArgumentError.value(amount, 'amount', 'must be positive');
    }
    final id = _ids.newId();
    final now = _nowMs;
    await _db
        .into(_db.progressLogs)
        .insert(
          ProgressLogsCompanion.insert(
            id: id,
            createdAt: now,
            updatedAt: now,
            deviceId: await _deviceId(),
            ownerType: ownerType,
            ownerId: ownerId,
            date: date.toIso(),
            amount: amount,
            sessionId: Value(sessionId),
          ),
        );
    return _toModel(
      await (_db.select(
        _db.progressLogs,
      )..where((t) => t.id.equals(id))).getSingle(),
    );
  }

  Future<void> remove(String id) async {
    await (_db.update(_db.progressLogs)..where((t) => t.id.equals(id))).write(
      ProgressLogsCompanion(
        updatedAt: Value(_nowMs),
        deviceId: Value(await _deviceId()),
        deletedAt: Value(_nowMs),
      ),
    );
  }

  ProgressLog _toModel(ProgressLogRow r) => ProgressLog(
    id: r.id,
    ownerType: r.ownerType,
    ownerId: r.ownerId,
    date: LogicalDate.parse(r.date),
    amount: r.amount,
    sessionId: r.sessionId,
  );
}
