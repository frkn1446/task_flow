import 'dart:ui';

import 'package:flutter/widgets.dart';
import 'package:task_flow/core/clock/clock.dart';
import 'package:task_flow/core/db/connection.dart';
import 'package:task_flow/core/db/ui_state_store.dart';
import 'package:task_flow/core/logging/logging.dart';
import 'package:task_flow/core/notifications/timer_notification_port.dart';
import 'package:task_flow/features/timer/data/surface_actions.dart';
import 'package:task_flow/features/timer/data/timer_factory.dart';
import 'package:task_flow/features/widgets/presentation/widget_refresh.dart';

/// Dart entry run by the Android code in a headless engine when a timer
/// notification action or a quick settings tile is tapped (the app may be
/// closed). [args] are the action (`pause` | `resume` | `finish` | `plus5`)
/// and the session id (ROADMAP 1.8.4, DECISIONS §8).
@pragma('vm:entry-point')
Future<void> timerActionMain(List<String> args) =>
    _run(Surface.notification, args);

/// Dart entry run in a headless engine for the home screen widgets, with
/// the app possibly closed. [args]: an action of [surfaceActions] with its
/// arguments, or `refresh` when only time has moved on (DECISIONS C39).
@pragma('vm:entry-point')
Future<void> widgetActionMain(List<String> args) => _run(Surface.widget, args);

/// Changes the shared database through the one work service, posts the
/// updated notification, works the widget snapshot out again with the app's
/// own providers (every surface shows the same numbers, DNT-34 F) and tells
/// the engine to stop.
Future<void> _run(Surface surface, List<String> args) async {
  WidgetsFlutterBinding.ensureInitialized();
  DartPluginRegistrant.ensureInitialized();
  const port = ChannelTimerNotificationPort();
  const logger = ConsoleLogger();
  final db = openAppDatabase();
  try {
    final work = buildWorkService(
      db: db,
      clock: const SystemClock(),
      logger: logger,
      port: port,
    );
    final action = args.isEmpty ? '' : args.first;
    if (action != 'refresh') {
      final changed = await runSurfaceAction(
        work,
        UiStateStore(db),
        surface,
        action,
        args.skip(1).toList(),
      );
      // Nothing changed: what the surface shows was behind.
      if (!changed) await work.timer.sync();
    }
    await refreshWidgets(db: db, logger: logger);
  } on Object catch (error, stack) {
    logger.error(
      surface.name,
      'Action $args failed',
      error: error,
      stackTrace: stack,
    );
  } finally {
    await db.close();
    await port.done();
  }
}
