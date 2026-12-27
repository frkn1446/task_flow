import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:task_flow/core/clock/clock_providers.dart';
import 'package:task_flow/core/db/app_meta_store.dart';
import 'package:task_flow/core/db/db_providers.dart';
import 'package:task_flow/features/projects/domain/project.dart';
import 'package:task_flow/features/projects/presentation/project_providers.dart';
import 'package:task_flow/features/tasks/data/checklist_repository.dart';
import 'package:task_flow/features/tasks/data/tag_repository.dart';
import 'package:task_flow/features/tasks/data/task_repository.dart';
import 'package:task_flow/features/tasks/domain/task.dart';

part 'task_providers.g.dart';

@Riverpod(keepAlive: true)
TaskRepository taskRepository(Ref ref) {
  final db = ref.watch(appDatabaseProvider);
  final meta = AppMetaStore(db);
  return TaskRepository(
    db,
    ref.watch(clockProvider),
    ref.watch(idGeneratorProvider),
    () async => await meta.get(AppMetaKeys.deviceId) ?? 'unknown-device',
  );
}

@Riverpod(keepAlive: true)
ChecklistRepository checklistRepository(Ref ref) {
  final db = ref.watch(appDatabaseProvider);
  final meta = AppMetaStore(db);
  return ChecklistRepository(
    db,
    ref.watch(clockProvider),
    ref.watch(idGeneratorProvider),
    () async => await meta.get(AppMetaKeys.deviceId) ?? 'unknown-device',
  );
}

@Riverpod(keepAlive: true)
TagRepository tagRepository(Ref ref) {
  final db = ref.watch(appDatabaseProvider);
  final meta = AppMetaStore(db);
  return TagRepository(
    db,
    ref.watch(clockProvider),
    ref.watch(idGeneratorProvider),
    () async => await meta.get(AppMetaKeys.deviceId) ?? 'unknown-device',
  );
}

/// Every live task, in `(sortKey, id)` order.
@riverpod
Stream<List<Task>> allTasks(Ref ref) =>
    ref.watch(taskRepositoryProvider).watchAll();

/// The live tasks somebody is asked to work on: those of active projects and
/// of the Inbox. A project that is on hold, for someday, archived or deleted
/// asks for nothing, so whatever plans, reminds or calls something late
/// takes this list and not [allTasks] (DNT-35).
@riverpod
List<Task> activeTasks(Ref ref) {
  final active = {
    for (final p in ref.watch(projectsProvider).value ?? const <Project>[])
      if (p.status == ProjectStatus.active) p.id,
  };
  return [
    for (final t in ref.watch(allTasksProvider).value ?? const <Task>[])
      if (t.projectId == null || active.contains(t.projectId)) t,
  ];
}

/// The live tasks of one project in order, done ones included.
@riverpod
Stream<List<Task>> projectTasks(Ref ref, String projectId) =>
    ref.watch(taskRepositoryProvider).watchProject(projectId);

/// One live task; `null` when it does not exist (or was deleted).
@riverpod
Stream<Task?> taskById(Ref ref, String id) =>
    ref.watch(taskRepositoryProvider).watch(id);

/// The sub-steps of one task in order.
@riverpod
Stream<List<ChecklistItem>> checklistOf(Ref ref, String taskId) =>
    ref.watch(checklistRepositoryProvider).watch(taskId);

/// All live tags by name.
@riverpod
Stream<List<Tag>> allTags(Ref ref) =>
    ref.watch(tagRepositoryProvider).watchAll();

/// The ids of the tags on one task.
@riverpod
Stream<Set<String>> tagIdsOf(Ref ref, String taskId) =>
    ref.watch(tagRepositoryProvider).watchTagIds(taskId);
