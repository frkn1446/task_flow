import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/core/theme/theme.dart';

import '../support/golden.dart';
import '../support/screens_harness.dart';

/// Golden images of "Diğer" and the two settings pages (DNT-34 F1, F4).
void main() {
  for (final (name, path) in [
    ('more', '/more'),
    ('settings', '/settings'),
    ('advanced', '/settings/advanced'),
  ]) {
    group(name, () {
      for (final id in AppThemeId.values) {
        for (final dark in [false, true]) {
          final file = '${name}_${id.name}_${dark ? 'dark' : 'light'}';
          testWidgets(file, (tester) async {
            enableBlurredShadows();
            await pumpScreens(
              tester,
              theme: id.name,
              specs: [ScreenSpec(dark: dark, location: (_) => path)],
              columns: 1,
            );
            expect(tester.takeException(), isNull);
            await expectLater(
              find.byKey(screensKey),
              matchesGoldenFile('more/$file.png'),
            );
          });
        }
      }
    });
  }
}
