import 'package:drift/drift.dart';
import 'package:task_flow/core/db/tables/sync_columns.dart';

/// A timer session (DATA_MODEL §5, ENGINES §8). At most one row is open
/// (`running` or `paused`); the repository enforces it.
@DataClassName('TimerSessionRow')
@TableIndex(name: 'timer_sessions_state', columns: {#state})
@TableIndex(name: 'timer_sessions_date', columns: {#date})
@TableIndex(name: 'timer_sessions_target', columns: {#targetType, #targetId})
class TimerSessions extends Table with SyncColumns {
  @override
  String get tableName => 'timer_sessions';

  /// `task` | `routine` | `routine_step` | `free`.
  TextColumn get targetType => text()();

  TextColumn get targetId => text().nullable()();

  /// `running` | `paused` | `finished` | `cancelled`.
  TextColumn get state => text()();

  IntColumn get startedAt => integer()();

  IntColumn get pauseStartedAt => integer().nullable()();

  IntColumn get pausedTotalMs => integer().withDefault(const Constant(0))();

  /// Count-down goal; grows with "+5 dk".
  IntColumn get plannedMs => integer()();

  IntColumn get endedAt => integer().nullable()();

  /// `normal` | `pomodoro`.
  TextColumn get mode => text().withDefault(const Constant('normal'))();

  IntColumn get pomodoroRound => integer().nullable()();

  /// Typed or edited by hand.
  BoolColumn get manual => boolean().withDefault(const Constant(false))();

  /// Logical day `YYYY-MM-DD` of the start.
  TextColumn get date => text()();
}
