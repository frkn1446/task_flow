import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/engines/recurrence/recurrence.dart';
import 'package:task_flow/core/engines/timer/timer.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/routines/domain/routine.dart';
import 'package:task_flow/features/timer/presentation/timer_providers.dart';

import '../features/routines/routine_run_screen_test.dart';
import '../features/routines/routines_support.dart';

/// The run page shows three buttons and keeps the rest behind ⋯
/// (DNT-36 (2)).
void main() {
  /// The labels of the buttons in sight, top to bottom.
  List<String> buttons(WidgetTester tester) => [
    for (final b in tester.widgetList<AppButton>(find.byType(AppButton)))
      b.label,
  ];

  const always = [
    'Rutini bitir',
    'Rutini bırak',
    'Baştan başla',
    '+5 dk',
    'Süre değiştir',
    'Adım ekle',
  ];

  /// Lets the action land while its "Geri al" is still up (4 seconds).
  Future<void> soon(WidgetTester tester) async {
    for (var i = 0; i < 12; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  testWidgets('three buttons, the rest in the menu', (tester) async {
    await openRun(tester);
    expect(buttons(tester), ['Tamam', 'Başlat', 'Atla']);
    await tester.tap(find.text('Başlat'));
    await settleRun(tester);
    expect(buttons(tester), ['Tamam', 'Duraklat', 'Atla']);
    for (final label in always) {
      expect(find.text(label), findsNothing, reason: label);
    }
    await openRunMenu(tester);
    for (final label in always) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
  });

  testWidgets('a workout follows the same rule', (tester) async {
    await openRun(
      tester,
      kind: RoutineKind.workout,
      steps: const [],
      before: (app, routine) => app.run(
        () => app.routines.addStep(
          routine.id,
          title: 'Bench press',
          sets: 2,
          reps: 10,
        ),
      ),
    );
    await tester.tap(find.text('Başlat'));
    await settleRun(tester);
    expect(buttons(tester), ['Tamam', 'Duraklat', 'Atla']);
    expect(find.text('Geçmiş'), findsNothing);
    await openRunMenu(tester);
    for (final label in ['Set ekle', 'Geçmiş', ...always]) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
    await tester.tap(find.text('Set ekle'));
    await settleRun(tester);
    expect(find.text('Set 3'), findsOneWidget);
  });

  testWidgets('Rutini bitir closes the whole routine; Geri al brings it back', (
    tester,
  ) async {
    final (app, routine) = await openRun(tester);
    await tester.tap(find.text('Başlat'));
    await settleRun(tester);
    await wait(app, tester, 90);
    await tester.tap(find.text('Tamam'));
    await settleRun(tester);
    await openRunMenu(tester);
    await tester.tap(find.text('Rutini bitir'));
    await soon(tester);
    expect(find.text('Rutin tamamlandı'), findsOneWidget);
    await tester.tap(find.text('Geri al'));
    await settleRun(tester);
    // The same step, and the timer runs on.
    expect(find.text('Diş'), findsOneWidget);
    expect(find.text('Duraklat'), findsOneWidget);
    await pickFromRunMenu(tester, 'Rutini bırak');
    await tester.pumpAndSettle();
    expect(await app.outcomeOf(routine.id, testToday), isNull);
  });

  testWidgets('Rutini bitir works before the start too', (tester) async {
    final (app, routine) = await openRun(tester);
    await openRunMenu(tester);
    // Nothing runs: nothing to leave or to make longer.
    expect(find.text('Rutini bırak'), findsNothing);
    expect(find.text('+5 dk'), findsNothing);
    await tester.tap(find.text('Rutini bitir'));
    await settleRun(tester);
    expect(find.text('Rutin tamamlandı'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(await app.outcomeOf(routine.id, testToday), RoutineOutcome.done);
  });

  testWidgets('Rutini bırak, Baştan başla and +5 dk do what they say', (
    tester,
  ) async {
    final (app, _) = await openRun(tester);
    await tester.tap(find.text('Başlat'));
    await settleRun(tester);
    final sub = app.container.listen(openTimersProvider, (_, _) {});
    await settleRun(tester);
    final before = sub.read().value!.single.session.plannedMs;
    expect(clock(RegExp(r'^0:\d\d$|^1:00$')), findsOneWidget);
    await pickFromRunMenu(tester, '+5 dk');
    // The step in sight gets them too, not only the plan of the timer.
    expect(clock(RegExp(r'^(5:\d\d|6:00)$')), findsOneWidget);
    expect(sub.read().value!.single.session.plannedMs, before + 5 * minuteMs);
    await wait(app, tester, 70);
    await tester.tap(find.text('Tamam'));
    await settleRun(tester);
    expect(find.text('Diş'), findsOneWidget);
    await openRunMenu(tester);
    await tester.tap(find.text('Baştan başla'));
    await soon(tester);
    expect(find.text('Yüz'), findsOneWidget);
    expect(find.text('Duraklat'), findsOneWidget);
    await tester.tap(find.text('Geri al'));
    await settleRun(tester);
    expect(find.text('Diş'), findsOneWidget);
    await pickFromRunMenu(tester, 'Rutini bırak');
    expect(find.text('Başlat'), findsOneWidget);
    expect(sub.read().value, isEmpty);
    sub.close();
    await tester.pumpAndSettle();
  });

  for (final scale in [1.0, 1.5]) {
    testWidgets('the buttons fit a narrow phone at $scale', (tester) async {
      final (_, _) = await openRun(tester);
      tester.view.physicalSize = const Size(320, 700);
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(buttons(tester), ['Tamam', 'Başlat', 'Atla']);
    });
  }
}
