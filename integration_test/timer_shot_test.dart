import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:patrol/patrol.dart';
import 'package:task_flow/core/engines/timer/timer.dart';
import 'package:task_flow/core/notifications/timer_notification_port.dart';
import 'package:task_flow/features/projects/presentation/project_providers.dart';
import 'package:task_flow/features/tasks/presentation/task_providers.dart';
import 'package:task_flow/features/timer/presentation/timer_providers.dart';

import 'app_support.dart';

// ROADMAP 1.8.14: leaves a timer running and the notification shade open
// for a while so `tool/timer_shot.ps1` can take the screenshot from outside.
// Nothing is asserted beyond the notification being there.
void main() {
  const port = ChannelTimerNotificationPort();

  patrolTest('timer: notification shade for the screenshot', ($) async {
    await $.pumpWidgetAndSettle(await bootstrapForTest());
    final container = ProviderScope.containerOf(
      $.tester.element(find.byType(Scaffold).first),
    );
    final granted = port.requestPermission();
    if (await $.platform.mobile.isPermissionDialogVisible(
      timeout: const Duration(seconds: 10),
    )) {
      await $.platform.mobile.grantPermissionWhenInUse();
    }
    await granted.timeout(permissionAnswerLimit);
    final project = await container
        .read(projectRepositoryProvider)
        .create(name: 'Tez');
    final task = await container
        .read(taskRepositoryProvider)
        .create(title: 'Taslağı yaz', projectId: project.id, estimateMin: 25);
    await container
        .read(timerServiceProvider)
        .start(TimerTargetType.task, targetId: task.id);
    await $.pump(const Duration(seconds: 3));
    await $.platform.mobile.openNotifications();
    await Future<void>.delayed(const Duration(seconds: 3));
    // The screenshot is taken now, from outside: the script waits for this
    // line in the log.
    // ignore: avoid_print
    print('SHADE_OPEN');
    await Future<void>.delayed(const Duration(seconds: 12));
    await $.platform.mobile.closeNotifications();
    final id = (await container.read(timerRepositoryProvider).active())!.id;
    await container.read(timerServiceProvider).finish(id);
  });
}
