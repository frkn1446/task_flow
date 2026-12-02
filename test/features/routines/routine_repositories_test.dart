import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/engines/recurrence/recurrence.dart';
import 'package:task_flow/core/engines/recurrence/recurrence_rule.dart';
import 'package:task_flow/core/ids/ids.dart';
import 'package:task_flow/features/routines/data/routine_log_repository.dart';
import 'package:task_flow/features/routines/data/routine_pause_repository.dart';
import 'package:task_flow/features/routines/data/routine_repository.dart';
import 'package:task_flow/features/routines/data/template_repository.dart';
import 'package:task_flow/features/routines/domain/routine.dart';
import 'package:task_flow/features/routines/domain/routine_log.dart';
import 'package:task_flow/features/routines/domain/routine_step.dart';
import 'package:task_flow/features/routines/domain/routine_template.dart';

import '../../support/harness.dart';

LogicalDate d(String text) => LogicalDate.parse(text);

void main() {
  late AppHarness harness;
  late RoutineRepository repo;
  late RoutineLogRepository logs;
  late RoutinePauseRepository pauses;
  late TemplateRepository templates;
  final today = d('2026-12-02');

  setUp(() {
    harness = AppHarness();
    final ids = UuidV7Generator(harness.clock);
    Future<String> device() async => 'device-1';
    repo = RoutineRepository(harness.db, harness.clock, ids, device);
    logs = RoutineLogRepository(harness.db, harness.clock, ids, device);
    pauses = RoutinePauseRepository(harness.db, harness.clock, ids, device);
    templates = TemplateRepository(harness.db, harness.clock, ids, device);
  });

  Future<Routine> make(String title, {RoutineKind kind = RoutineKind.single}) =>
      repo.create(title: title, kind: kind, startDate: today);

  group('routines (ROADMAP 1.5.2)', () {
    test('only a title and kind are needed; defaults fill the rest', () async {
      final routine = await make('Su iç');
      expect(routine.title, 'Su iç');
      expect(routine.kind, RoutineKind.single);
      expect(routine.rule, const RecurrenceRule.daily());
      expect(routine.startDate, today);
      expect(routine.timeMode, TimeMode.none);
      expect(routine.advanceMode, AdvanceMode.manual);
      expect(routine.active, isTrue);
      expect(routine.carryOver, isFalse);
      expect(isUuidV7(routine.id), isTrue);
      expect(routine.schedule.rule, routine.rule);
      expect(routine.schedule.startDate, today);
    });

    test('keeps every field and appends in order', () async {
      final a = await repo.create(
        title: '  Kira  ',
        kind: RoutineKind.check,
        startDate: today,
        rule: RecurrenceRule.monthlyDay(1),
        notes: ' not ',
        emoji: '🏠',
        color: 3,
        projectId: 'p1',
        estimateMin: 5,
        priority: 2,
        endDate: d('2027-12-31'),
        timeMode: TimeMode.dayPart,
        dayPart: DayPart.evening,
        advanceMode: AdvanceMode.auto,
        carryOver: true,
        continueOnLocked: true,
        remind: true,
      );
      final b = await make('İkinci');
      expect(a.title, 'Kira');
      expect(a.notes, 'not');
      expect(a.rule, RecurrenceRule.monthlyDay(1));
      expect(a.projectId, 'p1');
      expect(a.dayPart, DayPart.evening);
      expect(a.carryOver && a.continueOnLocked && a.remind, isTrue);
      expect(a.endDate, d('2027-12-31'));
      expect(a.sortKey.compareTo(b.sortKey), lessThan(0));
      expect((await repo.getAll()).map((r) => r.title), ['Kira', 'İkinci']);
      expect(await repo.watchAll().first, hasLength(2));
    });

    test('exact time is kept, the day part cleared', () async {
      final r = await repo.create(
        title: 'Hap',
        kind: RoutineKind.single,
        startDate: today,
        timeMode: TimeMode.exact,
        exactTime: 450,
        dayPart: DayPart.morning,
      );
      expect(r.exactTime, 450);
      expect(r.dayPart, isNull);
    });

    test('invalid input is rejected', () async {
      Future<Routine> create({
        String title = 'x',
        LogicalDate? end,
        int? estimate,
        int? priority,
        TimeMode mode = TimeMode.none,
        DayPart? part,
        int? exact,
      }) => repo.create(
        title: title,
        kind: RoutineKind.single,
        startDate: today,
        endDate: end,
        estimateMin: estimate,
        priority: priority,
        timeMode: mode,
        dayPart: part,
        exactTime: exact,
      );
      await expectLater(create(title: '  '), throwsArgumentError);
      await expectLater(create(end: d('2026-12-01')), throwsArgumentError);
      await expectLater(create(estimate: 0), throwsArgumentError);
      await expectLater(create(priority: 5), throwsArgumentError);
      await expectLater(create(priority: 0), throwsArgumentError);
      await expectLater(create(mode: TimeMode.dayPart), throwsArgumentError);
      await expectLater(create(mode: TimeMode.exact), throwsArgumentError);
      await expectLater(
        create(mode: TimeMode.exact, exact: 1440),
        throwsArgumentError,
      );
      await expectLater(
        create(mode: TimeMode.exact, exact: -1),
        throwsArgumentError,
      );
    });

    test('update saves the editable fields', () async {
      final r = await make('Eski');
      await repo.update(
        r.copyWith(
          title: 'Yeni',
          rule: RecurrenceRule.weekly([1, 3]),
          active: false,
          endDate: d('2027-01-01'),
          notes: ' ',
        ),
      );
      final back = (await repo.get(r.id))!;
      expect(back.title, 'Yeni');
      expect(back.rule, RecurrenceRule.weekly([1, 3]));
      expect(back.active, isFalse);
      expect(back.endDate, d('2027-01-01'));
      expect(back.notes, isNull);
      expect(back.sortKey, r.sortKey);
      await expectLater(
        repo.update(r.copyWith(id: 'missing')),
        throwsStateError,
      );
      await expectLater(
        repo.update(r.copyWith(title: '')),
        throwsArgumentError,
      );
    });

    test('setActive switches a routine off and on', () async {
      final r = await make('Aç/kapa');
      await repo.setActive(r.id, active: false);
      expect((await repo.get(r.id))!.active, isFalse);
      await repo.setActive(r.id, active: true);
      expect((await repo.get(r.id))!.active, isTrue);
    });

    test('soft delete hides, restore brings it back', () async {
      final r = await make('Sil');
      await repo.softDelete(r.id);
      expect(await repo.get(r.id), isNull);
      expect(await repo.getAll(), isEmpty);
      expect((await repo.getDeleted()).single.id, r.id);
      await repo.restore(r.id);
      expect((await repo.get(r.id))!.title, 'Sil');
      expect(await repo.getDeleted(), isEmpty);
      await repo.softDelete(r.id);
      await expectLater(repo.softDelete(r.id), throwsStateError);
    });
  });

  group('steps', () {
    late Routine chain;
    setUp(() async => chain = await make('Sabah', kind: RoutineKind.chain));

    test('are added in order with defaults', () async {
      final a = await repo.addStep(chain.id, title: ' Yüz yıka ');
      final b = await repo.addStep(
        chain.id,
        title: 'Diş',
        durationSec: 120,
        weekdayMask: 5,
        sets: 3,
        reps: 10,
        weight: 12.5,
        restSec: 30,
      );
      expect(a.title, 'Yüz yıka');
      expect(a.weekdayMask, allWeekdaysMask);
      expect(b.durationSec, 120);
      expect(b.weight, 12.5);
      expect((await repo.getSteps(chain.id)).map((s) => s.id), [a.id, b.id]);
      expect(await repo.watchSteps(chain.id).first, hasLength(2));
      final all = await repo.watchAllSteps().first;
      expect(all[chain.id], hasLength(2));
    });

    test('only chains and workouts have steps', () async {
      final single = await make('Tek');
      await expectLater(repo.addStep(single.id, title: 'x'), throwsStateError);
      await expectLater(repo.addStep('missing', title: 'x'), throwsStateError);
      final workout = await make('Spor', kind: RoutineKind.workout);
      expect((await repo.addStep(workout.id, title: 'Squat')).title, 'Squat');
    });

    test('invalid steps are rejected', () async {
      await expectLater(
        repo.addStep(chain.id, title: ' '),
        throwsArgumentError,
      );
      await expectLater(
        repo.addStep(chain.id, title: 'x', durationSec: 0),
        throwsArgumentError,
      );
      await expectLater(
        repo.addStep(chain.id, title: 'x', weekdayMask: 0),
        throwsArgumentError,
      );
      await expectLater(
        repo.addStep(chain.id, title: 'x', weekdayMask: 128),
        throwsArgumentError,
      );
    });

    test('update and delete', () async {
      final a = await repo.addStep(chain.id, title: 'A');
      await repo.updateStep(a.copyWith(title: 'A2', durationSec: 60));
      expect((await repo.getSteps(chain.id)).single.title, 'A2');
      await repo.deleteStep(a.id);
      expect(await repo.getSteps(chain.id), isEmpty);
      await expectLater(repo.deleteStep(a.id), throwsStateError);
      await expectLater(repo.updateStep(a), throwsStateError);
      await expectLater(
        repo.updateStep(a.copyWith(title: '')),
        throwsArgumentError,
      );
    });

    test('moveStep reorders and rebalances long keys', () async {
      final a = await repo.addStep(chain.id, title: 'A');
      final b = await repo.addStep(chain.id, title: 'B');
      final c = await repo.addStep(chain.id, title: 'C');
      await repo.moveStep(chain.id, c.id, beforeId: a.id);
      expect((await repo.getSteps(chain.id)).map((s) => s.title), [
        'C',
        'A',
        'B',
      ]);
      await repo.moveStep(chain.id, c.id, afterId: b.id);
      expect((await repo.getSteps(chain.id)).map((s) => s.title), [
        'A',
        'B',
        'C',
      ]);
      // Squeezing between the same two neighbours over and over grows the key
      // until the list is rebalanced; the order must survive.
      for (var i = 0; i < 60; i++) {
        await repo.moveStep(chain.id, c.id, afterId: a.id, beforeId: b.id);
        await repo.moveStep(chain.id, c.id, afterId: b.id);
        await repo.moveStep(chain.id, b.id, afterId: a.id, beforeId: c.id);
      }
      expect((await repo.getSteps(chain.id)).map((s) => s.title), [
        'A',
        'B',
        'C',
      ]);
    });

    test('deleting the routine keeps its steps', () async {
      await repo.addStep(chain.id, title: 'A');
      await repo.softDelete(chain.id);
      await repo.restore(chain.id);
      expect(await repo.getSteps(chain.id), hasLength(1));
    });
  });

  group('results', () {
    late Routine routine;
    setUp(() async => routine = await make('Hap'));

    test('setOutcome stores a result with a completion time', () async {
      final log = await logs.setOutcome(routine.id, today, RoutineOutcome.done);
      expect(log.outcome, RoutineOutcome.done);
      expect(log.date, today);
      expect(log.completedAt, isNotNull);
      expect(log.progress.isEmpty, isTrue);
      expect((await logs.get(routine.id, today))!.id, log.id);
    });

    test('skipped and missed have no completion time', () async {
      final skipped = await logs.setOutcome(
        routine.id,
        today,
        RoutineOutcome.skipped,
      );
      expect(skipped.completedAt, isNull);
      final notNeeded = await logs.setOutcome(
        routine.id,
        today.addDays(-1),
        RoutineOutcome.notNeeded,
      );
      expect(notNeeded.completedAt, isNotNull);
    });

    test('a second result for the day replaces the first', () async {
      final first = await logs.setOutcome(
        routine.id,
        today,
        RoutineOutcome.skipped,
      );
      final second = await logs.setOutcome(
        routine.id,
        today,
        RoutineOutcome.done,
      );
      expect(second.id, first.id);
      expect(second.outcome, RoutineOutcome.done);
      expect(
        await logs.getFor(routine.id, from: today.addDays(-5)),
        hasLength(1),
      );
    });

    test('clear reopens the day and a later result revives the row', () async {
      final first = await logs.setOutcome(
        routine.id,
        today,
        RoutineOutcome.done,
      );
      await logs.clear(routine.id, today);
      expect(await logs.get(routine.id, today), isNull);
      await logs.clear(routine.id, today); // nothing to clear: no error
      final again = await logs.setOutcome(
        routine.id,
        today,
        RoutineOutcome.skipped,
      );
      expect(again.id, first.id);
      expect(again.outcome, RoutineOutcome.skipped);
    });

    test('step progress round-trips', () async {
      const progress = StepProgress(
        done: ['s1'],
        skipped: ['s2'],
        extras: [ExtraStep(id: 'x1', title: 'Ekstra', durationSec: 60)],
        durations: {'s1': 90},
      );
      await logs.setOutcome(
        routine.id,
        today,
        RoutineOutcome.done,
        progress: progress,
      );
      final back = (await logs.get(routine.id, today))!.progress;
      expect(back.done, ['s1']);
      expect(back.skipped, ['s2']);
      expect(back.extras.single.title, 'Ekstra');
      expect(back.extras.single.durationSec, 60);
      expect(back.durations, {'s1': 90});
      expect(back.isEmpty, isFalse);
      expect(back.copyWith(done: const []).done, isEmpty);
    });

    test('watchRange covers both ends only', () async {
      for (final day in [
        '2026-11-30',
        '2026-12-01',
        '2026-12-02',
        '2026-12-03',
      ]) {
        await logs.setOutcome(routine.id, d(day), RoutineOutcome.done);
      }
      final seen = await logs
          .watchRange(d('2026-12-01'), d('2026-12-02'))
          .first;
      expect(seen.map((l) => l.date.toIso()).toSet(), {
        '2026-12-01',
        '2026-12-02',
      });
    });
  });

  group('StepProgress', () {
    test('empty and parse edge cases', () {
      expect(StepProgress.parse(null).isEmpty, isTrue);
      expect(StepProgress.parse('').isEmpty, isTrue);
      expect(StepProgress.parse('{}').isEmpty, isTrue);
      expect(() => StepProgress.parse('[1]'), throwsFormatException);
      expect(const ExtraStep(id: 'a', title: 'b').toJson(), {
        'id': 'a',
        'title': 'b',
      });
      expect(
        StepProgress.parse(const StepProgress(skipped: ['a']).encode()).skipped,
        ['a'],
      );
    });

    test('outcome storage names round-trip', () {
      for (final outcome in RoutineOutcome.values) {
        expect(RoutineOutcomeStorage.fromStorage(outcome.storageName), outcome);
      }
      expect(
        () => RoutineOutcomeStorage.fromStorage('nope'),
        throwsFormatException,
      );
    });
  });

  group('pauses (ROADMAP 1.5.7 limits)', () {
    test('add keeps dates and note; one routine or all', () async {
      final routine = await make('Hap');
      final one = await pauses.add(
        routineId: routine.id,
        startDate: today,
        endDate: today.addDays(3),
        today: today,
        note: ' tatil ',
      );
      final all = await pauses.add(
        startDate: today,
        endDate: today,
        today: today,
        note: ' ',
      );
      expect(one.note, 'tatil');
      expect(one.isForAll, isFalse);
      expect(all.isForAll, isTrue);
      expect(all.note, isNull);
      expect(one.span.contains(today.addDays(2)), isTrue);
      expect(await pauses.watchAll().first, hasLength(2));
      expect(await pauses.getFor(routine.id), hasLength(2));
      expect(await pauses.getFor('other'), [all]);
    });

    test('going back is limited to seven days', () async {
      final ok = await pauses.add(
        startDate: today.addDays(-7),
        endDate: today,
        today: today,
      );
      expect(ok.startDate, today.addDays(-7));
      await expectLater(
        pauses.add(startDate: today.addDays(-8), endDate: today, today: today),
        throwsArgumentError,
      );
      await expectLater(
        pauses.add(startDate: today.addDays(2), endDate: today, today: today),
        throwsArgumentError,
      );
    });

    test('a pause far in the future is allowed; delete ends it', () async {
      final far = await pauses.add(
        startDate: today.addDays(100),
        endDate: today.addDays(120),
        today: today,
      );
      await pauses.delete(far.id);
      expect(await pauses.getAll(), isEmpty);
      await expectLater(pauses.delete(far.id), throwsStateError);
    });
  });

  group('templates', () {
    test('save, list by name, delete', () async {
      await templates.save(
        name: 'Zeta',
        kind: TemplateKind.routine,
        payload: {
          'title': 'Z',
          'steps': ['a', 'b'],
        },
      );
      final alpha = await templates.save(
        name: ' Alfa ',
        kind: TemplateKind.project,
        payload: {'name': 'A'},
      );
      expect(alpha.name, 'Alfa');
      expect(alpha.builtin, isFalse);
      final all = await templates.getAll();
      expect(all.map((t) => t.name), ['Alfa', 'Zeta']);
      expect(all.last.payload['steps'], ['a', 'b']);
      expect(await templates.watchAll().first, hasLength(2));
      await templates.delete(alpha.id);
      expect((await templates.getAll()).single.name, 'Zeta');
      await expectLater(templates.delete(alpha.id), throwsStateError);
      await expectLater(
        templates.save(name: ' ', kind: TemplateKind.routine, payload: {}),
        throwsArgumentError,
      );
    });
  });

  group('domain details', () {
    test('step weekday mask and kind helpers', () {
      const step = RoutineStep(
        id: 's',
        routineId: 'r',
        title: 't',
        sortKey: 'a0',
        weekdayMask: 1 | 64,
      );
      expect(step.appliesOn(1), isTrue);
      expect(step.appliesOn(2), isFalse);
      expect(step.appliesOn(7), isTrue);
      expect(RoutineKind.chain.hasSteps, isTrue);
      expect(RoutineKind.workout.hasSteps, isTrue);
      expect(RoutineKind.single.hasSteps, isFalse);
      expect(RoutineKind.check.hasSteps, isFalse);
    });

    test('unknown storage names throw', () {
      expect(() => RoutineKind.fromStorage('x'), throwsFormatException);
      expect(() => TimeMode.fromStorage('x'), throwsFormatException);
      expect(() => DayPart.fromStorage('x'), throwsFormatException);
      expect(() => AdvanceMode.fromStorage('x'), throwsFormatException);
      expect(() => TemplateKind.fromStorage('x'), throwsFormatException);
      for (final kind in RoutineKind.values) {
        expect(RoutineKind.fromStorage(kind.storageName), kind);
      }
      for (final m in TimeMode.values) {
        expect(TimeMode.fromStorage(m.storageName), m);
      }
      for (final p in DayPart.values) {
        expect(DayPart.fromStorage(p.storageName), p);
      }
      for (final a in AdvanceMode.values) {
        expect(AdvanceMode.fromStorage(a.storageName), a);
      }
      for (final k in TemplateKind.values) {
        expect(TemplateKind.fromStorage(k.storageName), k);
      }
    });
  });
}
