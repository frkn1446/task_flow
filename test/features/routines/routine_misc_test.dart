import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/engines/recurrence/recurrence.dart';
import 'package:task_flow/core/engines/recurrence/recurrence_rule.dart';
import 'package:task_flow/core/ids/ids.dart';
import 'package:task_flow/features/routines/data/routine_from_payload.dart';
import 'package:task_flow/features/routines/data/routine_log_repository.dart';
import 'package:task_flow/features/routines/data/routine_pause_repository.dart';
import 'package:task_flow/features/routines/data/routine_pause_service.dart';
import 'package:task_flow/features/routines/data/routine_repository.dart';
import 'package:task_flow/features/routines/domain/project_payload.dart';
import 'package:task_flow/features/routines/domain/routine.dart';
import 'package:task_flow/features/routines/domain/routine_payload.dart';
import 'package:task_flow/features/routines/presentation/form/routine_rule_editor.dart';
import 'package:task_flow/features/routines/presentation/routine_labels.dart';
import 'package:task_flow/features/routines/presentation/run/run_clock.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

import '../../support/harness.dart';

LogicalDate d(String text) => LogicalDate.parse(text);

void main() {
  group('clock text', () {
    test('format and parse', () {
      expect(formatClock(0), '00:00');
      expect(formatClock(450), '07:30');
      expect(formatClock(23 * 60 + 59), '23:59');
      expect(parseClock('07:30'), 450);
      expect(parseClock(' 7:05 '), 425);
      expect(parseClock('7.05'), 425);
      expect(parseClock('24:00'), isNull);
      expect(parseClock('07:60'), isNull);
      expect(parseClock('7'), isNull);
      expect(parseClock('abc'), isNull);
    });

    test('the run clock goes negative after the time', () {
      expect(formatRunClock(300), '5:00');
      expect(formatRunClock(65), '1:05');
      expect(formatRunClock(0), '0:00');
      expect(formatRunClock(-5), '-0:05');
      expect(formatRunClock(-125), '-2:05');
    });
  });

  group('labels', () {
    late AppLocalizations l10n;
    setUp(
      () async =>
          l10n = await AppLocalizations.delegate.load(const Locale('tr')),
    );

    test('rule summaries', () {
      expect(l10n.ruleSummary(const RecurrenceRule.daily()), 'Her gün');
      expect(l10n.ruleSummary(const RecurrenceRule.weekdays()), 'Hafta içi');
      expect(l10n.ruleSummary(const RecurrenceRule.weekends()), 'Hafta sonu');
      expect(
        l10n.ruleSummary(RecurrenceRule.weekly([5, 1, 3])),
        'Pzt, Çar, Cum',
      );
      expect(l10n.ruleSummary(RecurrenceRule.everyNDays(3)), '3 günde bir');
      expect(
        l10n.ruleSummary(RecurrenceRule.monthlyDay(5)),
        'Her ayın 5. günü',
      );
      expect(
        l10n.ruleSummary(RecurrenceRule.monthlyDay(31)),
        'Her ayın son günü',
      );
      expect(l10n.ruleSummary(RecurrenceRule.timesPerWeek(3)), 'Haftada 3 kez');
    });

    test('step lengths', () {
      expect(l10n.stepDurationText(30), '30 sn');
      expect(l10n.stepDurationText(300), '5 dk');
      expect(l10n.stepDurationText(90), '1 dk 30 sn');
    });

    test('every enum has a text', () {
      for (final kind in RoutineKind.values) {
        expect(l10n.kindTitle(kind), isNotEmpty);
        expect(l10n.kindHint(kind), isNotEmpty);
      }
      for (final part in DayPart.values) {
        expect(l10n.dayPartTitle(part), isNotEmpty);
      }
      for (final mode in TimeMode.values) {
        expect(l10n.timeModeTitle(mode), isNotEmpty);
      }
      for (final mode in AdvanceMode.values) {
        expect(l10n.advanceTitle(mode), isNotEmpty);
      }
      for (final type in RuleType.values) {
        expect(l10n.ruleTypeTitle(type), isNotEmpty);
      }
    });

    test('time text of a routine', () {
      Routine r({TimeMode mode = TimeMode.none, DayPart? part, int? exact}) =>
          Routine(
            id: 'r',
            title: 'r',
            kind: RoutineKind.single,
            rule: const RecurrenceRule.daily(),
            startDate: d('2026-01-01'),
            sortKey: 'a',
            createdAt: DateTime.utc(2026),
            updatedAt: DateTime.utc(2026),
            timeMode: mode,
            dayPart: part,
            exactTime: exact,
          );
      expect(l10n.routineTimeText(r()), isNull);
      expect(
        l10n.routineTimeText(r(mode: TimeMode.dayPart, part: DayPart.noon)),
        'Öğle',
      );
      expect(l10n.routineTimeText(r(mode: TimeMode.dayPart)), isNull);
      expect(
        l10n.routineTimeText(r(mode: TimeMode.exact, exact: 450)),
        '07:30',
      );
      expect(l10n.routineTimeText(r(mode: TimeMode.exact)), isNull);
    });
  });

  group('RuleDraft', () {
    test('starts from a rule and turns back into one', () {
      for (final rule in [
        const RecurrenceRule.daily(),
        const RecurrenceRule.weekdays(),
        const RecurrenceRule.weekends(),
        RecurrenceRule.weekly([2, 4]),
        RecurrenceRule.everyNDays(5),
        RecurrenceRule.monthlyDay(12),
        RecurrenceRule.timesPerWeek(4),
      ]) {
        final draft = RuleDraft(rule);
        expect(draft.isValid, isTrue);
        expect(draft.toRule(), rule);
        draft.dispose();
      }
    });

    test('invalid numbers and an empty weekday set give no rule', () {
      final draft = RuleDraft(const RecurrenceRule.daily());
      addTearDown(draft.dispose);
      draft
        ..type = RuleType.everyNDays
        ..every.text = '0';
      expect(draft.everyValid, isFalse);
      expect(draft.toRule(), isNull);
      draft
        ..type = RuleType.monthlyDay
        ..monthDay.text = '32';
      expect(draft.monthDayValid, isFalse);
      expect(draft.toRule(), isNull);
      draft
        ..type = RuleType.timesPerWeek
        ..count.text = '8';
      expect(draft.countValid, isFalse);
      expect(draft.toRule(), isNull);
      draft.type = RuleType.weekly;
      expect(draft.toRule(), isNull);
      draft.days.add(3);
      expect(draft.toRule(), RecurrenceRule.weekly([3]));
    });
  });

  group('payloads', () {
    test('a routine payload round-trips', () {
      final payload = RoutinePayload(
        title: 'Sabah',
        kind: RoutineKind.workout,
        rule: RecurrenceRule.weekly([1, 3]),
        emoji: 'x',
        color: 2,
        notes: 'n',
        estimateMin: 5,
        priority: 2,
        timeMode: TimeMode.dayPart,
        dayPart: DayPart.morning,
        exactTime: 10,
        advanceMode: AdvanceMode.auto,
        carryOver: true,
        continueOnLocked: true,
        remind: true,
        steps: const [
          StepPayload(
            title: 'Squat',
            durationSec: 60,
            weekdayMask: 5,
            sets: 3,
            reps: 10,
            weight: 20.5,
            restSec: 30,
          ),
          StepPayload(title: 'Isınma'),
        ],
      );
      final back = RoutinePayload.fromJson(payload.toJson());
      expect(back.toJson(), payload.toJson());
      expect(back.steps.first.weight, 20.5);
      expect(back.steps.last.weekdayMask, 127);
      expect(back.rule, RecurrenceRule.weekly([1, 3]));
    });

    test('a minimal routine payload takes the defaults', () {
      final back = RoutinePayload.fromJson({
        'title': 'A',
        'kind': 'single',
        'rule': {'type': 'daily'},
      });
      expect(back.timeMode, TimeMode.none);
      expect(back.advanceMode, AdvanceMode.manual);
      expect(back.carryOver, isFalse);
      expect(back.steps, isEmpty);
    });

    test('a bad routine payload is a FormatException', () {
      expect(() => RoutinePayload.fromJson({}), throwsFormatException);
      expect(
        () => RoutinePayload.fromJson({
          'title': 'A',
          'kind': 'nope',
          'rule': {'type': 'daily'},
        }),
        throwsFormatException,
      );
      expect(
        () => RoutinePayload.fromJson({
          'title': 'A',
          'kind': 'single',
          'rule': {'type': 'yearly'},
        }),
        throwsFormatException,
      );
    });

    test('a project payload round-trips and rejects bad data', () {
      const payload = ProjectPayload(
        name: 'Ev',
        type: 'pool',
        poolPick: 'random',
        tasks: [
          TaskPayload(title: 'Boya', estimateMin: 90, priority: 1, notes: 'n'),
          TaskPayload(title: 'Süpür'),
        ],
      );
      final back = ProjectPayload.fromJson(payload.toJson());
      expect(back.toJson(), payload.toJson());
      expect(back.tasks.first.estimateMin, 90);
      expect(back.tasks.last.priority, isNull);
      expect(
        ProjectPayload.fromJson({'name': 'A', 'type': 'x'}).tasks,
        isEmpty,
      );
      expect(() => ProjectPayload.fromJson({}), throwsFormatException);
    });
  });

  group('services', () {
    late AppHarness harness;
    late RoutineRepository repo;
    late RoutineLogRepository logs;
    late RoutinePauseRepository pauses;
    final today = d('2026-12-02');

    setUp(() {
      harness = AppHarness();
      final ids = UuidV7Generator(harness.clock);
      Future<String> device() async => 'd';
      repo = RoutineRepository(harness.db, harness.clock, ids, device);
      logs = RoutineLogRepository(harness.db, harness.clock, ids, device);
      pauses = RoutinePauseRepository(harness.db, harness.clock, ids, device);
    });

    test('a template payload becomes a routine with its steps', () async {
      final routine = await createRoutineFromPayload(
        repo,
        RoutinePayload(
          title: 'Spor',
          kind: RoutineKind.workout,
          rule: RecurrenceRule.weekly([1]),
          estimateMin: 9,
          steps: const [StepPayload(title: 'Squat', sets: 3)],
        ),
        startDate: today,
      );
      expect(routine.estimateMin, isNull); // taken from the steps
      expect((await repo.getSteps(routine.id)).single.sets, 3);
      final single = await createRoutineFromPayload(
        repo,
        const RoutinePayload(
          title: 'Hap',
          kind: RoutineKind.single,
          rule: RecurrenceRule.daily(),
          estimateMin: 2,
          steps: [StepPayload(title: 'yok sayılır')],
        ),
        startDate: today,
      );
      expect(single.estimateMin, 2);
      expect(await repo.getSteps(single.id), isEmpty);
    });

    test('a pause over missed days makes them neutral again', () async {
      final a = await repo.create(
        title: 'A',
        kind: RoutineKind.single,
        startDate: today.addDays(-20),
      );
      final b = await repo.create(
        title: 'B',
        kind: RoutineKind.single,
        startDate: today.addDays(-20),
      );
      for (final r in [a, b]) {
        await logs.setOutcome(r.id, today.addDays(-3), RoutineOutcome.missed);
        await logs.setOutcome(r.id, today.addDays(-1), RoutineOutcome.done);
      }
      final service = RoutinePauseService(pauses, logs);
      // Pause only A, from three days ago to today.
      await service.pause(
        startDate: today.addDays(-3),
        endDate: today,
        today: today,
        routineId: a.id,
      );
      expect(await logs.get(a.id, today.addDays(-3)), isNull);
      expect(
        (await logs.get(a.id, today.addDays(-1)))!.outcome,
        RoutineOutcome.done,
      );
      // B keeps its missed day.
      expect(
        (await logs.get(b.id, today.addDays(-3)))!.outcome,
        RoutineOutcome.missed,
      );
      // Pausing everyone from now on touches nothing in the past.
      await service.pause(
        startDate: today,
        endDate: today.addDays(2),
        today: today,
      );
      expect(
        (await logs.get(b.id, today.addDays(-3)))!.outcome,
        RoutineOutcome.missed,
      );
      // An all-routines pause over the past neutralises B as well.
      await service.pause(
        startDate: today.addDays(-5),
        endDate: today.addDays(-2),
        today: today,
      );
      expect(await logs.get(b.id, today.addDays(-3)), isNull);
      expect(
        await logs.clearMissed(from: today.addDays(-9), to: today),
        isEmpty,
      );
    });

    test(
      'undoing a pause removes it and brings the missed days back',
      () async {
        final a = await repo.create(
          title: 'A',
          kind: RoutineKind.single,
          startDate: today.addDays(-20),
        );
        await logs.setOutcome(a.id, today.addDays(-3), RoutineOutcome.missed);
        await logs.setOutcome(a.id, today.addDays(-2), RoutineOutcome.missed);
        final service = RoutinePauseService(pauses, logs);
        final result = await service.pause(
          startDate: today.addDays(-3),
          endDate: today,
          today: today,
          routineId: a.id,
        );
        expect(result.clearedLogIds, hasLength(2));
        expect(await logs.get(a.id, today.addDays(-3)), isNull);
        expect(await pauses.getAll(), hasLength(1));

        // A day closed again in the meantime is not overwritten.
        await logs.setOutcome(a.id, today.addDays(-2), RoutineOutcome.done);
        await service.undo(result);
        expect(await pauses.getAll(), isEmpty);
        expect(
          (await logs.get(a.id, today.addDays(-3)))!.outcome,
          RoutineOutcome.missed,
        );
        expect(
          (await logs.get(a.id, today.addDays(-2)))!.outcome,
          RoutineOutcome.done,
        );
      },
    );

    test('undoing a forward pause only removes the pause', () async {
      final service = RoutinePauseService(pauses, logs);
      final result = await service.pause(
        startDate: today,
        endDate: today.addDays(2),
        today: today,
      );
      expect(result.clearedLogIds, isEmpty);
      await service.undo(result);
      expect(await pauses.getAll(), isEmpty);
    });

    test('the service keeps the back limit of the repository', () async {
      final service = RoutinePauseService(pauses, logs);
      await expectLater(
        service.pause(
          startDate: today.addDays(-8),
          endDate: today,
          today: today,
        ),
        throwsArgumentError,
      );
    });
  });
}
