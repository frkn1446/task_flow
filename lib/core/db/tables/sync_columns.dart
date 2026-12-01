import 'package:drift/drift.dart';

/// Columns shared by every user-data table (DATA_MODEL §2). `id` is a
/// UUID v7 string; timestamps are UTC epoch milliseconds.
mixin SyncColumns on Table {
  TextColumn get id => text()();

  IntColumn get createdAt => integer()();

  /// Set on every write.
  IntColumn get updatedAt => integer()();

  /// Soft delete: non-null means "in the trash".
  IntColumn get deletedAt => integer().nullable()();

  /// Device that last changed the record (`app_meta.device_id`).
  TextColumn get deviceId => text()();

  /// 1 = never synced ("only this device").
  BoolColumn get localOnly => boolean().withDefault(const Constant(false))();

  /// Bit mask: 1 phone · 2 tablet · 4 desktop · 8 web (default all = 15).
  IntColumn get visibleOn => integer().withDefault(const Constant(15))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
