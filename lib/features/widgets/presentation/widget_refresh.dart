import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:task_flow/core/clock/clock.dart';
import 'package:task_flow/core/clock/clock_providers.dart';
import 'package:task_flow/core/db/db.dart';
import 'package:task_flow/core/db/db_providers.dart';
import 'package:task_flow/core/db/ui_state_store.dart';
import 'package:task_flow/core/logging/logging.dart';
import 'package:task_flow/core/notifications/timer_notification_port.dart';
import 'package:task_flow/core/notifications/widget_port.dart';
import 'package:task_flow/core/platform/device_bit_provider.dart';
import 'package:task_flow/core/settings/settings.dart';
import 'package:task_flow/features/timer/data/surface_actions.dart';
import 'package:task_flow/features/timer/data/timer_factory.dart';
import 'package:task_flow/features/timer/data/work_service.dart';
import 'package:task_flow/features/widgets/presentation/widget_providers.dart';

/// The first complete widget snapshot of [container]: never one from lists
/// that are still loading (DNT-34 F7). Throws when the data does not answer
/// within [limit].
Future<WidgetSnapshot> loadedWidgetSnapshot(
  ProviderContainer container, {
  Duration limit = const Duration(seconds: 6),
}) async {
  final done = Completer<WidgetSnapshot>();
  final sub = container.listen<WidgetSnapshot?>(widgetSnapshotProvider, (
    _,
    next,
  ) {
    if (next != null && !done.isCompleted) done.complete(next);
  }, fireImmediately: true);
  try {
    return await done.future.timeout(limit);
  } finally {
    sub.close();
  }
}

/// Works the widget snapshot out from [db] without the app's UI and hands it
/// to the widgets: the same providers as in the app do the counting, so
/// every surface shows the same numbers (DECISIONS C39, DNT-34 F).
Future<void> refreshWidgets({
  required AppDatabase db,
  required AppLogger logger,
  int deviceBit = 1,
  Clock clock = const SystemClock(),
  WidgetPort port = const ChannelWidgetPort(),
}) async {
  final settings = await SettingsStore(db, clock, logger).loadRaw();
  final container = ProviderContainer(
    overrides: [
      appDatabaseProvider.overrideWithValue(db),
      clockProvider.overrideWithValue(clock),
      appLoggerProvider.overrideWithValue(logger),
      initialSettingsProvider.overrideWithValue(settings),
    ],
  );
  try {
    container.read(deviceBitProvider.notifier).use(deviceBit);
    await port.update(await loadedWidgetSnapshot(container));
  } finally {
    container.dispose();
  }
}

/// Runs one job from outside the app: a tap on the notification, a widget
/// or a tile ([args] = surface, action, its arguments), or `refresh` when
/// only time has moved on; [at] is when it was tapped. It goes through the
/// one work service, posts the notification again and then works the widgets
/// out. Whatever goes wrong is thrown, so the Android side can take its early
/// drawing back.
Future<void> runSurfaceJob(
  List<String> args, {
  required AppDatabase db,
  required AppLogger logger,
  DateTime? at,
  int deviceBit = 1,
  Clock clock = const SystemClock(),
  TimerNotificationPort timerPort = const ChannelTimerNotificationPort(),
  WidgetPort widgetPort = const ChannelWidgetPort(),
}) async {
  WorkService workAt(Clock clock) =>
      buildWorkService(db: db, clock: clock, logger: logger, port: timerPort);
  final work = workAt(clock);
  if (args.first == 'refresh') {
    // Perhaps a new day: what was left paused yesterday is closed.
    await work.closeStale(await work.timer.today());
    await work.timer.sync();
  } else {
    final surface = Surface.values.byName(args.first);
    final changed = await runSurfaceAction(
      // The engine takes a moment to start; what counts is the tap.
      at == null ? work : workAt(FixedClock(at)),
      UiStateStore(db),
      surface,
      args[1],
      args.skip(2).toList(),
    );
    // Nothing changed: what the surface shows was behind.
    if (!changed) await work.timer.sync();
  }
  await refreshWidgets(
    db: db,
    logger: logger,
    deviceBit: deviceBit,
    clock: clock,
    port: widgetPort,
  );
}
