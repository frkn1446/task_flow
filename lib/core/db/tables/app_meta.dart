import 'package:drift/drift.dart';

/// Device-level facts: `device_id`, `device_class`, `last_backup_at`,
/// `last_purge_at`, `onboarding_done`, `sample_data_ids` (DATA_MODEL §7).
@DataClassName('AppMetaRow')
class AppMeta extends Table {
  @override
  String get tableName => 'app_meta';

  TextColumn get key => text()();

  TextColumn get value => text()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}
