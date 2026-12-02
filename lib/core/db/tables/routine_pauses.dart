import 'package:drift/drift.dart';
import 'package:task_flow/core/db/tables/sync_columns.dart';

/// A paused stretch of one routine, or of all of them (DATA_MODEL §4).
@DataClassName('RoutinePauseRow')
class RoutinePauses extends Table with SyncColumns {
  @override
  String get tableName => 'routine_pauses';

  /// `NULL` = all routines.
  TextColumn get routineId => text().nullable()();

  TextColumn get startDate => text()();

  TextColumn get endDate => text()();

  TextColumn get note => text().nullable()();
}
