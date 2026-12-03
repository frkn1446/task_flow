import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/core/theme/theme.dart';

import '../support/golden.dart';
import '../support/routine_seed.dart';
import '../support/screens_harness.dart';
import '../support/timer_seed.dart';

/// The overview images of the auditor (ROADMAP 1.8.14): per theme, the timer
/// screen (`genel_<tema>.png`) and Bugün with the stuck timer card
/// (`bugun_<tema>.png`), light on the left and dark on the right.
/// Regenerate with
/// `flutter test --update-goldens test/goldens/timer_screenshots_test.dart`.
void main() {
  Future<void> shoot(
    WidgetTester tester,
    AppThemeId theme,
    String location,
    String file,
  ) async {
    enableBlurredShadows();
    await pumpScreens(
      tester,
      theme: theme.name,
      specs: [
        ScreenSpec(dark: false, location: (_) => location),
        ScreenSpec(dark: true, location: (_) => location),
      ],
      columns: 2,
      extraSeed: (db, clock) async {
        await seedRoutines(db, clock);
        await seedTodayExtras(db, clock);
        await seedRunningTimer(db, clock);
      },
    );
    expect(tester.takeException(), isNull);
    await expectLater(
      find.byKey(screensKey),
      matchesGoldenFile('../../docs/screenshots/1.8/${file}_${theme.name}.png'),
    );
  }

  group('overview images (docs/screenshots/1.8)', () {
    for (final theme in AppThemeId.values) {
      testWidgets('genel ${theme.name}', (tester) async {
        await shoot(tester, theme, '/timer', 'genel');
      });
      testWidgets('bugun ${theme.name}', (tester) async {
        await shoot(tester, theme, '/today', 'bugun');
      });
    }
  });
}
