import 'dart:convert';

import 'package:task_flow/core/clock/clock.dart';
import 'package:task_flow/core/db/app_database.dart';
import 'package:task_flow/core/logging/app_logger.dart';
import 'package:task_flow/core/settings/setting_def.dart';

/// Reads and writes settings in the `settings` table (DATA_MODEL §7).
///
/// Only values that differ from the registry default are stored: writing the
/// default deletes the row, so "reset to default" and "set to default" are
/// the same thing. Unreadable or invalid stored values fall back to the
/// default and are logged.
class SettingsStore {
  new(this._db, this._clock, this._logger);

  final AppDatabase _db;
  final Clock _clock;
  final AppLogger _logger;

  /// All stored rows as `key -> raw JSON text`.
  Future<Map<String, String>> loadRaw() async =>
      _toMap(await _db.select(_db.settings).get());

  /// Emits the stored rows (`key -> raw JSON`) now and after every change.
  Stream<Map<String, String>> watchRaw() =>
      _db.select(_db.settings).watch().map(_toMap);

  Map<String, String> _toMap(List<SettingRow> rows) => {
    for (final row in rows) row.key: row.value,
  };

  Future<T> read<T extends Object>(SettingDef<T> def) =>
      (_db.select(_db.settings)..where((t) => t.key.equals(def.key)))
          .getSingleOrNull()
          .then((row) => decodeSetting(def, row?.value, _logger));

  /// Stores [value]; the default value removes the row instead.
  Future<void> write<T extends Object>(SettingDef<T> def, T value) async {
    if (!def.isValid(value)) {
      throw ArgumentError.value(value, def.key, 'Invalid value for setting');
    }
    if (value == def.defaultValue) {
      await reset(def);
      return;
    }
    await _db
        .into(_db.settings)
        .insertOnConflictUpdate(
          SettingsCompanion.insert(
            key: def.key,
            value: jsonEncode(value),
            updatedAt: _clock.now().toUtc().millisecondsSinceEpoch,
            scope: def.scope,
          ),
        );
  }

  /// Back to the default value.
  Future<void> reset(SettingDef<Object> def) =>
      (_db.delete(_db.settings)..where((t) => t.key.equals(def.key))).go();

  /// Back to the defaults for every setting.
  Future<void> resetAll() => _db.delete(_db.settings).go();
}

/// Decodes a stored [raw] JSON text into a value of [def], falling back to
/// the default (and logging) for anything unusable. `null` means "not
/// stored".
T decodeSetting<T extends Object>(
  SettingDef<T> def,
  String? raw,
  AppLogger logger,
) {
  if (raw == null) return def.defaultValue;
  final Object? json;
  try {
    json = jsonDecode(raw);
  } on FormatException catch (error, stack) {
    logger.warning(
      'settings',
      'Stored value of ${def.key} is not JSON; using the default',
      error: error,
      stack: stack,
    );
    return def.defaultValue;
  }
  final value = def.fromJson(json);
  if (value == null) {
    logger.warning(
      'settings',
      'Stored value of ${def.key} is invalid ($raw); using the default',
    );
    return def.defaultValue;
  }
  return value;
}
