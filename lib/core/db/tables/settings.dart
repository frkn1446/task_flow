import 'package:drift/drift.dart';
import 'package:task_flow/core/settings/setting_scope.dart';

/// Only settings that differ from their registry default are stored
/// (DATA_MODEL §7); `value` is JSON.
@DataClassName('SettingRow')
class Settings extends Table {
  @override
  String get tableName => 'settings';

  TextColumn get key => text()();

  TextColumn get value => text()();

  IntColumn get updatedAt => integer()();

  TextColumn get scope => textEnum<SettingScope>()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}
