import 'package:flutter_test/flutter_test.dart';
import 'package:patrol/patrol.dart';
import 'package:task_flow/app/bootstrap.dart';

// ROADMAP 0.3 smoke test on a real Android system: the app boots through the
// same bootstrap as `main` (log file, database, settings), the five tabs can
// be visited, the theme mode can be changed and survives going to the
// background and back. The permission dialog half of the 0.2.1 sample lives
// in spikes/timer_notification (the app has no notification code yet).
void main() {
  patrolTest('app boots, tabs work, theme change survives backgrounding', (
    $,
  ) async {
    await $.pumpWidgetAndSettle(await bootstrapApp());
    expect($('Bugün'), findsWidgets);

    for (final tab in ['Takvim', 'Projeler', 'İstatistik', 'Ayarlar']) {
      await $(tab).tap();
      await $.pumpAndSettle();
      expect($(tab), findsWidgets);
    }

    // Settings: pick the dark mode.
    expect($('GÖRÜNÜM'), findsOneWidget);
    await $('Açık / koyu').tap();
    await $.pumpAndSettle();
    await $('Koyu').tap();
    await $.pumpAndSettle();
    expect($('Koyu'), findsOneWidget);

    await $.platform.mobile.openNotifications();
    await $.platform.mobile.closeNotifications();
    await $.platform.mobile.pressHome();
    await $.platform.mobile.openApp();
    await $.pumpAndSettle();
    expect($('Açık / koyu'), findsOneWidget);
    expect($('Koyu'), findsOneWidget);

    // Put the device back to the default so the next run starts clean.
    await $('Açık / koyu').tap();
    await $.pumpAndSettle();
    await $('Sistem').tap();
    await $.pumpAndSettle();
  });
}
