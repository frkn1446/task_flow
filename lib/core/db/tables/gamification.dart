import 'package:drift/drift.dart';
import 'package:task_flow/core/db/tables/sync_columns.dart';

/// Points given and spent (DATA_MODEL §6, ROADMAP 3.5.1). The balance is
/// the sum of the live lines; XP and level are derived from it.
@DataClassName('PointsLedgerRow')
@TableIndex(name: 'points_ledger_ref', columns: {#reason, #refType, #refId})
class PointsLedger extends Table with SyncColumns {
  @override
  String get tableName => 'points_ledger';

  /// Logical day `YYYY-MM-DD`.
  TextColumn get date => text()();

  /// Positive when earned, negative when spent.
  IntColumn get points => integer()();

  /// `task_done` | `routine_done` | `check_done` | `streak` | `pace_quota` |
  /// `reward_redeem`.
  TextColumn get reason => text()();

  TextColumn get refType => text()();

  TextColumn get refId => text()();
}

/// A reward the user defined for the shop (heavy level).
@DataClassName('RewardRow')
class Rewards extends Table with SyncColumns {
  @override
  String get tableName => 'rewards';

  TextColumn get title => text()();

  TextColumn get emoji => text().nullable()();

  IntColumn get cost => integer()();

  BoolColumn get active => boolean().withDefault(const Constant(true))();
}

/// A badge earned.
@DataClassName('BadgeRow')
class Badges extends Table with SyncColumns {
  @override
  String get tableName => 'badges';

  TextColumn get code => text()();

  IntColumn get earnedAt => integer()();
}
