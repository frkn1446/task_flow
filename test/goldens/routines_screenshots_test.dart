import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/core/theme/theme.dart';

import '../support/golden.dart';
import '../support/routine_seed.dart';
import '../support/screens_harness.dart';

/// The overview images of the auditor (ROADMAP 1.5.11): per theme, the
/// routines list above the executor, light on the left and dark on the
/// right (`genel_<tema>.png`, 800 px wide). Regenerate with
/// `flutter test --update-goldens test/goldens/routines_screenshots_test.dart`.
void main() {
  group('overview images (docs/screenshots/1.5)', () {
    for (final theme in AppThemeId.values) {
      testWidgets('genel ${theme.name}', (tester) async {
        enableBlurredShadows();
        await pumpScreens(
          tester,
          theme: theme.name,
          specs: [
            ScreenSpec(dark: false, location: (_) => '/projects'),
            ScreenSpec(dark: true, location: (_) => '/projects'),
            ScreenSpec(dark: false, location: (_) => '/projects'),
            ScreenSpec(dark: true, location: (_) => '/projects'),
          ],
          columns: 2,
          extraSeed: (db, clock) async {
            await seedRoutines(db, clock);
          },
        );
        await showRoutineScreens(tester, runCells: {2, 3});
        expect(tester.takeException(), isNull);
        await expectLater(
          find.byKey(screensKey),
          matchesGoldenFile(
            '../../docs/screenshots/1.5/genel_${theme.name}.png',
          ),
        );
      });
    }
  });
}
