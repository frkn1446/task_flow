import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/core/db/ui_state_store.dart';
import 'package:task_flow/core/theme/theme.dart';

import '../support/golden.dart';
import '../support/routine_seed.dart';
import '../support/screens_harness.dart';

/// Golden images of the Bugün timeline (ROADMAP 2.5.3).
void main() {
  Future<void> check(
    WidgetTester tester,
    String name, {
    required String theme,
    required bool dark,
  }) async {
    enableBlurredShadows();
    await pumpScreens(
      tester,
      theme: theme,
      specs: [ScreenSpec(dark: dark, location: (_) => '/today')],
      columns: 1,
      extraSeed: (db, clock) async {
        await seedRoutines(db, clock);
        await seedTodayExtras(db, clock);
        await UiStateStore(db).set('today_view', 'timeline');
      },
    );
    expect(tester.takeException(), isNull);
    await expectLater(
      find.byKey(screensKey),
      matchesGoldenFile('timeline/${name}_${dark ? 'dark' : 'light'}.png'),
    );
  }

  group('Zaman çizelgesi', () {
    for (final id in AppThemeId.values) {
      for (final dark in [false, true]) {
        testWidgets('${id.name} ${dark ? 'dark' : 'light'}', (tester) async {
          await check(
            tester,
            'timeline_${id.name}',
            theme: id.name,
            dark: dark,
          );
        });
      }
    }
  });
}
