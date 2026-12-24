import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/engines/recurrence/recurrence.dart';
import 'package:task_flow/core/engines/recurrence/recurrence_rule.dart';
import 'package:task_flow/features/projects/domain/project.dart';
import 'package:task_flow/features/routines/domain/routine.dart';

import '../projects/projects_support.dart';
import 'today_support.dart';

/// Unfolds "Kapananlar".
Future<void> openClosed(WidgetTester tester) async {
  await tester.tap(find.byKey(const ValueKey('today-closed')));
  await tester.pumpAndSettle();
}

void main() {
  group('the sections (ROADMAP 1.7.2)', () {
    testWidgets('an empty day shows the empty state', (tester) async {
      await TodayApp.open(tester);
      expect(find.text('Salı, 1 Aralık'), findsOneWidget);
      expect(find.text('Bugün için plan boş'), findsOneWidget);
      expect(find.text('Şimdi ne yapsam?'), findsOneWidget);
    });

    testWidgets('every section shows, in order, empty ones left out', (
      tester,
    ) async {
      await TodayApp.open(
        tester,
        // Tall enough for every section to be built at once.
        size: const Size(400, 1600),
        seed: (a) async {
          final r = await a.routines.create(
            title: 'Su iç',
            kind: RoutineKind.single,
            startDate: testDay.addDays(-5),
            estimateMin: 5,
            timeMode: TimeMode.dayPart,
            dayPart: DayPart.morning,
          );
          expect(r.title, 'Su iç');
          await a.routines.create(
            title: 'Vitamin',
            kind: RoutineKind.check,
            startDate: testDay.addDays(-5),
          );
          final p = await a.project('Tez');
          await a.tasks.create(
            title: 'Kaynak tara',
            projectId: p.id,
            estimateMin: 60,
          );
          await a.tasks.create(title: 'Taslak yaz', projectId: p.id);
          await a.tasks.create(
            title: 'Planlı',
            projectId: (await a.project('Ev')).id,
            plannedDate: testDay,
            estimateMin: 30,
          );
          await a.tasks.create(title: 'Inbox işi', plannedDate: testDay);
          final done = await a.tasks.create(title: 'Bitmiş iş');
          await a.tasks.complete(done.id);
        },
      );
      expect(sectionHeader('Rutinler'), findsOneWidget);
      expect(find.text('Su iç'), findsOneWidget);
      expect(find.text('Vitamin'), findsOneWidget);
      expect(sectionHeader('Bugünkü işler'), findsOneWidget);
      expect(find.text('Planlı'), findsOneWidget);
      expect(find.textContaining('Ev'), findsOneWidget);
      expect(find.text('Inbox işi'), findsOneWidget);
      expect(sectionHeader('Projelerden sıradaki'), findsOneWidget);
      expect(find.text('Kaynak tara'), findsOneWidget);
      // Only the next one: no faded rows behind it.
      expect(find.text('Taslak yaz'), findsNothing);
      expect(find.text('Bugüne al'), findsOneWidget);
      // One time line; the project task is not in it.
      expect(find.text("Kalan 35 dk · 10:05'te biter"), findsOneWidget);
      expect(
        find.text('Rutin 5 dk · İş 30 dk · 2 işin süresi yok'),
        findsOneWidget,
      );

      double top(Finder f) => tester.getTopLeft(f).dy;
      expect(top(find.text('Su iç')), lessThan(top(find.text('Vitamin'))));
      expect(top(find.text('Vitamin')), lessThan(top(find.text('Planlı'))));
      expect(top(find.text('Planlı')), lessThan(top(find.text('Inbox işi'))));
      expect(
        top(find.text('Inbox işi')),
        lessThan(top(find.text('Kaynak tara'))),
      );

      // What was closed is folded away.
      expect(find.text('Bitmiş iş'), findsNothing);
      await openClosed(tester);
      expect(
        top(find.text('Kaynak tara')),
        lessThan(top(find.text('Bitmiş iş'))),
      );
      await openClosed(tester);
      expect(find.text('Bitmiş iş'), findsNothing);
    });

    testWidgets('"Bugüne al" makes a project task part of the day', (
      tester,
    ) async {
      await TodayApp.open(
        tester,
        seed: (a) async {
          final p = await a.project('Tez');
          await a.tasks.create(
            title: 'Kaynak tara',
            projectId: p.id,
            estimateMin: 60,
          );
        },
      );
      expect(find.byKey(const ValueKey('budget-line')), findsNothing);
      await tester.tap(find.text('Bugüne al'));
      await tester.pumpAndSettle();
      expect(sectionHeader('Bugünkü işler'), findsOneWidget);
      expect(sectionHeader('Projelerden sıradaki'), findsNothing);
      expect(find.text("Kalan 1 sa · 10:30'da biter"), findsOneWidget);
      await tester.tap(find.text('Geri al'));
      await tester.pumpAndSettle();
      expect(sectionHeader('Projelerden sıradaki'), findsOneWidget);
    });

    testWidgets('held and archived projects and pools offer nothing', (
      tester,
    ) async {
      await TodayApp.open(
        tester,
        seed: (a) async {
          for (final (name, status, type) in [
            ('Beklemede', ProjectStatus.onHold, ProjectType.sequential),
            ('Arşiv', ProjectStatus.archived, ProjectType.sequential),
            ('Bir gün', ProjectStatus.someday, ProjectType.sequential),
            ('Havuz', ProjectStatus.active, ProjectType.pool),
          ]) {
            final p = await a.project(name, status: status, type: type);
            await a.tasks.create(title: 'iş $name', projectId: p.id);
          }
        },
      );
      expect(find.textContaining('iş '), findsNothing);
      expect(find.text('Bugün için plan boş'), findsOneWidget);
    });

    testWidgets('an overdue task says so', (tester) async {
      await TodayApp.open(
        tester,
        seed: (a) async {
          final p = await a.project('Tez');
          await a.tasks.create(
            title: 'Geç kalmış',
            projectId: p.id,
            deadline: testDay.addDays(-3),
            estimateMin: 25,
          );
        },
      );
      expect(find.textContaining('3 gün gecikti'), findsOneWidget);
    });
  });

  group('doing things on Bugün', () {
    testWidgets('ticking a task moves it to the done section', (tester) async {
      late String id;
      final today = await TodayApp.open(
        tester,
        seed: (a) async {
          id = (await a.tasks.create(
            title: 'Inbox işi',
            plannedDate: testDay,
          )).id;
        },
      );
      await tester.tap(bySpokenLabel('Inbox işi'));
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pumpAndSettle();
      expect(sectionHeader('Kapananlar'), findsOneWidget);
      expect(sectionHeader('Bugünkü işler'), findsNothing);
      expect(find.text('Görev tamamlandı'), findsOneWidget);
      final done = await today.app.run(() => today.tasks.get(id));
      expect(done!.isDone, isTrue);
      // Geri al brings it back.
      await tester.tap(find.text('Geri al'));
      await tester.pumpAndSettle();
      expect(sectionHeader('Bugünkü işler'), findsOneWidget);
    });

    testWidgets('ticking a routine moves it to the done section', (
      tester,
    ) async {
      final today = await TodayApp.open(
        tester,
        seed: (a) async {
          await a.routines.create(
            title: 'Su iç',
            kind: RoutineKind.single,
            startDate: testDay.addDays(-5),
          );
        },
      );
      expect(sectionHeader('Kapananlar'), findsNothing);
      await tester.tap(bySpokenLabel('Su iç'));
      await tester.pumpAndSettle();
      expect(sectionHeader('Kapananlar'), findsOneWidget);
      final routine = (await today.app.run(today.routines.getAll)).single;
      expect(
        (await today.app.run(() => today.logs.get(routine.id, testDay)))!
            .outcome,
        RoutineOutcome.done,
      );
    });

    testWidgets('both buttons of a check item close it', (tester) async {
      final today = await TodayApp.open(
        tester,
        seed: (a) async {
          for (final title in ['Vitamin', 'Kira']) {
            await a.routines.create(
              title: title,
              kind: RoutineKind.check,
              startDate: testDay.addDays(-5),
            );
          }
        },
      );
      await tester.tap(find.text('Yaptım').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Gerek yok').first);
      await tester.pumpAndSettle();
      expect(find.text('Yaptım'), findsNothing);
      expect(sectionHeader('Rutinler'), findsNothing);
      expect(sectionHeader('Kapananlar'), findsOneWidget);
      final outcomes = {
        for (final r in await today.app.run(today.routines.getAll))
          r.title: (await today.app.run(() => today.logs.get(r.id, testDay)))!
              .outcome,
      };
      expect(outcomes, {
        'Vitamin': RoutineOutcome.done,
        'Kira': RoutineOutcome.notNeeded,
      });
    });

    testWidgets('a tap on a task opens its page', (tester) async {
      final today = await TodayApp.open(
        tester,
        seed: (a) async {
          await a.tasks.create(title: 'Inbox işi', plannedDate: testDay);
        },
      );
      await tester.tap(find.text('Inbox işi'));
      await tester.pumpAndSettle();
      expect(today.topLocation, startsWith('/task/'));
    });

    testWidgets('the long-press menu takes a task off today', (tester) async {
      late String id;
      final today = await TodayApp.open(
        tester,
        seed: (a) async {
          id = (await a.tasks.create(
            title: 'Inbox işi',
            plannedDate: testDay,
          )).id;
        },
      );
      await tester.longPress(find.text('Inbox işi'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Bugünden çıkar'));
      await tester.pumpAndSettle();
      expect(find.text('Inbox işi'), findsNothing);
      expect(find.text('Bugünden çıkarıldı'), findsOneWidget);
      final task = await today.app.run(() => today.tasks.get(id));
      expect(task!.plannedDate, isNull);
      await tester.tap(find.text('Geri al'));
      await tester.pumpAndSettle();
      expect(find.text('Inbox işi'), findsOneWidget);
    });

    testWidgets('"Bugüne al" from a project brings a later task in', (
      tester,
    ) async {
      final today = await TodayApp.open(
        tester,
        seed: (a) async {
          final p = await a.project('Tez');
          for (final t in ['a1', 'a2', 'a3', 'a4', 'a5']) {
            await a.tasks.create(title: t, projectId: p.id);
          }
        },
      );
      expect(find.text('a5'), findsNothing);
      final project = await today.app.byName('Tez');
      today.app.router.go('/projects/${project.id}');
      await tester.pumpAndSettle();
      await tester.longPress(find.text('a2'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Bugüne al'));
      await tester.pumpAndSettle();
      expect(find.text('Bugüne alındı'), findsOneWidget);
      today.app.router.go('/today');
      await tester.pumpAndSettle();
      expect(find.text('a2'), findsOneWidget);
    });
  });

  group('device visibility (ROADMAP 1.7.4)', () {
    testWidgets('a phone-only task is hidden on a tablet', (tester) async {
      await TodayApp.open(
        tester,
        size: const Size(900, 1200),
        seed: (a) async {
          final phone = await a.tasks.create(
            title: 'Yalnız telefon',
            plannedDate: testDay,
          );
          await a.tasks.update(phone.copyWith(visibleOn: 1));
          await a.tasks.create(title: 'Her yerde', plannedDate: testDay);
        },
      );
      expect(find.text('Her yerde'), findsOneWidget);
      expect(find.text('Yalnız telefon'), findsNothing);
    });

    testWidgets('a phone shows the phone-only task', (tester) async {
      await TodayApp.open(
        tester,
        seed: (a) async {
          final phone = await a.tasks.create(
            title: 'Yalnız telefon',
            plannedDate: testDay,
          );
          await a.tasks.update(phone.copyWith(visibleOn: 1));
        },
      );
      expect(find.text('Yalnız telefon'), findsOneWidget);
    });

    testWidgets('a new workout routine is for phone and tablet only', (
      tester,
    ) async {
      final today = await TodayApp.open(
        tester,
        seed: (a) async {
          await a.routines.create(
            title: 'Spor',
            kind: RoutineKind.workout,
            startDate: testDay.addDays(-3),
          );
          await a.routines.create(
            title: 'Su',
            kind: RoutineKind.single,
            startDate: testDay.addDays(-3),
          );
        },
      );
      final all = await today.app.run(today.routines.getAll);
      expect(all.firstWhere((r) => r.title == 'Spor').visibleOn, 3);
      expect(all.firstWhere((r) => r.title == 'Su').visibleOn, 15);
      expect(find.text('Spor'), findsOneWidget);
    });
  });

  group('the logical day (ROADMAP 1.7.8)', () {
    testWidgets('03:59 is still yesterday, 04:00 starts the new day', (
      tester,
    ) async {
      final today = await TodayApp.open(
        tester,
        seed: (a) async {
          await a.routines.create(
            title: 'Salı rutini',
            kind: RoutineKind.single,
            startDate: testDay.addDays(-30),
            rule: RecurrenceRule.weekly([2]),
          );
          await a.routines.create(
            title: 'Çarşamba rutini',
            kind: RoutineKind.single,
            startDate: testDay.addDays(-30),
            rule: RecurrenceRule.weekly([3]),
          );
        },
      );
      // 09:30 on Tuesday.
      expect(find.text('Salı rutini'), findsOneWidget);
      expect(find.text('Çarşamba rutini'), findsNothing);

      today.app.harness.clock.jumpTo(DateTime(2026, 12, 2, 3, 59));
      await today.refreshDay();
      expect(find.text('Salı, 1 Aralık'), findsOneWidget);
      expect(find.text('Salı rutini'), findsOneWidget);
      expect(find.text('Çarşamba rutini'), findsNothing);

      today.app.harness.clock.jumpTo(DateTime(2026, 12, 2, 4));
      await today.refreshDay();
      expect(find.text('Çarşamba, 2 Aralık'), findsOneWidget);
      expect(find.text('Çarşamba rutini'), findsOneWidget);
      expect(find.text('Salı rutini'), findsNothing);
    });
  });

  group('the closing run on opening', () {
    testWidgets('writes missed for days nobody closed', (tester) async {
      final today = await TodayApp.open(
        tester,
        seed: (a) async {
          await a.routines.create(
            title: 'Su iç',
            kind: RoutineKind.single,
            startDate: testDay.addDays(-3),
          );
        },
      );
      final routine = (await today.app.run(today.routines.getAll)).single;
      await tester.pumpAndSettle();
      // The run started when the screen opened.
      expect(await today.missedDays(routine.id), [
        '2026-11-28',
        '2026-11-29',
        '2026-11-30',
      ]);
    });
  });
}
