import 'package:drift/drift.dart';
import 'package:task_flow/core/db/tables/sync_columns.dart';

/// Explicit results of a routine on a day (DATA_MODEL §4). One row per
/// routine and day; undoing a result soft deletes the row and a later result
/// for the same day revives it.
@DataClassName('RoutineLogRow')
@TableIndex(
  name: 'routine_logs_routine_date',
  columns: {#routineId, #date},
  unique: true,
)
@TableIndex(name: 'routine_logs_date', columns: {#date})
class RoutineLogs extends Table with SyncColumns {
  @override
  String get tableName => 'routine_logs';

  TextColumn get routineId => text()();

  /// Logical date `YYYY-MM-DD`.
  TextColumn get date => text()();

  /// `done` | `not_needed` | `skipped` | `missed`.
  TextColumn get outcome => text()();

  IntColumn get completedAt => integer().nullable()();

  /// Chain progress JSON (done/skipped step ids, one-off extras).
  TextColumn get stepProgress => text().nullable()();
}
