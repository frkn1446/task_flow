import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/engines/recurrence/recurrence.dart';
import 'package:task_flow/core/engines/recurrence/recurrence_rule.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/routines/domain/routine.dart';

import '../projects/projects_support.dart';
import 'routines_support.dart';

void main() {
  group('the Rutinler view (ROADMAP 1.5.4)', () {
    testWidgets('sits between Projeler and Inbox in the switch', (
      tester,
    ) async {
      await ProjectsApp.launch(tester);
      expect(find.text('Projeler'), findsWidgets);
      expect(find.text('Rutinler'), findsOneWidget);
      expect(find.text('Inbox'), findsOneWidget);
      double chip(String label) =>
          tester.getTopLeft(find.widgetWithText(AppChip, label)).dx;
      final projects = chip('Projeler');
      final routines = chip('Rutinler');
      final inbox = chip('Inbox');
      expect(routines, greaterThan(projects));
      expect(inbox, greaterThan(routines));
    });

    testWidgets('an empty list invites to add the first routine', (
      tester,
    ) async {
      await launchRoutines(tester);
      expect(find.text('Henüz rutin yok'), findsOneWidget);
      expect(find.text('Yeni rutin'), findsNWidgets(2)); // header + empty
      expect(find.text('Yeni proje'), findsNothing);
    });

    testWidgets("groups by part of the day and shows today's status", (
      tester,
    ) async {
      await launchRoutines(
        tester,
        // Tall enough for every section to be built at once.
        size: const Size(400, 1400),
        seed: (app) async {
          await app.routine('Su iç', estimateMin: 2);
          final morning = await app.routine(
            'Sabah rutini',
            kind: RoutineKind.chain,
            timeMode: TimeMode.dayPart,
            dayPart: DayPart.morning,
          );
          await app.steps(morning.id, [('Yüz', 120), ('Diş', 180)]);
          await app.routine(
            'Kira',
            kind: RoutineKind.check,
            rule: RecurrenceRule.monthlyDay(1),
            timeMode: TimeMode.exact,
            exactTime: 20 * 60,
          );
          await app.routine(
            'Haftalık',
            rule: RecurrenceRule.weekly([4]),
            timeMode: TimeMode.dayPart,
            dayPart: DayPart.evening,
          );
          final off = await app.routine('Eski');
          await app.run(() => app.routines.setActive(off.id, active: false));
        },
      );
      expect(sectionHeader('Sabah'), findsOneWidget);
      expect(sectionHeader('Akşam'), findsOneWidget);
      expect(sectionHeader('Gün içinde'), findsOneWidget);
      expect(sectionHeader('Pasif'), findsOneWidget);
      // Chain: duration from the steps, rule and status in the quiet line.
      expect(find.textContaining('5 dk · '), findsOneWidget);
      expect(find.textContaining('Her gün · Sabah · Bugün'), findsOneWidget);
      // A weekly Thursday routine is not due on Tuesday.
      expect(find.textContaining('Per · Sıradaki: Per 3 Aralık'), findsNothing);
      expect(find.textContaining('Sıradaki: Per 3 Aralık'), findsOneWidget);
      expect(find.textContaining('Pasif'), findsWidgets);
      // The progress line counts routines due today.
      expect(find.textContaining('Bugün 0/3'), findsOneWidget);
    });

    testWidgets('a single job ticks off, can be undone and reopened', (
      tester,
    ) async {
      final app = await launchRoutines(
        tester,
        seed: (app) async {
          await app.routine('Su iç');
        },
      );
      final routine = (await app.run(() => app.routines.getAll())).single;
      await tester.tap(bySpokenLabel('Su iç'));
      await tester.pumpAndSettle();
      final outcome = await app.outcomeOf(routine.id, testToday);
      expect(outcome, RoutineOutcome.done);
      expect(find.textContaining('«Su iç» yapıldı'), findsOneWidget);

      await tester.tap(find.text('Geri al'));
      await tester.pumpAndSettle();
      expect(await app.outcomeOf(routine.id, testToday), isNull);
    });

    testWidgets('both buttons of a check item close it (DECISIONS X5)', (
      tester,
    ) async {
      final app = await launchRoutines(
        tester,
        seed: (app) async {
          await app.routine('Vitamin', kind: RoutineKind.check);
          await app.routine('Diş ipi', kind: RoutineKind.check);
        },
      );
      expect(find.text('Yaptım'), findsNWidgets(2));
      expect(find.text('Gerek yok'), findsNWidgets(2));
      final all = await app.run(() => app.routines.getAll());
      final vitamin = all.firstWhere((r) => r.title == 'Vitamin');
      final floss = all.firstWhere((r) => r.title == 'Diş ipi');

      await tester.tap(find.text('Yaptım').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Gerek yok').last);
      await tester.pumpAndSettle();

      // Different stored results, the same effect on the list.
      expect(await app.outcomeOf(vitamin.id, testToday), RoutineOutcome.done);
      expect(
        await app.outcomeOf(floss.id, testToday),
        RoutineOutcome.notNeeded,
      );
      expect(find.text('Yaptım'), findsNothing);
      expect(find.textContaining('Gerek yok'), findsOneWidget); // status line
      expect(find.textContaining('Yapıldı'), findsOneWidget);
      expect(find.text('Geri al'), findsWidgets);
      expect(find.textContaining('Bugün 2/2'), findsOneWidget);
    });

    testWidgets('a check item can be reopened', (tester) async {
      final app = await launchRoutines(
        tester,
        seed: (app) async {
          await app.routine('Vitamin', kind: RoutineKind.check);
        },
      );
      final r = (await app.run(() => app.routines.getAll())).single;
      await tester.tap(find.text('Yaptım'));
      await tester.pumpAndSettle();
      // Wait out the undo bar, then reopen from the row's own button.
      await tester.pump(const Duration(seconds: 10));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Geri al').last);
      await tester.pumpAndSettle();
      expect(await app.outcomeOf(r.id, testToday), isNull);
      expect(find.text('Yaptım'), findsOneWidget);
    });

    testWidgets('the kind filter narrows the list', (tester) async {
      await launchRoutines(
        tester,
        seed: (app) async {
          await app.routine('Su iç');
          await app.routine('Vitamin', kind: RoutineKind.check);
        },
      );
      expect(find.text('Su iç'), findsOneWidget);
      expect(find.text('Vitamin'), findsOneWidget);
      await tester.tap(find.text('Kontrol').last);
      await tester.pumpAndSettle();
      expect(find.text('Su iç'), findsNothing);
      expect(find.text('Vitamin'), findsOneWidget);
      await tester.tap(find.text('Tümü'));
      await tester.pumpAndSettle();
      expect(find.text('Su iç'), findsOneWidget);
    });

    testWidgets('an open day carries over with its label', (tester) async {
      await launchRoutines(
        tester,
        seed: (app) async {
          await app.routine(
            'Çamaşır',
            rule: RecurrenceRule.weekly([7]), // Sunday 11-29 left open
            carry: true,
          );
        },
      );
      expect(find.textContaining('Önceki günden'), findsOneWidget);
    });

    testWidgets('a streak badge appears once the streak is two or more', (
      tester,
    ) async {
      await launchRoutines(
        tester,
        seed: (app) async {
          final r = await app.routine('Su iç');
          for (final back in [1, 2, 3]) {
            await app.outcome(
              r.id,
              testToday.addDays(-back),
              RoutineOutcome.done,
            );
          }
        },
      );
      expect(find.text('3 gün seri'), findsOneWidget);
    });

    testWidgets('a short streak shows no badge', (tester) async {
      await launchRoutines(
        tester,
        seed: (app) async {
          final r = await app.routine('Su iç');
          await app.outcome(r.id, testToday.addDays(-1), RoutineOutcome.done);
        },
      );
      expect(find.textContaining('seri'), findsNothing);
    });

    testWidgets('a times-per-week routine shows a week streak', (tester) async {
      await launchRoutines(
        tester,
        seed: (app) async {
          final r = await app.routine(
            'Koşu',
            rule: RecurrenceRule.timesPerWeek(1),
          );
          // The two previous weeks (Mon 11-16 and 11-23) each have one done.
          for (final day in [testToday.addDays(-14), testToday.addDays(-7)]) {
            await app.outcome(r.id, day, RoutineOutcome.done);
          }
        },
      );
      expect(find.text('2 hafta seri'), findsOneWidget);
    });
  });
}
