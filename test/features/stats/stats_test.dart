import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/engines/recurrence/recurrence.dart';
import 'package:task_flow/core/engines/timer/timer.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/pace/presentation/pace_providers.dart';
import 'package:task_flow/features/routines/domain/routine.dart';
import 'package:task_flow/features/stats/presentation/stats_providers.dart';
import 'package:task_flow/features/timer/presentation/timer_providers.dart';

import '../today/today_support.dart';

/// Clock: Tuesday 2026-12-01 09:30.
Future<void> _settle(WidgetTester tester) async {
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 80)),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
}

Future<TodayApp> _open(WidgetTester tester, {bool seed = true}) =>
    TodayApp.open(
      tester,
      location: '/stats',
      seed: seed
          ? (a) async {
              final p = await a.app.repo.create(
                name: 'Fizik',
                deadline: testDay.addDays(9),
                targetUnit: 'sayfa',
                targetTotal: 30,
              );
              final q = await a.app.repo.create(name: 'Kimya');
              final t1 = await a.tasks.create(
                title: 'Bir',
                projectId: p.id,
                estimateMin: 30,
              );
              final t2 = await a.tasks.create(
                title: 'İki',
                projectId: q.id,
                estimateMin: 30,
              );
              await a.tasks.complete(t1.id);
              await a.tasks.complete(t2.id);
              final timers = a.app.container.read(timerRepositoryProvider);
              await timers.addManual(
                targetType: TimerTargetType.task,
                targetId: t1.id,
                startedAt: DateTime(2026, 12, 1, 7),
                endedAt: DateTime(2026, 12, 1, 7, 45),
                dayStartMinutes: 0,
              );
              await timers.addManual(
                targetType: TimerTargetType.task,
                targetId: t2.id,
                startedAt: DateTime(2026, 12, 1, 8),
                endedAt: DateTime(2026, 12, 1, 8, 15),
                dayStartMinutes: 0,
              );
              await a.app.container
                  .read(progressLogRepositoryProvider)
                  .add(
                    ownerType: 'project',
                    ownerId: p.id,
                    date: testDay,
                    amount: 4,
                  );
              final r = await a.routines.create(
                title: 'Su',
                kind: RoutineKind.single,
                startDate: LogicalDate(2026, 11, 1),
              );
              await a.logs.setOutcome(
                r.id,
                LogicalDate(2026, 11, 30),
                RoutineOutcome.done,
              );
              await a.logs.setOutcome(r.id, testDay, RoutineOutcome.missed);
            }
          : null,
    );

void main() {
  testWidgets('Genel: completed, focus and budget use (ROADMAP 3.3.2)', (
    tester,
  ) async {
    await _open(tester);
    await _settle(tester);
    expect(find.text('2'), findsWidgets);
    expect(find.text('1 sa'), findsWidgets); // 45 + 15 min of focus
    expect(find.text('%100 (1 sa / 1 sa)'), findsOneWidget);
    expect(find.text('Gün'), findsOneWidget);
  });

  testWidgets('the period and project filters narrow the numbers', (
    tester,
  ) async {
    await _open(tester);
    await _settle(tester);
    await tester.tap(find.text('Kimya'));
    await _settle(tester);
    expect(find.text('15 dk'), findsWidgets);
    expect(find.text('%50 (15 dk / 30 dk)'), findsOneWidget);
    await tester.tap(find.text('Tüm projeler'));
    await tester.tap(find.text('Gün'));
    await _settle(tester);
    expect(find.text('1 sa'), findsWidgets);
  });

  testWidgets('Projeler: time per project and the pace chart (3.3.3)', (
    tester,
  ) async {
    await _open(tester);
    await _settle(tester);
    await tester.tap(find.widgetWithText(GestureDetector, 'Projeler').first);
    await _settle(tester);
    expect(find.text('45 dk'), findsOneWidget);
    expect(find.text('Fizik: 4 / 30 sayfa'), findsOneWidget);
  });

  testWidgets('Zaman: estimate accuracy (3.3.4)', (tester) async {
    await _open(tester);
    await _settle(tester);
    await tester.tap(find.text('Zaman'));
    await _settle(tester);
    expect(find.byKey(const ValueKey('stats-accuracy')), findsOneWidget);
    expect(find.text('%50 (2 görev)'), findsOneWidget);
    expect(find.text('Tahminler tutuyor'), findsOneWidget);
  });

  testWidgets('Rutinler: completion rate (3.3.5)', (tester) async {
    await _open(tester);
    await _settle(tester);
    await tester.tap(find.text('Rutinler').last);
    await _settle(tester);
    expect(find.text('Su'), findsOneWidget);
    expect(find.text('1/2 (%50)'), findsOneWidget);
  });

  testWidgets('Spor without sets says so (3.3.7)', (tester) async {
    await _open(tester);
    await _settle(tester);
    await tester.tap(find.text('Spor'));
    await _settle(tester);
    expect(find.text('Henüz kayıtlı spor seti yok'), findsOneWidget);
  });

  testWidgets('an empty app has empty states, not errors', (tester) async {
    await _open(tester, seed: false);
    await _settle(tester);
    expect(find.byKey(const ValueKey('stats-empty')), findsOneWidget);
    expect(find.text('Planlanan süre yok'), findsOneWidget);
    await tester.tap(find.text('Zaman'));
    await _settle(tester);
    expect(find.byKey(const ValueKey('stats-empty')), findsOneWidget);
  });

  testWidgets('Zaman: heat map and Hafta: the two weeks (3.4.1, 3.4.2)', (
    tester,
  ) async {
    await _open(tester);
    await _settle(tester);
    await tester.tap(find.text('Zaman'));
    await _settle(tester);
    expect(find.byKey(const ValueKey('stats-heat')), findsOneWidget);
    expect(find.byKey(const ValueKey('heat-1-7')), findsOneWidget);
    final weekTab = find.descendant(
      of: find.byType(AppTabStrip),
      matching: find.text('Hafta'),
    );
    await tester.ensureVisible(weekTab);
    await tester.tap(weekTab);
    await _settle(tester);
    expect(find.text('Son 7 gün'), findsWidgets);
    expect(find.text('Önceki 7 gün'), findsWidgets);
  });

  testWidgets('Rutinler: a check item says how often it is done (3.4.4)', (
    tester,
  ) async {
    final app = await TodayApp.open(
      tester,
      location: '/stats',
      seed: (a) async {
        final r = await a.routines.create(
          title: 'Vitamin',
          kind: RoutineKind.check,
          startDate: LogicalDate(2026, 11, 1),
        );
        for (final day in [20, 23, 26, 29]) {
          await a.logs.setOutcome(
            r.id,
            LogicalDate(2026, 11, day),
            RoutineOutcome.done,
          );
        }
      },
    );
    expect(app.topLocation, '/stats');
    await _settle(tester);
    await tester.tap(find.text('Rutinler').last);
    await _settle(tester);
    expect(find.textContaining('yaklaşık 3 günde bir'), findsOneWidget);
  });

  testWidgets('CSV: the chosen range as text (3.4.5)', (tester) async {
    final app = await _open(tester);
    await _settle(tester);
    final csv = app.app.container.read(statsCsvProvider);
    expect(csv, contains('date,completed,focus_min'));
    expect(csv, contains('2026-12-01,2,60'));
  });
}
