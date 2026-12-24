// Diagnosis of DNT-34: each test states the behaviour that is wanted and
// failed on the code before the change (docs/DINAMIK_DENETIM.md, "Teşhis").
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/engines/recurrence/recurrence.dart';
import 'package:task_flow/core/engines/timer/timer.dart';
import 'package:task_flow/features/projects/presentation/project_providers.dart';
import 'package:task_flow/features/routines/domain/routine.dart';
import 'package:task_flow/features/routines/presentation/routine_providers.dart';
import 'package:task_flow/features/tasks/presentation/task_providers.dart';
import 'package:task_flow/features/timer/presentation/timer_providers.dart';
import 'package:task_flow/features/today/presentation/budget_providers.dart';
import 'package:task_flow/features/today/presentation/today_providers.dart';
import 'package:task_flow/features/widgets/presentation/widget_providers.dart';

import '../support/fake_timer_port.dart';
import '../support/harness.dart';

final today = LogicalDate(2026, 12, 1);

void main() {
  late AppHarness h;
  late ProviderContainer c;

  setUp(() {
    h = AppHarness();
    c = ProviderContainer(
      overrides: [
        ...h.overrides(),
        timerNotificationPortProvider.overrideWithValue(
          FakeTimerNotificationPort(),
        ),
      ],
    );
    addTearDown(c.dispose);
  });

  Future<void> settle() =>
      Future<void>.delayed(const Duration(milliseconds: 120));
  void advance(int minutes) =>
      h.clock.jumpTo(h.clock.now().add(Duration(minutes: minutes)));

  Future<Routine> routine(
    String title, {
    RoutineKind kind = RoutineKind.single,
    int? min,
  }) => c
      .read(routineRepositoryProvider)
      .create(title: title, kind: kind, startDate: today, estimateMin: min);

  group('B', () {
    test('ticking a task closes its open session', () async {
      final task = await c.read(taskRepositoryProvider).create(title: 'x');
      final timer = c.read(timerServiceProvider);
      await timer.start(TimerTargetType.task, targetId: task.id);
      advance(10);
      await c.read(taskRepositoryProvider).complete(task.id);
      expect(await timer.repository.open(), isEmpty);
    });

    test('closing a routine closes its open session', () async {
      final r = await routine('r', min: 20);
      final timer = c.read(timerServiceProvider);
      await timer.start(TimerTargetType.routine, targetId: r.id);
      advance(10);
      await c
          .read(routineLogRepositoryProvider)
          .setOutcome(r.id, today, RoutineOutcome.done);
      expect(await timer.repository.open(), isEmpty);
    });

    test('deleting a task closes its open session', () async {
      final task = await c.read(taskRepositoryProvider).create(title: 'x');
      final timer = c.read(timerServiceProvider);
      await timer.start(TimerTargetType.task, targetId: task.id);
      await c.read(taskRepositoryProvider).softDelete(task.id);
      expect(await timer.repository.open(), isEmpty);
    });

    test('a paused session of yesterday does not stay open', () async {
      final task = await c.read(taskRepositoryProvider).create(title: 'x');
      await routine('r');
      final timer = c.read(timerServiceProvider);
      final s = await timer.start(TimerTargetType.task, targetId: task.id);
      advance(5);
      await timer.pause(s.id);
      advance(24 * 60);
      final close = c.listen(dayCloseProvider.future, (_, _) {});
      await close.read();
      close.close();
      expect(await timer.repository.open(), isEmpty);
    });
  });

  group('C', () {
    Future<int> work() async {
      final sub = c.listen(dayBudgetProvider(1), (_, _) {});
      await settle();
      final v = c.read(dayBudgetProvider(1)).result.remainingWork;
      sub.close();
      return v;
    }

    test('worked time comes off the remaining work', () async {
      final task = await c
          .read(taskRepositoryProvider)
          .create(title: 'x', estimateMin: 60, plannedDate: today);
      final timer = c.read(timerServiceProvider);
      final s = await timer.start(TimerTargetType.task, targetId: task.id);
      advance(20);
      await timer.repository.finish(s.id);
      expect(await work(), 40);
    });

    test('the next task of a project is not part of today', () async {
      final p = await c.read(projectRepositoryProvider).create(name: 'p');
      await c
          .read(taskRepositoryProvider)
          .create(title: 'x', estimateMin: 60, projectId: p.id);
      expect(await work(), 0);
    });

    test('no duration is made up for an item without one', () async {
      await c
          .read(taskRepositoryProvider)
          .create(title: 'x', plannedDate: today);
      expect(await work(), 0);
    });

    test('the budget looks at the clock', () async {
      final sub = c.listen(dayBudgetProvider(1), (_, _) {});
      await settle();
      final morning = c.read(dayBudgetProvider(1)).result.remainingTime;
      h.clock.jumpTo(DateTime(2026, 12, 1, 22, 50));
      c.invalidate(dayBudgetProvider(1));
      await settle();
      final night = c.read(dayBudgetProvider(1)).result.remainingTime;
      sub.close();
      expect(night, lessThan(morning));
      expect(night, 10);
    });

    test('a step session is not counted twice with its routine', () async {
      final r = await routine('zincir', kind: RoutineKind.chain);
      final step = await c
          .read(routineRepositoryProvider)
          .addStep(r.id, title: 'a', durationSec: 600);
      final timer = c.read(timerServiceProvider);
      final s = await timer.start(
        TimerTargetType.routineStep,
        targetId: step.id,
      );
      advance(10);
      await timer.repository.finish(s.id);
      await c
          .read(routineLogRepositoryProvider)
          .setOutcome(r.id, today, RoutineOutcome.done);
      final sub = c.listen(dayBudgetProvider(1), (_, _) {});
      await settle();
      expect(c.read(dayBudgetProvider(1)).result.used, 10);
      sub.close();
    });
  }, skip: 'fixed in 4.8.C');

  group('D', () {
    test('a skipped routine stays visible among the closed ones', () async {
      final r = await routine('r');
      await c
          .read(routineLogRepositoryProvider)
          .setOutcome(r.id, today, RoutineOutcome.skipped);
      final sub = c.listen(todayDataProvider(1), (_, _) {});
      await settle();
      expect(
        c.read(todayDataProvider(1)).view.completed.map((x) => x.routineId),
        [r.id],
      );
      sub.close();
    });
  }, skip: 'fixed in 4.8.D');

  group('F', () {
    test('the Bugün widget lists the routines too', () async {
      await routine('Diş fırçala');
      final sub = c.listen(widgetSnapshotProvider, (_, _) {});
      await settle();
      expect(
        c.read(widgetSnapshotProvider).todayItems.map((i) => i.title),
        contains('Diş fırçala'),
      );
      sub.close();
    });
  }, skip: 'fixed in 4.8.F');
}
