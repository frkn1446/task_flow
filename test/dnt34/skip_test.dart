// "Bugün atla" and "Kalanları atla" (DNT-34 D).
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/clock/today_provider.dart';
import 'package:task_flow/core/engines/recurrence/recurrence.dart';
import 'package:task_flow/core/engines/recurrence/recurrence_rule.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/routines/domain/routine.dart';
import 'package:task_flow/features/routines/domain/routine_entries.dart';
import 'package:task_flow/features/routines/presentation/routine_entries_provider.dart';
import 'package:task_flow/features/routines/presentation/routine_providers.dart';

import '../features/projects/projects_support.dart';
import '../features/today/today_support.dart';
import 'work_support.dart';

const Map<String, RoutineKind> _kinds = {
  'Su iç': RoutineKind.single,
  'Sabah': RoutineKind.chain,
  'Vitamin': RoutineKind.check,
  'Bacak': RoutineKind.workout,
};

Future<TodayApp> _open(WidgetTester tester) => TodayApp.open(
  tester,
  size: const Size(400, 1000),
  seed: (a) async {
    for (final MapEntry(key: title, value: kind) in _kinds.entries) {
      final r = await a.routines.create(
        title: title,
        kind: kind,
        startDate: testDay,
        estimateMin: kind.hasSteps ? null : 10,
      );
      if (kind.hasSteps) {
        for (final step in ['a', 'b']) {
          await a.routines.addStep(r.id, title: step, durationSec: 60);
        }
      }
    }
  },
);

Future<Map<String, RoutineOutcome?>> _outcomes(TodayApp app) => app.app.run(
  () async => {
    for (final r in await app.routines.getAll())
      r.title: (await app.logs.get(r.id, testDay))?.outcome,
  },
);

RoutineOutcome _skipped(String title) => _kinds[title] == RoutineKind.check
    ? RoutineOutcome.notNeeded
    : RoutineOutcome.skipped;

Future<void> _openClosed(WidgetTester tester) async {
  await tester.tap(find.byKey(const ValueKey('today-closed')));
  await tester.pumpAndSettle();
}

void main() {
  for (final title in _kinds.keys) {
    testWidgets('${_kinds[title]!.name}: a swipe to the left skips it today', (
      tester,
    ) async {
      final app = await _open(tester);
      await tester.drag(find.text(title), const Offset(-300, 0));
      await tester.pumpAndSettle();
      expect((await _outcomes(app))[title], _skipped(title));
      expect(find.text(title), findsNothing);

      // It is among the closed ones, and opens again from there.
      await _openClosed(tester);
      final row = tester.widget<TaskRow>(find.widgetWithText(TaskRow, title));
      expect(row.state, TaskRowState.skipped);
      await tester.tap(bySpokenLabel(title));
      await tester.pumpAndSettle();
      expect((await _outcomes(app))[title], isNull);
      expect(find.text(title), findsOneWidget);
    });

    testWidgets('${_kinds[title]!.name}: the long-press menu skips it too', (
      tester,
    ) async {
      final app = await _open(tester);
      await tester.longPress(find.text(title));
      await tester.pumpAndSettle();
      expect(find.text('Baştan'), findsOneWidget);
      expect(find.text('Sil'), findsOneWidget);
      await tester.tap(find.text('Bugün atla'));
      await tester.pumpAndSettle();
      expect((await _outcomes(app))[title], _skipped(title));
      await tester.tap(find.text('Geri al'));
      await tester.pumpAndSettle();
      expect((await _outcomes(app))[title], isNull);
      expect(find.text(title), findsOneWidget);
    });
  }

  testWidgets('"Kalanları atla" takes the rest, one "Geri al" all of them', (
    tester,
  ) async {
    final app = await _open(tester);
    await tester.tap(bySpokenLabel('Su iç'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('today-routines-menu')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kalanları atla'));
    await tester.pumpAndSettle();
    expect(find.text('3 rutin atlandı'), findsOneWidget);
    expect(await _outcomes(app), {
      'Su iç': RoutineOutcome.done,
      for (final t in ['Sabah', 'Vitamin', 'Bacak']) t: _skipped(t),
    });
    expect(sectionHeader('Rutinler'), findsNothing);

    await tester.tap(find.text('Geri al'));
    await tester.pumpAndSettle();
    expect(await _outcomes(app), {
      'Su iç': RoutineOutcome.done,
      for (final t in ['Sabah', 'Vitamin', 'Bacak']) t: null,
    });
  });

  testWidgets('a skipped routine can be deleted and brought back', (
    tester,
  ) async {
    final app = await _open(tester);
    await tester.longPress(find.text('Su iç'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sil'));
    await tester.pumpAndSettle();
    expect(find.text('Su iç'), findsNothing);
    await tester.tap(find.text('Geri al'));
    await tester.pumpAndSettle();
    expect(find.text('Su iç'), findsOneWidget);
    expect(await _outcomes(app), hasLength(4));
  });

  test(
    'skipping all closes a running session and undo brings it back',
    () async {
      final app = WorkApp();
      final ids = {
        for (final k in [
          JobKind.rutin,
          JobKind.adimli,
          JobKind.kontrol,
          JobKind.spor,
        ])
          await app.job(k),
      };
      final session = await app.start(JobKind.rutin, ids.first);
      app.minutes(5);
      final before = await app.picture();
      final change = await app.work.skipRoutines(ids, workDay);
      expect((await app.sessions.get(session.id))!.isOpen, isFalse);
      expect(await app.workedMinutes(JobKind.rutin, ids.first), 5);
      await change.undo();
      expect(await app.picture(), before);
    },
  );

  test('a carried routine that is skipped does not come back', () async {
    final app = WorkApp();
    // Sunday 29 November was left open and carries over.
    final r = await app.container
        .read(routineRepositoryProvider)
        .create(
          title: 'Çamaşır',
          kind: RoutineKind.single,
          startDate: workDay.addDays(-7),
          rule: RecurrenceRule.weekly([7]),
          carryOver: true,
        );
    final sub = app.container.listen(routineEntriesProvider, (_, _) {});
    addTearDown(sub.close);
    RoutineStatus status() =>
        app.container.read(routineEntriesProvider).single.status;
    await app.settle();
    expect(status(), RoutineStatus.carried);
    await app.work.skipRoutines({r.id}, workDay);
    await app.settle();
    expect(status(), RoutineStatus.skipped);
    app.advance(const Duration(days: 1));
    app.container.invalidate(todayProvider);
    await app.settle();
    expect(status(), RoutineStatus.later);
  });
}
