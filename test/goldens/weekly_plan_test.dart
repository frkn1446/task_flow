import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/core/theme/theme.dart';

import '../support/golden.dart';
import '../support/routine_seed.dart';
import '../support/screens_harness.dart';

/// Golden images of the weekly review and the planning screen (ROADMAP
/// 2.6.3, 2.7.3): Sade light and dark.
void main() {
  Future<void> check(
    WidgetTester tester,
    String screen,
    String path, {
    required bool dark,
    String theme = 'sade',
  }) async {
    enableBlurredShadows();
    await pumpScreens(
      tester,
      theme: theme,
      specs: [ScreenSpec(dark: dark, location: (_) => path)],
      columns: 1,
      extraSeed: (db, clock) async {
        await seedRoutines(db, clock);
        await seedTodayExtras(db, clock);
      },
    );
    expect(tester.takeException(), isNull);
    await expectLater(
      find.byKey(screensKey),
      matchesGoldenFile('weekly_plan/${screen}_${dark ? 'dark' : 'light'}.png'),
    );
  }

  group('Haftalık değerlendirme ve Günü planla', () {
    for (final id in AppThemeId.values) {
      for (final dark in [false, true]) {
        final tag = '${id.name} ${dark ? 'dark' : 'light'}';
        testWidgets('weekly $tag', (tester) async {
          await check(
            tester,
            'weekly_${id.name}',
            '/weekly',
            dark: dark,
            theme: id.name,
          );
        });
        testWidgets('plan $tag', (tester) async {
          await check(
            tester,
            'plan_${id.name}',
            '/plan?day=today',
            dark: dark,
            theme: id.name,
          );
        });
      }
    }
  });

  group('Şimdi ne yapsam?', () {
    for (final id in ['sade', 'akis']) {
      for (final dark in [false, true]) {
        testWidgets('suggest $id ${dark ? 'dark' : 'light'}', (tester) async {
          await check(tester, 'suggest_$id', '/suggest', dark: dark, theme: id);
        });
      }
    }
  });

  group('İstatistik', () {
    for (final id in AppThemeId.values) {
      for (final dark in [false, true]) {
        testWidgets('stats ${id.name} ${dark ? 'dark' : 'light'}', (
          tester,
        ) async {
          await check(
            tester,
            'stats_${id.name}',
            '/stats',
            dark: dark,
            theme: id.name,
          );
        });
      }
    }
  });

  group('Başarılar', () {
    for (final dark in [false, true]) {
      testWidgets('achievements ${dark ? 'dark' : 'light'}', (tester) async {
        await check(tester, 'achievements_sade', '/achievements', dark: dark);
      });
    }
  });
}
