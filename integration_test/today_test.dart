import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:patrol/patrol.dart';
import 'package:task_flow/app/bootstrap.dart';
import 'package:task_flow/core/clock/today_provider.dart';
import 'package:task_flow/core/engines/recurrence/recurrence.dart';
import 'package:task_flow/features/routines/domain/routine.dart';
import 'package:task_flow/features/routines/presentation/routine_providers.dart';
import 'package:task_flow/features/tasks/presentation/task_providers.dart';

// ROADMAP 1.7 on a real Android system: the app opens on Bugün, shows the
// routines, a check item and a task planned for today, closes a routine and
// a check item (both buttons end the same way) and a task. Going to the
// background is covered by routines_test.dart.
void main() {
  patrolTest('Bugün: opens, ticks a routine, closes a check item', ($) async {
    await $.pumpWidgetAndSettle(await bootstrapApp());
    final container = ProviderScope.containerOf(
      $.tester.element(find.byType(Scaffold).first),
    );
    final today = container.read(todayProvider);
    final stamp = DateTime.now().millisecondsSinceEpoch;
    final routineName = 'Rutin $stamp';
    final checkName = 'Kontrol $stamp';
    final taskName = 'Is $stamp';

    final routines = container.read(routineRepositoryProvider);
    final routine = await routines.create(
      title: routineName,
      kind: RoutineKind.single,
      startDate: today,
    );
    final check = await routines.create(
      title: checkName,
      kind: RoutineKind.check,
      startDate: today,
    );
    final task = await container
        .read(taskRepositoryProvider)
        .create(title: taskName, plannedDate: today);
    await $.pumpAndSettle();

    // Bugün is the first screen: routine, check item and planned task.
    expect($(routineName), findsOneWidget);
    expect($(checkName), findsOneWidget);
    expect($(taskName), findsOneWidget);
    expect($('Yaptım'), findsOneWidget);

    // Ticking the routine moves it to "Bugün tamamlananlar".
    await $.tester.tap(find.bySemanticsLabel(routineName));
    await $.pumpAndSettle();
    final routineLog = await container
        .read(routineLogRepositoryProvider)
        .get(routine.id, today);
    expect(routineLog?.outcome, RoutineOutcome.done);

    // "Gerek yok" closes the check item as well, with its own result.
    await $('Gerek yok').tap();
    await $.pumpAndSettle();
    expect($('Yaptım'), findsNothing);
    final checkLog = await container
        .read(routineLogRepositoryProvider)
        .get(check.id, today);
    expect(checkLog?.outcome, RoutineOutcome.notNeeded);

    expect($(taskName), findsOneWidget);

    // Ticking the task closes it too. The task sits in an animated list, where
    // the label matches the list item first and the check button last: tap
    // the check button (an ambiguous finder makes tap() throw, and any failed
    // expect() makes the Patrol run look like a hang).
    await $.tester.tap(find.bySemanticsLabel(taskName).last);
    await $.pumpAndSettle();
    final stored = await container.read(taskRepositoryProvider).get(task.id);
    expect(stored?.isDone, isTrue);

    await routines.softDelete(routine.id);
    await routines.softDelete(check.id);
    await container.read(taskRepositoryProvider).softDelete(task.id);
  });
}
