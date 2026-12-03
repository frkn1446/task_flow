import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/engines/recurrence/recurrence.dart';
import 'package:task_flow/core/engines/recurrence/recurrence_rule.dart';
import 'package:task_flow/core/ids/ids.dart';
import 'package:task_flow/features/locked_days/data/locked_day_repository.dart';
import 'package:task_flow/features/routines/data/routine_log_repository.dart';
import 'package:task_flow/features/routines/data/routine_pause_repository.dart';
import 'package:task_flow/features/routines/data/routine_repository.dart';
import 'package:task_flow/features/routines/domain/routine.dart';
import 'package:task_flow/features/today/data/day_close_service.dart';
import 'package:task_flow/features/today/data/day_plan_repository.dart';

import '../../support/harness.dart';

LogicalDate d(String text) => LogicalDate.parse(text);

void main() {
  late AppHarness harness;
  late RoutineRepository routines;
  late RoutineLogRepository logs;
  late RoutinePauseRepository pauses;
  late DayPlanRepository plans;
  late DayCloseService service;
  final today = d('2026-12-02');

  setUp(() {
    harness = AppHarness();
    final ids = UuidV7Generator(harness.clock);
    Future<String> device() async => 'device-1';
    routines = RoutineRepository(harness.db, harness.clock, ids, device);
    logs = RoutineLogRepository(harness.db, harness.clock, ids, device);
    pauses = RoutinePauseRepository(harness.db, harness.clock, ids, device);
    plans = DayPlanRepository(harness.db, harness.clock, ids, device);
    service = DayCloseService(
      routines,
      logs,
      pauses,
      plans,
      LockedDayRepository(harness.db, harness.clock, ids, device),
    );
  });

  Future<Routine> make(
    String title, {
    String start = '2026-11-28',
    bool carry = false,
    RecurrenceRule rule = const RecurrenceRule.daily(),
  }) => routines.create(
    title: title,
    kind: RoutineKind.single,
    startDate: d(start),
    carryOver: carry,
    rule: rule,
  );

  group('day plans (ROADMAP 1.7.5)', () {
    test('records closed days and the settled carry-over', () async {
      expect(await plans.get(today), isNull);
      await plans.markClosed([d('2026-12-01'), d('2026-11-30')]);
      await plans.markCarryoverResolved(today);
      expect((await plans.get(d('2026-12-01')))!.isClosed, isTrue);
      expect((await plans.get(d('2026-12-01')))!.carryoverResolved, isFalse);
      final settled = (await plans.get(today))!;
      expect(settled.carryoverResolved, isTrue);
      expect(settled.isClosed, isFalse);
      expect(settled.plannedAt, isNull);
      expect(settled.availableMinOverride, isNull);
      expect(await plans.closedDays(d('2026-11-01'), today), {
        d('2026-11-30'),
        d('2026-12-01'),
      });
      expect(await plans.closedDays(d('2026-12-01'), d('2026-12-01')), {
        d('2026-12-01'),
      });
    });

    test(
      'stamping a day again keeps its first time and adds the other',
      () async {
        await plans.markClosed([today]);
        final first = (await plans.get(today))!.closedAt;
        harness.clock.advance(const Duration(hours: 1));
        await plans.markClosed([today]);
        await plans.markCarryoverResolved(today);
        final plan = (await plans.get(today))!;
        expect(plan.closedAt, first);
        expect(plan.carryoverResolved, isTrue);
        expect(await plans.closedDays(today, today), {today});
      },
    );

    test('watching a day follows its state', () async {
      final stream = plans.watch(today);
      final states = <bool>[];
      final sub = stream.listen((p) => states.add(p?.isClosed ?? false));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      await plans.markClosed([today]);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      await sub.cancel();
      expect(states, [false, true]);
    });
  });

  group('the closing run (ENGINES §11)', () {
    test('writes missed for due days without a result, once', () async {
      final r = await make('Su iç');
      await logs.setOutcome(r.id, d('2026-12-01'), RoutineOutcome.done);
      final days = await service.run(today);
      expect(days, [
        d('2026-11-28'),
        d('2026-11-29'),
        d('2026-11-30'),
        d('2026-12-01'),
      ]);
      for (final day in ['2026-11-28', '2026-11-29', '2026-11-30']) {
        expect(
          (await logs.get(r.id, d(day)))!.outcome,
          RoutineOutcome.missed,
          reason: day,
        );
      }
      expect(
        (await logs.get(r.id, d('2026-12-01')))!.outcome,
        RoutineOutcome.done,
      );
      // Today stays open.
      expect(await logs.get(r.id, today), isNull);
      // The second run has nothing to do.
      expect(await service.run(today), isEmpty);
      expect(
        await plans.closedDays(d('2026-11-28'), d('2026-12-01')),
        hasLength(4),
      );
    });

    test('a routine added later is not blamed for days before it', () async {
      await make('Eski', start: '2026-11-30');
      await service.run(today);
      final later = await make('Yeni', start: today.toIso());
      final days = await service.run(today.addDays(1));
      expect(days, [today]);
      expect(await logs.get(later.id, today), isNotNull);
    });

    test(
      'carry-over, paused and switched-off routines are left alone',
      () async {
        final carry = await make('Devreden', carry: true);
        final paused = await make('Duraklatılmış');
        final off = await make('Kapalı');
        await routines.setActive(off.id, active: false);
        await pauses.add(
          startDate: d('2026-11-28'),
          endDate: d('2026-12-01'),
          today: today,
          routineId: paused.id,
        );
        await service.run(today);
        for (final r in [carry, paused, off]) {
          expect(
            await logs.get(r.id, d('2026-11-30')),
            isNull,
            reason: r.title,
          );
        }
      },
    );

    test('nothing happens without routines, days still count later', () async {
      expect(await service.run(today), isEmpty);
      expect(await plans.closedDays(d('2026-11-01'), today), isEmpty);
    });

    test('goes back at most 14 days', () async {
      final r = await make('Eski rutin', start: '2026-10-01');
      await service.run(today);
      expect(await logs.get(r.id, d('2026-11-17')), isNull);
      expect(await logs.get(r.id, d('2026-11-18')), isNotNull);
    });

    test('only days the rule schedules get a missed result', () async {
      final r = await make('Pazartesi', rule: RecurrenceRule.weekly([1]));
      await service.run(today);
      expect(
        (await logs.get(r.id, d('2026-11-30')))!.outcome,
        RoutineOutcome.missed,
      );
      expect(await logs.get(r.id, d('2026-11-29')), isNull);
    });
  });
}
