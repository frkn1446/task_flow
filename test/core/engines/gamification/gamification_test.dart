import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/core/engines/gamification/gamification.dart';

void main() {
  test('what each level switches on', () {
    expect(GamificationLevel.off.badges, isFalse);
    expect(GamificationLevel.light.badges, isTrue);
    expect(GamificationLevel.light.xp, isFalse);
    expect(GamificationLevel.medium.xp, isTrue);
    expect(GamificationLevel.medium.shop, isFalse);
    expect(GamificationLevel.heavy.shop, isTrue);
    expect(GamificationLevel.heavy.xp, isTrue);
  });

  test('task points: 10 + estimate/5, at most 30', () {
    expect(taskPoints(null), 10);
    expect(taskPoints(4), 10);
    expect(taskPoints(30), 16);
    expect(taskPoints(100), 30);
    expect(taskPoints(1000), 30);
    expect(routinePoints, 5);
    expect(checkPoints, 2);
    expect(paceQuotaPoints, 10);
    expect(streakMilestones, {7: 50, 30: 200, 100: 1000});
  });

  test('levels: floor(sqrt(xp / 50))', () {
    expect(levelOf(-5), 0);
    expect(levelOf(0), 0);
    expect(levelOf(49), 0);
    expect(levelOf(50), 1);
    expect(levelOf(199), 1);
    expect(levelOf(200), 2);
    expect(levelOf(4999), 9);
    expect(levelOf(5000), 10);
    expect(xpForLevel(3), 450);
  });

  test('progress inside a level', () {
    final p = levelProgress(125);
    expect((p.level, p.into, p.span), (1, 75, 150));
    expect(p.fraction, 0.5);
    expect(levelProgress(0).fraction, 0);
    expect(levelProgress(-3).into, 0);
  });

  test('badges', () {
    expect(earnedBadges(const BadgeFacts()), isEmpty);
    expect(
      earnedBadges(
        const BadgeFacts(
          completedProjects: 1,
          bestStreak: 7,
          completedTasks: 100,
          focusMinutes: 600,
        ),
      ),
      BadgeCode.values.toSet(),
    );
    expect(
      earnedBadges(const BadgeFacts(bestStreak: 6, completedTasks: 99)),
      isEmpty,
    );
    expect(BadgeCode.streak7.code, 'streak_7');
  });

  group('ledger', () {
    LedgerLine line(String reason, String id, int points) =>
        LedgerLine(reason: reason, refType: 'task', refId: id, points: points);

    test('balance sums signed points', () {
      expect(balance([line('a', '1', 10), line('b', '2', -4)]), 6);
      expect(balance(const []), 0);
    });

    test('new facts are added, vanished ones taken back', () {
      final r = reconcileLedger(
        current: [line('task_done', '1', 10), line('task_done', '2', 10)],
        entitled: [line('task_done', '2', 10), line('task_done', '3', 12)],
      );
      expect([for (final l in r.add) l.refId], ['3']);
      expect(r.revoke, ['task_done|task|1']);
    });

    test('an undone completion loses its points; kept reasons stay', () {
      final r = reconcileLedger(
        current: [line('task_done', '1', 10), line('reward_redeem', 'x', -50)],
        entitled: const [],
        keep: {'reward_redeem'},
      );
      expect(r.revoke, ['task_done|task|1']);
      expect(r.add, isEmpty);
    });

    test('nothing to do when equal', () {
      final same = [line('task_done', '1', 10)];
      final r = reconcileLedger(current: same, entitled: same);
      expect(r.add, isEmpty);
      expect(r.revoke, isEmpty);
    });
  });
}
