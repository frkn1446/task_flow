import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/core/logging/logging.dart';
import 'package:task_flow/core/settings/settings.dart';
import 'package:task_flow/core/theme/theme.dart';

import '../support/golden.dart';
import '../support/routine_seed.dart';
import '../support/screens_harness.dart';

/// Golden images of the Bugün screen (ROADMAP 1.7.8): every theme in light
/// and dark, and Sade at text scale 1.5.
void main() {
  Future<void> check(
    WidgetTester tester,
    String name, {
    required String theme,
    required bool dark,
    double scale = 1,
    String? font,
  }) async {
    enableBlurredShadows();
    await pumpScreens(
      tester,
      theme: theme,
      specs: [ScreenSpec(dark: dark, location: (_) => '/today')],
      columns: 1,
      textScale: scale,
      extraSeed: (db, clock) async {
        await seedRoutines(db, clock);
        await seedTodayExtras(db, clock);
        if (font != null) {
          await SettingsStore(
            db,
            clock,
            MemoryLogger(),
          ).write(AppSettings.font, font);
        }
      },
    );
    expect(tester.takeException(), isNull);
    await expectLater(
      find.byKey(screensKey),
      matchesGoldenFile('today/${name}_${dark ? 'dark' : 'light'}.png'),
    );
  }

  group('Bugün', () {
    for (final id in AppThemeId.values) {
      for (final dark in [false, true]) {
        testWidgets('${id.name} ${dark ? 'dark' : 'light'}', (tester) async {
          await check(tester, 'today_${id.name}', theme: id.name, dark: dark);
        });
      }
    }
    testWidgets('sade light in Manrope', (tester) async {
      await check(
        tester,
        'today_sade_manrope',
        theme: 'sade',
        dark: false,
        font: 'manrope',
      );
    });
    for (final dark in [false, true]) {
      testWidgets('sade at 1.5x ${dark ? 'dark' : 'light'}', (tester) async {
        await check(
          tester,
          'today_sade_1_5x',
          theme: 'sade',
          dark: dark,
          scale: 1.5,
        );
      });
    }
  });
}
