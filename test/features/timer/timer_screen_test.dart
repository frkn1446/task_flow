import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/core/engines/timer/timer.dart';
import 'package:task_flow/core/notifications/timer_notification_port.dart';
import 'package:task_flow/features/pace/presentation/pace_providers.dart';
import 'package:task_flow/features/timer/presentation/timer_providers.dart';
import 'package:task_flow/features/today/presentation/today_providers.dart';

import '../../support/fake_timer_port.dart';
import '../projects/projects_support.dart' show sectionHeader;
import '../today/today_support.dart';

const int _min = minuteMs;

void main() {
  late FakeTimerNotificationPort port;

  setUp(() => port = FakeTimerNotificationPort());

  Future<TodayApp> open(
    WidgetTester tester, {
    String location = '/timer',
    Future<void> Function(TodayApp app)? seed,
  }) => TodayApp.open(
    tester,
    location: location,
    seed: seed,
    extraOverrides: [timerNotificationPortProvider.overrideWithValue(port)],
  );

  /// Lets queries and the one-second tick catch up (never `pumpAndSettle`:
  /// a running timer ticks for ever, DNT-25).
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 8; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 40)),
      );
      await tester.pump(const Duration(seconds: 1));
    }
  }

  /// While a screen with live queries is open a write in `runAsync` waits
  /// for ever (see `AppHarness`), so the service is called from the test's
  /// own zone and the clock is pumped until it is through.
  Future<void> startFreeFor(TodayApp app, WidgetTester tester, int min) async {
    unawaited(
      app.app.container
          .read(timerServiceProvider)
          .start(TimerTargetType.free, plannedMin: min),
    );
    await settle(tester);
  }

  Future<void> startFree(TodayApp app, WidgetTester tester) async {
    await startFreeFor(app, tester, 25);
  }

  void advance(TodayApp app, int minutes) => app.app.harness.clock.jumpTo(
    app.app.harness.clock.now().add(Duration(minutes: minutes)),
  );

  group('timer screen (ROADMAP 1.8.3)', () {
    testWidgets('nothing running: a free timer starts after the explainer', (
      tester,
    ) async {
      port.current = const TimerNotificationStatus(enabled: false);
      await open(tester);
      expect(find.text('Çalışan zamanlayıcı yok'), findsOneWidget);
      // The banner says notifications are off.
      expect(
        find.text(
          'Bildirimler kapalı: zamanlayıcı yalnızca uygulama açıkken görünür.',
        ),
        findsOneWidget,
      );
      await tester.tap(find.text('Serbest zamanlayıcı başlat'));
      await settle(tester);
      expect(find.text('Bildirimlere izin ver'), findsOneWidget);
      await tester.tap(find.text('İzin ver'));
      await settle(tester);
      expect(port.permissionRequests, 1);
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await settle(tester);
      expect(find.text('Çalışan zamanlayıcı yok'), findsNothing);
      expect(find.text('Serbest çalışma'), findsOneWidget);
      expect(port.last!.running, isTrue);
    });

    testWidgets('the explainer is shown once only', (tester) async {
      port.current = const TimerNotificationStatus(enabled: false);
      await open(tester);
      await tester.tap(find.text('Serbest zamanlayıcı başlat'));
      await settle(tester);
      await tester.tap(find.text('Şimdi değil'));
      await settle(tester);
      expect(port.permissionRequests, 0);
      expect(find.text('Serbest çalışma'), findsOneWidget);
      await tester.tap(find.text('Bitir'));
      await settle(tester);
      await tester.tap(find.text('Serbest zamanlayıcı başlat'));
      await settle(tester);
      expect(find.text('Bildirimlere izin ver'), findsNothing);
    });

    testWidgets('the digits count down from the clock, then count up', (
      tester,
    ) async {
      final app = await open(tester);
      await startFree(app, tester);
      expect(find.text('25:00'), findsOneWidget);
      advance(app, 5);
      await settle(tester);
      expect(find.text('20:00'), findsOneWidget);
      advance(app, 25);
      await settle(tester);
      expect(find.text('+05:00'), findsOneWidget);
      expect(find.text('süre aştı'), findsOneWidget);
    });

    testWidgets('finishing a task timer asks how much of its target (DNT-29)', (
      tester,
    ) async {
      late String taskId;
      final app = await open(
        tester,
        seed: (a) async {
          final p = await a.project('Düz');
          taskId = (await a.tasks.create(
            title: 'Soru çöz',
            projectId: p.id,
            deadline: testDay.addDays(3),
            targetUnit: 'soru',
            targetTotal: 12,
            targetStart: testDay,
          )).id;
        },
      );
      unawaited(
        app.app.container
            .read(timerServiceProvider)
            .start(TimerTargetType.task, targetId: taskId, plannedMin: 25),
      );
      await settle(tester);
      await tester.tap(find.text('Bitir'));
      await settle(tester);
      expect(find.text('Kaç soru yaptın?'), findsOneWidget);
      await tester.tap(find.text('5'));
      await settle(tester);
      final logs = await app.app.container
          .read(progressLogRepositoryProvider)
          .getFor('task', taskId);
      expect(logs.single.amount, 5);
      expect(logs.single.sessionId, isNotNull);
    });

    testWidgets('pause, resume, +5 and finish buttons', (tester) async {
      final app = await open(tester);
      await startFree(app, tester);
      await tester.tap(find.text('Duraklat'));
      await settle(tester);
      expect(find.text('Devam'), findsOneWidget);
      expect(port.last!.running, isFalse);
      await tester.tap(find.text('Devam'));
      await settle(tester);
      expect(port.last!.running, isTrue);
      await tester.tap(find.text('+5 dk'));
      await settle(tester);
      expect(find.text('30:00'), findsOneWidget);
      await tester.tap(find.text('Bitir'));
      await settle(tester);
      expect(find.text('Çalışan zamanlayıcı yok'), findsOneWidget);
      expect(port.clears, greaterThan(0));
    });

    testWidgets('other paused timers can be resumed', (tester) async {
      final app = await open(tester);
      await startFree(app, tester);
      await startFreeFor(app, tester, 10);
      expect(sectionHeader('Duraklatılmış zamanlayıcılar'), findsOneWidget);
      await tester.tap(find.text('Devam'));
      await settle(tester);
      // The two swapped: the 25 min one runs again.
      expect(find.text('25:00'), findsOneWidget);
    });
  });

  group('Bugün: the stuck card', () {
    testWidgets('shows the running timer and opens the screen', (tester) async {
      final app = await open(tester, location: '/today');
      expect(find.text('25:00'), findsNothing);
      await startFree(app, tester);
      expect(find.text('25:00'), findsOneWidget);
      expect(find.textContaining('çalışıyor'), findsOneWidget);
      await tester.tap(find.text('Serbest çalışma'));
      await settle(tester);
      expect(app.topLocation, '/timer');
    });

    testWidgets('its button pauses and resumes', (tester) async {
      final app = await open(tester, location: '/today');
      await startFree(app, tester);
      await tester.tap(find.bySemanticsLabel('Duraklat'));
      await settle(tester);
      expect(find.textContaining('duraklatıldı'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Devam'));
      await settle(tester);
      expect(find.textContaining('çalışıyor'), findsOneWidget);
    });
  });

  group('starting from rows (ROADMAP 1.8.3, 1.8.7)', () {
    Future<TodayApp> withTasks(WidgetTester tester) => open(
      tester,
      location: '/today',
      seed: (a) async {
        final p = await a.project('Tez');
        await a.tasks.create(
          title: 'Taslak yaz',
          projectId: p.id,
          estimateMin: 30,
        );
        await a.tasks.create(title: 'Kaynakça', projectId: p.id);
      },
    );

    testWidgets('the play button starts a timer on the task', (tester) async {
      final app = await withTasks(tester);
      await tester.tap(find.bySemanticsLabel('Başlat').first);
      await settle(tester);
      expect(port.last!.title, 'Taslak yaz');
      expect(port.last!.plannedMs, 30 * _min);
      expect(find.text('30:00'), findsOneWidget);
      expect(app.topLocation, '/today');
      // The same button now pauses it.
      await tester.tap(find.bySemanticsLabel('Duraklat').last);
      await settle(tester);
      expect(port.last!.running, isFalse);
    });

    testWidgets('Bitir completes the task without asking anything', (
      tester,
    ) async {
      final app = await withTasks(tester);
      await tester.tap(find.bySemanticsLabel('Başlat').first);
      await settle(tester);
      app.app.router.go('/timer');
      await settle(tester);
      await tester.tap(find.text('Bitir'));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 60)),
      );
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('Çalışan zamanlayıcı yok'), findsOneWidget);
      expect(find.textContaining('Sıradaki'), findsNothing);
      expect(find.textContaining('bitti'), findsOneWidget);
      await tester.tap(find.text('Geri al'));
      await settle(tester);
      expect(find.text('Duraklat'), findsOneWidget);
    });

    testWidgets('Bırak keeps the job open, Baştan starts from zero', (
      tester,
    ) async {
      final app = await withTasks(tester);
      await tester.tap(find.bySemanticsLabel('Başlat').first);
      await settle(tester);
      app.app.router.go('/timer');
      advance(app, 3);
      await settle(tester);
      final first = app.app.container.read(activeTimerProvider).value!;
      await tester.tap(find.text('Baştan'));
      await settle(tester);
      final second = app.app.container.read(activeTimerProvider).value!;
      expect(second.id, isNot(first.id));
      expect(second.targetId, first.targetId);
      advance(app, 2);
      await settle(tester);
      await tester.tap(find.text('Bırak'));
      await settle(tester);
      expect(find.text('Çalışan zamanlayıcı yok'), findsOneWidget);
      app.app.router.go('/today');
      await settle(tester);
      final view = app.app.container.read(todayDataProvider(1));
      expect(view.tasks[first.targetId]!.isDone, isFalse);
    });
  });

  group('notification banner (ROADMAP 1.8.12)', () {
    testWidgets('opens the system notification settings', (tester) async {
      port.current = const TimerNotificationStatus(enabled: false);
      await open(tester);
      await tester.tap(find.text('Ayarlar'));
      await settle(tester);
      expect(port.opened, [SystemSettingsPage.notifications]);
    });

    testWidgets('no banner while notifications are on', (tester) async {
      await open(tester);
      expect(find.textContaining('Bildirimler kapalı'), findsNothing);
    });
  });
}
