import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/engines/recurrence/recurrence.dart';
import 'package:task_flow/core/engines/timer/timer.dart';
import 'package:task_flow/features/projects/domain/project.dart';
import 'package:task_flow/features/routines/domain/routine.dart';
import 'package:task_flow/features/timer/presentation/timer_providers.dart';
import 'package:task_flow/features/weekly_review/presentation/weekly_providers.dart';

import '../today/today_support.dart';

/// Clock: Tuesday 2026-12-01 09:30; the reviewed week is 23–29 November.
Future<void> _settle(WidgetTester tester) async {
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 60)),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
}

Future<TodayApp> _open(WidgetTester tester) => TodayApp.open(
  tester,
  location: '/weekly',
  seed: (a) async {
    final clock = a.app.harness.clock;
    final now = clock.now();
    clock.jumpTo(DateTime(2026, 11, 25, 10));
    final t1 = await a.tasks.create(title: 'Bir');
    final t2 = await a.tasks.create(title: 'İki');
    await a.tasks.complete(t1.id);
    await a.tasks.complete(t2.id);
    final r = await a.routines.create(
      title: 'Su',
      kind: RoutineKind.single,
      startDate: LogicalDate(2026, 11, 1),
    );
    await a.logs.setOutcome(
      r.id,
      LogicalDate(2026, 11, 24),
      RoutineOutcome.done,
    );
    await a.logs.setOutcome(
      r.id,
      LogicalDate(2026, 11, 25),
      RoutineOutcome.skipped,
    );
    await a.app.container
        .read(timerRepositoryProvider)
        .addManual(
          targetType: TimerTargetType.free,
          startedAt: DateTime(2026, 11, 26, 9),
          endedAt: DateTime(2026, 11, 26, 9, 45),
          dayStartMinutes: 0,
        );
    clock.jumpTo(now);
    await a.tasks.create(title: 'Yaklaşan', deadline: testDay.addDays(5));
    final p = await a.project('Rafta', status: ProjectStatus.onHold);
    await a.tasks.create(
      title: 'Raftaki',
      projectId: p.id,
      deadline: testDay.addDays(5),
    );
  },
);

void main() {
  testWidgets('last week in numbers (ROADMAP 2.7.1)', (tester) async {
    await _open(tester);
    await _settle(tester);
    expect(find.text('2 görev tamamlandı'), findsOneWidget);
    expect(find.text('45 dk odaklandın'), findsOneWidget);
    expect(find.text('Rutinler: 1/2 (%50)'), findsOneWidget);
    expect(find.text('GEÇEN HAFTA'), findsOneWidget);
    // Thursday carries the focus: the tallest bar.
    final thursday = tester.getSize(find.byKey(const ValueKey('weekly-bar-3')));
    final monday = tester.getSize(find.byKey(const ValueKey('weekly-bar-0')));
    expect(thursday.height, greaterThan(monday.height));
  });

  testWidgets('deadlines of the week ahead are listed', (tester) async {
    await _open(tester);
    await _settle(tester);
    expect(find.textContaining('Yaklaşan'), findsOneWidget);
    // A project on hold asks for nothing (DNT-35).
    expect(find.textContaining('Raftaki'), findsNothing);
  });

  testWidgets('the note is kept for the week', (tester) async {
    final app = await _open(tester);
    await _settle(tester);
    await tester.enterText(find.byType(EditableText).last, 'Daha az ertele');
    await _settle(tester);
    final saved = await app.app.container
        .read(weeklyReviewRepositoryProvider)
        .note(LogicalDate(2026, 11, 23));
    expect(saved, 'Daha az ertele');
  });

  testWidgets('"Haftayı planla" opens the planning screen', (tester) async {
    final app = await _open(tester);
    await _settle(tester);
    await tester.ensureVisible(find.text('Haftayı planla'));
    await tester.tap(find.text('Haftayı planla'));
    await tester.pumpAndSettle();
    expect(app.topLocation, '/plan');
  });

  testWidgets('a week without anything says so', (tester) async {
    await TodayApp.open(tester, location: '/weekly');
    await _settle(tester);
    expect(find.text('0 görev tamamlandı'), findsOneWidget);
    expect(find.text('Bu hafta sayılan rutin günü yok'), findsOneWidget);
    expect(find.text('Önümüzdeki hafta bitiş yok'), findsOneWidget);
  });
}
