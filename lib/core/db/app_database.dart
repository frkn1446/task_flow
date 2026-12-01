import 'package:drift/drift.dart';
import 'package:task_flow/core/db/schema_versions.dart';
import 'package:task_flow/core/db/tables/app_meta.dart';
import 'package:task_flow/core/db/tables/settings.dart';
import 'package:task_flow/core/db/tables/ui_state.dart';
import 'package:task_flow/core/settings/setting_scope.dart';

part 'app_database.g.dart';

/// The single local database (DATA_MODEL). Every schema change bumps
/// [schemaVersion], adds a migration step and a migration test (CLAUDE.md §5).
@DriftDatabase(tables: [AppMeta, Settings, UiState])
class AppDatabase extends _$AppDatabase {
  new(super.e);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: stepByStep(),
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
