import 'package:drift/drift.dart';
import 'package:task_flow/core/db/tables/sync_columns.dart';

/// Sub-steps of a task (DATA_MODEL §3).
@DataClassName('ChecklistItemRow')
@TableIndex(name: 'checklist_items_task', columns: {#taskId, #sortKey})
class ChecklistItems extends Table with SyncColumns {
  @override
  String get tableName => 'checklist_items';

  TextColumn get taskId => text()();

  TextColumn get title => text()();

  BoolColumn get done => boolean().withDefault(const Constant(false))();

  IntColumn get doneAt => integer().nullable()();

  TextColumn get sortKey => text()();
}
