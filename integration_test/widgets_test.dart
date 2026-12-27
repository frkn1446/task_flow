import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:patrol/patrol.dart';
import 'package:task_flow/core/clock/today_provider.dart';
import 'package:task_flow/core/notifications/widget_port.dart';
import 'package:task_flow/features/tasks/presentation/task_providers.dart';

import 'app_support.dart';

// DNT-34 F on a real Android system: the app hands the home screen widgets
// its facts, a tap shows at once and then lands in the database, a second
// tap does nothing, and a failed one is taken back. DNT-33 (C39): the status
// widget shows the right circle colour around the yellow tick on black.
void main() {
  const port = ChannelWidgetPort();
  const channel = MethodChannel('task_flow/widgets');

  Future<String> waitForStored(
    PatrolIntegrationTester $,
    bool Function(String json) ok,
    String what,
  ) async {
    final end = DateTime.now().add(const Duration(seconds: 30));
    String? stored;
    while (DateTime.now().isBefore(end)) {
      stored = await port.stored();
      if (stored != null && ok(stored)) return stored;
      await pumpOrFail($);
      await Future<void>.delayed(const Duration(milliseconds: 500));
    }
    fail('No snapshot with $what arrived (last: $stored)');
  }

  bool near(int argb, int expected) {
    int c(int v, int shift) => (v >> shift) & 0xFF;
    return [16, 8, 0].every((s) => (c(argb, s) - c(expected, s)).abs() <= 12);
  }

  Future<Map<String, Object?>> waitForShown(
    PatrolIntegrationTester $,
    bool Function(Map<String, Object?> shown) ok,
    String what,
  ) async {
    final end = DateTime.now().add(const Duration(seconds: 30));
    var shown = <String, Object?>{};
    while (DateTime.now().isBefore(end)) {
      shown = await port.shown();
      if (ok(shown)) return shown;
      await pumpOrFail($);
      await Future<void>.delayed(const Duration(milliseconds: 300));
    }
    fail('The widgets never showed $what (last: $shown)');
  }

  /// The debounce of the widgets: two taps closer than half a second.
  Future<void> apart() =>
      Future<void>.delayed(const Duration(milliseconds: 700));

  patrolTest('the app keeps the widget snapshot up to date', ($) async {
    await $.pumpWidgetAndSettle(await bootstrapForTest());
    final first = await waitForStored($, (j) => j.contains('texts'), 'texts');
    expect(first, contains('dayEndsAt'));
    // A fresh install has nothing to do today.
    await waitForShown($, (s) => s['status'] == 'done', 'done');

    // A task past its deadline makes the day tight.
    final container = ProviderScope.containerOf(
      $.tester.element(find.byType(Scaffold).first),
    );
    final today = container.read(todayProvider);
    final task = await container
        .read(taskRepositoryProvider)
        .create(
          title: 'Gecikmiş ${DateTime.now().millisecondsSinceEpoch}',
          plannedDate: today,
          deadline: today.addDays(-1),
        );
    await waitForShown($, (s) => s['status'] == 'tight', 'tight');
    await container.read(taskRepositoryProvider).softDelete(task.id);
    await waitForShown($, (s) => s['status'] == 'done', 'done');
  });

  // DNT-36 (1): the time line is red for a day that is too full, and only
  // for that; a late job is red in its own row and in the status icon.
  patrolTest('the time line is red only when the day is too full', ($) async {
    await $.pumpWidgetAndSettle(await bootstrapForTest());
    final container = ProviderScope.containerOf(
      $.tester.element(find.byType(Scaffold).first),
    );
    final today = container.read(todayProvider);
    final tasks = container.read(taskRepositoryProvider);
    await waitForShown($, (s) => s['status'] == 'done', 'done');
    // Without a duration it cannot make the day too long at any hour.
    await tasks.create(
      title: 'Geciken',
      plannedDate: today,
      deadline: today.addDays(-1),
    );
    final late = await waitForShown($, (s) => s['status'] == 'tight', 'late');
    expect(late['summaryRed'], isFalse);

    await tasks.create(
      title: 'Çok uzun',
      plannedDate: today,
      estimateMin: 25 * 60,
    );
    final full = await waitForShown(
      $,
      (s) => (s['jobs']! as List).length == 2,
      'the long job',
    );
    expect(full['status'], 'tight');
    expect(full['summaryRed'], isTrue);
  });

  patrolTest('a tap shows at once, counts once, and can fail', ($) async {
    await $.pumpWidgetAndSettle(await bootstrapForTest());
    final container = ProviderScope.containerOf(
      $.tester.element(find.byType(Scaffold).first),
    );
    final tasks = container.read(taskRepositoryProvider);
    final a = await tasks.create(
      title: 'Birinci',
      plannedDate: container.read(todayProvider),
      estimateMin: 25,
    );
    final b = await tasks.create(
      title: 'İkinci',
      plannedDate: container.read(todayProvider),
    );
    List<Object?> jobs(Map<String, Object?> s) => s['jobs']! as List;
    await waitForShown($, (s) => jobs(s).length == 2, 'two jobs');

    // A job the database cannot do: gone at once, back when it failed.
    final key = 'task:${b.id}';
    expect(await port.tap('complete', arg: key, surface: 'nowhere'), isTrue);
    expect(jobs(await port.shown()), isNot(contains(key)));
    await waitForShown($, (s) => jobs(s).contains(key), 'the job again');
    expect((await tasks.get(b.id))!.isDone, isFalse);

    // Start, pause: the time left is real and stands still.
    await apart();
    expect(await port.tap('start', arg: 'task:${a.id}'), isTrue);
    final started = await port.shown();
    expect(started['timer'], 'Birinci');
    expect(started['running'], isTrue);
    expect(started['leftMs'], greaterThan(24 * 60000));
    await waitForStored($, (j) => !j.contains('"runEndAt":0,'), 'the timer');
    await Future<void>.delayed(const Duration(seconds: 2));
    // A blank id: the widget may not know the session yet.
    expect(await port.tap('pause'), isTrue);
    expect(await port.tap('pause'), isFalse);
    final paused = await port.shown();
    expect(paused['running'], isFalse);
    await waitForStored($, (j) => j.contains('"runEndAt":0,'), 'the pause');
    final later = await port.shown();
    expect(later['running'], isFalse);
    expect(later['leftMs'], paused['leftMs']);
    expect(later['leftMs'], lessThan(25 * 60000));
    expect(later['leftMs'], greaterThan(24 * 60000));

    // ✓ closes the job and its timer, once; the app sees it too.
    await apart();
    expect(await port.tap('complete', arg: 'task:${a.id}'), isTrue);
    expect(await port.tap('complete', arg: 'task:${a.id}'), isFalse);
    expect((await port.shown())['timer'], isNull);
    await $.waitUntilVisible($('İkinci'));
    final end = DateTime.now().add(const Duration(seconds: 20));
    while (!(await tasks.get(a.id))!.isDone && DateTime.now().isBefore(end)) {
      await pumpOrFail($);
      await Future<void>.delayed(const Duration(milliseconds: 300));
    }
    expect((await tasks.get(a.id))!.isDone, isTrue);
    await waitForShown(
      $,
      (s) => jobs(s).length == 1 && s['timer'] == null,
      'only the second job',
    );
  });

  patrolTest('the status widget draws each state (C39)', ($) async {
    await $.pumpWidgetAndSettle(await bootstrapForTest());
    const yellow = 0xFFD9B44A;
    const black = 0xFF000000;
    const red = 0xFFC85A4B;
    for (final (status, ring) in [
      ('open', yellow),
      ('done', black),
      ('tight', red),
    ]) {
      final pixels = (await channel.invokeMapMethod<String, int>(
        'statusPixels',
        {'status': status, 'size': 288},
      ))!;
      expect(near(pixels['ring']!, ring), isTrue, reason: '$status ring');
      expect(near(pixels['tick']!, yellow), isTrue, reason: '$status tick');
      expect(near(pixels['background']!, black), isTrue, reason: status);
      expect(near(pixels['outside']!, black), isTrue, reason: status);
    }
  });
}
