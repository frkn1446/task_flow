import 'dart:io' show Platform;

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:task_flow/core/clock/clock_providers.dart';
import 'package:task_flow/core/db/db_providers.dart';
import 'package:task_flow/core/logging/logging_providers.dart';
import 'package:task_flow/core/settings/settings.dart';
import 'package:task_flow/features/projects/presentation/project_providers.dart';
import 'package:task_flow/features/routines/presentation/routine_providers.dart';
import 'package:task_flow/features/tasks/presentation/attachments/attachment_providers.dart';
import 'package:task_flow/features/tasks/presentation/task_providers.dart';
import 'package:task_flow/features/trash/data/trash_repository.dart';
import 'package:task_flow/features/trash/domain/trash_entry.dart';

part 'trash_providers.g.dart';

@Riverpod(keepAlive: true)
TrashRepository trashRepository(Ref ref) => TrashRepository(
  ref.watch(appDatabaseProvider),
  ref.watch(clockProvider),
  ref.watch(projectRepositoryProvider),
  ref.watch(taskRepositoryProvider),
  ref.watch(routineRepositoryProvider),
  ref.watch(attachmentRepositoryProvider),
);

/// The trash as a live list.
@riverpod
Stream<List<TrashEntry>> trashEntries(Ref ref) =>
    ref.watch(trashRepositoryProvider).watch();

/// Whether the app runs its housekeeping (trash cleanup) at start and on
/// resume. Tests leave it off and call the repository directly.
@Riverpod(keepAlive: true)
bool maintenanceEnabled(Ref ref) =>
    Platform.isAndroid ||
    (Platform.isWindows && !Platform.environment.containsKey('FLUTTER_TEST'));

/// Removes what outlived the retention period; logs what went.
@riverpod
Future<int> trashCleanup(Ref ref) async {
  try {
    final days = await ref
        .read(settingsStoreProvider)
        .read(AppSettings.trashDays);
    final removed = await ref.read(trashRepositoryProvider).cleanup(days);
    if (removed > 0) {
      ref.read(appLoggerProvider).info('trash', 'Cleaned $removed old items');
    }
    return removed;
  } on Object catch (error, stack) {
    ref
        .read(appLoggerProvider)
        .error(
          'trash',
          'Trash cleanup failed',
          error: error,
          stackTrace: stack,
        );
    return 0;
  }
}
