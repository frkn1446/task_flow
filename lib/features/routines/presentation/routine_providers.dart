import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:task_flow/core/clock/clock_providers.dart';
import 'package:task_flow/core/db/app_meta_store.dart';
import 'package:task_flow/core/db/db_providers.dart';
import 'package:task_flow/features/projects/presentation/project_providers.dart';
import 'package:task_flow/features/routines/data/routine_log_repository.dart';
import 'package:task_flow/features/routines/data/routine_pause_repository.dart';
import 'package:task_flow/features/routines/data/routine_pause_service.dart';
import 'package:task_flow/features/routines/data/routine_repository.dart';
import 'package:task_flow/features/routines/data/template_repository.dart';
import 'package:task_flow/features/routines/data/workout_set_log_repository.dart';
import 'package:task_flow/features/routines/domain/routine.dart';
import 'package:task_flow/features/routines/domain/routine_pause.dart';
import 'package:task_flow/features/routines/domain/routine_step.dart';
import 'package:task_flow/features/routines/domain/routine_template.dart';
import 'package:task_flow/features/routines/domain/workout_set_log.dart';

part 'routine_providers.g.dart';

Future<String> Function() _deviceIdOf(Ref ref) {
  final meta = AppMetaStore(ref.watch(appDatabaseProvider));
  return () async => await meta.get(AppMetaKeys.deviceId) ?? 'unknown-device';
}

/// The routine repository (routines and their steps).
@Riverpod(keepAlive: true)
RoutineRepository routineRepository(Ref ref) => RoutineRepository(
  ref.watch(appDatabaseProvider),
  ref.watch(clockProvider),
  ref.watch(idGeneratorProvider),
  _deviceIdOf(ref),
);

/// The routine results repository.
@Riverpod(keepAlive: true)
RoutineLogRepository routineLogRepository(Ref ref) => RoutineLogRepository(
  ref.watch(appDatabaseProvider),
  ref.watch(clockProvider),
  ref.watch(idGeneratorProvider),
  _deviceIdOf(ref),
);

/// The sets done in workout runs.
@Riverpod(keepAlive: true)
WorkoutSetLogRepository workoutSetLogRepository(Ref ref) =>
    WorkoutSetLogRepository(
      ref.watch(appDatabaseProvider),
      ref.watch(clockProvider),
      ref.watch(idGeneratorProvider),
      _deviceIdOf(ref),
    );

/// The pause repository.
@Riverpod(keepAlive: true)
RoutinePauseRepository routinePauseRepository(Ref ref) =>
    RoutinePauseRepository(
      ref.watch(appDatabaseProvider),
      ref.watch(clockProvider),
      ref.watch(idGeneratorProvider),
      _deviceIdOf(ref),
    );

/// Pauses routines and neutralises the days it covers.
@Riverpod(keepAlive: true)
RoutinePauseService routinePauseService(Ref ref) => RoutinePauseService(
  ref.watch(routinePauseRepositoryProvider),
  ref.watch(routineLogRepositoryProvider),
);

/// The user's own templates.
@Riverpod(keepAlive: true)
TemplateRepository templateRepository(Ref ref) => TemplateRepository(
  ref.watch(appDatabaseProvider),
  ref.watch(clockProvider),
  ref.watch(idGeneratorProvider),
  _deviceIdOf(ref),
);

/// Live list of all routines (not in the trash), in display order.
@riverpod
Stream<List<Routine>> routines(Ref ref) =>
    ref.watch(routineRepositoryProvider).watchAll();

/// One routine by id; `null` when it does not exist (or was deleted).
@riverpod
Stream<Routine?> routineById(Ref ref, String id) => ref
    .watch(routineRepositoryProvider)
    .watchAll()
    .map((all) => all.where((r) => r.id == id).firstOrNull);

/// The days an exercise (routine step) was done, newest first.
@riverpod
Future<List<WorkoutSession>> workoutHistory(Ref ref, String stepId) =>
    ref.watch(workoutSetLogRepositoryProvider).history(stepId);

/// The steps of one routine in order.
@riverpod
Stream<List<RoutineStep>> routineSteps(Ref ref, String routineId) =>
    ref.watch(routineRepositoryProvider).watchSteps(routineId);

/// The steps of every routine, by routine id.
@riverpod
Stream<Map<String, List<RoutineStep>>> allRoutineSteps(Ref ref) =>
    ref.watch(routineRepositoryProvider).watchAllSteps();

/// Every live pause.
@riverpod
Stream<List<RoutinePause>> routinePauses(Ref ref) =>
    ref.watch(routinePauseRepositoryProvider).watchAll();

/// The user's own templates.
@riverpod
Stream<List<Template>> userTemplates(Ref ref) =>
    ref.watch(templateRepositoryProvider).watchAll();
