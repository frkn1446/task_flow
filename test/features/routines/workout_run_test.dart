import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/features/routines/domain/routine.dart';
import 'package:task_flow/features/routines/presentation/routine_providers.dart';

import '../projects/projects_support.dart';
import 'routines_support.dart';

/// A workout with one exercise (3 × 10, 20 kg, 90 s rest) opened in the
/// executor.
Future<(ProjectsApp, Routine, String)> openWorkout(
  WidgetTester tester, {
  RoutineKind kind = RoutineKind.workout,
  Future<void> Function(ProjectsApp app, String routineId, String stepId)?
  before,
  int? restSec = 90,
  int? sets = 3,
}) async {
  final app = await ProjectsApp.launch(tester);
  final routine = await app.routine('Göğüs günü', kind: kind);
  final step = await app.run(
    () => app.routines.addStep(
      routine.id,
      title: 'Bench press',
      sets: kind == RoutineKind.workout ? sets : null,
      reps: kind == RoutineKind.workout ? 10 : null,
      weight: kind == RoutineKind.workout ? 20 : null,
      restSec: kind == RoutineKind.workout ? restSec : null,
    ),
  );
  if (before != null) await before(app, routine.id, step.id);
  unawaited(app.router.push('/routines/${routine.id}/run'));
  await tester.pumpAndSettle();
  return (app, routine, step.id);
}

extension on ProjectsApp {
  Future<void> seedSet(
    String routineId,
    String stepId,
    String day,
    int index,
    int reps,
    double? weight,
  ) => run(
    () => container
        .read(workoutSetLogRepositoryProvider)
        .record(
          routineId: routineId,
          stepId: stepId,
          date: LogicalDate.parse(day),
          setIndex: index,
          reps: reps,
          weight: weight,
        ),
  );

  Future<List<(int, int, double?)>> setsOf(String routineId) => run(() async {
    final sets = await container
        .read(workoutSetLogRepositoryProvider)
        .getDay(routineId, testToday);
    return [for (final s in sets) (s.setIndex, s.reps, s.weight)];
  });
}

