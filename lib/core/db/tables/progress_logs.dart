import 'package:drift/drift.dart';
import 'package:task_flow/core/db/tables/sync_columns.dart';

/// Progress made towards a pace target (DATA_MODEL §5, ROADMAP 2.3.2).
@DataClassName('ProgressLogRow')
@TableIndex(name: 'progress_logs_owner', columns: {#ownerType, #ownerId, #date})
class ProgressLogs extends Table with SyncColumns {
  @override
  String get tableName => 'progress_logs';

  /// `project` | `task`.
  TextColumn get ownerType => text()();

  TextColumn get ownerId => text()();

  /// Logical day `YYYY-MM-DD`.
  TextColumn get date => text()();

  RealColumn get amount => real()();

  /// The timer session it came from, if any.
  TextColumn get sessionId => text().nullable()();

  TextColumn get note => text().nullable()();
}
