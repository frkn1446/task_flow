import 'package:task_flow/core/db/app_database.dart';

/// Per-device view state in the `ui_state` table, e.g. which project is
/// folded (DATA_MODEL §7). Never synced, included in backups.
class UiStateStore {
  new(this._db);

  final AppDatabase _db;

  /// Key of the "folded" flag of project [projectId].
  static String projectCollapsedKey(String projectId) =>
      'project_collapsed:$projectId';

  /// The stored value, or `null`.
  Future<String?> get(String key) async {
    final row = await (_db.select(
      _db.uiState,
    )..where((t) => t.key.equals(key))).getSingleOrNull();
    return row?.value;
  }

  /// Emits the value of [key] now and whenever it changes.
  Stream<String?> watch(String key) =>
      (_db.select(_db.uiState)..where((t) => t.key.equals(key)))
          .watchSingleOrNull()
          .map((row) => row?.value);

  /// Stores [value] under [key]; `null` removes the entry.
  Future<void> set(String key, String? value) async {
    if (value == null) {
      await (_db.delete(_db.uiState)..where((t) => t.key.equals(key))).go();
      return;
    }
    await _db
        .into(_db.uiState)
        .insertOnConflictUpdate(
          UiStateCompanion.insert(key: key, value: value),
        );
  }

  Stream<bool> watchFlag(String key) => watch(key).map((value) => value == '1');

  Future<void> setFlag(String key, {required bool value}) =>
      set(key, value ? '1' : null);
}
