import 'dart:async';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/core/engines/timer/timer.dart';
import 'package:task_flow/core/logging/logging.dart';
import 'package:task_flow/core/notifications/widget_port.dart';
import 'package:task_flow/features/routines/domain/routine.dart';
import 'package:task_flow/features/routines/domain/routine_log.dart';
import 'package:task_flow/features/routines/domain/routine_run.dart';
import 'package:task_flow/features/timer/data/timer_factory.dart';
import 'package:task_flow/features/timer/data/work_service.dart';
import 'package:task_flow/features/timer/presentation/timer_providers.dart';
import 'package:task_flow/features/today/presentation/budget_providers.dart';
import 'package:task_flow/features/widgets/presentation/widget_refresh.dart';

import '../features/today/today_support.dart';
import '../support/fake_timer_port.dart';
import 'work_support.dart';

class _Widgets implements WidgetPort {
  final sent = <WidgetSnapshot>[];

  @override
  Future<void> update(WidgetSnapshot snapshot) async => sent.add(snapshot);
}

/// docs/DINAMIK_DENETIM.md §3 and §4: the app killed, the phone restarted,
/// the clock moved, and the extra bugs of the audit. What the Android side
/// does after a restart is in integration_test/timer_test.dart.
void main() {
  late WorkApp app;

  setUp(() => app = WorkApp());

  /// The app as a new process finds it: only the database is left.
  (WorkService, FakeTimerNotificationPort) restarted() {
    final port = FakeTimerNotificationPort();
    return (
      buildWorkService(
        db: app.harness.db,
        clock: app.harness.clock,
        logger: MemoryLogger(),
        port: port,
      ),
      port,
    );
  }

  for (final code in ['oldur-calisan', 'yeniden-baslat-calisan']) {
    test(code, () async {
      final id = await app.job(JobKind.gorev);
      final session = await app.start(JobKind.gorev, id);
      final end = app.now + 30 * minuteMs;
      app.minutes(12);
      final (work, port) = restarted();
      await work.cleanUp();
      await work.timer.sync();
      expect((await work.timer.repository.active())!.id, session.id);
      expect(
        await work.timer.repository.workedMs(TimerTargetType.task, id),
        12 * minuteMs,
      );
      expect(port.last!.endAtMs, end);
      expect(port.last!.running, isTrue);
    });
  }

  test('yeniden-baslat-adimli', () async {
    final id = await app.job(JobKind.adimli);
    final steps = await app.routines.getSteps(id);
    await app.start(JobKind.adimli, id);
    app.minutes(6);
    await app.work.saveRun(
      id,
      workDay,
      withDone(StepProgress.empty, steps.first.id, workedMs: 6 * minuteMs),
      finished: false,
    );
    app.minutes(4);
    final (work, _) = restarted();
    await work.cleanUp();
    final progress = StepProgress.parse(
      await app.ui.get(routineRunKey(id, workDay)),
    );
    expect(progress.done, [steps.first.id]);
    expect(
      stepElapsedMs(
        progress,
        await work.timer.repository.workedMs(TimerTargetType.routine, id),
      ),
      4 * minuteMs,
    );
  });

  test('oldur-widget', () async {
    final id = await app.job(JobKind.rutin);
    final widgets = _Widgets();
    final (_, port) = restarted();
    Future<void> tap(List<String> args) => runSurfaceJob(
      args,
      db: app.harness.db,
      logger: MemoryLogger(),
      clock: app.harness.clock,
      timerPort: port,
      widgetPort: widgets,
    );
    await tap(['widget', 'start', 'routine', id]);
    final session = (await app.sessions.active())!;
    app.minutes(3);
    await tap(['notification', 'pause', session.id]);
    expect(port.last!.running, isFalse);
    expect(widgets.sent.last.jobs.single.leftMin, 27);
    await tap(['notification', 'finish', session.id]);
    expect(port.clears, 1);
    expect(widgets.sent.last.jobs, isEmpty);
    expect(widgets.sent, hasLength(3));
  });

  test('saat-ileri', () async {
    await app.job(JobKind.gorev, min: 60);
    app.container.listen(dayBudgetProvider(1), (_, _) {});
    await app.settle();
    expect(app.container.read(dayBudgetProvider(1)).result.excess, 0);
    app.minutes(13 * 60);
    app.container.invalidate(dayBudgetProvider);
    final late = app.container.read(dayBudgetProvider(1)).result;
    expect(late.remainingTime, 30);
    expect(late.excess, 30);
    app.minutes(2 * 60);
    app.container.invalidate(dayBudgetProvider);
    final over = app.container.read(dayBudgetProvider(1)).result;
    expect(over.remainingTime, 0);
    expect(over.excess, 60);
  });

  testWidgets('ek-oneri-tek-rutin', (tester) async {
    final today = await TodayApp.open(
      tester,
      location: '/suggest',
      seed: (a) => a.routines.create(
        title: 'Su iç',
        kind: RoutineKind.single,
        startDate: testDay,
        estimateMin: 10,
      ),
      extraOverrides: [
        timerNotificationPortProvider.overrideWithValue(
          FakeTimerNotificationPort(),
        ),
      ],
    );
    Future<void> settle() async {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 60)),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
    }

    await settle();
    unawaited(tester.tap(find.text('Başla')));
    await settle();
    await settle();
    final running = await tester.runAsync(
      today.app.container.read(timerRepositoryProvider).active,
    );
    expect(running!.targetType, TimerTargetType.routine);
    expect(find.textContaining('bulunamadı'), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  test('ek-istek-kodu', () {
    // Two PendingIntents are the same when their address is: every link and
    // every tap carries its own, whatever the request code.
    String kotlin(String name) =>
        File('android/app/src/main/kotlin/com/furkan/task_flow/$name.kt')
            .readAsStringSync();
    expect(kotlin('SurfaceActions'), contains('.setData('));
    expect(kotlin('AppWidgets'), contains('Uri.parse(link)'));
    for (final name in ['StatusWidget', 'NowWidget']) {
      expect(kotlin(name), isNot(contains('PendingIntent.get')));
    }
  });

  test('ek-devir-oturum', () async {
    // "Bırak" on the carry-over screen.
    final id = await app.job(JobKind.gorev);
    await app.start(JobKind.gorev, id);
    app.minutes(5);
    final before = await app.picture();
    final change = await app.work.planTasks({id}, null);
    expect(await app.sessions.open(), isEmpty);
    expect(await app.workedMinutes(JobKind.gorev, id), 5);
    await change.undo();
    expect(await app.picture(), before);

    // "Başka gün" on the edit page: a later day closes it, today does not.
    await app.tasks.plan(id, workDay, today: workDay);
    expect(await app.sessions.open(), hasLength(1));
    await app.tasks.plan(id, workDay.addDays(2), today: workDay);
    expect(await app.sessions.open(), isEmpty);
    expect(await app.workedMinutes(JobKind.gorev, id), 5);
  });
}
