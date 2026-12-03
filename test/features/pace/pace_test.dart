import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/core/engines/timer/timer.dart';
import 'package:task_flow/core/ids/ids.dart';
import 'package:task_flow/features/locked_days/presentation/locked_day_providers.dart';
import 'package:task_flow/features/pace/data/progress_log_repository.dart';
import 'package:task_flow/features/pace/presentation/pace_providers.dart';
import 'package:task_flow/features/timer/presentation/timer_providers.dart';
import 'package:task_flow/features/today/presentation/budget_providers.dart';

import '../../support/harness.dart';
import '../today/today_support.dart';

void main() {
  test('progress logs: add, list, remove, validate', () async {
    final h = AppHarness();
    final repo = ProgressLogRepository(
      h.db,
      h.clock,
      UuidV7Generator(h.clock),
      () async => 'd',
    );
    final a = await repo.add(
      ownerType: 'project',
      ownerId: 'p',
      date: testDay,
      amount: 2.5,
      sessionId: 's',
    );
    await repo.add(
      ownerType: 'project',
      ownerId: 'p',
      date: testDay,
      amount: 1,
    );
    await repo.add(ownerType: 'task', ownerId: 'p', date: testDay, amount: 9);
    expect((await repo.getFor('project', 'p')).map((l) => l.amount), [2.5, 1]);
    expect(a.sessionId, 's');
    expect((await repo.watchFor('project', 'p').first).length, 2);
    await repo.remove(a.id);
    expect((await repo.getFor('project', 'p')).single.amount, 1);
    await expectLater(
      repo.add(ownerType: 'project', ownerId: 'p', date: testDay, amount: 0),
      throwsArgumentError,
    );
  });

  Future<TodayApp> open(
    WidgetTester tester, {
    String location = '/today',
    bool locked = false,
  }) => TodayApp.open(
    tester,
    location: location,
    seed: (a) async {
      final p = await a.app.repo.create(
        name: 'Kitap',
        deadline: testDay.addDays(9),
        targetUnit: 'sayfa',
        targetTotal: 30,
      );
      await a.tasks.create(title: 'Oku', projectId: p.id);
      if (locked) {
        await a.app.container
            .read(lockedDayRepositoryProvider)
            .add(
              start: testDay.addDays(3),
              end: testDay.addDays(4),
              full: true,
              today: testDay,
            );
      }
    },
  );

  group('pace on screen (ROADMAP 2.3.4)', () {
    testWidgets('30 pages in 10 days: 3 a day, on track', (tester) async {
      await open(tester);
      expect(find.text('Bugün: 3 sayfa (0/3)'), findsOneWidget);
      expect(find.byKey(const ValueKey('pace-status')), findsOneWidget);
      expect(find.text('Yolunda'), findsOneWidget);
    });

    testWidgets('two locked days raise the quota to 4', (tester) async {
      await open(tester, locked: true);
      expect(find.text('Bugün: 4 sayfa (0/4)'), findsOneWidget);
    });

    testWidgets('entering progress updates the quota line', (tester) async {
      final app = await open(tester);
      final p = await app.app.byName('Kitap');
      app.app.router.go('/projects/${p.id}');
      await tester.pumpAndSettle();
      expect(find.text('İlerleme ekle'), findsOneWidget);
      await tester.tap(find.text('İlerleme ekle'));
      await tester.pumpAndSettle();
      expect(find.text('Kaç sayfa yaptın?'), findsOneWidget);
      await tester.tap(find.text('3'));
      await tester.pumpAndSettle();
      expect(find.text('Bugünlük tamam: 3 sayfa'), findsOneWidget);
      expect(find.text('27 sayfa kaldı · 10 gün'), findsOneWidget);
    });

    testWidgets('learned time per unit feeds the day budget', (tester) async {
      final app = await open(tester);
      final c = app.app.container;
      final p = await app.app.byName('Kitap');
      final timers = c.read(timerRepositoryProvider);
      final logs = c.read(progressLogRepositoryProvider);
      for (var i = 1; i <= 3; i++) {
        final end = DateTime(testDay.year, testDay.month, testDay.day, 8 + i);
        final r = await timers.addManual(
          targetType: TimerTargetType.task,
          startedAt: end.subtract(const Duration(minutes: 30)),
          endedAt: end,
          dayStartMinutes: 0,
        );
        await logs.add(
          ownerType: 'project',
          ownerId: p.id,
          date: testDay.addDays(-i),
          amount: 3,
          sessionId: r.id,
        );
      }
      await tester.pumpAndSettle();
      // 3 of 30 done before today: 27 left over 10 days -> 3 a day,
      // 10 min a page -> 30 min for the task without an estimate.
      final budget = c.read(dayBudgetProvider(1));
      expect(budget.lines.single.minutes, 30);
    });

    testWidgets('a project without a target shows nothing', (tester) async {
      await TodayApp.open(
        tester,
        seed: (a) async {
          final p = await a.project('Düz');
          await a.tasks.create(title: 'x', projectId: p.id);
        },
      );
      expect(find.textContaining('Bugün:'), findsNothing);
    });
  });
}
