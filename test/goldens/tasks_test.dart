import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/theme/theme.dart';
import 'package:task_flow/features/tasks/domain/attachment.dart';

import '../features/projects/projects_support.dart';
import '../support/golden.dart';
import '../support/screens_harness.dart';

/// Golden images of the project page and the task page (ROADMAP 1.2.10):
/// every theme in light and dark, Sade also at text scale 1.5, and the edit
/// mode.
void main() {
  Future<void> show(
    WidgetTester tester,
    String name, {
    required String theme,
    required bool dark,
    required String Function(SampleData data) location,
    double scale = 1,
  }) async {
    enableBlurredShadows();
    await pumpScreens(
      tester,
      theme: theme,
      specs: [ScreenSpec(dark: dark, location: location)],
      columns: 1,
      cellSize: const Size(400, 800),
      textScale: scale,
    );
    expect(tester.takeException(), isNull);
    await expectLater(
      find.byKey(screensKey),
      matchesGoldenFile('tasks/${name}_${dark ? 'dark' : 'light'}.png'),
    );
  }

  String project(SampleData d) => '/projects/${d.project.id}';
  String task(SampleData d) => '/task/${d.detailTask.id}';

  group('project page', () {
    for (final id in AppThemeId.values) {
      for (final dark in [false, true]) {
        testWidgets('${id.name} ${dark ? 'dark' : 'light'}', (tester) async {
          await show(
            tester,
            'project_${id.name}',
            theme: id.name,
            dark: dark,
            location: project,
          );
        });
      }
    }
    for (final dark in [false, true]) {
      testWidgets('sade at 1.5x ${dark ? 'dark' : 'light'}', (tester) async {
        await show(
          tester,
          'project_sade_1_5x',
          theme: 'sade',
          dark: dark,
          location: project,
          scale: 1.5,
        );
      });
    }

    testWidgets('edit mode', (tester) async {
      enableBlurredShadows();
      await pumpScreens(
        tester,
        theme: 'sade',
        specs: [ScreenSpec(dark: false, location: project)],
        columns: 1,
        cellSize: const Size(400, 800),
      );
      await tester.longPress(find.textContaining('Tez').first);
      await tester.pumpAndSettle();
      await tester.tap(bySpokenLabel('Kaynakçayı düzenle'));
      await tester.pumpAndSettle();
      await expectLater(
        find.byKey(screensKey),
        matchesGoldenFile('tasks/project_edit_mode_light.png'),
      );
    });
  });

  group('task page', () {
    for (final id in AppThemeId.values) {
      for (final dark in [false, true]) {
        testWidgets('${id.name} ${dark ? 'dark' : 'light'}', (tester) async {
          await show(
            tester,
            'task_${id.name}',
            theme: id.name,
            dark: dark,
            location: task,
          );
        });
      }
    }
    for (final dark in [false, true]) {
      testWidgets('sade at 1.5x ${dark ? 'dark' : 'light'}', (tester) async {
        await show(
          tester,
          'task_sade_1_5x',
          theme: 'sade',
          dark: dark,
          location: task,
          scale: 1.5,
        );
      });
    }
  });
  group('task page with every part open', () {
    for (final dark in [false, true]) {
      testWidgets('sade ${dark ? 'dark' : 'light'}', (tester) async {
        enableBlurredShadows();
        await pumpScreens(
          tester,
          theme: 'sade',
          specs: [ScreenSpec(dark: dark, location: task)],
          columns: 1,
          cellSize: const Size(400, 1900),
        );
        await unfold(tester, 'Ayrıntılar');
        await unfold(tester, 'Gelişmiş');
        expect(tester.takeException(), isNull);
        await expectLater(
          find.byKey(screensKey),
          matchesGoldenFile('tasks/task_open_${dark ? 'dark' : 'light'}.png'),
        );
      });
    }
  });

  group('task page with attachments', () {
    for (final dark in [false, true]) {
      testWidgets('sade ${dark ? 'dark' : 'light'}', (tester) async {
        enableBlurredShadows();
        await pumpScreens(
          tester,
          theme: 'sade',
          specs: [
            ScreenSpec(dark: dark, location: (d) => '/task/${d.tasks[2].id}'),
          ],
          columns: 1,
          cellSize: const Size(400, 800),
          withAttachments: (attachments, data) async {
            final dir = Directory.systemTemp.createTempSync('task_flow_src_');
            for (final name in ['plan.pdf', 'kaynakca.docx', 'olcumler.xlsx']) {
              final file = File('${dir.path}/$name')..writeAsBytesSync([1, 2]);
              await attachments.add(
                ownerType: AttachmentOwnerType.task,
                ownerId: data.tasks[2].id,
                sourcePath: file.path,
                fileName: name,
              );
            }
            dir.deleteSync(recursive: true);
          },
        );
        await unfold(tester, 'Gelişmiş');
        await tester.ensureVisible(find.text('Ek ekle'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await expectLater(
          find.byKey(screensKey),
          matchesGoldenFile(
            'tasks/task_attachments_${dark ? 'dark' : 'light'}.png',
          ),
        );
      });
    }
  });
}
