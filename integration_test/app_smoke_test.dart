import 'package:flutter_test/flutter_test.dart';
import 'package:patrol/patrol.dart';

import 'app_support.dart';

// ROADMAP 0.3 smoke test on a real Android system: the app boots through the
// same bootstrap as `main` (log file, database, settings), the four tabs and
// the pages of Diğer can be visited, the theme mode can be changed and
// survives going to the background and back.
void main() {
  patrolTest('app boots, tabs work, theme change survives backgrounding', (
    $,
  ) async {
    await $.pumpWidgetAndSettle(await bootstrapForTest());
    expect($('Bugün'), findsWidgets);

    for (final tab in ['Rutinler', 'Projeler', 'Diğer']) {
      await $(tab).tap();
      await $.pumpAndSettle();
      expect($(tab), findsWidgets);
    }
    for (final page in ['Takvim', 'İstatistik', 'Çöp kutusu']) {
      await $(page).tap();
      await $.pumpAndSettle();
      await $.platform.android.pressBack();
      await $.pumpAndSettle();
      expect($(page), findsOneWidget);
    }
    await $('Ayarlar').tap();
    await $.pumpAndSettle();

    // Settings: pick the dark mode.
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
