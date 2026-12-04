import 'package:drift/drift.dart';
import 'package:task_flow/core/db/tables/sync_columns.dart';

/// A reminder on a day, set from the calendar (DATA_MODEL §5, ROADMAP 2.4.4).
@DataClassName('ReminderRow')
@TableIndex(name: 'reminders_date', columns: {#date})
class Reminders extends Table with SyncColumns {
  @override
  String get tableName => 'reminders';

  /// Logical day `YYYY-MM-DD`.
  TextColumn get date => text()();

  /// Minutes after the start of the day; `null` = all day.
  IntColumn get timeMin => integer().nullable()();

  TextColumn get title => text()();

  /// The task it belongs to, if any.
  TextColumn get taskId => text().nullable()();
}
