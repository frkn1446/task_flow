import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Size;
import 'package:task_flow/core/theme/theme.dart';

import '../features/projects/projects_support.dart';
import '../support/golden.dart';
import '../support/routine_seed.dart';
import '../support/screens_harness.dart';

/// Golden images of the Rutinler view and the executor (ROADMAP 1.5.11):
/// every theme in light and dark, and Sade at text scale 1.5.
void main() {
  Future<void> check(
    WidgetTester tester,
    String name, {
    required String theme,
    required bool dark,
    required bool run,
    double scale = 1,
  }) async {
    enableBlurredShadows();
    await pumpScreens(
      tester,
      theme: theme,
      specs: [ScreenSpec(dark: dark, location: (_) => '/routines')],
      columns: 1,
      textScale: scale,
      extraSeed: (db, clock) async {
        await seedRoutines(db, clock);
      },
    );
    await showRoutineScreens(tester, runCells: run ? {0} : {});
    expect(tester.takeException(), isNull);
    await expectLater(
      find.byKey(screensKey),
      matchesGoldenFile('routines/${name}_${dark ? 'dark' : 'light'}.png'),
    );
  }

  group('Rutinler list', () {
    for (final id in AppThemeId.values) {
      for (final dark in [false, true]) {
        testWidgets('${id.name} ${dark ? 'dark' : 'light'}', (tester) async {
          await check(
            tester,
            'list_${id.name}',
            theme: id.name,
            dark: dark,
            run: false,
          );
        });
      }
    }
    for (final dark in [false, true]) {
      testWidgets('sade at 1.5x ${dark ? 'dark' : 'light'}', (tester) async {
        await check(
          tester,
          'list_sade_1_5x',
          theme: 'sade',
          dark: dark,
          run: false,
          scale: 1.5,
        );
      });
    }
  });

  group('Rutin yürütücü', () {
    for (final id in AppThemeId.values) {
      for (final dark in [false, true]) {
        testWidgets('${id.name} ${dark ? 'dark' : 'light'}', (tester) async {
          await check(
            tester,
            'run_${id.name}',
            theme: id.name,
            dark: dark,
            run: true,
          );
        });
      }
    }
    for (final dark in [false, true]) {
      testWidgets('sade at 1.5x ${dark ? 'dark' : 'light'}', (tester) async {
        await check(
          tester,
          'run_sade_1_5x',
          theme: 'sade',
          dark: dark,
          run: true,
          scale: 1.5,
        );
      });
    }
  });

  group('Rutin düzenleme, every part open', () {
    for (final dark in [false, true]) {
      testWidgets('sade ${dark ? 'dark' : 'light'}', (tester) async {
        enableBlurredShadows();
        await pumpScreens(
          tester,
          theme: 'sade',
          specs: [ScreenSpec(dark: dark, location: (_) => '/routines')],
          columns: 1,
          cellSize: const Size(400, 2100),
          extraSeed: (db, clock) async {
            await seedRoutines(db, clock);
          },
        );
        await showRoutineScreens(tester, runCells: {});
        await tester.tap(find.textContaining('Sabah rutini').first);
        await tester.pumpAndSettle();
        await unfold(tester, 'Ayrıntılar');
        await unfold(tester, 'Gelişmiş');
        expect(tester.takeException(), isNull);
        await expectLater(
          find.byKey(screensKey),
          matchesGoldenFile('routines/edit_${dark ? 'dark' : 'light'}.png'),
        );
      });
    }
  });
}
