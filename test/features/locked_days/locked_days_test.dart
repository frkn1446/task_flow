import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/core/ids/ids.dart';
import 'package:task_flow/features/locked_days/data/locked_day_repository.dart';
import 'package:task_flow/features/locked_days/presentation/locked_day_providers.dart';
import 'package:task_flow/features/routines/domain/routine.dart';

import '../../support/harness.dart';
import '../today/today_support.dart';

void main() {
  group('repository (ROADMAP 2.2.1)', () {
    late LockedDayRepository repo;

    setUp(() {
      final h = AppHarness();
      repo = LockedDayRepository(
        h.db,
        h.clock,
        UuidV7Generator(h.clock),
        () async => 'd',
      );
    });

    test('add, list in order, remove', () async {
      final b = await repo.add(
        start: testDay.addDays(5),
        end: testDay.addDays(7),
        full: true,
        today: testDay,
        note: '  tatil ',
      );
      final a = await repo.add(
        start: testDay,
        end: testDay,
        full: false,
        availableMin: 120,
        today: testDay,
      );
      expect(b.note, 'tatil');
      expect(a.availableMin, 120);
      expect([for (final l in await repo.getAll()) l.id], [a.id, b.id]);
      expect((await repo.watchAll().first).length, 2);
      await repo.remove(b.id);
      expect((await repo.getAll()).single.id, a.id);
    });

    test('too old, empty range and a reduced day without minutes fail', () {
      expect(
        repo.add(
          start: testDay.addDays(-8),
          end: testDay,
          full: true,
          today: testDay,
        ),
        throwsArgumentError,
      );
      expect(
        repo.add(
          start: testDay.addDays(2),
          end: testDay,
          full: true,
          today: testDay,
        ),
        throwsArgumentError,
      );
      expect(
        repo.add(start: testDay, end: testDay, full: false, today: testDay),
        throwsArgumentError,
      );
      expect(
        repo
            .add(
              start: testDay.addDays(-7),
              end: testDay,
              full: true,
              today: testDay,
            )
            .then((l) => l.full),
        completion(isTrue),
      );
    });
  });

  group('screens and engines (ROADMAP 2.2.2–2.2.5)', () {
    testWidgets('a three-day lock: routines stop, list shows it', (
      tester,
    ) async {
      final app = await TodayApp.open(
        tester,
        seed: (a) async {
          await a.routines.create(
            title: 'Su iç',
            kind: RoutineKind.single,
            startDate: testDay.addDays(-5),
          );
          await a.app.container
              .read(lockedDayRepositoryProvider)
              .add(
                start: testDay,
                end: testDay.addDays(2),
                full: true,
                today: testDay,
              );
        },
      );
      expect(find.text('Su iç'), findsNothing);
      expect(find.byKey(const ValueKey('budget-line')), findsNothing);
      app.app.router.go('/locked-days');
      await tester.pumpAndSettle();
      expect(find.text('Tam gün'), findsOneWidget);
      await tester.tap(find.text('Kilidi kaldır'));
      await tester.pumpAndSettle();
      expect(find.text('Kilitli gün yok'), findsOneWidget);
      app.app.router.go('/today');
      await tester.pumpAndSettle();
      expect(find.text('Su iç'), findsOneWidget);
    });

    testWidgets('a reduced day limits what fits', (tester) async {
      await TodayApp.open(
        tester,
        seed: (a) async {
          await a.app.container
              .read(lockedDayRepositoryProvider)
              .add(
                start: testDay,
                end: testDay,
                full: false,
                availableMin: 120,
                today: testDay,
              );
          await a.tasks.create(
            title: 'Uzun iş',
            estimateMin: 150,
            plannedDate: testDay,
          );
        },
      );
      expect(find.text('Bugüne 30 dk fazla'), findsOneWidget);
    });

    testWidgets('a project deadline on a locked day warns', (tester) async {
      final app = await TodayApp.open(
        tester,
        seed: (a) async {
          await a.app.container
              .read(lockedDayRepositoryProvider)
              .add(
                start: testDay.addDays(3),
                end: testDay.addDays(4),
                full: true,
                today: testDay,
              );
          final p = await a.app.repo.create(
            name: 'Tez',
            deadline: testDay.addDays(4),
          );
          await a.tasks.create(title: 'x', projectId: p.id);
        },
      );
      final p = await app.app.byName('Tez');
      app.app.router.go('/projects/${p.id}');
      await tester.pumpAndSettle();
      expect(find.textContaining('kilitli bir güne denk'), findsOneWidget);
    });

    testWidgets('Ayarlar → Kilitli günler opens the screen', (tester) async {
      final app = await TodayApp.open(
        tester,
        location: '/settings/advanced',
        size: const Size(400, 7000),
      );
      await tester.tap(find.text('Kilitli günler'));
      await tester.pumpAndSettle();
      expect(app.topLocation, '/locked-days');
      expect(find.text('Kilitli gün yok'), findsOneWidget);
    });
  });
}
