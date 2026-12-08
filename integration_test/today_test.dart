import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:patrol/patrol.dart';
import 'package:task_flow/core/clock/today_provider.dart';
import 'package:task_flow/core/engines/recurrence/recurrence.dart';
import 'package:task_flow/features/routines/domain/routine.dart';
import 'package:task_flow/features/routines/presentation/routine_providers.dart';
import 'package:task_flow/features/tasks/presentation/task_providers.dart';

import 'app_support.dart';

// ROADMAP 1.7 on a real Android system: the app opens on Bugün, shows the
// routines, a check item and a task planned for today, closes a routine and
// a check item (both buttons end the same way) and a task. Going to the
// background is covered by routines_test.dart.
void main() {
  patrolTest('Bugün: opens, ticks a routine, closes a check item', ($) async {
    await $.pumpWidgetAndSettle(await bootstrapForTest());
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
    // The row shows the tick for `completionPreview` (a timer, which
    // pumpAndSettle does not wait for) before it writes (DNT-33: once the
    // read came first and found the task still open).
    await $.pump(const Duration(milliseconds: 800));
    await $.pumpAndSettle();
    var stored = await container.read(taskRepositoryProvider).get(task.id);
    for (var i = 0; i < 10 && stored?.isDone != true; i++) {
      await $.pump(const Duration(milliseconds: 500));
      stored = await container.read(taskRepositoryProvider).get(task.id);
    }
    expect(stored?.isDone, isTrue);

    await routines.softDelete(routine.id);
    await routines.softDelete(check.id);
    await container.read(taskRepositoryProvider).softDelete(task.id);
  });
}
