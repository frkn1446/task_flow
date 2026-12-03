import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/core/theme/theme.dart';

import '../support/golden.dart';
import '../support/screens_harness.dart';
import '../support/trash_seed.dart';

/// Golden images of the trash, the search and the history (ROADMAP 1.9):
/// Sade and Pastel, light and dark.
void main() {
  Future<void> check(
    WidgetTester tester,
    String screen,
    String location, {
    required String theme,
    required bool dark,
  }) async {
    enableBlurredShadows();
    await pumpScreens(
      tester,
      theme: theme,
      specs: [ScreenSpec(dark: dark, location: (_) => location)],
      columns: 1,
      extraSeed: seedTrashAndHistory,
    );
    expect(tester.takeException(), isNull);
    await expectLater(
      find.byKey(screensKey),
      matchesGoldenFile(
        'archive/${screen}_${theme}_${dark ? 'dark' : 'light'}.png',
      ),
    );
  }

  for (final (screen, location) in [
    ('trash', '/trash'),
    ('search', '/search'),
    ('logbook', '/logbook'),
  ]) {
    group(screen, () {
      for (final id in [AppThemeId.sade, AppThemeId.pastel]) {
        for (final dark in [false, true]) {
          testWidgets('${id.name} ${dark ? 'dark' : 'light'}', (tester) async {
            await check(tester, screen, location, theme: id.name, dark: dark);
          });
        }
      }
    });
  }
}