void main() {
  group('workout executor (ROADMAP 1.6.3)', () {
    testWidgets('shows the sets with their targets', (tester) async {
      await openWorkout(tester);
      expect(find.text('Bench press'), findsOneWidget);
      expect(sectionHeader('Setler'), findsOneWidget);
      expect(find.text('3 × 10 · 20 kg · 90 sn dinlenme'), findsOneWidget);
      for (final n in [1, 2, 3]) {
        expect(find.text('Set $n'), findsOneWidget);
      }
      expect(find.text('Set 4'), findsNothing);
      expect(find.text('Hedef: 10 × 20 kg'), findsNWidgets(3));
    });

    testWidgets('a chain routine has no sets block', (tester) async {
      await openWorkout(tester, kind: RoutineKind.chain);
      expect(sectionHeader('Setler'), findsNothing);
    });

    testWidgets('entering a set saves it and starts the rest countdown', (
      tester,
    ) async {
      final (app, routine, _) = await openWorkout(tester);
      await tester.tap(find.text('Set 1'));
      await tester.pumpAndSettle();
      // The sheet starts with the target numbers.
      expect(find.widgetWithText(TextField, '10'), findsOneWidget);
      expect(find.widgetWithText(TextField, '20'), findsOneWidget);
      await tester.enterText(find.widgetWithText(TextField, '10'), '12');
      await tester.enterText(find.widgetWithText(TextField, '20'), '22,5');
      await tester.tap(find.text('Kaydet'));
      await tester.pumpAndSettle();

      expect(find.text('12 × 22,5 kg'), findsOneWidget);
      expect(await app.setsOf(routine.id), [(1, 12, 22.5)]);
      expect(find.text('Dinlenme'), findsOneWidget);
      expect(find.text('1:30'), findsOneWidget);
      await tester.pump(const Duration(seconds: 30));
      expect(find.text('1:00'), findsOneWidget);
      await tester.pump(const Duration(seconds: 61));
      expect(find.text('Dinlenme bitti'), findsOneWidget);
      await tester.tap(find.text('Kapat').last);
      await tester.pumpAndSettle();
      expect(find.text('Dinlenme bitti'), findsNothing);
    });

    testWidgets('the rest can be skipped', (tester) async {
      await openWorkout(tester);
      await tester.tap(find.text('Set 1'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Kaydet'));
      await tester.pumpAndSettle();
      expect(find.text('Dinlenme'), findsOneWidget);
      await tester.tap(find.text('Dinlenmeyi atla'));
      await tester.pumpAndSettle();
      expect(find.text('Dinlenme'), findsNothing);
      expect(find.text('Dinlenmeyi atla'), findsNothing);
    });

    testWidgets('there is no rest after the last set or without a rest', (
      tester,
    ) async {
      await openWorkout(tester, sets: 1);
      await tester.tap(find.text('Set 1'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Kaydet'));
      await tester.pumpAndSettle();
      expect(find.text('Dinlenme'), findsNothing);
    });

    testWidgets('an exercise without a rest time never rests', (tester) async {
      await openWorkout(tester, restSec: null);
      await tester.tap(find.text('Set 1'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Kaydet'));
      await tester.pumpAndSettle();
      expect(find.text('Dinlenme'), findsNothing);
    });

    testWidgets('last time numbers show in grey and fill the sheet', (
      tester,
    ) async {
      await openWorkout(
        tester,
        before: (app, routineId, stepId) async {
          await app.seedSet(routineId, stepId, '2026-11-28', 1, 6, 10);
          await app.seedSet(routineId, stepId, '2026-11-30', 1, 8, 17.5);
          await app.seedSet(routineId, stepId, '2026-11-30', 2, 7, 17.5);
        },
      );
      expect(find.text('Geçen sefer: 8 × 17,5 kg'), findsOneWidget);
      expect(find.text('Geçen sefer: 7 × 17,5 kg'), findsOneWidget);
      // Set 3 has no counterpart last time.
      expect(find.textContaining('Geçen sefer'), findsNWidgets(2));
      await tester.tap(find.text('Set 1'));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(TextField, '8'), findsOneWidget);
      expect(find.widgetWithText(TextField, '17,5'), findsOneWidget);
    });

    testWidgets('a recorded set can be changed and removed', (tester) async {
      final (app, routine, _) = await openWorkout(
        tester,
        before: (app, routineId, stepId) async {
          await app.seedSet(routineId, stepId, '2026-12-01', 2, 9, 20);
        },
      );
      // Today's set shows what was done, no target line.
      expect(find.text('9 × 20 kg'), findsOneWidget);
      expect(find.text('Hedef: 10 × 20 kg'), findsNWidgets(2));
      await tester.tap(find.text('Set 2'));
      await tester.pumpAndSettle();
      await tester.enterText(find.widgetWithText(TextField, '9'), '11');
      await tester.tap(find.text('Kaydet'));
      await tester.pumpAndSettle();
      expect(find.text('11 × 20 kg'), findsOneWidget);
      // Changing a recorded set starts no rest.
      expect(find.text('Dinlenme'), findsNothing);
      expect(await app.setsOf(routine.id), [(2, 11, 20.0)]);

      await tester.tap(find.text('Set 2'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Seti sil'));
      await tester.pumpAndSettle();
      expect(find.text('11 × 20 kg'), findsNothing);
      expect(await app.setsOf(routine.id), isEmpty);
    });

    testWidgets('bad numbers keep the sheet open with a message', (
      tester,
    ) async {
      final (app, routine, _) = await openWorkout(tester);
      await tester.tap(find.text('Set 1'));
      await tester.pumpAndSettle();
      await tester.enterText(find.widgetWithText(TextField, '10'), '');
      await tester.tap(find.text('Kaydet'));
      await tester.pumpAndSettle();
      expect(find.text('Tekrar sayısı gerekli'), findsOneWidget);
      await tester.enterText(find.widgetWithText(TextField, ''), '10');
      await tester.enterText(find.widgetWithText(TextField, '20'), 'abc');
      await tester.tap(find.text('Kaydet'));
      await tester.pumpAndSettle();
      expect(find.text('Geçerli bir sayı yaz'), findsOneWidget);
      expect(await app.setsOf(routine.id), isEmpty);
    });

    testWidgets('a bodyweight set can be saved without a weight', (
      tester,
    ) async {
      final (app, routine, _) = await openWorkout(tester);
      await tester.tap(find.text('Set 1'));
      await tester.pumpAndSettle();
      await tester.enterText(find.widgetWithText(TextField, '20'), '');
      await tester.tap(find.text('Kaydet'));
      await tester.pumpAndSettle();
      expect(find.text('10 tekrar'), findsOneWidget);
      expect(await app.setsOf(routine.id), [(1, 10, null)]);
    });

    testWidgets('Set ekle adds one more set', (tester) async {
      await openWorkout(tester);
      await tester.tap(find.text('Set ekle'));
      await tester.pumpAndSettle();
      expect(find.text('Set 4'), findsOneWidget);
    });

    testWidgets('a day with more recorded sets than planned shows them all', (
      tester,
    ) async {
      await openWorkout(
        tester,
        sets: 1,
        before: (app, routineId, stepId) async {
          await app.seedSet(routineId, stepId, '2026-12-01', 3, 5, null);
        },
      );
      expect(find.text('Set 3'), findsOneWidget);
      expect(find.text('5 tekrar'), findsOneWidget);
    });

    testWidgets('the history lists earlier days, newest first', (tester) async {
      await openWorkout(
        tester,
        before: (app, routineId, stepId) async {
          await app.seedSet(routineId, stepId, '2026-11-28', 1, 6, 10);
          await app.seedSet(routineId, stepId, '2026-11-30', 1, 8, 17.5);
          await app.seedSet(routineId, stepId, '2026-11-30', 2, 7, 20);
        },
      );
      await tester.tap(find.text('Geçmiş'));
      await tester.pumpAndSettle();
      expect(find.text('Geçmiş: Bench press'), findsOneWidget);
      expect(find.text('Set 1: 8 × 17,5 kg'), findsOneWidget);
      expect(find.text('Set 2: 7 × 20 kg'), findsOneWidget);
      expect(find.text('Set 1: 6 × 10 kg'), findsOneWidget);
      expect(find.text('En ağır 20 kg · toplam 280 kg'), findsOneWidget);
      final newer = tester.getTopLeft(find.text('Set 2: 7 × 20 kg')).dy;
      final older = tester.getTopLeft(find.text('Set 1: 6 × 10 kg')).dy;
      expect(newer, lessThan(older));
    });

    testWidgets('the history of a new exercise is empty', (tester) async {
      await openWorkout(tester);
      await tester.tap(find.text('Geçmiş'));
      await tester.pumpAndSettle();
      expect(find.text('Henüz kayıtlı set yok'), findsOneWidget);
    });

    testWidgets('finishing the exercise keeps the recorded sets', (
      tester,
    ) async {
      final (app, routine, _) = await openWorkout(tester);
      await tester.tap(find.text('Set 1'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Kaydet'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(find.text('Tamam'), 200);
      await tester.tap(find.text('Tamam'));
      await tester.pumpAndSettle();
      expect(find.text('Rutin tamamlandı'), findsOneWidget);
      expect(await app.setsOf(routine.id), [(1, 10, 20.0)]);
    });
  });
}
