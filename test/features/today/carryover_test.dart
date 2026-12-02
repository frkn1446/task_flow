import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/today/presentation/today_providers.dart';

import 'today_support.dart';

/// Opens Bugün with [titles] planned for earlier days (oldest first) and an
/// open task for today.
Future<(TodayApp, List<String>)> openCarryover(
  WidgetTester tester, {
  List<String> titles = const ['Eski iş', 'Dünkü iş'],
  String location = '/today',
}) async {
  final ids = <String>[];
  final app = await TodayApp.open(
    tester,
    location: location,
    seed: (a) async {
      for (final (i, title) in titles.indexed) {
        final task = await a.tasks.create(
          title: title,
          plannedDate: testDay.addDays(-(titles.length - i)),
        );
        ids.add(task.id);
      }
      await a.tasks.create(title: 'Bugünkü iş', plannedDate: testDay);
    },
  );
  return (app, ids);
}

/// The close button (✕) of the carry-over screen.
Finder closeButton() => find.byWidgetPredicate(
  (w) => w is Tappable && w.semanticLabel == 'Kapat',
  description: 'close button',
);

void main() {
  group('Dünden kalanlar (ROADMAP 1.7.6)', () {
    testWidgets('opens by itself on the first visit of the day', (
      tester,
    ) async {
      final (app, _) = await openCarryover(tester);
      expect(app.topLocation, '/carryover');
      expect(find.text('Dünden kalanlar'), findsOneWidget);
      expect(find.text('Eski iş'), findsOneWidget);
      expect(find.text('Dünkü iş'), findsOneWidget);
      // The oldest plan comes first, with its day.
      expect(
        tester.getTopLeft(find.text('Eski iş')).dy,
        lessThan(tester.getTopLeft(find.text('Dünkü iş')).dy),
      );
      expect(find.text('29 Kasım için planlanmıştı'), findsOneWidget);
      expect(find.text('30 Kasım için planlanmıştı'), findsOneWidget);
      expect(find.text('Hepsini devret'), findsOneWidget);
    });

    testWidgets('closing it leaves a banner on Bugün', (tester) async {
      final (app, _) = await openCarryover(tester);
      await tester.tap(closeButton().first);
      await tester.pumpAndSettle();
      expect(app.topLocation, '/today');
      expect(find.text('Dünden kalanlar (2)'), findsOneWidget);
      await tester.tap(find.text('Dünden kalanlar (2)'));
      await tester.pumpAndSettle();
      expect(app.topLocation, '/carryover');
    });

    testWidgets('Devret plans the task for today, without counting it', (
      tester,
    ) async {
      final (app, ids) = await openCarryover(tester);
      await tester.tap(find.text('Devret').first);
      await tester.pumpAndSettle();
      expect(find.text('Eski iş'), findsNothing);
      expect(find.text('Bugüne devredildi'), findsOneWidget);
      final task = (await app.app.run(() => app.tasks.get(ids.first)))!;
      expect(task.plannedDate, testDay);
      expect(task.postponeCount, 0);
      // Geri al puts the old plan back.
      await tester.tap(find.text('Geri al'));
      await tester.pumpAndSettle();
      expect(find.text('Eski iş'), findsOneWidget);
      expect(
        (await app.app.run(() => app.tasks.get(ids.first)))!.plannedDate,
        testDay.addDays(-2),
      );
    });

    testWidgets('Ertele plans a chosen day and counts the postponement', (
      tester,
    ) async {
      final (app, ids) = await openCarryover(tester);
      await tester.tap(find.text('Ertele').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Yarın'));
      await tester.pumpAndSettle();
      expect(find.text('Eski iş'), findsNothing);
      final task = (await app.app.run(() => app.tasks.get(ids.first)))!;
      expect(task.plannedDate, testDay.addDays(1));
      expect(task.postponeCount, 1);
    });

    testWidgets('Bırak removes the planned day', (tester) async {
      final (app, ids) = await openCarryover(tester);
      await tester.tap(find.text('Bırak').first);
      await tester.pumpAndSettle();
      expect(find.text('Plan kaldırıldı'), findsOneWidget);
      final task = (await app.app.run(() => app.tasks.get(ids.first)))!;
      expect(task.plannedDate, isNull);
      expect(task.postponeCount, 0);
    });

    testWidgets('Hepsini devret carries every task and settles the day', (
      tester,
    ) async {
      final (app, ids) = await openCarryover(tester);
      await tester.tap(find.text('Hepsini devret'));
      await tester.pumpAndSettle();
      expect(find.text('Dünden kalan iş yok'), findsOneWidget);
      expect(find.text('2 iş bugüne devredildi'), findsOneWidget);
      for (final id in ids) {
        expect(
          (await app.app.run(() => app.tasks.get(id)))!.plannedDate,
          testDay,
        );
      }
      // The day is recorded as settled.
      final plan = await app.app.run(
        () => app.app.container.read(dayPlanRepositoryProvider).get(testDay),
      );
      expect(plan!.carryoverResolved, isTrue);
      // Back on Bugün there is no banner and both tasks are listed.
      await tester.tap(closeButton().first);
      await tester.pumpAndSettle();
      expect(find.textContaining('Dünden kalanlar'), findsNothing);
      expect(find.text('Eski iş'), findsOneWidget);
      expect(find.text('Dünkü iş'), findsOneWidget);
    });

    testWidgets('settled once the last task is handled; no auto-open again', (
      tester,
    ) async {
      final (app, _) = await openCarryover(tester, titles: const ['Tek iş']);
      // One task: no "Hepsini devret".
      expect(find.text('Hepsini devret'), findsNothing);
      await tester.tap(find.text('Bırak'));
      await tester.pumpAndSettle();
      expect(find.text('Dünden kalan iş yok'), findsOneWidget);
      final plan = await app.app.run(
        () => app.app.container.read(dayPlanRepositoryProvider).get(testDay),
      );
      expect(plan!.carryoverResolved, isTrue);
    });

    testWidgets('a day without left-overs has no banner and no screen', (
      tester,
    ) async {
      final (app, _) = await openCarryover(tester, titles: const []);
      expect(app.topLocation, '/today');
      expect(find.textContaining('Dünden kalanlar'), findsNothing);
    });

    testWidgets('done and waiting tasks are not left over', (tester) async {
      final app = await TodayApp.open(
        tester,
        seed: (a) async {
          final done = await a.tasks.create(
            title: 'Bitmiş',
            plannedDate: testDay.addDays(-1),
          );
          await a.tasks.complete(done.id);
          final waiting = await a.tasks.create(
            title: 'Bekleyen',
            plannedDate: testDay.addDays(-1),
          );
          await a.tasks.setWaiting(waiting.id, waiting: true);
        },
      );
      expect(app.topLocation, '/today');
      expect(find.textContaining('Dünden kalanlar'), findsNothing);
    });
  });
}
