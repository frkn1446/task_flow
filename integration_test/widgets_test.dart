import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:patrol/patrol.dart';
import 'package:task_flow/core/clock/today_provider.dart';
import 'package:task_flow/core/notifications/widget_port.dart';
import 'package:task_flow/features/tasks/presentation/task_providers.dart';

import 'app_support.dart';

// ROADMAP 4.4.8 on a real Android system: the app hands the home screen
// widgets their snapshot (texts, colours, today's open tasks, the day's
// state) and the Android side stores it. DNT-33 (C39): the status widget,
// drawn by Android itself for each state, shows the right circle colour
// around the yellow tick on black.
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

  patrolTest('the app keeps the widget snapshot up to date', ($) async {
    await $.pumpWidgetAndSettle(await bootstrapForTest());
    final first = await waitForStored(
      $,
      (j) => j.contains('todayTitle'),
      'texts',
    );
    expect(first, contains('budgetText'));
    expect(first, contains('dayEndsAt'));
    // A fresh install has nothing to do today.
    await waitForStored($, (j) => j.contains('"status":"done"'), 'done');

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
    await waitForStored($, (j) => j.contains('"status":"tight"'), 'tight');
    await container.read(taskRepositoryProvider).softDelete(task.id);
    await waitForStored($, (j) => j.contains('"status":"done"'), 'done');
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
