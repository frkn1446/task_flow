import 'package:drift/drift.dart';
import 'package:task_flow/core/db/tables/sync_columns.dart';

/// Projects and "vakit kalırsa" pools (DATA_MODEL §3, DNT-14). The text
/// columns `type` and `status` hold the storage names of the domain enums
/// (`ProjectType`, `ProjectStatus`); the repository maps them.
@DataClassName('ProjectRow')
@TableIndex(
  name: 'projects_status_order',
  columns: {#deletedAt, #status, #sortKey},
)
class Projects extends Table with SyncColumns {
  @override
  String get tableName => 'projects';

  /// The only required field.
  TextColumn get name => text()();

  TextColumn get description => text().nullable()();

  TextColumn get category => text().nullable()();

  /// Index into the project palette (DATA_MODEL §3, C14).
  IntColumn get color => integer().nullable()();

  TextColumn get emoji => text().nullable()();

  /// `sequential` | `parallel` | `pool`.
  TextColumn get type => text().withDefault(const Constant('sequential'))();

  /// `next` | `random`; only for `pool` projects.
  TextColumn get poolPick => text().nullable()();

  /// `active` | `on_hold` | `someday` | `archived`.
  TextColumn get status => text().withDefault(const Constant('active'))();

  /// Logical date `YYYY-MM-DD`.
  TextColumn get deadline => text().nullable()();

  TextColumn get targetUnit => text().nullable()();

  RealColumn get targetTotal => real().nullable()();

  /// Fractional order key among all projects; sort by `(sortKey, id)`.
  TextColumn get sortKey => text()();

  IntColumn get completedAt => integer().nullable()();
}
