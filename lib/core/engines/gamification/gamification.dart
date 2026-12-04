import 'dart:math' as math;

/// How much of the game is switched on (ENGINES §14, DECISIONS L3).
enum GamificationLevel {
  off,
  light,
  medium,
  heavy;

  /// Streak badges and the badge screen.
  bool get badges => this != off;

  /// XP bar and level.
  bool get xp => this == medium || this == heavy;

  /// Point balance and the reward shop.
  bool get shop => this == heavy;
}

/// Points of a finished task: 10 plus a fifth of its estimate, at most 30.
int taskPoints(int? estimateMin) =>
    (10 + (estimateMin ?? 0) ~/ 5).clamp(10, 30);

/// A finished routine.
const routinePoints = 5;

/// A check item answered "Yaptım".
const checkPoints = 2;

/// A day's pace quota reached.
const paceQuotaPoints = 10;

/// Streak milestones and what they pay (days → points).
const streakMilestones = {7: 50, 30: 200, 100: 1000};

/// `floor(sqrt(totalXp / 50))` (ENGINES §14).
int levelOf(int totalXp) => totalXp <= 0 ? 0 : math.sqrt(totalXp / 50).floor();

/// XP at which [level] starts: `50 × level²`.
int xpForLevel(int level) => 50 * level * level;

/// Where [totalXp] stands inside its level.
({int level, int into, int span, double fraction}) levelProgress(int totalXp) {
  final level = levelOf(totalXp);
  final start = xpForLevel(level);
  final span = xpForLevel(level + 1) - start;
  final into = (totalXp < 0 ? 0 : totalXp) - start;
  return (level: level, into: into, span: span, fraction: into / span);
}

/// The badges (the list is fixed in code).
enum BadgeCode {
  firstProject('first_project'),
  streak7('streak_7'),
  tasks100('tasks_100'),
  focus10h('focus_10h');

  new(this.code);

  final String code;
}

/// The facts badges depend on.
final class BadgeFacts {
  const new({
    this.completedProjects = 0,
    this.bestStreak = 0,
    this.completedTasks = 0,
    this.focusMinutes = 0,
  });

  final int completedProjects;
  final int bestStreak;
  final int completedTasks;
  final int focusMinutes;
}

/// The badges the [facts] earn.
Set<BadgeCode> earnedBadges(BadgeFacts facts) => {
  if (facts.completedProjects >= 1) BadgeCode.firstProject,
  if (facts.bestStreak >= 7) BadgeCode.streak7,
  if (facts.completedTasks >= 100) BadgeCode.tasks100,
  if (facts.focusMinutes >= 600) BadgeCode.focus10h,
};

/// One line of the points ledger as the engine sees it.
final class LedgerLine {
  const new({
    required this.reason,
    required this.refType,
    required this.refId,
    required this.points,
  });

  final String reason;
  final String refType;
  final String refId;
  final int points;

  /// Identifies the fact the points were given for.
  String get key => '$reason|$refType|$refId';
}

/// The balance of a ledger.
int balance(Iterable<LedgerLine> lines) =>
    lines.fold(0, (sum, l) => sum + l.points);

/// What to change so the [current] ledger matches the [entitled] points:
/// lines to add and keys to take back (a finished task that was undone).
/// Keys whose reason is in [keep] are never taken back (past quota days,
/// redemptions).
({List<LedgerLine> add, List<String> revoke}) reconcileLedger({
  required Iterable<LedgerLine> current,
  required Iterable<LedgerLine> entitled,
  Set<String> keep = const {},
}) {
  final have = {for (final l in current) l.key: l};
  final want = {for (final l in entitled) l.key: l};
  return (
    add: [
      for (final l in want.values)
        if (!have.containsKey(l.key)) l,
    ],
    revoke: [
      for (final l in have.values)
        if (!want.containsKey(l.key) && !keep.contains(l.reason)) l.key,
    ],
  );
}
