import 'package:drift/drift.dart';
import 'package:task_flow/core/db/tables/sync_columns.dart';

/// "Bugün değil": an item left out of the suggestions for one day
/// (DATA_MODEL §5, ROADMAP 3.1.2).
@DataClassName('SuggestionSnoozeRow')
@TableIndex(name: 'suggestion_snoozes_date', columns: {#date})
class SuggestionSnoozes extends Table with SyncColumns {
  @override
  String get tableName => 'suggestion_snoozes';

  /// `task` | `routine`.
  TextColumn get targetType => text()();

  TextColumn get targetId => text()();

  /// Logical day `YYYY-MM-DD`.
  TextColumn get date => text()();
}
