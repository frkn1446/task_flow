import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/core/theme/theme.dart';

import '../support/golden.dart';
import '../support/routine_seed.dart';
import '../support/screens_harness.dart';

/// The overview images of the auditor (ROADMAP 1.7.9): per theme, Bugün in
/// light (left) and dark (right), `genel_<tema>.png`. Regenerate with
/// `flutter test --update-goldens test/goldens/today_screenshots_test.dart`.
void main() {
  group('overview images (docs/screenshots/1.7)', () {
    for (final theme in AppThemeId.values) {
      testWidgets('genel ${theme.name}', (tester) async {
        enableBlurredShadows();
        await pumpScreens(
          tester,
          theme: theme.name,
          specs: [
            ScreenSpec(dark: false, location: (_) => '/today'),
            ScreenSpec(dark: true, location: (_) => '/today'),
          ],
          columns: 2,
          extraSeed: (db, clock) async {
            await seedRoutines(db, clock);
            await seedTodayExtras(db, clock);
          },
        );
        expect(tester.takeException(), isNull);
        await expectLater(
          find.byKey(screensKey),
          matchesGoldenFile(
            '../../docs/screenshots/1.7/genel_${theme.name}.png',
          ),
        );
      });
    }
  });
}
