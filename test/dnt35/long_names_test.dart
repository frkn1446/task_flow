import 'dart:async';

import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/engines/recurrence/recurrence.dart';
import 'package:task_flow/core/engines/timer/timer.dart';
import 'package:task_flow/core/settings/settings.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/routines/domain/routine.dart';
import 'package:task_flow/features/tasks/presentation/task_providers.dart';
import 'package:task_flow/features/timer/presentation/timer_providers.dart';

import '../features/today/today_support.dart';
import '../support/fake_timer_port.dart';

/// Real days have long names (DNT-35 (4)): nothing is cut off or crowded.
void main() {
  const long = 'Magnezyum ve demir takviyesini akşam yemeğinden sonra al';

  bool cut(WidgetTester tester, Finder text) =>
      tester.renderObject<RenderParagraph>(text).didExceedMaxLines;

  testWidgets('a long routine keeps its whole name on Bugün', (tester) async {
    await TodayApp.open(
      tester,
      seed: (a) async {
        final r = await a.routines.create(
          title: long,
          kind: RoutineKind.check,
          startDate: testDay.addDays(-5),
        );
        for (var i = 1; i < 5; i++) {
          await a.logs.setOutcome(
            r.id,
            testDay.addDays(-i),
            RoutineOutcome.done,
          );
        }
      },
    );
    expect(cut(tester, find.text(long)), isFalse);
    // The streak has its place on the Rutinler tab.
    expect(find.text('4 gün seri'), findsNothing);
    await tester.tap(find.text('Rutinler').last);
    await tester.pumpAndSettle();
    expect(find.text('4 gün seri'), findsOneWidget);
  });

  testWidgets('the quota of a project stands under the name of its task', (
    tester,
  ) async {
    await TodayApp.open(
      tester,
      seed: (a) async {
        final p = await a.app.repo.create(
          name: 'Tez',
          deadline: testDay.addDays(9),
          targetUnit: 'sayfa',
          targetTotal: 30,
        );
        await a.tasks.create(
          title: 'Oku',
          projectId: p.id,
          plannedDate: testDay,
        );
      },
    );
    final quota = tester.getRect(find.textContaining('Bugün: 3 sayfa'));
    final row = tester.getRect(find.widgetWithText(TaskRow, 'Oku'));
    expect(quota.left, tester.getRect(find.text('Oku')).left);
    expect(quota.top, greaterThan(row.bottom + 4));
  });

  testWidgets('the running job says its state first, on one line', (
    tester,
  ) async {
    late String id;
    final app = await TodayApp.open(
      tester,
      extraOverrides: [
        timerNotificationPortProvider.overrideWithValue(
          FakeTimerNotificationPort(),
        ),
      ],
      seed: (a) async {
        final p = await a.project(
          'Yüksek lisans tezi: gömülü sistemlerde enerji verimliliği',
        );
        final t = await a.tasks.create(
          title: long,
          projectId: p.id,
          plannedDate: testDay,
        );
        id = t.id;
      },
    );
    // A running timer ticks for ever: never `pumpAndSettle` (DNT-25).
    Future<void> settle() async {
      for (var i = 0; i < 8; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 40)),
        );
        await tester.pump(const Duration(seconds: 1));
      }
    }

    unawaited(
      app.app.container
          .read(timerServiceProvider)
          .start(TimerTargetType.task, targetId: id, plannedMin: 25),
    );
    await settle();
    final caption = find.textContaining('Çalışıyor · Yüksek lisans');
    expect(tester.getSize(caption).height, lessThan(24));
    await tester.tap(find.bySemanticsLabel('Duraklat').first);
    await settle();
    expect(find.textContaining('Duraklatıldı · Yüksek'), findsOneWidget);
  });

  testWidgets('an open sheet follows when the theme goes dark', (tester) async {
    final app = await TodayApp.open(
      tester,
      seed: (a) => a.routines.create(
        title: 'Su',
        kind: RoutineKind.single,
        startDate: testDay,
      ),
    );
    await tester.tap(find.byKey(const ValueKey('today-routines-menu')));
    await tester.pumpAndSettle();
    Color sheet() => tester
        .widget<Material>(
          find
              .ancestor(
                of: find.text('Kalanları atla'),
                matching: find.byType(Material),
              )
              .first,
        )
        .color!;
    final light = sheet().computeLuminance();
    unawaited(
      app.app.container
          .read(settingsStoreProvider)
          .write(AppSettings.themeMode, 'dark'),
    );
    for (var i = 0; i < 4; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 40)),
      );
      await tester.pumpAndSettle();
    }
    expect(light, greaterThan(0.8));
    expect(sheet().computeLuminance(), lessThan(0.2));
  });

  testWidgets('the edit page shows the whole name; Enter does not break it', (
    tester,
  ) async {
    late String id;
    final app = await TodayApp.open(
      tester,
      seed: (a) async {
        id = (await a.tasks.create(title: long, priority: 1)).id;
      },
    );
    app.app.router.go('/task/$id');
    await tester.pumpAndSettle();
    final name = find.descendant(
      of: find.byKey(const ValueKey('job-name')),
      matching: find.byType(EditableText),
    );
    // Two lines high, so the end of the name is in sight.
    expect(tester.getSize(name).height, greaterThan(30));
    await tester.enterText(name, 'Vergi\n beyanı ');
    await tester.tap(find.text('Gelişmiş'));
    await tester.pumpAndSettle();
    expect(find.text('Öncelik'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('job-save')));
    await tester.pumpAndSettle();
    final saved = await app.app.run(
      () => app.app.container.read(taskRepositoryProvider).get(id),
    );
    expect(saved!.title, 'Vergi beyanı');
  });
}
