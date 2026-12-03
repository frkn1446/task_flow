import 'package:drift/drift.dart';
import 'package:task_flow/core/db/tables/sync_columns.dart';

/// Days the user locked (DATA_MODEL §5, DECISIONS X4): a holiday, an exam
/// week. A range of whole days or of reduced days.
@DataClassName('LockedDayRow')
@TableIndex(name: 'locked_days_range', columns: {#startDate, #endDate})
class LockedDays extends Table with SyncColumns {
  @override
  String get tableName => 'locked_days';

  /// First day `YYYY-MM-DD`.
  TextColumn get startDate => text()();

  /// Last day `YYYY-MM-DD`, included.
  TextColumn get endDate => text()();

  /// `full` | `partial`.
  TextColumn get kind => text()();

  /// Partial days: the available minutes of those days.
  IntColumn get availableMin => integer().nullable()();

  TextColumn get note => text().nullable()();
}
