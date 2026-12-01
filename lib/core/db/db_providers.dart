import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:task_flow/core/db/app_database.dart';
import 'package:task_flow/core/db/ui_state_store.dart';

part 'db_providers.g.dart';

/// The open database. `main` (and every test) must override it, so there is
/// never an accidental second connection.
@Riverpod(keepAlive: true)
AppDatabase appDatabase(Ref ref) =>
    throw UnimplementedError('appDatabaseProvider must be overridden');

/// Per-device view state (folded projects and the like).
@Riverpod(keepAlive: true)
UiStateStore uiStateStore(Ref ref) =>
    UiStateStore(ref.watch(appDatabaseProvider));

/// Whether the project [projectId] is folded on this device (DECISIONS D7).
@riverpod
Stream<bool> projectCollapsed(Ref ref, String projectId) => ref
    .watch(uiStateStoreProvider)
    .watchFlag(UiStateStore.projectCollapsedKey(projectId));
