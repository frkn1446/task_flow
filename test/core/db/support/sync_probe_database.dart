import 'package:drift/drift.dart';
import 'package:task_flow/core/db/tables/sync_columns.dart';

part 'sync_probe_database.g.dart';

/// Test-only table that uses the [SyncColumns] mixin, since no production
/// table does yet (the first ones arrive in ROADMAP 1.1).
class SyncProbe extends Table with SyncColumns {
  TextColumn get title => text()();
}

@DriftDatabase(tables: [SyncProbe])
class SyncProbeDatabase extends _$SyncProbeDatabase {
  new(super.e);

  @override
  int get schemaVersion => 1;
}
