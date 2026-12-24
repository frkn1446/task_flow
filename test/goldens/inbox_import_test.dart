import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/clock/clock.dart';
import 'package:task_flow/core/db/db.dart';
import 'package:task_flow/core/ids/ids.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/tasks/data/task_repository.dart';

import '../support/golden.dart';
import '../support/screens_harness.dart';

/// Golden images of the Inbox, the quick-add sheet and the bulk paste page
/// (ROADMAP 1.4.6): Sade light and dark, Sade at text scale 1.5, Gece dark.
void main() {
  const variants = [
    ('sade', false, 1.0, 'sade_light'),
    ('sade', true, 1.0, 'sade_dark'),
    ('sade', false, 1.5, 'sade_1_5x_light'),
    ('gece', true, 1.0, 'gece_dark'),
  ];

  Future<void> seedInbox(AppDatabase db, Clock clock) async {
    final tasks = TaskRepository(
      db,
      clock,
      UuidV7Generator(clock),
      () async => 'device-1',
    );
    await tasks.create(title: 'Süt ve ekmek al', estimateMin: 15);
    await tasks.create(title: 'Elektrik faturasını öde', priority: 1);
    await tasks.create(title: 'Doktor randevusu al');
  }

  Future<void> show(
    WidgetTester tester,
    String name, {
    required String theme,
    required bool dark,
    required double scale,
    required String location,
    Future<void> Function()? then,
  }) async {
    enableBlurredShadows();
    await pumpScreens(
      tester,
      theme: theme,
      specs: [ScreenSpec(dark: dark, location: (_) => location)],
      columns: 1,
      cellSize: const Size(400, 800),
      textScale: scale,
      extraSeed: seedInbox,
    );
    if (then != null) await then();
    expect(tester.takeException(), isNull);
    await expectLater(
      find.byKey(screensKey),
      matchesGoldenFile('inbox/${name}_${dark ? 'dark' : 'light'}.png'),
    );
  }

  group('Inbox', () {
    for (final (theme, dark, scale, label) in variants) {
      testWidgets(label, (tester) async {
        await show(
          tester,
          'inbox_$theme${scale == 1 ? '' : '_1_5x'}',
          theme: theme,
          dark: dark,
          scale: scale,
          location: '/projects',
          then: () async {
            await tester.tap(find.textContaining('Inbox'));
            await tester.pumpAndSettle();
          },
        );
      });
    }
  });

  group('add sheet', () {
    for (final (theme, dark, scale, label) in variants) {
      testWidgets(label, (tester) async {
        await show(
          tester,
          'job_add_$theme${scale == 1 ? '' : '_1_5x'}',
          theme: theme,
          dark: dark,
          scale: scale,
          location: '/today',
          then: () async {
            await tester.tap(find.byType(AddFab));
            await tester.pumpAndSettle();
            await tester.enterText(
              find.byType(EditableText).first,
              'Rapor yaz',
            );
            await tester.tap(find.text('25 dk').last);
            await tester.pumpAndSettle();
          },
        );
      });
      testWidgets('$label repeating with details', (tester) async {
        await show(
          tester,
          'job_add_details_$theme${scale == 1 ? '' : '_1_5x'}',
          theme: theme,
          dark: dark,
          scale: scale,
          location: '/today',
          then: () async {
            await tester.tap(find.byType(AddFab));
            await tester.pumpAndSettle();
            await tester.enterText(find.byType(EditableText).first, 'Sabah');
            await tester.tap(find.text('Tekrarla'));
            await tester.pumpAndSettle();
            await tester.ensureVisible(find.text('Ayrıntılar'));
            await tester.pumpAndSettle();
            await tester.tap(find.text('Ayrıntılar'));
            await tester.pumpAndSettle();
          },
        );
      });
    }
  });

  group('bulk paste page', () {
    const plan =
        '# Tez\n'
        '- Kaynak tara [2sa] [!yüksek]\n'
        '  - Makaleleri indir\n'
        '  - Özet çıkar\n'
        '- Taslak yaz [10 sayfa] [son:2026-12-20]\n'
        '# Hobi [havuz]\n'
        '- Gitar [30dk] [tekrar]\n'
        '- Resim [enerji:düşük] [son:2026-02-30]';
    for (final (theme, dark, scale, label) in variants) {
      testWidgets(label, (tester) async {
        await show(
          tester,
          'import_$theme${scale == 1 ? '' : '_1_5x'}',
          theme: theme,
          dark: dark,
          scale: scale,
          location: '/import',
          then: () async {
            await tester.enterText(find.byType(EditableText).first, plan);
            await tester.pumpAndSettle();
          },
        );
      });
    }

    testWidgets('empty', (tester) async {
      await show(
        tester,
        'import_empty_sade',
        theme: 'sade',
        dark: false,
        scale: 1,
        location: '/import',
      );
    });
  });
}
