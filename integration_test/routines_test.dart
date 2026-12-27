import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:patrol/patrol.dart';
import 'package:task_flow/core/clock/today_provider.dart';
import 'package:task_flow/core/engines/recurrence/recurrence.dart';
import 'package:task_flow/core/notifications/timer_notification_port.dart';
import 'package:task_flow/features/routines/domain/routine.dart';
import 'package:task_flow/features/routines/domain/routine_template.dart';
import 'package:task_flow/features/routines/presentation/routine_providers.dart';

import 'app_support.dart';

// ROADMAP 1.5 on a real Android system: a chain routine is created, run step
// by step, survives going to the background in the middle of a run, and is
// recorded as done when the last step is closed.
void main() {
  patrolTest('routine chain: run, background, resume, finish', ($) async {
    await $.pumpWidgetAndSettle(await bootstrapForTest());
    final container = ProviderScope.containerOf(
      $.tester.element(find.byType(Scaffold).first),
    );
    // The first timer would explain the notification permission first.
    final granted = const ChannelTimerNotificationPort().requestPermission();
    await answerPermissionDialog($, grant: true);
    expect(await granted.timeout(permissionAnswerLimit), isTrue);

    final repo = container.read(routineRepositoryProvider);
    final today = container.read(todayProvider);
    final name = 'Patrol ${DateTime.now().millisecondsSinceEpoch}';
    final routine = await repo.create(
      title: name,
      kind: RoutineKind.chain,
      startDate: today,
    );
    await repo.addStep(routine.id, title: 'Birinci adım', durationSec: 300);
    await repo.addStep(routine.id, title: 'İkinci adım', durationSec: 300);

    await $('Rutinler').tap();
    await $.pumpAndSettle();
    expect($(name), findsOneWidget);
    await $.tester.tap(find.bySemanticsLabel('Başlat'));
    // The timer is written to the database before the page opens, and nothing
    // draws meanwhile: pumpAndSettle comes back too early (measured: 540 ms).
    await $('Birinci adım').waitUntilVisible();
    expect($('Birinci adım'), findsOneWidget);
    await $('Tamam').tap();
    await $('İkinci adım').waitUntilVisible();
    expect($('İkinci adım'), findsOneWidget);

    await $.platform.mobile.pressHome();
    await $.platform.mobile.openApp();
    await $.pumpAndSettle();
    expect($('İkinci adım'), findsOneWidget);

    await $('Tamam').tap();
    await $('Rutin tamamlandı').waitUntilVisible();
    expect($('Rutin tamamlandı'), findsOneWidget);
    final log = await container
        .read(routineLogRepositoryProvider)
        .get(routine.id, today);
    expect(log?.outcome, RoutineOutcome.done);
    expect(log?.progress.done, hasLength(2));

    await $('Kapat').tap();
    await $.pumpAndSettle();
    await repo.softDelete(routine.id);
  });

  // DNT-23: the delete chip of the template sheet works with a real touch
  // (the sheet used to sit under the add button, which took the tap).
  patrolTest('template sheet: the delete chip takes a real tap', ($) async {
    await $.pumpWidgetAndSettle(await bootstrapForTest());
    final container = ProviderScope.containerOf(
      $.tester.element(find.byType(Scaffold).first),
    );
    final name = 'Sablon ${DateTime.now().millisecondsSinceEpoch}';
    await container
        .read(templateRepositoryProvider)
        .save(
          name: name,
          kind: TemplateKind.routine,
          payload: {
            'title': name,
            'kind': 'single',
            'rule': {'type': 'daily'},
          },
        );

    await $('Rutinler').tap();
    await $.pumpAndSettle();
    await $(const Key('routines-menu')).tap();
    await $.pumpAndSettle();
    await $('Şablondan ekle').tap();
    await $.pumpAndSettle();
    expect($(name), findsOneWidget);

    await $('Sil').tap();
    await $.pumpAndSettle();
    await $(Dialog).$('Sil').tap();
    await $.pumpAndSettle();
    expect($(name), findsNothing);
    expect(await container.read(templateRepositoryProvider).getAll(), isEmpty);
  });
}
