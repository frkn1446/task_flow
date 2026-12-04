import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/app/locale.dart';
import 'package:task_flow/core/engines/notification_plan/notification_plan.dart';
import 'package:task_flow/features/calendar/presentation/calendar_providers.dart';
import 'package:task_flow/features/planning/presentation/plan_sync_providers.dart';
import 'package:task_flow/features/today/presentation/today_providers.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

import '../today/today_support.dart';

/// Clock: Tuesday 2026-12-01 09:30.
Future<void> _settle(WidgetTester tester) async {
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 60)),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
}

Future<TodayApp> _open(WidgetTester tester, {String day = 'today'}) =>
    TodayApp.open(
      tester,
      location: '/plan?day=$day',
      seed: (a) async {
        await a.tasks.create(
          title: 'Büyük iş',
          plannedDate: testDay.addDays(1),
          estimateMin: 600,
        );
        await a.tasks.create(
          title: 'Küçük iş',
          plannedDate: testDay,
          estimateMin: 30,
        );
      },
    );

void main() {
  group('plan the day (ROADMAP 2.6.3)', () {
    testWidgets('shows the day, the budget and what was added', (tester) async {
      await _open(tester);
      expect(find.text('Günü planla'), findsWidgets);
      expect(find.text('Küçük iş · 30 dk'), findsOneWidget);
      expect(find.byKey(const ValueKey('plan-budget')), findsOneWidget);
      expect(find.byKey(const ValueKey('plan-over')), findsNothing);
    });

    testWidgets('a short day warns about over-planning', (tester) async {
      await _open(tester, day: 'tomorrow');
      // 10 h planned; the available time of a weekday is shorter than that
      // or becomes so with the smallest choice.
      await tester.tap(find.text('1 sa'));
      await _settle(tester);
      expect(find.byKey(const ValueKey('plan-over')), findsOneWidget);
      expect(find.textContaining('/ 1 sa'), findsOneWidget);
      expect(find.textContaining('Fazla planladın'), findsOneWidget);
    });

    testWidgets('the available time is saved for the day and can be reset', (
      tester,
    ) async {
      final app = await _open(tester);
      await tester.tap(find.text('2 sa'));
      await _settle(tester);
      var plan = await app.app.container
          .read(dayPlanRepositoryProvider)
          .get(testDay);
      expect(plan!.availableMinOverride, 120);
      await tester.tap(find.text('Varsayılan'));
      await _settle(tester);
      plan = await app.app.container
          .read(dayPlanRepositoryProvider)
          .get(testDay);
      expect(plan!.availableMinOverride, isNull);
    });

    testWidgets('confirming stamps the day and closes the screen', (
      tester,
    ) async {
      final app = await TodayApp.open(
        tester,
        seed: (a) async {
          await a.tasks.create(title: 'x', plannedDate: testDay);
        },
      );
      unawaited(app.app.router.push<void>('/plan?day=today'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Planı onayla'));
      await _settle(tester);
      final plan = await app.app.container
          .read(dayPlanRepositoryProvider)
          .get(testDay);
      expect(plan!.plannedAt, isNotNull);
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Planı onayla'), findsNothing);
    });

    testWidgets('Bugün has a button that opens the planning screen', (
      tester,
    ) async {
      final app = await TodayApp.open(
        tester,
        seed: (a) async {
          await a.tasks.create(title: 'x', plannedDate: testDay);
        },
      );
      await tester.tap(find.text('Günü planla'));
      await tester.pumpAndSettle();
      expect(app.topLocation, '/plan');
    });
  });

  group('notification plan from the data (ROADMAP 2.6.2, 2.6.6)', () {
    testWidgets('reminders, deadlines and the daily calls', (tester) async {
      final app = await TodayApp.open(
        tester,
        seed: (a) async {
          await a.tasks.create(title: 'Rapor', deadline: testDay.addDays(3));
          await a.app.container
              .read(reminderRepositoryProvider)
              .add(date: testDay.addDays(1), title: 'Ara', timeMin: 600);
        },
      );
      app.app.container.listen(plannedNotificationsProvider, (_, _) {});
      await _settle(tester);
      await _settle(tester);
      final planned = app.app.container.read(plannedNotificationsProvider);
      final ids = planned.map((n) => n.id).toList();
      expect(planned.any((n) => n.kind == NotifKind.reminder), isTrue);
      expect(planned.any((n) => n.kind == NotifKind.deadline), isTrue);
      expect(ids, contains('summary:2026-12-01'));
      expect(ids, contains('plan-evening:2026-12-01'));
      // 09:30 now: this morning's call is past.
      expect(ids, isNot(contains('plan-morning:2026-12-01')));
      expect(ids, contains('plan-morning:2026-12-02'));
    });

    testWidgets('a confirmed day drops its morning call', (tester) async {
      final app = await TodayApp.open(tester);
      // Somebody listens, as the app root does.
      app.app.container.listen(plannedNotificationsProvider, (_, _) {});
      unawaited(
        app.app.container
            .read(dayPlanRepositoryProvider)
            .markPlanned(testDay.addDays(1)),
      );
      await _settle(tester);
      await _settle(tester);
      final ids = app.app.container
          .read(plannedNotificationsProvider)
          .map((n) => n.id);
      expect(ids, isNot(contains('plan-morning:2026-12-02')));
    });
  });

  test('every kind has a text; the summary names the minutes', () {
    final l10n = lookupAppLocalizations(appLocale);
    for (final kind in NotifKind.values) {
      final n = PlannedNotification(
        id: 'x',
        at: DateTime(2026, 12, 2, 9),
        channel: NotifChannel.reminders,
        kind: kind,
        title: 'T',
        minutesFree: 130,
        minutesWork: 200,
      );
      final s = notificationText(l10n, n);
      expect(s.title, isNotEmpty);
      expect(s.text, isNotEmpty);
      expect(s.target, '/today');
    }
    final summary = notificationText(
      l10n,
      PlannedNotification(
        id: 's',
        at: DateTime(2026, 12, 2, 17),
        channel: NotifChannel.dailySummary,
        kind: NotifKind.summary,
        minutesFree: 130,
        minutesWork: 200,
        target: '/today',
      ),
    );
    expect(summary.text, 'Bugün 2 sa 10 dk boş zamanın, 3 sa 20 dk işin kaldı');
  });
}
