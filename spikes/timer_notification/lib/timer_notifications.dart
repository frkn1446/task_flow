import 'dart:ui';

import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import 'spike_db.dart';

/// Spike for ROADMAP 0.2.2 (ongoing count-down notification with three
/// actions handled while the app is closed) and 0.2.5 (exact alarm that
/// survives a reboot).
const timerNotificationId = 1;
const alarmNotificationId = 3;
const timerTitle = 'Deep work';
const alarmTitle = 'Time is up';

const _timerChannel = 'timer';
const _alertChannel = 'timer_alert';

final FlutterLocalNotificationsPlugin notifications =
    FlutterLocalNotificationsPlugin();

AndroidFlutterLocalNotificationsPlugin get androidNotifications => notifications
    .resolvePlatformSpecificImplementation<
      AndroidFlutterLocalNotificationsPlugin
    >()!;

Future<void> initNotifications({required bool background}) async {
  tzdata.initializeTimeZones();
  tz.setLocalLocation(tz.UTC);
  await notifications.initialize(
    settings: const InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    ),
    onDidReceiveBackgroundNotificationResponse: background
        ? null
        : onBackgroundNotificationResponse,
  );
}

/// Runs in a separate engine/isolate started by the plugin, also when the
/// app process was dead before the action was tapped.
@pragma('vm:entry-point')
Future<void> onBackgroundNotificationResponse(NotificationResponse r) async {
  WidgetsFlutterBinding.ensureInitialized();
  DartPluginRegistrant.ensureInitialized();
  await initNotifications(background: true);
  await handleTimerAction(r.actionId, origin: 'background');
}

/// Starts a 25-minute timer: state in the database, ongoing notification.
Future<void> startTimer({required String origin}) async {
  final db = SpikeDb();
  try {
    final endAt = DateTime.now()
        .add(const Duration(minutes: 25))
        .millisecondsSinceEpoch;
    await db.setInt('endAt', endAt);
    await db.setInt('pausedRemaining', null);
    await showTimerNotification(endAt: endAt);
    await db.addEvent('start', origin);
  } finally {
    await db.close();
  }
}

/// Re-posts the ongoing notification from the stored state (boot restore).
Future<bool> restoreTimer({required String origin}) async {
  final db = SpikeDb();
  try {
    final endAt = await db.getInt('endAt');
    final paused = await db.getInt('pausedRemaining');
    if (endAt == null && paused == null) return false;
    await showTimerNotification(endAt: endAt, pausedRemaining: paused);
    await db.addEvent('restore', origin);
    return true;
  } finally {
    await db.close();
  }
}

Future<void> handleTimerAction(
  String? actionId, {
  required String origin,
}) async {
  final db = SpikeDb();
  try {
    final now = DateTime.now().millisecondsSinceEpoch;
    final endAt = await db.getInt('endAt');
    final paused = await db.getInt('pausedRemaining');
    const fiveMin = 5 * 60 * 1000;
    switch (actionId) {
      case 'pause' when paused == null && endAt != null:
        await db.setInt('pausedRemaining', endAt - now);
        await db.setInt('endAt', null);
        await showTimerNotification(pausedRemaining: endAt - now);
      case 'pause' when paused != null:
        await db.setInt('endAt', now + paused);
        await db.setInt('pausedRemaining', null);
        await showTimerNotification(endAt: now + paused);
      case 'plus5' when paused != null:
        await db.setInt('pausedRemaining', paused + fiveMin);
        await showTimerNotification(pausedRemaining: paused + fiveMin);
      case 'plus5' when endAt != null:
        await db.setInt('endAt', endAt + fiveMin);
        await showTimerNotification(endAt: endAt + fiveMin);
      case 'finish':
        await db.setInt('endAt', null);
        await db.setInt('pausedRemaining', null);
        await notifications.cancel(id: timerNotificationId);
    }
    await db.addEvent('action:$actionId', origin);
  } finally {
    await db.close();
  }
}

Future<void> showTimerNotification({int? endAt, int? pausedRemaining}) {
  final running = endAt != null;
  final body = running
      ? 'Project spike'
      : 'Paused, ${(pausedRemaining! / 60000).round()} min left';
  return notifications.show(
    id: timerNotificationId,
    title: timerTitle,
    body: body,
    notificationDetails: NotificationDetails(
      android: AndroidNotificationDetails(
        _timerChannel,
        'Timer',
        importance: Importance.low,
        priority: Priority.low,
        ongoing: true,
        autoCancel: false,
        onlyAlertOnce: true,
        showWhen: running,
        when: endAt,
        usesChronometer: running,
        chronometerCountDown: true,
        actions: [
          AndroidNotificationAction(
            'pause',
            running ? 'Pause' : 'Resume',
            cancelNotification: false,
          ),
          const AndroidNotificationAction('finish', 'Finish'),
          const AndroidNotificationAction(
            'plus5',
            '+5 min',
            cancelNotification: false,
          ),
        ],
      ),
    ),
  );
}

/// Exact alarm through `USE_EXACT_ALARM` (no user prompt). The plugin's
/// `ScheduledNotificationBootReceiver` re-registers it after a reboot.
Future<void> scheduleAlarm(Duration after) => notifications.zonedSchedule(
  id: alarmNotificationId,
  title: alarmTitle,
  body: 'Spike alarm',
  scheduledDate: tz.TZDateTime.now(tz.UTC).add(after),
  androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
  notificationDetails: const NotificationDetails(
    android: AndroidNotificationDetails(
      _alertChannel,
      'Timer alert',
      importance: Importance.high,
      priority: Priority.high,
    ),
  ),
);
