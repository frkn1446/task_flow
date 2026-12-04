import 'package:drift/drift.dart';
import 'package:task_flow/core/db/tables/sync_columns.dart';

/// Tasks of projects, pools and the Inbox (DATA_MODEL §3). `status` holds
/// the storage name of `TaskStatus`; the repository maps it.
@DataClassName('TaskRow')
@TableIndex(
  name: 'tasks_project_order',
  columns: {#projectId, #deletedAt, #status, #sortKey},
)
class Tasks extends Table with SyncColumns {
  @override
  String get tableName => 'tasks';

  /// `NULL` = Inbox. A plain column (no foreign key): projects are only
  /// soft deleted, and a task must survive a purged project row.
  TextColumn get projectId => text().nullable()();

  TextColumn get title => text()();

  /// Unlimited; URLs in it become links.
  TextColumn get notes => text().nullable()();

  TextColumn get url => text().nullable()();

  /// Minutes; blank = the default duration setting applies.
  IntColumn get estimateMin => integer().nullable()();

  /// Canonical 1–4, 1 is the highest (ENGINES §9).
  IntColumn get priority => integer().nullable()();

  /// Logical date `YYYY-MM-DD`.
  TextColumn get deadline => text().nullable()();

  /// Logical date: "I will do this on this day".
  TextColumn get plannedDate => text().nullable()();

  /// `low` | `medium` | `high`.
  TextColumn get energy => text().nullable()();

  /// Bit mask: 1 phone · 2 computer · 4 home · 8 out.
  IntColumn get contextMask => integer().nullable()();

  /// Index into the project palette.
  IntColumn get color => integer().nullable()();

  TextColumn get emoji => text().nullable()();

  /// `open` | `waiting` | `done`.
  TextColumn get status => text().withDefault(const Constant('open'))();

  IntColumn get doneAt => integer().nullable()();

  /// Fractional order key inside the project (or the Inbox).
  TextColumn get sortKey => text()();

  TextColumn get targetUnit => text().nullable()();

  RealColumn get targetTotal => real().nullable()();

  /// Logical day (`YYYY-MM-DD`) the pace target was entered (DNT-29).
  TextColumn get targetStart => text().nullable()();

  IntColumn get postponeCount => integer().withDefault(const Constant(0))();

  /// Pool items only: done means "to the end of the pool" (DNT-14).
  BoolColumn get repeatable => boolean().withDefault(const Constant(false))();
}
