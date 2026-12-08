import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/core/clock/clock.dart';
import 'package:task_flow/core/ids/ids.dart';
import 'package:task_flow/core/logging/logging.dart';
import 'package:task_flow/core/notifications/widget_port.dart';
import 'package:task_flow/features/tasks/data/task_repository.dart';
import 'package:task_flow/features/widgets/presentation/widget_providers.dart';
import 'package:task_flow/features/widgets/presentation/widget_refresh.dart';

import '../../support/harness.dart';
import '../today/today_support.dart';

/// DECISIONS C39: the state the status widget shows comes with the widget
/// snapshot, worked out by the Today builder and the budget.
Future<String> _statusOf(
  WidgetTester tester,
  Future<void> Function(TodayApp app)? seed,
) async {
  final app = await TodayApp.open(tester, seed: seed);
  final c = app.app.container..listen(widgetSnapshotProvider, (_, _) {});
  for (var i = 0; i < 2; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 80)),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
  }
  return c.read(widgetSnapshotProvider).status;
}

class _Capture implements WidgetPort {
  final sent = <WidgetSnapshot>[];

  @override
  Future<void> update(WidgetSnapshot snapshot) async => sent.add(snapshot);
}

void main() {
  group('status in the widget snapshot (C39)', () {
    testWidgets('open work that fits the day: open (yellow)', (tester) async {
      final status = await _statusOf(
        tester,
        (a) => a.tasks.create(
          title: 'Raporu yaz',
          plannedDate: testDay,
          estimateMin: 60,
        ),
      );
      expect(status, 'open');
    });

    testWidgets('nothing open today: done (only the tick)', (tester) async {
      final status = await _statusOf(tester, (a) async {
        final t = await a.tasks.create(
          title: 'Bitti',
          plannedDate: testDay,
          estimateMin: 20,
        );
        await a.tasks.complete(t.id);
      });
      expect(status, 'done');
    });

    testWidgets('an empty day is done as well', (tester) async {
      expect(await _statusOf(tester, null), 'done');
    });

    testWidgets('a task past its deadline: tight (red)', (tester) async {
      final status = await _statusOf(
        tester,
        (a) => a.tasks.create(
          title: 'Gecikmiş',
          plannedDate: testDay,
          deadline: testDay.addDays(-2),
          estimateMin: 10,
        ),
      );
      expect(status, 'tight');
    });

    testWidgets('more work than time left: tight (red)', (tester) async {
      // 09:30 with the default 8 h day: far less than 15 h is left.
      final status = await _statusOf(
        tester,
        (a) => a.tasks.create(
          title: 'Dev iş',
          plannedDate: testDay,
          estimateMin: 15 * 60,
        ),
      );
      expect(status, 'tight');
    });

    testWidgets('the snapshot knows when the day ends (04:00 next day)', (
      tester,
    ) async {
      final app = await TodayApp.open(tester);
      final c = app.app.container..listen(widgetSnapshotProvider, (_, _) {});
      await tester.pump();
      expect(
        DateTime.fromMillisecondsSinceEpoch(
          c.read(widgetSnapshotProvider).dayEndsAt,
        ),
        DateTime(2026, 12, 2, 4),
      );
      expect(c.read(widgetSnapshotProvider).toMap()['status'], isA<String>());
    });
  });

  group('refresh without the app (headless engine, C39)', () {
    test(
      'works the snapshot out from the database and hands it over',
      () async {
        final h = AppHarness();
        final tasks = TaskRepository(
          h.db,
          h.clock,
          UuidV7Generator(h.clock),
          () async => 'device-1',
        );
        await tasks.create(
          title: 'Gecikmiş',
          plannedDate: testDay,
          deadline: testDay.addDays(-1),
        );
        final port = _Capture();
        await refreshWidgets(
          db: h.db,
          logger: MemoryLogger(),
          clock: h.clock,
          port: port,
        );
        expect(port.sent, hasLength(1));
        expect(port.sent.single.status, 'tight');
        expect(
          port.sent.single.todayItems.map((i) => i.title),
          contains('Gecikmiş'),
        );
      },
    );

    test('the settled snapshot waits for the queries', () async {
      final h = AppHarness();
      final c = ProviderContainer(overrides: h.overrides());
      addTearDown(c.dispose);
      final tasks = TaskRepository(
        h.db,
        FixedClock(h.clock.now()),
        UuidV7Generator(h.clock),
        () async => 'device-1',
      );
      await tasks.create(title: 'Açık iş', plannedDate: testDay);
      final s = await settledWidgetSnapshot(
        c,
        quiet: const Duration(milliseconds: 300),
      );
      expect(s.status, 'open');
      expect(s.todayItems.single.title, 'Açık iş');
    });
  });
}
