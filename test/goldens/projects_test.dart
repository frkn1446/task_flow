import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/theme/theme.dart';

import '../features/projects/projects_support.dart';
import '../support/golden.dart';

/// Golden images of the Projeler tab and the project edit page (ROADMAP
/// 1.1.7): every theme in light and dark, and Sade at text scale 1.5.
void main() {
  Future<void> check(
    WidgetTester tester,
    String name, {
    required String theme,
    required bool dark,
    double scale = 1,
    String location = '/projects',
    Size size = const Size(400, 800),
    Future<void> Function(ProjectsApp app)? before,
  }) async {
    enableBlurredShadows();
    final app = await ProjectsApp.launch(
      tester,
      seed: seedAllGroups,
      theme: theme,
      dark: dark,
      textScale: scale,
      size: size,
    );
    if (before != null) await before(app);
    expect(
      tester.element(find.byType(Scaffold).first).tokens.brightness,
      dark ? Brightness.dark : Brightness.light,
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('projects/${name}_${dark ? 'dark' : 'light'}.png'),
    );
  }

  group('Projeler tab', () {
    for (final id in AppThemeId.values) {
      for (final dark in [false, true]) {
        testWidgets('${id.name} ${dark ? 'dark' : 'light'}', (tester) async {
          await check(tester, 'list_${id.name}', theme: id.name, dark: dark);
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
          scale: 1.5,
        );
      });
    }

    testWidgets('empty state', (tester) async {
      enableBlurredShadows();
      await ProjectsApp.launch(tester);
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('projects/empty_light.png'),
      );
    });

    testWidgets('reorder mode', (tester) async {
      await check(
        tester,
        'reorder_sade',
        theme: 'sade',
        dark: false,
        before: (app) async {
          await tester.tap(find.text('Sırala'));
          await tester.pumpAndSettle();
        },
      );
    });
  });

  group('edit page', () {
    for (final dark in [false, true]) {
      for (final scale in [1.0, 1.5]) {
        testWidgets('sade ${dark ? 'dark' : 'light'} ${scale}x', (
          tester,
        ) async {
          await check(
            tester,
            'edit_sade_${scale}x',
            theme: 'sade',
            dark: dark,
            scale: scale,
            before: (app) async {
              await tester.longPress(find.text('Tez'));
              await tester.pumpAndSettle();
            },
          );
        });
      }
    }
  });
}
