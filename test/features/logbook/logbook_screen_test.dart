import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/core/engines/recurrence/recurrence.dart';
import 'package:task_flow/features/routines/domain/routine.dart';

import '../projects/projects_support.dart' show sectionHeader;
import '../today/today_support.dart';

void main() {
  group('history (ROADMAP 1.9.5)', () {
    testWidgets('empty: says so', (tester) async {
      await TodayApp.open(tester, location: '/logbook');
      expect(find.text('Henüz biten bir şey yok'), findsOneWidget);
    });

    testWidgets('finished tasks and routines are grouped by day', (
      tester,
    ) async {
      await TodayApp.open(
        tester,
        location: '/logbook',
        seed: (a) async {
          final clock = a.app.harness.clock;
          final p = await a.project('Tez');
          final one = await a.tasks.create(title: 'Taslak', projectId: p.id);
          final two = await a.tasks.create(title: 'Kaynakça');
          final routine = await a.routines.create(
            title: 'Su iç',
            kind: RoutineKind.single,
            startDate: testDay.addDays(-3),
          );
          // Yesterday 10:00.
          clock.jumpTo(DateTime(2026, 11, 30, 10));
          await a.tasks.complete(one.id);
          await a.logs.setOutcome(
            routine.id,
            testDay.addDays(-1),
            RoutineOutcome.done,
          );
          // Today 11:00 (clock of the harness is 2026-12-01).
          clock.jumpTo(DateTime(2026, 12, 1, 11));
          await a.tasks.complete(two.id);
        },
      );
      expect(sectionHeader('Salı, 1 Aralık'), findsOneWidget);
      expect(sectionHeader('Pazartesi, 30 Kasım'), findsOneWidget);
      expect(find.text('Kaynakça'), findsOneWidget);
      expect(find.text('Taslak'), findsOneWidget);
      expect(find.text('Tez'), findsOneWidget);
      expect(find.text('Su iç'), findsOneWidget);
      double top(Finder f) => tester.getTopLeft(f).dy;
      expect(top(find.text('Kaynakça')), lessThan(top(find.text('Taslak'))));
    });

    testWidgets('a row opens its task', (tester) async {
      final app = await TodayApp.open(
        tester,
        location: '/logbook',
        seed: (a) async {
          final t = await a.tasks.create(title: 'Bitti');
          await a.tasks.complete(t.id);
        },
      );
      await tester.tap(find.text('Bitti'));
      await tester.pumpAndSettle();
      expect(app.topLocation, startsWith('/task/'));
    });

    testWidgets('a task finished after midnight but before the day start '
        'belongs to the day before', (tester) async {
      await TodayApp.open(
        tester,
        location: '/logbook',
        seed: (a) async {
          final t = await a.tasks.create(title: 'Gece işi');
          a.app.harness.clock.jumpTo(DateTime(2026, 12, 1, 2));
          await a.tasks.complete(t.id);
        },
      );
      expect(sectionHeader('Pazartesi, 30 Kasım'), findsOneWidget);
    });
  });
}
