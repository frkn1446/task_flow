import 'package:task_flow/core/clock/clock.dart';
import 'package:task_flow/core/db/app_database.dart';
import 'package:task_flow/core/db/app_meta_store.dart';
import 'package:task_flow/core/ids/ids.dart';
import 'package:task_flow/core/logging/logging.dart';
import 'package:task_flow/core/notifications/timer_notification_port.dart';
import 'package:task_flow/core/settings/settings_store.dart';
import 'package:task_flow/features/projects/data/project_repository.dart';
import 'package:task_flow/features/routines/data/routine_repository.dart';
import 'package:task_flow/features/tasks/data/task_repository.dart';
import 'package:task_flow/features/timer/data/timer_repository.dart';
import 'package:task_flow/features/timer/data/timer_service.dart';
import 'package:task_flow/features/timer/data/timer_target_resolver.dart';

/// Builds a [TimerService] from a database alone, for the places that have
/// no Riverpod container: a notification action or a reboot in a headless
/// engine.
TimerService buildTimerService({
  required AppDatabase db,
  required Clock clock,
  required AppLogger logger,
  required TimerNotificationPort port,
}) {
  final meta = AppMetaStore(db);
  Future<String> deviceId() async =>
      await meta.get(AppMetaKeys.deviceId) ?? 'unknown-device';
  final ids = UuidV7Generator(clock);
  return TimerService(
    repository: TimerRepository(db, clock, ids, deviceId),
    port: port,
    clock: clock,
    settings: SettingsStore(db, clock, logger),
    logger: logger,
    resolver: TimerTargetResolver(
      tasks: TaskRepository(db, clock, ids, deviceId),
      projects: ProjectRepository(db, clock, ids, deviceId),
      routines: RoutineRepository(db, clock, ids, deviceId),
    ),
  );
}
