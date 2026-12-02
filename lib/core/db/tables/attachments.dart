import 'package:drift/drift.dart';
import 'package:task_flow/core/db/tables/sync_columns.dart';

/// Files and photos attached to a task, project, routine or routine step
/// (DATA_MODEL §3). The bytes live in `attachments/<id>.<ext>` below the
/// app documents folder; this row keeps the metadata.
@DataClassName('AttachmentRow')
@TableIndex(
  name: 'attachments_owner',
  columns: {#ownerType, #ownerId, #sortKey},
)
class Attachments extends Table with SyncColumns {
  @override
  String get tableName => 'attachments';

  /// `task` | `project` | `routine` | `routine_step`.
  TextColumn get ownerType => text()();

  TextColumn get ownerId => text()();

  /// `image` | `file`.
  TextColumn get kind => text()();

  TextColumn get fileName => text()();

  TextColumn get mime => text()();

  IntColumn get sizeBytes => integer()();

  TextColumn get sha256 => text()();

  /// Path relative to the documents folder.
  TextColumn get relPath => text()();

  TextColumn get sortKey => text()();
}
