import 'package:drift/drift.dart';
import 'package:task_flow/core/db/tables/sync_columns.dart';

/// The note of a weekly review (DATA_MODEL §5, ROADMAP 2.7.1).
@DataClassName('WeeklyReviewRow')
@TableIndex(name: 'weekly_reviews_week', columns: {#weekStart})
class WeeklyReviews extends Table with SyncColumns {
  @override
  String get tableName => 'weekly_reviews';

  /// The Monday of the week, `YYYY-MM-DD`.
  TextColumn get weekStart => text()();

  TextColumn get notes => text().nullable()();

  IntColumn get completedAt => integer().nullable()();
}
