import 'package:drift/drift.dart';
import 'package:task_flow/core/db/tables/sync_columns.dart';

/// Repeating things: single jobs, step chains, check items, workouts
/// (DATA_MODEL §4). Enum columns hold the storage names the repository maps.
@DataClassName('RoutineRow')
@TableIndex(name: 'routines_active', columns: {#active, #deletedAt})
class Routines extends Table with SyncColumns {
  @override
  String get tableName => 'routines';

  TextColumn get title => text()();

  /// `single` | `chain` | `check` | `workout`.
  TextColumn get kind => text()();

  TextColumn get notes => text().nullable()();

  TextColumn get emoji => text().nullable()();

  IntColumn get color => integer().nullable()();

  /// A repeating project job ("rent on the 1st"): plain column, no key.
  TextColumn get projectId => text().nullable()();

  IntColumn get estimateMin => integer().nullable()();

  IntColumn get priority => integer().nullable()();

  /// Repeat rule JSON (ENGINES §2).
  TextColumn get rule => text()();

  /// Logical date `YYYY-MM-DD`.
  TextColumn get startDate => text()();

  TextColumn get endDate => text().nullable()();

  /// `none` | `day_part` | `exact`.
  TextColumn get timeMode => text().withDefault(const Constant('none'))();

  /// `morning` | `noon` | `evening` | `night`.
  TextColumn get dayPart => text().nullable()();

  /// Minutes after midnight.
  IntColumn get exactTime => integer().nullable()();

  /// Chain step change: `manual` | `auto`.
  TextColumn get advanceMode => text().withDefault(const Constant('manual'))();

  BoolColumn get carryOver => boolean().withDefault(const Constant(false))();

  BoolColumn get continueOnLocked =>
      boolean().withDefault(const Constant(false))();

  BoolColumn get remind => boolean().withDefault(const Constant(false))();

  BoolColumn get active => boolean().withDefault(const Constant(true))();

  TextColumn get sortKey => text()();
}
