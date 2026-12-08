import 'package:flutter_test/flutter_test.dart';
import 'package:patrol/patrol.dart';

import 'app_support.dart';

// ROADMAP 3.6.3 on a real Android system. The tiles are registered by the
// system (checked by `adb shell cmd statusbar add-tile
// com.furkan.task_flow/com.furkan.task_flow.SuggestTileService` and
// `...TimerTileService`, which fail for an unknown tile); here the Quick
// Settings panel is opened with both tiles in the shade and the app must
// survive it. A tap relaunches the app process and so ends an instrumented
// run; the link the tile opens is covered by the deep-link test.
void main() {
  patrolTest('the app survives the Quick Settings panel with its tiles', (
    $,
  ) async {
    await $.pumpWidgetAndSettle(await bootstrapForTest());
    await $.platform.mobile.pressHome();
    await $.platform.mobile.openQuickSettings();
    // openApp alone leaves the panel on top, where it would hide the next
    // test's permission dialog; home closes it.
    await $.platform.mobile.pressHome();
    await $.platform.mobile.openApp();
    await $.pump(const Duration(seconds: 1));
    expect(find.text('Bugün'), findsWidgets);
  });
}
