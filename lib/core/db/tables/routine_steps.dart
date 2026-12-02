import 'package:drift/drift.dart';
import 'package:task_flow/core/db/tables/sync_columns.dart';

/// Steps of a chain or workout routine (DATA_MODEL §4).
@DataClassName('RoutineStepRow')
@TableIndex(name: 'routine_steps_routine', columns: {#routineId, #sortKey})
class RoutineSteps extends Table with SyncColumns {
  @override
  String get tableName => 'routine_steps';

  TextColumn get routineId => text()();

  TextColumn get title => text()();

  IntColumn get durationSec => integer().nullable()();

  /// Weekdays the step applies to (Mon = 1 … Sun = 64); workouts only.
  IntColumn get weekdayMask => integer().withDefault(const Constant(127))();

  IntColumn get sets => integer().nullable()();

  IntColumn get reps => integer().nullable()();

  RealColumn get weight => real().nullable()();

  IntColumn get restSec => integer().nullable()();

  TextColumn get sortKey => text()();
}
