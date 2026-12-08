import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/engines/recurrence/recurrence.dart';
import 'package:task_flow/core/engines/recurrence/recurrence_rule.dart';
import 'package:task_flow/core/settings/settings.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/projects/domain/project.dart';
import 'package:task_flow/features/routines/domain/routine.dart';
import 'package:task_flow/features/today/presentation/today_providers.dart';

import '../projects/projects_support.dart';
import 'today_support.dart';

/// Writes a setting in the test's own (fake) time: real async time would wait
/// forever on the live queries of the open screens.
Future<void> writeSetting<T extends Object>(
  TodayApp today,
  SettingDef<T> def,
  T value,
) async {
  unawaited(today.app.container.read(settingsStoreProvider).write(def, value));
  await today.tester.pumpAndSettle();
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
          await a.tasks.create(title: 'Inbox işi', plannedDate: testDay);
          final done = await a.tasks.create(title: 'Bitmiş iş');
          await a.tasks.complete(done.id);
        },
      );
      expect(sectionHeader('Sabah'), findsOneWidget);
      expect(find.text('Su iç'), findsOneWidget);
      expect(sectionHeader('Kontroller'), findsOneWidget);
      expect(find.text('Vitamin'), findsOneWidget);
      expect(sectionHeader('Projeler'), findsWidgets); // and the tab label
      expect(find.text('Tez'), findsOneWidget);
      expect(find.text('Kaynak tara'), findsOneWidget);
      expect(find.text('Taslak yaz'), findsOneWidget); // faded next one
      expect(sectionHeader('Inbox'), findsOneWidget);
      expect(find.text('Inbox işi'), findsOneWidget);
      expect(sectionHeader('Bugün tamamlananlar'), findsOneWidget);
      expect(find.text('Bitmiş iş'), findsOneWidget);
      // The day budget is the one place that totals the plan.
      expect(find.byType(BudgetMeter), findsOneWidget);
      // Nothing else: no "Vakit kalırsa" without a pool.
      expect(sectionHeader('Vakit kalırsa'), findsNothing);

      double top(Finder f) => tester.getTopLeft(f).dy;
      expect(top(find.text('Su iç')), lessThan(top(find.text('Vitamin'))));
      expect(top(find.text('Vitamin')), lessThan(top(find.text('Tez'))));
      expect(top(find.text('Tez')), lessThan(top(find.text('Inbox işi'))));
      expect(
        top(find.text('Inbox işi')),
        lessThan(top(find.text('Bitmiş iş'))),
      );
    });

    testWidgets('a tap on a project header folds its tasks', (tester) async {
      await TodayApp.open(
        tester,
        seed: (a) async {
          final p = await a.project('Tez');
          await a.tasks.create(title: 'Kaynak tara', projectId: p.id);
        },
      );
      expect(find.text('Kaynak tara'), findsOneWidget);
      await tester.tap(find.text('Tez'));
      await tester.pumpAndSettle();
      expect(find.text('Kaynak tara'), findsNothing);
      await tester.tap(find.text('Tez'));
      await tester.pumpAndSettle();
      expect(find.text('Kaynak tara'), findsOneWidget);
    });

    testWidgets('a long press on a project header opens the project', (
      tester,
    ) async {
      final today = await TodayApp.open(
        tester,
        seed: (a) async {
          final p = await a.project('Tez');
          await a.tasks.create(title: 'Kaynak tara', projectId: p.id);
        },
      );
      await tester.longPress(find.text('Tez'));
      await tester.pumpAndSettle();
      expect(today.topLocation, startsWith('/projects/'));
    });

    testWidgets('a sequential project shows the next steps; a free one its '
        'first task', (tester) async {
      await TodayApp.open(
        tester,
        seed: (a) async {
          final seq = await a.project('Sıralı');
          for (final t in ['a1', 'a2', 'a3', 'a4', 'a5', 'a6']) {
            await a.tasks.create(title: t, projectId: seq.id);
          }
          final free = await a.project('Serbest', type: ProjectType.parallel);
          for (final t in ['b1', 'b2']) {
            await a.tasks.create(title: t, projectId: free.id);
          }
        },
      );
      expect(find.text('a1'), findsOneWidget);
      expect(find.text('a4'), findsOneWidget); // three faded
      expect(find.text('a5'), findsNothing);
      expect(find.text('+2 daha'), findsOneWidget);
      expect(find.text('b1'), findsOneWidget);
      expect(find.text('b2'), findsNothing);
    });

    testWidgets('held and archived projects and pools are not in Projeler', (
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
      for (final name in ['Beklemede', 'Arşiv', 'Bir gün']) {
        expect(find.text('iş $name'), findsNothing);
      }
      // The pool's task is only in "Vakit kalırsa".
      expect(find.text('iş Havuz'), findsOneWidget);
      expect(
        sectionHeader('Bugünlük plan tamam — vaktin varsa:'),
        findsOneWidget,
      );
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
      expect(sectionHeader('Bugün tamamlananlar'), findsOneWidget);
      expect(sectionHeader('Inbox'), findsNothing);
      expect(find.text('Görev tamamlandı'), findsOneWidget);
      final done = await today.app.run(() => today.tasks.get(id));
      expect(done!.isDone, isTrue);
      // Geri al brings it back.
      await tester.tap(find.text('Geri al'));
      await tester.pumpAndSettle();
      expect(sectionHeader('Inbox'), findsOneWidget);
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
      expect(sectionHeader('Bugün tamamlananlar'), findsNothing);
      await tester.tap(bySpokenLabel('Su iç'));
      await tester.pumpAndSettle();
      expect(sectionHeader('Bugün tamamlananlar'), findsOneWidget);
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
      expect(sectionHeader('Kontroller'), findsNothing);
      expect(sectionHeader('Bugün tamamlananlar'), findsOneWidget);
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

    testWidgets('"Bugün\'e ekle" from a project brings a later task in', (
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
      await tester.tap(find.text("Bugün'e ekle"));
      await tester.pumpAndSettle();
      expect(find.text("Bugün'e eklendi"), findsOneWidget);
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

  group('vakit kalırsa (ROADMAP 1.7.10)', () {
    Future<TodayApp> openPool(
      WidgetTester tester, {
      bool openWork = false,
      PoolPick pick = PoolPick.next,
      bool repeatFirst = false,
    }) => TodayApp.open(
      tester,
      seed: (a) async {
        final pool = await a.project(
          'Hobi',
          type: ProjectType.pool,
          pick: pick,
        );
        for (final t in ['gitar', 'resim', 'kitap']) {
          await a.tasks.create(
            title: t,
            projectId: pool.id,
            repeatable: repeatFirst && t == 'gitar',
          );
        }
        if (openWork) {
          await a.tasks.create(title: 'Önce bu', plannedDate: testDay);
        }
      },
    );

    testWidgets('shows one pool item, quietly, while the plan is open', (
      tester,
    ) async {
      await openPool(tester, openWork: true);
      expect(sectionHeader('Vakit kalırsa'), findsOneWidget);
      expect(find.text('gitar'), findsOneWidget);
      expect(find.text('resim'), findsNothing);
      expect(
        sectionHeader('Bugünlük plan tamam — vaktin varsa:'),
        findsNothing,
      );
    });

    testWidgets('is highlighted once the plan is done', (tester) async {
      await openPool(tester);
      expect(
        sectionHeader('Bugünlük plan tamam — vaktin varsa:'),
        findsOneWidget,
      );
      expect(find.text('gitar'), findsOneWidget);
    });

    testWidgets('"Başka göster" moves on and stays for the day', (
      tester,
    ) async {
      final today = await openPool(tester);
      await tester.tap(find.text('Başka göster'));
      await tester.pumpAndSettle();
      expect(find.text('resim'), findsOneWidget);
      expect(find.text('gitar'), findsNothing);
      await tester.tap(find.text('Başka göster'));
      await tester.pumpAndSettle();
      expect(find.text('kitap'), findsOneWidget);
      await tester.tap(find.text('Başka göster'));
      await tester.pumpAndSettle();
      expect(find.text('gitar'), findsOneWidget);
      expect(today.app.container.read(poolOffsetProvider), 3);
    });

    testWidgets('the count setting shows more items, 0 hides the section', (
      tester,
    ) async {
      final today = await openPool(tester);
      await writeSetting(today, AppSettings.ifTimeCount, 2);
      expect(find.text('gitar'), findsOneWidget);
      expect(find.text('resim'), findsOneWidget);
      await writeSetting(today, AppSettings.ifTimeCount, 0);
      expect(sectionHeader('Vakit kalırsa'), findsNothing);
      expect(
        sectionHeader('Bugünlük plan tamam — vaktin varsa:'),
        findsNothing,
      );
    });

    testWidgets('"only when the plan is done" hides it while work is open', (
      tester,
    ) async {
      final today = await openPool(tester, openWork: true);
      await writeSetting(today, AppSettings.ifTimeShow, 'afterPlan');
      expect(find.text('gitar'), findsNothing);
      // Doing the open task finishes the plan and brings the pool in.
      await tester.tap(bySpokenLabel('Önce bu'));
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pumpAndSettle();
      expect(find.text('gitar'), findsOneWidget);
      expect(
        sectionHeader('Bugünlük plan tamam — vaktin varsa:'),
        findsOneWidget,
      );
    });

    testWidgets('ticking a repeatable item sends it to the end of the pool', (
      tester,
    ) async {
      final today = await openPool(tester, repeatFirst: true);
      await tester.tap(bySpokenLabel('gitar'));
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pumpAndSettle();
      expect(find.text('resim'), findsOneWidget);
      final pool = await today.app.byName('Hobi');
      final titles = [
        for (final t in await today.app.run(
          () => today.tasks.getForProject(pool.id),
        ))
          t.title,
      ];
      expect(titles, ['resim', 'kitap', 'gitar']);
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
