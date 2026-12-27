import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/db/db_providers.dart';
import 'package:task_flow/core/engines/recurrence/recurrence.dart';
import 'package:task_flow/core/engines/timer/timer.dart';
import 'package:task_flow/features/routines/domain/routine.dart';
import 'package:task_flow/features/routines/domain/routine_run.dart';
import 'package:task_flow/features/timer/presentation/timer_providers.dart';

import '../projects/projects_support.dart';
import 'routines_support.dart';

Future<(ProjectsApp, Routine)> openRun(
  WidgetTester tester, {
  List<(String, int?)> steps = const [('Yüz', 60), ('Diş', 120), ('Su', null)],
  RoutineKind kind = RoutineKind.chain,
  AdvanceMode advance = AdvanceMode.manual,
  Future<void> Function(ProjectsApp app, Routine routine)? before,
}) async {
  final app = await ProjectsApp.launch(tester);
  final routine = await app.routine('Sabah', kind: kind, advance: advance);
  if (steps.isNotEmpty) await app.steps(routine.id, steps);
  if (before != null) await before(app, routine);
  unawaited(app.router.push('/routines/${routine.id}/run'));
  await tester.pumpAndSettle();
  return (app, routine);
}

/// Opens the ⋯ menu of the run page. Works while a timer ticks.
Future<void> openRunMenu(WidgetTester tester) async {
  await tester.tap(bySpokenLabel('Rutin menüsü'));
  await settleRun(tester);
}

Future<void> pickFromRunMenu(WidgetTester tester, String label) async {
  await openRunMenu(tester);
  await tester.tap(find.text(label));
  await settleRun(tester);
}

/// The countdown text, whose seconds move while sheets animate.
Finder clock(RegExp pattern) => find.byWidgetPredicate(
  (w) => w is Text && pattern.hasMatch(w.data ?? ''),
  description: 'countdown $pattern',
);

/// A running timer ticks for ever, so `pumpAndSettle` would not end.
Future<void> settleRun(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 40)),
    );
    await tester.pump(const Duration(seconds: 1));
  }
}

/// Moves the clock on by [seconds] and shows it.
Future<void> wait(ProjectsApp app, WidgetTester tester, int seconds) async {
  app.harness.clock.jumpTo(
    app.harness.clock.now().add(Duration(seconds: seconds)),
  );
  await tester.pump(const Duration(seconds: 1));
  await tester.pump();
}

