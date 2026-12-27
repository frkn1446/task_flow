import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/core/engines/timer/timer.dart';
import 'package:task_flow/features/routines/domain/routine.dart';
import 'package:task_flow/features/timer/presentation/timer_providers.dart';
import 'package:task_flow/features/today/presentation/timeline_view.dart';

import 'today_support.dart';

/// Clock: Tuesday 2026-12-01 09:30.
/// Opens the timeline from the menu of Bugün.
Future<void> _openTimeline(WidgetTester tester) async {
  await tester.tap(find.byKey(const ValueKey('today-menu')));
  await _settle(tester);
  await tester.tap(find.text('Zaman çizelgesi'));
  await _settle(tester);
}

Future<TodayApp> _open(
  WidgetTester tester, {
  Size size = const Size(400, 800),
  bool withRoutine = true,
}) => TodayApp.open(
  tester,
  size: size,
  seed: (a) async {
    await a.tasks.create(title: 'Alfa', plannedDate: testDay, estimateMin: 30);
    await a.tasks.create(title: 'Beta', plannedDate: testDay, estimateMin: 60);
    await a.tasks.create(title: 'Gama', plannedDate: testDay, estimateMin: 20);
    if (withRoutine) {
      await a.routines.create(
        title: 'Spor',
        kind: RoutineKind.single,
        startDate: testDay,
        estimateMin: 60,
        timeMode: TimeMode.exact,
        exactTime: 11 * 60,
      );
    }
  },
);

/// A write runs in real time; then the screen catches up.
Future<void> _settle(WidgetTester tester) async {
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 60)),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
}

void main() {
  group('timeline (ROADMAP 2.5.2)', () {
    testWidgets('the list is the page; the menu opens the timeline', (
      tester,
    ) async {
      await _open(tester);
      expect(find.byType(TimelineView), findsNothing);
      await _openTimeline(tester);
      expect(find.byType(TimelineView), findsOneWidget);
    });

    testWidgets('fixed routine keeps its hour, the rest flows from now', (
      tester,
    ) async {
      await _open(tester);
      await _openTimeline(tester);
      expect(find.text('Şimdi 09:30'), findsOneWidget);
      // Alfa 09:30–10:00, Beta 10:00–11:00, Spor 11:00 fixed, Gama after.
      expect(find.text('09:30–10:00 · 30 dk'), findsOneWidget);
      expect(find.text('10:00–11:00 · 1 sa'), findsOneWidget);
      expect(find.text('11:00–12:00 · 1 sa'), findsOneWidget);
      expect(find.text('12:00–12:20 · 20 dk'), findsOneWidget);
      expect(find.textContaining('Tüm işler'), findsNothing);
    });

    testWidgets('an untimed task gets no made-up length', (tester) async {
      final app = await _open(tester, withRoutine: false);
      await app.tasks.create(title: 'Delta', plannedDate: testDay);
      await _openTimeline(tester);
      expect(find.text('11:00–11:20 · 20 dk'), findsOneWidget);
      expect(find.text('süresi yok'), findsOneWidget);
    });

    testWidgets('a task whose time is used up is not one without a time', (
      tester,
    ) async {
      final app = await _open(tester, withRoutine: false);
      final task = await app.tasks.create(
        title: 'Delta',
        plannedDate: testDay,
        estimateMin: 10,
      );
      final now = app.app.harness.clock.now();
      await app.app.container
          .read(timerRepositoryProvider)
          .addManual(
            targetType: TimerTargetType.task,
            targetId: task.id,
            startedAt: now.subtract(const Duration(minutes: 20)),
            endedAt: now,
            dayStartMinutes: 4 * 60,
          );
      await _openTimeline(tester);
      expect(find.text('süresi doldu'), findsOneWidget);
      expect(find.text('süresi yok'), findsNothing);
    });

    testWidgets('a task block opens the task', (tester) async {
      final app = await _open(tester);
      await _openTimeline(tester);
      await tester.tap(find.text('Alfa').last);
      await _settle(tester);
      expect(app.topLocation, startsWith('/task/'));
    });
  });
}
