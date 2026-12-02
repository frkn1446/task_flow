import 'package:drift/drift.dart';
import 'package:task_flow/core/db/tables/sync_columns.dart';

/// Saved routine and project structures (DATA_MODEL §4). Built-in templates
/// are not stored: they live in code; only the user's own are rows.
@DataClassName('TemplateRow')
class Templates extends Table with SyncColumns {
  @override
  String get tableName => 'templates';

  TextColumn get name => text()();

  /// `routine` | `project`.
  TextColumn get kind => text()();

  /// The whole structure as JSON.
  TextColumn get payload => text()();

  BoolColumn get builtin => boolean().withDefault(const Constant(false))();
}
