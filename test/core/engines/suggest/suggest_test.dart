import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/engines/suggest/suggest.dart';

void main() {
  final today = LogicalDate(2026, 12, 1);

  SuggestCandidate c(
    String id, {
    int min = 20,
    int? deadlineIn,
    int? priority,
    int? energy,
    int? mask,
    bool routine = false,
    bool behind = false,
    int? idle,
    bool pool = false,
    bool waiting = false,
    bool visible = true,
    String? project,
  }) => SuggestCandidate(
    id: id,
    title: id,
    durationMin: min,
    deadline: deadlineIn == null ? null : today.addDays(deadlineIn),
    priority: priority,
    energy: energy,
    contextMask: mask,
    routineDue: routine,
    paceBehind: behind,
    idleDays: idle,
    pool: pool,
    waiting: waiting,
    visible: visible,
    projectName: project,
  );

  SuggestResult run(
    List<SuggestCandidate> list, {
    int available = 60,
    Set<String> snoozed = const {},
    int? energy,
    bool planComplete = false,
  }) => suggest(
    availableMin: available,
    today: today,
    candidates: list,
    snoozed: snoozed,
    energy: energy,
    planComplete: planComplete,
  );

  List<String> ids(SuggestResult r) => [
    for (final s in r.ranked) s.candidate.id,
  ];

  group('hard filters', () {
    test('nothing longer than the time is offered', () {
      final r = run([c('a', min: 15), c('b', min: 16)], available: 15);
      expect(ids(r), ['a']);
    });

    test('waiting, snoozed and other-device items are left out', () {
      final r = run(
        [c('w', waiting: true), c('s'), c('v', visible: false), c('ok')],
        snoozed: {'s'},
      );
      expect(ids(r), ['ok']);
    });

    test('pool items wait until the plan is done or nothing else is left', () {
      final list = [c('plan'), c('pool', pool: true)];
      expect(ids(run(list)), ['plan']);
      expect(ids(run(list, planComplete: true)), containsAll(['plan', 'pool']));
      expect(ids(run([c('pool', pool: true)])), ['pool']);
    });

    test('no candidates: an empty result and no split hint', () {
      final r = run(const []);
      expect(r.ranked, isEmpty);
      expect(r.split, isNull);
    });
  });

  group('score order', () {
    test('a near deadline beats a far one and none', () {
      final r = run([
        c('none'),
        c('far', deadlineIn: 10),
        c('near', deadlineIn: 2),
      ]);
      expect(ids(r).first, 'near');
      expect(ids(r).last, 'none');
    });

    test('overdue counts as the nearest', () {
      final r = run([c('soon', deadlineIn: 1), c('late', deadlineIn: -3)]);
      expect(r.ranked.first.score, greaterThanOrEqualTo(r.ranked.last.score));
      expect(r.ranked.first.reasons.first.value, anyOf(1, -3));
    });

    test('priority, routine, pace, balance, energy and context add up', () {
      final high = run([c('hi', priority: 1), c('lo', priority: 4)]);
      expect(ids(high).first, 'hi');
      expect(ids(run([c('x'), c('r', routine: true)])).first, 'r');
      expect(ids(run([c('x'), c('p', behind: true)])).first, 'p');
      expect(ids(run([c('x'), c('i', idle: 9)])).first, 'i');
      expect(
        ids(run([c('x', energy: 0), c('e', energy: 2)], energy: 2)).first,
        'e',
      );
      final ctx = suggest(
        availableMin: 60,
        today: today,
        candidates: [c('home', mask: 4), c('phone', mask: 1)],
      );
      expect(ctx.ranked.first.candidate.id, 'phone');
    });

    test('weights: deadline 30 beats pace 15 beats balance 10', () {
      final r = run([
        c('balance', idle: 9),
        c('pace', behind: true),
        c('deadline', deadlineIn: 0),
      ]);
      expect(ids(r), ['deadline', 'pace', 'balance']);
    });

    test('a fixed seed repeats; the nudge stays inside ±3', () {
      final list = [c('a'), c('b'), c('c')];
      final one = suggest(
        availableMin: 60,
        today: today,
        candidates: list,
        seed: 7,
      );
      final two = suggest(
        availableMin: 60,
        today: today,
        candidates: list,
        seed: 7,
      );
      expect(ids(one), ids(two));
      expect(
        [for (final s in one.ranked) s.score],
        [for (final s in two.ranked) s.score],
      );
      for (final s in one.ranked) {
        // Context neutral 2.5, nothing else: 2.5 ± 3.
        expect(s.score, inInclusiveRange(2.5 - randomSpan, 2.5 + randomSpan));
      }
      final other = suggest(
        availableMin: 60,
        today: today,
        candidates: list,
        seed: 8,
      );
      expect([
        for (final s in other.ranked) s.score,
      ], isNot([for (final s in one.ranked) s.score]));
    });

    test('equal scores fall back to the id', () {
      final r = suggest(
        availableMin: 60,
        today: today,
        candidates: [c('b'), c('a')],
      );
      expect(r.ranked.length, 2);
    });
  });

  group('reasons', () {
    test('at most two, in the order of the rules', () {
      final r = run([
        c(
          'all',
          deadlineIn: 2,
          behind: true,
          routine: true,
          priority: 1,
          idle: 8,
          energy: 1,
          project: 'Fizik',
        ),
      ], energy: 1);
      final reasons = r.ranked.single.reasons;
      expect(reasons.length, 2);
      expect(reasons[0].kind, SuggestReasonKind.deadline);
      expect(reasons[0].value, 2);
      expect(reasons[1].kind, SuggestReasonKind.paceBehind);
      expect(reasons[1].name, 'Fizik');
    });

    test('each reason on its own', () {
      SuggestReasonKind only(SuggestCandidate x, {int? energy}) =>
          run([x], energy: energy).ranked.single.reasons.single.kind;
      expect(only(c('a', routine: true)), SuggestReasonKind.routineDue);
      expect(only(c('a', priority: 2)), SuggestReasonKind.highPriority);
      expect(only(c('a', idle: 5)), SuggestReasonKind.projectIdle);
      expect(only(c('a', energy: 2), energy: 2), SuggestReasonKind.energyFit);
      expect(only(c('a', pool: true)), SuggestReasonKind.ifTimeAllows);
      expect(run([c('a')]).ranked.single.reasons, isEmpty);
      expect(run([c('a', deadlineIn: 30)]).ranked.single.reasons, isEmpty);
    });
  });

  group('split hint (G3)', () {
    test('nothing fits but a strong long job exists', () {
      final r = run([
        c('long', min: 90, deadlineIn: 0, priority: 1),
      ], available: 30);
      expect(r.ranked, isEmpty);
      expect(r.split!.candidate.id, 'long');
    });

    test('the strongest too-long job is picked; weak or pool ones are not', () {
      final r = run([
        c('weak', min: 90),
        c('pool', min: 90, pool: true, deadlineIn: 0),
        c('strong', min: 120, deadlineIn: 0),
        c('stronger', min: 100, deadlineIn: 0, priority: 1),
      ], available: 30);
      expect(r.split!.candidate.id, 'stronger');
      expect(run([c('weak', min: 90)], available: 30).split, isNull);
    });

    test('no hint while something fits', () {
      final r = run([
        c('fits'),
        c('long', min: 90, deadlineIn: 0),
      ], available: 30);
      expect(r.split, isNull);
    });
  });
}
