import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/core/theme/theme.dart';

import '../support/golden.dart';
import '../support/screens_harness.dart';

/// The overview images of the auditor (ROADMAP 1.2.11), light on the left,
/// dark on the right, one pair of images per theme:
///  * `genel_<tema>.png` — the project page above the task page,
///  * `proje_<tema>.png` — the Projeler tab above the project edit page
///    (carried over from 1.1).
/// Each image is 800 px wide. Regenerate with
/// `flutter test --update-goldens test/goldens/screenshots_test.dart`.
void main() {
  Future<void> shot(
    WidgetTester tester,
    AppThemeId theme,
    String file,
    String Function(SampleData) top,
    String Function(SampleData) bottom,
  ) async {
    enableBlurredShadows();
    await pumpScreens(
      tester,
      theme: theme.name,
      specs: [
        ScreenSpec(dark: false, location: top),
        ScreenSpec(dark: true, location: top),
        ScreenSpec(dark: false, location: bottom),
        ScreenSpec(dark: true, location: bottom),
      ],
      columns: 2,
    );
    expect(tester.takeException(), isNull);
    await expectLater(
      find.byKey(screensKey),
      matchesGoldenFile('../../docs/screenshots/1.2/${file}_${theme.name}.png'),
    );
  }

  group('overview images (docs/screenshots/1.2)', () {
    for (final theme in AppThemeId.values) {
      testWidgets('genel ${theme.name}', (tester) async {
        await shot(
          tester,
          theme,
          'genel',
          (d) => '/projects/${d.project.id}',
          (d) => '/task/${d.detailTask.id}',
        );
      });

      testWidgets('proje ${theme.name}', (tester) async {
        await shot(
          tester,
          theme,
          'proje',
          (d) => '/projects',
          (d) => '/projects/${d.project.id}/edit',
        );
      });
    }
  });
}
