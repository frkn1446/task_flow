import 'package:drift/drift.dart';
import 'package:task_flow/core/db/tables/sync_columns.dart';

/// State of one logical day (DATA_MODEL §5): whether the closing run has
/// been through it and whether the "left over from yesterday" screen was
/// settled. One row per day.
@DataClassName('DayPlanRow')
@TableIndex(name: 'day_plans_date', columns: {#date}, unique: true)
class DayPlans extends Table with SyncColumns {
  @override
  String get tableName => 'day_plans';

  /// Logical date `YYYY-MM-DD`.
  TextColumn get date => text()();

  /// "Today I only have 3 hours" (minutes); used by the budget in phase 2.
  IntColumn get availableMinOverride => integer().nullable()();

  /// The planning screen was confirmed.
  IntColumn get plannedAt => integer().nullable()();

  /// The "left over from yesterday" screen was settled.
  IntColumn get carryoverResolvedAt => integer().nullable()();

  /// The closing run went through the day (`missed` results written).
  IntColumn get closedAt => integer().nullable()();
}
