import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/core/settings/settings.dart';
import 'package:task_flow/features/routines/domain/routine.dart';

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
      );
    },
  );

  group('day budget strip (ROADMAP 2.1.4)', () {
    testWidgets('shows time and work left; nothing used yet', (tester) async {
      await open(tester);
      // 8 h available on a Tuesday, 95 min of work.
      expect(
        find.text('Kalan zaman 8 sa · Kalan iş 1 sa 35 dk'),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('budget-warning')), findsNothing);
    });

    testWidgets('over-planning shows the red warning', (tester) async {
      await open(tester, taskMin: 600);
      expect(find.byKey(const ValueKey('budget-warning')), findsOneWidget);
      expect(find.textContaining('Aşırı planlama'), findsOneWidget);
    });

    testWidgets('both check buttons take the item off the work left', (
      tester,
    ) async {
      for (final button in ['Yaptım', 'Gerek yok']) {
        final app = await open(tester);
        expect(find.textContaining('Kalan iş 1 sa 35 dk'), findsOneWidget);
        await tester.tap(find.text(button));
        await tester.pumpAndSettle();
        expect(find.textContaining('Kalan iş 1 sa 30 dk'), findsOneWidget);
        expect(app, isNotNull);
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('the detail page lists every number and item', (tester) async {
      final app = await open(tester);
      await tester.tap(find.textContaining('Kalan zaman'));
      await tester.pumpAndSettle();
      expect(app.topLocation, '/budget');
      expect(find.text('Günlük süre bütçesi'), findsOneWidget);
      expect(find.text('Su iç'), findsOneWidget);
      expect(find.text('Taslak'), findsOneWidget);
      expect(find.text('Vitamin'), findsOneWidget);
      expect(find.text('Kullanılabilir'), findsOneWidget);
    });

    testWidgets('"bugün sadece X vaktim var" changes only today', (
      tester,
    ) async {
      await open(tester, location: '/budget');
      await tester.tap(find.text('Bugün sadece … vaktim var'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('1 sa').last);
      await tester.pumpAndSettle();
      expect(find.text('Bugün için 1 sa'), findsOneWidget);
      expect(find.text('Haftalık ayara dön'), findsOneWidget);
      await tester.tap(find.text('Haftalık ayara dön'));
      await tester.pumpAndSettle();
      expect(find.text('Bugün sadece … vaktim var'), findsOneWidget);
    });
  });

  group('settings (ROADMAP 2.1.2)', () {
    test('weekday defaults and the lookup', () {
      expect(AppSettings.availableFor(1).defaultValue, 480);
      expect(AppSettings.availableFor(6).defaultValue, 240);
      expect(AppSettings.availableFor(7).key, 'budget.availableSun');
      expect(AppSettings.wakeMode.defaultValue, isFalse);
      expect(AppSettings.wakeStart.defaultValue, 420);
      expect(AppSettings.wakeEnd.defaultValue, 1380);
    });
  });
}
