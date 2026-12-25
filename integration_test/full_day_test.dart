import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:patrol/patrol.dart';
import 'package:task_flow/core/clock/clock.dart';
import 'package:task_flow/core/clock/clock_providers.dart';
import 'package:task_flow/core/clock/today_provider.dart';
import 'package:task_flow/core/db/db_providers.dart';
import 'package:task_flow/core/engines/recurrence/recurrence.dart';
import 'package:task_flow/core/engines/timer/timer.dart';
import 'package:task_flow/core/notifications/timer_notification_port.dart';
import 'package:task_flow/core/notifications/widget_port.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/routines/domain/routine.dart';
import 'package:task_flow/features/routines/presentation/routine_providers.dart';
import 'package:task_flow/features/tasks/domain/task.dart';
import 'package:task_flow/features/tasks/presentation/task_providers.dart';
import 'package:task_flow/features/timer/presentation/timer_providers.dart';

import 'app_support.dart';

// DNT-34 G2: one whole day on a real Android system. Add, start, pause,
// restart and finish a job; leave a stepped routine and come back; skip what
// is left and take it back; use the notification and the widget; close the
// app and open it again; and the next day. Killing the process and a real
// reboot cannot be done from inside a test: they are checked over adb
// (docs/PROGRESS.md, DNT-34 G).
//
// A running timer ticks every second, so nothing here waits for the UI to
// settle while one runs.
class _ShiftedClock implements Clock {
  Duration by = Duration.zero;

  @override
  DateTime now() => DateTime.now().add(by);
}

