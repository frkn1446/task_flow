import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/core/settings/settings.dart';
import 'package:task_flow/features/routines/domain/routine.dart';

import '../projects/projects_support.dart';
import 'today_support.dart';

void main() {
  Future<TodayApp> open(
    WidgetTester tester, {
    int taskMin = 60,
    String location = '/today',
  }) => TodayApp.open(
    tester,
    location: location,
    seed: (a) async {
      await a.routines.create(
        title: 'Su iç',
        kind: RoutineKind.single,
        startDate: testDay.addDays(-5),
        estimateMin: 30,
      );
      await a.routines.create(
        title: 'Vitamin',
        kind: RoutineKind.check,
        startDate: testDay.addDays(-5),
        estimateMin: 5,
      );
      final p = await a.project('Tez');
      await a.tasks.create(
        title: 'Taslak',
        projectId: p.id,
        estimateMin: taskMin,
        plannedDate: testDay,
      );
    },
  );

  group('the time line of Bugün (DNT-34 C5)', () {
    testWidgets('says what is left and when it ends', (tester) async {
      await open(tester);
      // 09:30, 95 minutes of work.
      expect(find.text("Kalan 1 sa 35 dk · 11:05'te biter"), findsOneWidget);
      expect(find.text('Rutin 35 dk · İş 1 sa'), findsOneWidget);
      expect(find.byKey(const ValueKey('budget-warning')), findsNothing);
      for (final gone in ['kullanılabilir', 'Boşta', 'planlandı']) {
        expect(find.textContaining(gone), findsNothing);
      }
    });

    testWidgets('one warning when it goes past the end of the day', (
      tester,
    ) async {
      await open(tester, taskMin: 800);
      expect(find.text('Bugüne 25 dk fazla'), findsOneWidget);
    });

    testWidgets('ticking and skipping take the item off', (tester) async {
      for (final skip in [false, true]) {
        await open(tester);
        if (skip) {
          await tester.drag(find.text('Vitamin'), const Offset(-300, 0));
        } else {
          await tester.tap(bySpokenLabel('Vitamin'));
        }
        await tester.pumpAndSettle();
        expect(find.textContaining('Kalan 1 sa 30 dk'), findsOneWidget);
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('moves on with the clock while the screen stays open', (
      tester,
    ) async {
      final app = await open(tester);
      app.app.harness.clock.jumpTo(DateTime(2026, 12, 1, 9, 45));
      await tester.pump(const Duration(minutes: 1));
      await tester.pumpAndSettle();
      expect(find.text("Kalan 1 sa 35 dk · 11:20'de biter"), findsOneWidget);
    });

    testWidgets('and when the app comes back to the front', (tester) async {
      final app = await open(tester);
      app.app.harness.clock.jumpTo(DateTime(2026, 12, 1, 22));
      tester.binding
        ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
        ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      expect(find.text('Bugüne 35 dk fazla'), findsOneWidget);
    });

    testWidgets('opens the page with every item', (tester) async {
      final app = await open(tester);
      await tester.tap(find.byKey(const ValueKey('budget-line')));
      await tester.pumpAndSettle();
      expect(app.topLocation, '/budget');
      expect(find.text('Bugünün süresi'), findsOneWidget);
      expect(find.text('Su iç'), findsOneWidget);
      expect(find.text('Taslak'), findsOneWidget);
      expect(find.text('Vitamin'), findsOneWidget);
      expect(find.text('Tahmini bitiş'), findsOneWidget);
      expect(find.text('11:05'), findsOneWidget);
    });

    testWidgets('a limit for today holds for today only', (tester) async {
      await open(tester, location: '/budget');
      await tester.tap(find.text('Bugün en çok ne kadar?'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('1 sa').last);
      await tester.pumpAndSettle();
      expect(find.text('Bugün en çok 1 sa'), findsOneWidget);
      expect(find.text('Bugüne 35 dk fazla'), findsOneWidget);
      await tester.tap(find.text('Sınırı kaldır'));
      await tester.pumpAndSettle();
      expect(find.text('Bugün en çok ne kadar?'), findsOneWidget);
      expect(find.text('Bugüne 35 dk fazla'), findsNothing);
    });
  });

  test('the end of the day is one setting: 23:00', () {
    expect(AppSettings.wakeEnd.defaultValue, 23 * 60);
    expect(AppSettings.inGroup(SettingGroup.timeAndBudget).map((s) => s.key), [
      'time.dayStart',
      'budget.wakeEnd',
    ]);
  });
}
