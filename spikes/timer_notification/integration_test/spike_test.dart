import 'package:flutter_test/flutter_test.dart';
import 'package:patrol/patrol.dart';
import 'package:timer_spike/live_update.dart';
import 'package:timer_spike/main.dart';
import 'package:timer_spike/spike_db.dart';
import 'package:timer_spike/timer_notifications.dart';

/// Pass `--dart-define=EXPECT_PROMOTED=true` on the 36.1 AVD (DNT-3).
const expectPromoted = bool.fromEnvironment('EXPECT_PROMOTED');

Future<void> launchAndStart(PatrolIntegrationTester $) async {
  await initNotifications(background: false);
  await $.pumpWidgetAndSettle(const SpikeApp());
  await $(#start).tap();
  // 0.2.1: the Android 13+ notification permission dialog.
  if (await $.platform.mobile.isPermissionDialogVisible(
    timeout: const Duration(seconds: 5),
  )) {
    await $.platform.mobile.grantPermissionWhenInUse();
  }
  await $.pumpAndSettle();
  expect($('permission=true'), findsOneWidget);
}

/// Titles of this app's notifications, straight from NotificationManager
/// (Patrol's getNotifications only scrapes what is on screen).
Future<List<String?>> activeTitles() async => [
  for (final n in await notifications.getActiveNotifications()) n.title,
];

/// The Kotlin bridge answers after it read the posted flags back.
Future<String> waitForStatus(PatrolIntegrationTester $, String part) async {
  for (var i = 0; i < 20; i++) {
    await $.pump(const Duration(milliseconds: 250));
    final text = $(#status).text ?? '';
    if (text.contains(part)) return text;
  }
  return $(#status).text ?? '';
}

Future<List<String>> waitForEvent(String event) async {
  final db = SpikeDb();
  try {
    var events = <String>[];
    for (var i = 0; i < 40 && !events.contains(event); i++) {
      await Future<void>.delayed(const Duration(milliseconds: 250));
      events = await db.events();
    }
    return events;
  } finally {
    await db.close();
  }
}

Future<int?> readInt(String key) async {
  final db = SpikeDb();
  try {
    return await db.getInt(key);
  } finally {
    await db.close();
  }
}

Future<void> tapAction(String title) async {
  expect(await LiveUpdateBridge.fireAction(timerNotificationId, title), isTrue);
}

Future<void> timerActions() async {
  final before = DateTime.now().millisecondsSinceEpoch;
  await tapAction('+5 min');
  var events = await waitForEvent('action:plus5@background');
  expect(events, containsAllInOrder(['start@main', 'action:plus5@background']));
  final endAt = (await readInt('endAt'))!;
  expect(
    endAt - before,
    greaterThan(const Duration(minutes: 29).inMilliseconds),
  );

  await tapAction('Pause');
  events = await waitForEvent('action:pause@background');
  expect(events, contains('action:pause@background'));
  expect(await readInt('pausedRemaining'), isNotNull);
  // The re-posted notification offers Resume instead of Pause.
  await Future<void>.delayed(const Duration(milliseconds: 500));
  await tapAction('Resume');
  await Future<void>.delayed(const Duration(seconds: 1));
  expect(await readInt('pausedRemaining'), isNull);

  await tapAction('Finish');
  events = await waitForEvent('action:finish@background');
  expect(events, contains('action:finish@background'));
}

void main() {
  patrolTest('timer notification actions write to the DB from the background', (
    $,
  ) async {
    await launchAndStart($);

    expect(await activeTitles(), contains(timerTitle));

    // The shade must open and close cleanly with the ongoing notification.
    await $.platform.mobile.openNotifications();
    await $.platform.mobile.closeNotifications();
    await timerActions();
    expect(await activeTitles(), isNot(contains(timerTitle)));
  });

  patrolTest('live update bridge posts a progress notification', ($) async {
    await launchAndStart($);
    await $(#live).tap();
    final status = await waitForStatus($, 'mode=');
    // ignore: avoid_print
    print('live status: $status');
    // DNT-3: promotion arrives with 36.1; 36.0 must fall back.
    if (expectPromoted) {
      expect(status, contains('mode=live'));
      expect(status, contains('promoted=true'));
    } else if (status.contains('canPost=false')) {
      expect(status, contains('mode=fallback'));
    }
    expect(await activeTitles(), contains('Live update'));
  });

  patrolTest('live update fallback posts a plain ongoing notification', (
    $,
  ) async {
    await launchAndStart($);
    await $(#fallback).tap();
    final status = await waitForStatus($, 'mode=');
    expect(status, contains('mode=fallback'));
    expect(status, contains('promoted=false'));
    expect(await activeTitles(), contains('Live fallback'));
  });

  patrolTest('exact alarm fires on time without a prompt', ($) async {
    await launchAndStart($);
    await $(#alarm).tap();
    await $.pumpAndSettle();
    expect($('exact=true'), findsOneWidget);
    await $.platform.mobile.pressHome();
    await Future<void>.delayed(const Duration(seconds: 8));
    expect(await activeTitles(), contains(alarmTitle));
  });
}
