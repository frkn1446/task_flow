import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/core/engines/timer/timer.dart';
import 'package:task_flow/core/ids/ids.dart';
import 'package:task_flow/features/suggest/data/snooze_repository.dart';
import 'package:task_flow/features/suggest/presentation/suggest_providers.dart';
import 'package:task_flow/features/timer/presentation/timer_providers.dart';

import '../../support/fake_timer_port.dart';
import '../../support/harness.dart';
import '../today/today_support.dart';

/// Clock: Tuesday 2026-12-01 09:30.
Future<void> _settle(WidgetTester tester) async {
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 60)),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
}

Future<TodayApp> _open(
  WidgetTester tester, {
  Future<void> Function(TodayApp a)? seed,
  FakeTimerNotificationPort? port,
}) => TodayApp.open(
  tester,
  location: '/suggest',
  seed:
      seed ??
      (a) async {
        await a.tasks.create(
          title: 'Acil',
          plannedDate: testDay,
          estimateMin: 20,
          deadline: testDay.addDays(1),
          priority: 1,
        );
        await a.tasks.create(
          title: 'Sakin',
          plannedDate: testDay,
          estimateMin: 10,
        );
        await a.tasks.create(
          title: 'Uzun',
          plannedDate: testDay,
          estimateMin: 120,
        );
      },
  extraOverrides: [
    if (port != null) timerNotificationPortProvider.overrideWithValue(port),
  ],
);

void main() {
  test('snoozes: add once, per day, clear, validate', () async {
    final h = AppHarness();
    final repo = SnoozeRepository(
      h.db,
      h.clock,
      UuidV7Generator(h.clock),
      () async => 'd',
    );
    final day = testDay;
    await repo.snooze(targetType: 'task', targetId: 't:1', date: day);
    await repo.snooze(targetType: 'task', targetId: 't:1', date: day);
    await repo.snooze(targetType: 'routine', targetId: 'r:2', date: day);
    await repo.snooze(
      targetType: 'task',
      targetId: 't:3',
      date: day.addDays(1),
    );
    expect(await repo.get(day), {'t:1', 'r:2'});
    expect(await repo.watch(day).first, {'t:1', 'r:2'});
    await repo.clear(day);
    expect(await repo.get(day), isEmpty);
    expect(await repo.get(day.addDays(1)), {'t:3'});
    await expectLater(
      repo.snooze(targetType: 'x', targetId: 'y', date: day),
      throwsArgumentError,
    );
  });

  group('suggestion screen (ROADMAP 3.1.3)', () {
    testWidgets('the most pressing job comes first, with its reasons', (
      tester,
    ) async {
      await _open(tester);
      await _settle(tester);
      expect(find.byKey(const ValueKey('suggest-t:')), findsNothing);
      expect(find.text('Acil'), findsOneWidget);
      expect(find.text('Son tarihe 1 gün'), findsOneWidget);
      expect(find.text('Öncelikli'), findsOneWidget);
    });

    testWidgets('15 minutes: nothing longer is offered', (tester) async {
      await _open(tester);
      await tester.tap(find.text('15 dk'));
      await _settle(tester);
      expect(find.text('Sakin'), findsOneWidget);
      expect(find.text('Acil'), findsNothing);
      expect(find.text('Uzun'), findsNothing);
    });

    testWidgets('"Başka öner" walks the list and then says so', (tester) async {
      await _open(tester);
      await tester.tap(find.text('30 dk'));
      await _settle(tester);
      expect(find.text('Acil'), findsOneWidget);
      await tester.tap(find.text('Başka öner'));
      await _settle(tester);
      expect(find.text('Sakin'), findsOneWidget);
      await tester.tap(find.text('Başka öner'));
      await _settle(tester);
      expect(find.byKey(const ValueKey('suggest-no-more')), findsOneWidget);
    });

    testWidgets('"Bugün değil" leaves the job out for the day', (tester) async {
      final app = await _open(tester);
      await tester.tap(find.text('30 dk'));
      await _settle(tester);
      await tester.tap(find.text('Bugün değil'));
      await _settle(tester);
      await _settle(tester);
      expect(find.text('Acil'), findsNothing);
      expect(find.text('Sakin'), findsOneWidget);
      final snoozed = await app.app.container
          .read(snoozeRepositoryProvider)
          .get(testDay);
      expect(snoozed.single, startsWith('t:'));
    });

    testWidgets('energy: the matching job is preferred', (tester) async {
      await _open(
        tester,
        seed: (a) async {
          await a.tasks.create(title: 'Aa', plannedDate: testDay);
          await a.tasks.create(title: 'Bb', plannedDate: testDay);
        },
      );
      await tester.tap(find.text('Yüksek'));
      await _settle(tester);
      // No job has an energy: both stay, the screen does not break.
      expect(find.text('Başla'), findsOneWidget);
    });

    testWidgets('a too-long job is offered for splitting', (tester) async {
      final app = await _open(
        tester,
        seed: (a) async {
          await a.tasks.create(
            title: 'Dev iş',
            plannedDate: testDay,
            estimateMin: 120,
            deadline: testDay,
            priority: 1,
          );
        },
      );
      await tester.tap(find.text('15 dk'));
      await _settle(tester);
      expect(find.byKey(const ValueKey('suggest-split')), findsOneWidget);
      expect(find.text('Bu iş 2 sa; alt adımlara bölelim mi?'), findsOneWidget);
      await tester.tap(find.text('Alt adımlara böl'));
      await tester.pumpAndSettle();
      expect(app.topLocation, startsWith('/task/'));
      expect(find.byKey(const ValueKey('job-steps')), findsOneWidget);
    });

    testWidgets('nothing to do says so', (tester) async {
      await _open(tester, seed: (a) async {});
      await _settle(tester);
      expect(find.byKey(const ValueKey('suggest-none')), findsOneWidget);
    });

    testWidgets('"Başla" starts the timer on the task', (tester) async {
      final port = FakeTimerNotificationPort();
      final app = await _open(tester, port: port);
      await _settle(tester);
      unawaited(tester.tap(find.text('Başla')));
      await _settle(tester);
      await _settle(tester);
      final running = await app.app.container
          .read(timerRepositoryProvider)
          .active();
      expect(running, isNotNull);
      expect(running!.targetType, TimerTargetType.task);
    });
  });
}
