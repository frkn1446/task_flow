import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:patrol/patrol.dart';
import 'package:task_flow/core/engines/timer/timer.dart';
import 'package:task_flow/core/notifications/timer_notification_port.dart';
import 'package:task_flow/core/settings/settings.dart';
import 'package:task_flow/features/timer/domain/timer_record.dart';
import 'package:task_flow/features/timer/presentation/timer_providers.dart';

import 'app_support.dart';

// ROADMAP 1.8.13 on a real Android system: the ongoing notification, its
// actions (the same PendingIntents System UI sends, run by the headless
// engine), the time-is-up alert, the reminder chime, overtime, and the
// restore a reboot does. The Live Update promotion is checked when the
// system supports it (task_flow_telefon_36_1); the other AVD falls back to
// the plain ongoing notification.
//
// A running timer ticks every second, so nothing here waits for the UI to
// settle while a timer runs.
void main() {
  const port = ChannelTimerNotificationPort();

  Future<T> until<T>(
    PatrolIntegrationTester $,
    Future<T?> Function() read, {
    int seconds = 20,
    String what = 'condition',
  }) async {
    final end = DateTime.now().add(Duration(seconds: seconds));
    while (DateTime.now().isBefore(end)) {
      final value = await read();
      if (value != null) return value;
      await $.pump(const Duration(milliseconds: 500));
      await Future<void>.delayed(const Duration(milliseconds: 500));
    }
    fail('Timed out waiting for $what');
  }

  patrolTest('timer: actions, alert, chime, overtime, restore', ($) async {
    await $.pumpWidgetAndSettle(await bootstrapForTest());
    final container = ProviderScope.containerOf(
      $.tester.element(find.byType(Scaffold).first),
    );
    final service = container.read(timerServiceProvider);
    final repo = container.read(timerRepositoryProvider);
    final store = container.read(settingsStoreProvider);

    // The permission dialog of Android 13+.
    final granted = port.requestPermission();
    expect(
      await $.platform.mobile.isPermissionDialogVisible(
        timeout: const Duration(seconds: 10),
      ),
      isTrue,
    );
    await $.platform.mobile.grantPermissionWhenInUse();
    expect(await granted.timeout(permissionAnswerLimit), isTrue);
    await store.write(AppSettings.timerChimeInterval, 1);

    Future<TimerRecord?> reload(String id) => repo.get(id);

    // 1. Start, then pause / resume / +5 / finish from the notification.
    var record = await service.start(TimerTargetType.free, plannedMin: 10);
    var status = await until($, () async {
      final s = await port.status();
      return s.posted ? s : null;
    }, what: 'the ongoing notification');
    if (status.liveSupported) {
      status = await until($, () async {
        final s = await port.status();
        return s.promoted ? s : null;
      }, what: 'the Live Update promotion');
    }
    expect(status.enabled, isTrue);

    await $.pump(const Duration(seconds: 2));
    expect($('Serbest çalışma'), findsWidgets); // Bugün's stuck card

    expect(await port.fireAction('Duraklat'), isTrue);
    await until(
      $,
      () async => (await reload(record.id))!.session.state == TimerState.paused
          ? true
          : null,
      what: 'pause from the notification',
    );
    expect(await port.fireAction('Devam'), isTrue);
    await until(
      $,
      () async => (await reload(record.id))!.isRunning ? true : null,
      what: 'resume from the notification',
    );
    expect(await port.fireAction('+5 dk'), isTrue);
    await until(
      $,
      () async => (await reload(record.id))!.session.plannedMs == 15 * minuteMs
          ? true
          : null,
      what: '+5 from the notification',
    );
    expect(await port.fireAction('Bitir'), isTrue);
    await until(
      $,
      () async =>
          (await reload(record.id))!.session.state == TimerState.finished
          ? true
          : null,
      what: 'finish from the notification',
    );
    await until(
      $,
      () async => (await port.status()).posted ? null : true,
      what: 'the notification to go',
    );

    // 2. A one-minute timer: the chime and the time-is-up alert come on
    // their own (exact alarms), and the notification turns to overtime.
    record = await service.start(TimerTargetType.free, plannedMin: 1);
    var sawChime = false;
    var sawAlert = false;
    final end = DateTime.now().add(const Duration(seconds: 100));
    while (DateTime.now().isBefore(end) && !(sawChime && sawAlert)) {
      final s = await port.status();
      sawChime |= s.chimePosted;
      sawAlert |= s.alertPosted;
      await $.pump(const Duration(milliseconds: 500));
      await Future<void>.delayed(const Duration(milliseconds: 500));
    }
    expect(sawChime, isTrue, reason: 'reminder chime');
    expect(sawAlert, isTrue, reason: 'time-is-up alert');
    final over = (await reload(record.id))!;
    expect(
      isOvertime(over.session, DateTime.now().millisecondsSinceEpoch),
      isTrue,
    );
    expect((await port.status()).posted, isTrue);

    // 3. A notification that is gone comes back, as after a reboot.
    await port.testDismiss();
    expect((await port.status()).posted, isFalse);
    await port.testRestore();
    expect((await port.status()).posted, isTrue);

    // 4. The app start rebuilds it from the database as well.
    await port.testDismiss();
    await service.sync();
    expect((await port.status()).posted, isTrue);

    await service.finish(record.id);
    await until(
      $,
      () async => (await port.status()).posted ? null : true,
      what: 'the notification to go',
    );
  });
}