void main() {
  group('the executor (ROADMAP 1.5.5)', () {
    testWidgets('shows the first step, the next one and the position', (
      tester,
    ) async {
      await openRun(tester);
      expect(find.text('Yüz'), findsOneWidget);
      expect(find.text('Sıradaki: Diş'), findsOneWidget);
      expect(find.text('1/3'), findsOneWidget);
      expect(find.text('1:00'), findsOneWidget);
      expect(find.text('Tamam'), findsOneWidget);
      expect(find.text('Atla'), findsOneWidget);
    });

    testWidgets('Tamam moves on; finishing records the day as done', (
      tester,
    ) async {
      final (app, routine) = await openRun(tester);
      await tester.tap(find.text('Tamam'));
      await tester.pumpAndSettle();
      expect(find.text('Diş'), findsOneWidget);
      expect(find.text('2/3'), findsOneWidget);
      expect(find.text('Sıradaki: Su'), findsOneWidget);
      await tester.tap(find.text('Tamam'));
      await tester.pumpAndSettle();
      expect(find.text('Son adım'), findsOneWidget);
      expect(find.text('Süre sınırı yok'), findsWidgets);
      expect(await app.outcomeOf(routine.id, testToday), isNull);
      await tester.tap(find.text('Tamam'));
      await tester.pumpAndSettle();

      expect(find.text('Rutin tamamlandı'), findsOneWidget);
      expect(find.text('«Sabah» bitti.'), findsOneWidget);
      final log = (await app.run(
        () => app.routineLogs.get(routine.id, testToday),
      ))!;
      expect(log.outcome, RoutineOutcome.done);
      expect(log.progress.done, hasLength(3));
      expect(log.progress.skipped, isEmpty);
      // The unfinished-run note is gone.
      final stored = await app.run(
        () => app.container
            .read(uiStateStoreProvider)
            .get(routineRunKey(routine.id, testToday)),
      );
      expect(stored, isNull);
      await tester.tap(find.text('Kapat').last);
      await tester.pumpAndSettle();
      expect(find.text('Rutin tamamlandı'), findsNothing);
    });

    testWidgets('Atla skips a step and the run still finishes', (tester) async {
      final (app, routine) = await openRun(tester);
      await tester.tap(find.text('Atla'));
      await tester.pumpAndSettle();
      expect(find.text('Diş'), findsOneWidget);
      await tester.tap(find.text('Tamam'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Atla'));
      await tester.pumpAndSettle();
      expect(find.text('Rutin tamamlandı'), findsOneWidget);
      final log = (await app.run(
        () => app.routineLogs.get(routine.id, testToday),
      ))!;
      expect(log.progress.skipped, hasLength(2));
      expect(log.progress.done, hasLength(1));
    });

    testWidgets(
      'the countdown follows the session and counts up after the time',
      (tester) async {
        final (app, routine) = await openRun(tester, steps: [('Yüz', 60)]);
        // Nothing counts before the routine is started.
        await tester.pump(const Duration(seconds: 10));
        expect(find.text('1:00'), findsOneWidget);
        await tester.tap(find.text('Başlat'));
        await settleRun(tester);
        await wait(app, tester, 10);
        expect(find.text('0:50'), findsOneWidget);
        await tester.tap(find.text('Duraklat'));
        await settleRun(tester);
        await wait(app, tester, 30);
        expect(find.text('0:50'), findsOneWidget);
        await tester.tap(find.text('Devam'));
        await settleRun(tester);
        await wait(app, tester, 55);
        // Written like the timer page writes it (DNT-36).
        expect(find.text('+0:05'), findsOneWidget);
        expect(find.text('süre aştı'), findsOneWidget);
        // Manual advance: nothing moved on by itself.
        expect(find.text('Yüz'), findsOneWidget);
        expect(find.text('Rutin tamamlandı'), findsNothing);
        // One session, on the routine itself (DNT-34 B5).
        final sub = app.container.listen(openTimersProvider, (_, _) {});
        await settleRun(tester);
        final open = sub.read().value!;
        sub.close();
        expect(open.single.targetType, TimerTargetType.routine);
        expect(open.single.targetId, routine.id);
      },
    );

    testWidgets('oldur-adimli: leaving the screen does not lose step time', (
      tester,
    ) async {
      final (app, routine) = await openRun(tester);
      await tester.tap(find.text('Başlat'));
      await settleRun(tester);
      await wait(app, tester, 40);
      await tester.tap(find.text('Tamam'));
      await settleRun(tester);
      await wait(app, tester, 15);
      expect(find.text('Diş'), findsOneWidget);
      expect(find.text('1:45'), findsOneWidget);
      app.router.go(neutralLocation);
      await settleRun(tester);
      app.harness.clock.jumpTo(
        app.harness.clock.now().add(const Duration(seconds: 30)),
      );
      app.router.go('/routines/${routine.id}/run');
      await settleRun(tester);
      expect(find.text('Diş'), findsOneWidget);
      expect(find.text('1:15'), findsOneWidget);
    });

    testWidgets('with automatic advance a run left alone catches up', (
      tester,
    ) async {
      final (app, routine) = await openRun(
        tester,
        steps: [('Birinci', 60), ('İkinci', 60)],
        advance: AdvanceMode.auto,
      );
      expect(find.text('Birinci'), findsOneWidget);
      await tester.tap(find.text('Başlat'));
      await settleRun(tester);
      await wait(app, tester, 70);
      expect(find.text('İkinci'), findsOneWidget);
      expect(find.text('0:50'), findsOneWidget);
      await wait(app, tester, 600);
      await settleRun(tester);
      expect(find.text('Rutin tamamlandı'), findsOneWidget);
      await tester.pumpAndSettle();
      expect(await app.outcomeOf(routine.id, testToday), RoutineOutcome.done);
      // Its time is that of the steps, not of the wait.
      final worked = await app.run(
        () => app.container
            .read(timerRepositoryProvider)
            .workedMs(TimerTargetType.routine, routine.id),
      );
      expect(worked, 2 * minuteMs);
    });

    testWidgets('a finished run opens again and can start over', (
      tester,
    ) async {
      final (app, routine) = await openRun(tester, steps: [('Yüz', 60)]);
      await tester.tap(find.text('Tamam'));
      await tester.pumpAndSettle();
      expect(find.text('Rutin tamamlandı'), findsOneWidget);
      await tester.tap(find.text('Geri aç'));
      await tester.pumpAndSettle();
      expect(find.text('Bütün adımlar bitti.'), findsOneWidget);
      await tester.tap(find.text('Rutini bitir'));
      await tester.pumpAndSettle();
      expect(find.text('Rutin tamamlandı'), findsOneWidget);
      await tester.tap(find.text('Baştan'));
      await settleRun(tester);
      expect(find.text('Yüz'), findsOneWidget);
      expect(find.text('Duraklat'), findsOneWidget);
      await pickFromRunMenu(tester, 'Rutini bırak');
      expect(find.text('Yüz'), findsOneWidget);
      expect(find.text('Başlat'), findsOneWidget);
      await tester.pumpAndSettle();
      expect(await app.outcomeOf(routine.id, testToday), isNull);
    });

    testWidgets('Süre değiştir changes the length for this run only', (
      tester,
    ) async {
      final (app, routine) = await openRun(tester);
      await pickFromRunMenu(tester, 'Süre değiştir');
      await tester.enterText(find.byType(EditableText).last, '2,5');
      await tester.tap(find.text('Kaydet'));
      await tester.pumpAndSettle();
      // Time keeps running while the sheet closes: allow a second or two.
      expect(clock(RegExp(r'^2:(30|29|28)$')), findsOneWidget);
      // The step itself is unchanged.
      final steps = await app.run(() => app.routines.getSteps(routine.id));
      expect(steps.first.durationSec, 60);
    });

    testWidgets('a bad length is refused', (tester) async {
      await openRun(tester);
      await pickFromRunMenu(tester, 'Süre değiştir');
      await tester.enterText(find.byType(EditableText).last, '0');
      await tester.tap(find.text('Kaydet'));
      await tester.pumpAndSettle();
      expect(find.text('Geçerli bir süre yaz'), findsOneWidget);
      expect(clock(RegExp(r'^(1:00|0:5\d)$')), findsOneWidget);
    });

    testWidgets('Adım ekle adds a one-off step at the end', (tester) async {
      final (app, routine) = await openRun(tester, steps: [('Yüz', 60)]);
      await pickFromRunMenu(tester, 'Adım ekle');
      await tester.enterText(find.byType(EditableText).first, 'Su iç');
      await tester.enterText(find.byType(EditableText).last, '1');
      await tester.tap(find.text('Ekle'));
      await tester.pumpAndSettle();
      expect(find.text('Sıradaki: Su iç'), findsOneWidget);
      expect(find.text('1/2'), findsOneWidget);
      await tester.tap(find.text('Tamam'));
      await tester.pumpAndSettle();
      expect(find.text('Su iç'), findsOneWidget);
      expect(find.text('Bu seferlik'), findsOneWidget);
      expect(find.text('1:00'), findsOneWidget);
      await tester.tap(find.text('Tamam'));
      await tester.pumpAndSettle();
      expect(find.text('Rutin tamamlandı'), findsOneWidget);
      // The routine itself did not get the step.
      expect(
        await app.run(() => app.routines.getSteps(routine.id)),
        hasLength(1),
      );
      final log = (await app.run(
        () => app.routineLogs.get(routine.id, testToday),
      ))!;
      expect(log.progress.extras.single.title, 'Su iç');
    });

    testWidgets('a blank one-off step is refused', (tester) async {
      await openRun(tester);
      await pickFromRunMenu(tester, 'Adım ekle');
      await tester.tap(find.text('Ekle'));
      await tester.pumpAndSettle();
      expect(find.text('Ad boş olamaz'), findsOneWidget);
      await tester.enterText(find.byType(EditableText).first, 'X');
      await tester.enterText(find.byType(EditableText).last, 'abc');
      await tester.tap(find.text('Ekle'));
      await tester.pumpAndSettle();
      expect(find.text('Geçerli bir süre yaz'), findsOneWidget);
    });

    testWidgets('leaving and coming back resumes where the run was', (
      tester,
    ) async {
      final (app, routine) = await openRun(tester);
      await tester.tap(find.text('Tamam'));
      await tester.pumpAndSettle();
      await tester.tap(bySpokenLabel('Kapat'));
      await tester.pumpAndSettle();
      expect(find.text('Diş'), findsNothing);
      unawaited(app.router.push('/routines/${routine.id}/run'));
      await tester.pumpAndSettle();
      expect(find.text('Diş'), findsOneWidget);
      expect(find.text('2/3'), findsOneWidget);
    });

    testWidgets("a workout shows only the steps of today's weekday", (
      tester,
    ) async {
      // Today is a Tuesday (bit 2); the Monday-only step is left out.
      await openRun(
        tester,
        kind: RoutineKind.workout,
        steps: const [],
        before: (app, routine) => app.run(() async {
          await app.routines.addStep(
            routine.id,
            title: 'Pazartesi',
            weekdayMask: 1,
          );
          await app.routines.addStep(routine.id, title: 'Salı', weekdayMask: 2);
        }),
      );
      expect(find.text('Salı'), findsOneWidget);
      expect(find.text('1/1'), findsOneWidget);
      expect(find.text('Pazartesi'), findsNothing);
    });

    testWidgets('a day without steps says so', (tester) async {
      await openRun(
        tester,
        kind: RoutineKind.workout,
        steps: const [],
        before: (app, routine) => app.run(
          () => app.routines.addStep(
            routine.id,
            title: 'Pazartesi',
            weekdayMask: 1,
          ),
        ),
      );
      expect(find.text('Bu rutinin bugün için adımı yok.'), findsOneWidget);
    });

    testWidgets('a routine already done today shows the finished view', (
      tester,
    ) async {
      await openRun(
        tester,
        before: (app, routine) =>
            app.outcome(routine.id, testToday, RoutineOutcome.done),
      );
      expect(find.text('Rutin tamamlandı'), findsOneWidget);
    });

    testWidgets('a single routine has no executor', (tester) async {
      await openRun(tester, kind: RoutineKind.single, steps: const []);
      expect(find.text('Rutin bulunamadı'), findsOneWidget);
    });

    testWidgets('the play button of an open chain opens the executor', (
      tester,
    ) async {
      final app = await ProjectsApp.launch(tester);
      final routine = await app.routine('Sabah', kind: RoutineKind.chain);
      await app.steps(routine.id, [('Yüz', 60)]);
      await app.openRoutinesTab();
      await tester.tap(bySpokenLabel('Başlat'));
      await settleRun(tester);
      expect(find.text('Yüz'), findsOneWidget);
      expect(find.text('Tamam'), findsOneWidget);
    });
  });
}