void main() {
  const notifications = ChannelTimerNotificationPort();
  const widgets = ChannelWidgetPort();
  final clock = _ShiftedClock();

  Future<ProviderContainer> start(PatrolIntegrationTester $) async {
    await $.tester.pumpWidget(
      await bootstrapForTest(
        overrides: [clockProvider.overrideWithValue(clock)],
      ),
    );
    await $.pump(const Duration(seconds: 2));
    return ProviderScope.containerOf(
      $.tester.element(find.byType(Scaffold).first),
    );
  }

  Future<void> stop(PatrolIntegrationTester $, ProviderContainer c) async {
    // The container goes away with the widgets; the database is ours to close.
    final db = c.read(appDatabaseProvider);
    await $.tester.pumpWidget(const SizedBox());
    await $.pump(const Duration(seconds: 1));
    await db.close();
  }

  Future<void> until(
    PatrolIntegrationTester $,
    Future<bool> Function() ok,
    String what,
  ) async {
    final end = DateTime.now().add(const Duration(seconds: 25));
    while (DateTime.now().isBefore(end)) {
      if (await ok()) return;
      await pumpOrFail($);
      await Future<void>.delayed(const Duration(milliseconds: 300));
    }
    fail('Timed out waiting for $what');
  }

  Future<void> tap(PatrolIntegrationTester $, Finder finder) async {
    await until($, () async => finder.evaluate().isNotEmpty, '$finder');
    await $.tester.tap(finder.first);
    await $.pump(const Duration(milliseconds: 600));
    await $.pump(const Duration(milliseconds: 600));
  }

  Finder icon(AppIconData data) =>
      find.byWidgetPredicate((w) => w is AppIcon && w.icon == data);

  Finder play(String title) => find.descendant(
    of: find.widgetWithText(TaskRow, title),
    matching: icon(AppIcons.play),
  );

  Future<void> add(
    PatrolIntegrationTester $,
    String name, {
    bool repeat = false,
  }) async {
    await tap($, find.byType(AddFab));
    await $.tester.enterText(
      find.descendant(
        of: find.byKey(const ValueKey('job-name')),
        matching: find.byType(EditableText),
      ),
      name,
    );
    if (repeat) await tap($, find.text('Tekrarla'));
    await tap($, find.byKey(const ValueKey('job-save')));
    await until(
      $,
      () async => find.widgetWithText(TaskRow, name).evaluate().isNotEmpty,
      '$name on Bugün',
    );
  }

  patrolTest('one whole day', ($) async {
    var c = await start($);
    final granted = notifications.requestPermission();
    await answerPermissionDialog($, grant: true);
    expect(await granted.timeout(permissionAnswerLimit), isTrue);

    final tasks = c.read(taskRepositoryProvider);
    final sessions = c.read(timerRepositoryProvider);
    Future<Task> task(String title) async =>
        (await tasks.watchAll().first).firstWhere((t) => t.title == title);

    // 1. Add → start → pause → start over → finish.
    await add($, 'Rapor');
    final report = await task('Rapor');
    expect(report.plannedDate, c.read(todayProvider));
    await tap($, play('Rapor'));
    await until($, () async => await sessions.active() != null, 'the timer');
    await until(
      $,
      () async => (await notifications.status()).posted,
      'the notification',
    );
    // The card opens the timer page with every action.
    await tap($, find.byType(TimerCard));
    await tap($, find.text('Duraklat'));
    await until(
      $,
      () async => !(await sessions.active())!.isRunning,
      'the pause',
    );
    final first = (await sessions.active())!;
    await tap($, find.text('Baştan'));
    await until(
      $,
      () async => (await sessions.active())?.isRunning ?? false,
      'the restart',
    );
    expect((await sessions.active())!.id, isNot(first.id));
    await tap($, find.text('Bitir'));
    await until($, () async => (await task('Rapor')).isDone, 'the finish');
    expect(await sessions.open(), isEmpty);
    await until(
      $,
      () async => !(await notifications.status()).posted,
      'the notification to go',
    );

    await tap($, icon(AppIcons.close));

    // 2. A stepped routine: the first step, out, and back in at the second.
    final routines = c.read(routineRepositoryProvider);
    final chain = await routines.create(
      title: 'Sabah rutini',
      kind: RoutineKind.chain,
      startDate: c.read(todayProvider),
    );
    for (final step in ['Yüz', 'Diş', 'Su']) {
      await routines.addStep(chain.id, title: step, durationSec: 120);
    }
    await tap($, play('Sabah rutini'));
    await tap($, find.text('Tamam'));
    await until($, () async => find.text('Diş').evaluate().isNotEmpty, 'Diş');
    final chainSession = (await sessions.active())!;
    expect(chainSession.targetType, TimerTargetType.routine);
    await tap($, icon(AppIcons.close));
    await until(
      $,
      () async => find.byType(AddFab).evaluate().isNotEmpty,
      'Bugün',
    );
    await Future<void>.delayed(const Duration(seconds: 3));

    // The app goes away with the timer running and comes back.
    await stop($, c);
    c = await start($);
    final after = c.read(timerRepositoryProvider);
    expect((await after.active())!.id, chainSession.id);
    expect((await after.active())!.isRunning, isTrue);
    expect(
      await after.workedMs(TimerTargetType.routine, chain.id),
      greaterThan(3000),
    );

    // 3. The notification pauses it, the widget goes on and finishes it.
    expect(await notifications.fireAction('Duraklat'), isTrue);
    await until(
      $,
      () async => !(await after.active())!.isRunning,
      'the pause of the notification',
    );
    expect(await widgets.tap('resume', arg: chainSession.id), isTrue);
    await until(
      $,
      () async => (await after.active())!.isRunning,
      'the widget to go on',
    );
    await Future<void>.delayed(const Duration(milliseconds: 700));
    expect(await widgets.tap('finish', arg: chainSession.id), isTrue);
    final day = c.read(todayProvider);
    final logsAfter = c.read(routineLogRepositoryProvider);
    await until(
      $,
      () async =>
          (await logsAfter.get(chain.id, day))?.outcome == RoutineOutcome.done,
      'the routine to be done',
    );
    expect(await after.open(), isEmpty);

    // 4. "Kalanları atla" and "Geri al".
    await add($, 'Su iç', repeat: true);
    await add($, 'Kitap oku', repeat: true);
    await tap($, find.byKey(const ValueKey('today-routines-menu')));
    await tap($, find.text('Kalanları atla'));
    final daily = [
      for (final r in await c.read(routineRepositoryProvider).getAll())
        if (r.id != chain.id) r.id,
    ];
    expect(daily, hasLength(2));
    Future<bool> all(RoutineOutcome? outcome) async {
      for (final id in daily) {
        if ((await logsAfter.get(id, day))?.outcome != outcome) return false;
      }
      return true;
    }

    await until($, () => all(RoutineOutcome.skipped), 'both skipped');
    await tap($, find.text('Geri al'));
    await until($, () => all(null), 'both open again');

    // 5. The next day: the open timer of yesterday is closed with its time,
    // the routines are open again, the finished ones too.
    await c
        .read(workServiceProvider)
        .start(TimerTargetType.routine, daily.first);
    await Future<void>.delayed(const Duration(seconds: 2));
    await c
        .read(timerServiceProvider)
        .pause((await c.read(timerRepositoryProvider).active())!.id);
    await stop($, c);
    clock.by = const Duration(days: 1);
    c = await start($);
    expect(c.read(todayProvider), day.addDays(1));
    final tomorrow = c.read(timerRepositoryProvider);
    await until(
      $,
      () async => (await tomorrow.open()).isEmpty,
      "yesterday's timer to close",
    );
    for (final title in ['Sabah rutini', 'Su iç', 'Kitap oku']) {
      await until(
        $,
        () async => find.widgetWithText(TaskRow, title).evaluate().isNotEmpty,
        '$title on the next day',
      );
    }
    expect(find.widgetWithText(TaskRow, 'Rapor'), findsNothing);
  });
}
