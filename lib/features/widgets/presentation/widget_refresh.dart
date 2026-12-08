import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:task_flow/core/clock/clock.dart';
import 'package:task_flow/core/clock/clock_providers.dart';
import 'package:task_flow/core/db/db.dart';
import 'package:task_flow/core/db/db_providers.dart';
import 'package:task_flow/core/logging/logging.dart';
import 'package:task_flow/core/notifications/widget_port.dart';
import 'package:task_flow/core/settings/settings.dart';
import 'package:task_flow/features/widgets/presentation/widget_providers.dart';

/// The widget snapshot once its queries have loaded: the first value comes
/// from empty lists while the database answers, so the value that stays
/// unchanged for [quiet] is taken (at the latest after [limit]).
Future<WidgetSnapshot> settledWidgetSnapshot(
  ProviderContainer container, {
  Duration quiet = const Duration(milliseconds: 700),
  Duration limit = const Duration(seconds: 8),
}) async {
  final done = Completer<WidgetSnapshot>();
  Timer? calm;
  void take(WidgetSnapshot value) {
    if (!done.isCompleted) done.complete(value);
  }

  late WidgetSnapshot last;
  final sub = container.listen<WidgetSnapshot>(widgetSnapshotProvider, (
    _,
    next,
  ) {
    last = next;
    calm?.cancel();
    calm = Timer(quiet, () => take(last));
  }, fireImmediately: true);
  final cap = Timer(limit, () => take(last));
  try {
    return await done.future;
  } finally {
    sub.close();
    calm?.cancel();
    cap.cancel();
  }
}

/// Works the widget snapshot out from [db] without the app's UI and hands it
/// to the widgets (DECISIONS C39): run by the headless engine at the start
/// of a new day and after the Bugün widget ticked a task off, when the app
/// may be closed. The same providers as in the app do the counting.
Future<void> refreshWidgets({
  required AppDatabase db,
  required AppLogger logger,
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
    await port.update(await settledWidgetSnapshot(container));
  } finally {
    container.dispose();
  }
}
