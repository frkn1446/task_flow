import 'package:task_flow/core/db/app_database.dart';

/// Keys used in the `app_meta` table (DATA_MODEL §7).
abstract final class AppMetaKeys {
  static const deviceId = 'device_id';
  static const deviceClass = 'device_class';
  static const lastBackupAt = 'last_backup_at';
  static const lastPurgeAt = 'last_purge_at';
  static const onboardingDone = 'onboarding_done';
  static const sampleDataIds = 'sample_data_ids';
}

/// Small key/value access to `app_meta`.
class AppMetaStore {
  new(this._db);

  final AppDatabase _db;

  Future<String?> get(String key) async {
    final row = await (_db.select(
      _db.appMeta,
    )..where((t) => t.key.equals(key))).getSingleOrNull();
    return row?.value;
  }

  Future<void> set(String key, String value) => _db
      .into(_db.appMeta)
      .insertOnConflictUpdate(AppMetaCompanion.insert(key: key, value: value));

  Future<void> remove(String key) =>
      (_db.delete(_db.appMeta)..where((t) => t.key.equals(key))).go();
}
