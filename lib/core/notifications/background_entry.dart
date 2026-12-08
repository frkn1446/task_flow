import 'dart:ui';

import 'package:flutter/widgets.dart';
import 'package:task_flow/core/clock/clock.dart';
import 'package:task_flow/core/db/app_meta_store.dart';
import 'package:task_flow/core/db/connection.dart';
import 'package:task_flow/core/ids/ids.dart';
import 'package:task_flow/core/logging/logging.dart';
import 'package:task_flow/core/notifications/timer_notification_port.dart';
import 'package:task_flow/features/tasks/data/task_repository.dart';
import 'package:task_flow/features/timer/data/timer_factory.dart';
import 'package:task_flow/features/widgets/presentation/widget_refresh.dart';

/// Dart entry run by the Android code in a headless engine when a timer
/// notification action is tapped (the app may be closed). [args] are the
/// action (`pause` | `resume` | `finish` | `plus5`) and the session id
/// (ROADMAP 1.8.4, DECISIONS §8). It changes the session in the shared
/// database, posts the updated notification and tells the engine to stop.
@pragma('vm:entry-point')
Future<void> timerActionMain(List<String> args) async {
  WidgetsFlutterBinding.ensureInitialized();
  DartPluginRegistrant.ensureInitialized();
  const port = ChannelTimerNotificationPort();
  const logger = ConsoleLogger();
  final db = openAppDatabase();
  try {
    final service = buildTimerService(
      db: db,
      clock: const SystemClock(),
      logger: logger,
      port: port,
    );
    final action = args.isNotEmpty ? args[0] : '';
    final id = args.length > 1 ? args[1] : '';
    switch (action) {
      case 'pause':
        await service.pause(id);
      case 'resume':
        await service.resume(id);
      case 'finish':
        await service.finish(id);
      case 'plus5':
        await service.plusFive(id);
      default:
        logger.warning('timer', 'Unknown notification action "$action"');
        await service.sync();
    }
  } on Object catch (error, stack) {
    logger.error(
      'timer',
      'Notification action failed',
      error: error,
      stackTrace: stack,
    );
  } finally {
    await db.close();
    await port.done();
  }
}

/// Dart entry run in a headless engine for the home screen widgets, with
/// the app possibly closed. [args]: `complete <task id>` when the "✓" of
/// the Bugün widget is tapped (ROADMAP 4.4.5): the task is ticked in the
/// shared database; `refresh` at the start of a new day (DECISIONS C39).
/// Both then work the widget snapshot out again with the app's own
/// providers, so the status widget follows. Tells the engine to stop.
@pragma('vm:entry-point')
Future<void> widgetActionMain(List<String> args) async {
  WidgetsFlutterBinding.ensureInitialized();
  DartPluginRegistrant.ensureInitialized();
  const port = ChannelTimerNotificationPort();
  const logger = ConsoleLogger();
  final db = openAppDatabase();
  try {
    const clock = SystemClock();
    final meta = AppMetaStore(db);
    final tasks = TaskRepository(
      db,
      clock,
      UuidV7Generator(clock),
      () async => await meta.get(AppMetaKeys.deviceId) ?? 'unknown-device',
    );
    if (args.length > 1 && args[0] == 'complete') await tasks.complete(args[1]);
    await refreshWidgets(db: db, logger: logger);
  } on Object catch (error, stack) {
    logger.error(
      'widgets',
      'Widget action failed',
      error: error,
      stackTrace: stack,
    );
  } finally {
    await db.close();
    await port.done();
  }
}
