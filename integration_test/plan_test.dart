import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:patrol/patrol.dart';
import 'package:task_flow/core/clock/today_provider.dart';
import 'package:task_flow/core/notifications/plan_notification_port.dart';
import 'package:task_flow/core/notifications/timer_notification_port.dart';
import 'package:task_flow/features/today/presentation/today_providers.dart';

import 'app_support.dart';

// ROADMAP 2.6.9 on a real Android system: tapping a planning notification
// opens the planning screen, and a day planned in the evening gets no
// morning notification.
void main() {
  const port = ChannelPlanNotificationPort();

  Future<T> until<T>(
    PatrolIntegrationTester $,
    Future<T?> Function() read, {
    int seconds = 30,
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

  patrolTest('tapping the planning notification opens "Günü planla"', (
    $,
  ) async {
    await $.pumpWidgetAndSettle(await bootstrapForTest());
    final granted = const ChannelTimerNotificationPort().requestPermission();
    if (await $.platform.mobile.isPermissionDialogVisible(
      timeout: const Duration(seconds: 10),
    )) {
      await $.platform.mobile.grantPermissionWhenInUse();
    }
    expect(await granted.timeout(permissionAnswerLimit), isTrue);

    await port.schedule([
      ScheduledNotification(
        id: 'patrol-plan',
        atMs: DateTime.now().millisecondsSinceEpoch + 3000,
        channel: 'planning',
        title: 'Yarını planla',
        text: 'Yarın için birkaç dakika ayır.',
        target: '/plan',
      ),
    ]);
    await Future<void>.delayed(const Duration(seconds: 5));
    await $.platform.mobile.openNotifications();
    await $.platform.mobile.tapOnNotificationBySelector(
      Selector(textContains: 'Yarını planla'),
    );
    await until($, () async {
      await $.pump(const Duration(milliseconds: 300));
      return find.text('Planı onayla').evaluate().isEmpty ? null : true;
    }, what: 'the planning screen');
    expect($('Planı onayla'), findsOneWidget);
  });

  patrolTest('a day planned in the evening gets no morning notification', (
    $,
  ) async {
    await $.pumpWidgetAndSettle(await bootstrapForTest());
    final container = ProviderScope.containerOf(
      $.tester.element(find.byType(Scaffold).first),
    );
    final tomorrow = container.read(todayProvider).addDays(1).toIso();
    final morning = 'plan-morning:$tomorrow';

    // The app keeps the system schedule in step by itself.
    await until($, () async {
      final ids = await port.pending();
      return ids.contains(morning) ? ids : null;
    }, what: 'the morning notification of tomorrow');

    await container
        .read(dayPlanRepositoryProvider)
        .markPlanned(container.read(todayProvider).addDays(1));
    await until($, () async {
      final ids = await port.pending();
      return ids.contains(morning) ? null : ids;
    }, what: 'the morning notification to be dropped');
    expect(await port.pending(), isNot(contains(morning)));
  });
}
