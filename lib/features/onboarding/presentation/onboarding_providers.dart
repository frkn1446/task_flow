import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:task_flow/core/clock/clock_providers.dart';
import 'package:task_flow/core/clock/today_provider.dart';
import 'package:task_flow/core/db/app_meta_store.dart';
import 'package:task_flow/core/db/db_providers.dart';
import 'package:task_flow/features/onboarding/data/sample_data_service.dart';
import 'package:task_flow/features/projects/presentation/project_providers.dart';
import 'package:task_flow/features/routines/presentation/routine_providers.dart';
import 'package:task_flow/features/tasks/presentation/task_providers.dart';
import 'package:task_flow/features/trash/presentation/trash_providers.dart';

part 'onboarding_providers.g.dart';

@Riverpod(keepAlive: true)
AppMetaStore appMetaStore(Ref ref) =>
    AppMetaStore(ref.watch(appDatabaseProvider));

@Riverpod(keepAlive: true)
SampleDataService sampleDataService(Ref ref) => SampleDataService(
  ref.watch(clockProvider),
  () => ref.read(todayProvider),
  ref.watch(appMetaStoreProvider),
  ref.watch(projectRepositoryProvider),
  ref.watch(taskRepositoryProvider),
  ref.watch(routineRepositoryProvider),
  ref.watch(trashRepositoryProvider),
);

/// Whether the first start shows the introduction. `main` turns it on; tests
/// and the Patrol runs (which start on clean data) leave it off.
@Riverpod(keepAlive: true)
bool onboardingEnabled(Ref ref) => false;

/// Whether sample data is present (the "Örnek verileri sil" row shows).
@riverpod
Future<bool> sampleDataExists(Ref ref) =>
    ref.watch(sampleDataServiceProvider).exists();
