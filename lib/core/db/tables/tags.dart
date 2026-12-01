import 'package:drift/drift.dart';
import 'package:task_flow/core/db/tables/sync_columns.dart';

/// Labels that can be put on tasks (DATA_MODEL §3). Names are unique among
/// live tags (compared without regard to letter case by the repository).
@DataClassName('TagRow')
class Tags extends Table with SyncColumns {
  @override
  String get tableName => 'tags';

  TextColumn get name => text()();

  /// Index into the project palette.
  IntColumn get color => integer().nullable()();
}

/// Which tags a task carries (composite key; only the time and delete
/// columns of the shared set, DATA_MODEL §3).
@DataClassName('TaskTagRow')
class TaskTags extends Table {
  @override
  String get tableName => 'task_tags';

  TextColumn get taskId => text()();

  TextColumn get tagId => text()();

  IntColumn get createdAt => integer()();

  IntColumn get updatedAt => integer()();

  IntColumn get deletedAt => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {taskId, tagId};
}
