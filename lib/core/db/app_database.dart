import 'package:drift/drift.dart';
import 'package:task_flow/core/db/schema_versions.dart';
import 'package:task_flow/core/db/tables/app_meta.dart';
import 'package:task_flow/core/db/tables/attachments.dart';
import 'package:task_flow/core/db/tables/checklist_items.dart';
import 'package:task_flow/core/db/tables/projects.dart';
import 'package:task_flow/core/db/tables/settings.dart';
import 'package:task_flow/core/db/tables/tags.dart';
import 'package:task_flow/core/db/tables/tasks.dart';
import 'package:task_flow/core/db/tables/ui_state.dart';
import 'package:task_flow/core/settings/setting_scope.dart';

part 'app_database.g.dart';

/// The single local database (DATA_MODEL). Every schema change bumps
/// [schemaVersion], adds a migration step and a migration test
/// (working guide §5).
@DriftDatabase(
  tables: [
    AppMeta,
    Settings,
    UiState,
    Projects,
    Tasks,
    ChecklistItems,
    Tags,
    TaskTags,
    Attachments,
  ],
)
class AppDatabase extends _$AppDatabase {
  new(super.e);

  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: stepByStep(
      from1To2: (m, schema) async {
        await m.createTable(schema.projects);
        await m.createIndex(schema.projectsStatusOrder);
      },
      from2To3: (m, schema) async {
        await m.createTable(schema.tasks);
        await m.createIndex(schema.tasksProjectOrder);
        await m.createTable(schema.checklistItems);
        await m.createIndex(schema.checklistItemsTask);
        await m.createTable(schema.tags);
        await m.createTable(schema.taskTags);
      },
      from3To4: (m, schema) async {
        await m.createTable(schema.attachments);
        await m.createIndex(schema.attachmentsOwner);
      },
    ),
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
