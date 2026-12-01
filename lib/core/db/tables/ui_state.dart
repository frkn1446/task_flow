import 'package:drift/drift.dart';

/// Per-device view state such as `project_collapsed:<id>`; never synced,
/// included in backups (DATA_MODEL §7).
@DataClassName('UiStateRow')
class UiState extends Table {
  @override
  String get tableName => 'ui_state';

  TextColumn get key => text()();

  TextColumn get value => text()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}
