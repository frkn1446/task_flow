import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:patrol/patrol.dart';
import 'package:task_flow/app/app.dart';
import 'package:task_flow/app/locale.dart';

// ROADMAP 0.2.1: Patrol is wired into the real app. The permission dialog
// half of the sample lives in spikes/timer_notification (the app itself has
// no notification code yet, DECISIONS C1).
void main() {
  patrolTest('app starts and survives the notification shade', ($) async {
    await initializeAppLocale();
    await $.pumpWidgetAndSettle(const ProviderScope(child: TaskFlowApp()));
    expect($('task_flow hazırlanıyor…'), findsOneWidget);

    await $.platform.mobile.openNotifications();
    await $.platform.mobile.closeNotifications();

    await $.platform.mobile.pressHome();
    await $.platform.mobile.openApp();
    await $.pumpAndSettle();
    expect($('task_flow hazırlanıyor…'), findsOneWidget);
  });
}
