import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:task_flow/core/clock/clock_providers.dart';
import 'package:task_flow/core/db/app_meta_store.dart';
import 'package:task_flow/core/db/db_providers.dart';
import 'package:task_flow/core/ids/ids.dart';
import 'package:task_flow/features/projects/data/project_repository.dart';
import 'package:task_flow/features/projects/domain/project.dart';

part 'project_providers.g.dart';

/// Id generator for new records.
@Riverpod(keepAlive: true)
IdGenerator idGenerator(Ref ref) => UuidV7Generator(ref.watch(clockProvider));

/// The project repository.
@Riverpod(keepAlive: true)
ProjectRepository projectRepository(Ref ref) {
  final db = ref.watch(appDatabaseProvider);
  final meta = AppMetaStore(db);
  return ProjectRepository(
    db,
    ref.watch(clockProvider),
    ref.watch(idGeneratorProvider),
    () async => await meta.get(AppMetaKeys.deviceId) ?? 'unknown-device',
  );
}

/// Live list of all projects (not in the trash) in display order.
@riverpod
Stream<List<Project>> projects(Ref ref) =>
    ref.watch(projectRepositoryProvider).watchAll();

/// One project by id; `null` when it does not exist (or was deleted).
@riverpod
Stream<Project?> projectById(Ref ref, String id) => ref
    .watch(projectRepositoryProvider)
    .watchAll()
    .map((all) => all.where((p) => p.id == id).firstOrNull);
