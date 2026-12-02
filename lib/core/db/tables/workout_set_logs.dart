import 'package:drift/drift.dart';
import 'package:task_flow/core/db/tables/sync_columns.dart';

/// The sets done in a workout run (DATA_MODEL §4, ROADMAP 1.6.4): one row
/// per exercise (routine step), day and set number. Doing the same set
/// again changes its row; removing a set soft deletes it.
@DataClassName('WorkoutSetLogRow')
@TableIndex(name: 'workout_set_logs_step_date', columns: {#stepId, #date})
class WorkoutSetLogs extends Table with SyncColumns {
  @override
  String get tableName => 'workout_set_logs';

  TextColumn get routineId => text()();

  TextColumn get stepId => text()();

  /// Logical date `YYYY-MM-DD` of the workout.
  TextColumn get date => text()();

  /// Number of the set within the exercise, from 1.
  IntColumn get setIndex => integer()();

  IntColumn get reps => integer()();

  /// Kilograms; `null` for bodyweight.
  RealColumn get weight => real().nullable()();

  IntColumn get doneAt => integer()();
}
