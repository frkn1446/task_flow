import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:task_flow/core/db/db_providers.dart';
import 'package:task_flow/features/import/data/plan_importer.dart';
import 'package:task_flow/features/projects/presentation/project_providers.dart';
import 'package:task_flow/features/tasks/presentation/task_providers.dart';

part 'import_providers.g.dart';

/// Saves a parsed plan.
@Riverpod(keepAlive: true)
PlanImporter planImporter(Ref ref) => PlanImporter(
  ref.watch(appDatabaseProvider),
  ref.watch(projectRepositoryProvider),
  ref.watch(taskRepositoryProvider),
  ref.watch(checklistRepositoryProvider),
);
