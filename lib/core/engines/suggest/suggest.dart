import 'package:task_flow/core/clock/logical_date.dart';

/// Why an item was suggested (ENGINES §10 "neden" labels).
enum SuggestReasonKind {
  /// [SuggestReason.value] = days left (negative = overdue).
  deadline,

  /// [SuggestReason.name] = the project behind its pace.
  paceBehind,
  routineDue,
  highPriority,

  /// [SuggestReason.value] = days since the project was touched.
  projectIdle,
  energyFit,
  ifTimeAllows,
}

final class SuggestReason {
  const new(this.kind, {this.value, this.name});

  final SuggestReasonKind kind;
  final int? value;
  final String? name;
}

/// One thing that could be done now.
final class SuggestCandidate {
  const new({
    required this.id,
    required this.title,
    this.durationMin,
    this.projectName,
    this.deadline,
    this.priority,
    this.energy,
    this.contextMask,
    this.routineDue = false,
    this.paceBehind = false,
    this.idleDays,
    this.pool = false,
    this.waiting = false,
    this.visible = true,
  });

  final String id;
  final String title;

  /// What is left of the estimate; `null` when nobody said how long it
  /// takes. Such an item fits any time.
  final int? durationMin;
  final String? projectName;
  final LogicalDate? deadline;

  /// Canonical 1 (highest) – 4.
  final int? priority;

  /// 0 low, 1 medium, 2 high.
  final int? energy;
  final int? contextMask;

  /// A routine that is due today.
  final bool routineDue;

  /// Its project is behind its pace.
  final bool paceBehind;

  /// Days since its project was last touched.
  final int? idleDays;

  /// A pool item ("Vakit kalırsa").
  final bool pool;
  final bool waiting;

  /// Meant for this device (`visible_on`).
  final bool visible;
}

/// A ranked suggestion.
final class Suggestion {
  const new({
    required this.candidate,
    required this.score,
    required this.reasons,
  });

  final SuggestCandidate candidate;
  final double score;

  /// At most two.
  final List<SuggestReason> reasons;
}

/// "This job takes X minutes; shall we split it?" (G3).
final class SplitHint {
  const new(this.candidate);

  final SuggestCandidate candidate;
}

final class SuggestResult {
  const new({required this.ranked, this.split});

  final List<Suggestion> ranked;

  /// Set when nothing fits but a high-scoring job is too long.
  final SplitHint? split;
}

/// The weights of the score (ENGINES §10); they add up to 100.
const weightDeadline = 30.0;
const weightPriority = 20.0;
const weightRoutine = 15.0;
const weightPace = 15.0;
const weightBalance = 10.0;
const weightEnergy = 5.0;
const weightContext = 5.0;

/// Size of the seeded random nudge: ±[randomSpan].
const randomSpan = 3.0;

/// A too-long job needs at least this score to be offered for splitting.
const splitMinScore = 30.0;

/// Days after which a project counts as neglected.
const idleAfterDays = 3;

bool _fits(SuggestCandidate c, int availableMin) =>
    c.durationMin == null || c.durationMin! <= availableMin;

double _deadlineShare(LogicalDate? deadline, LogicalDate today) {
  if (deadline == null) return 0;
  final days = deadline.daysSince(today);
  if (days <= 0) return 1;
  return days >= 14 ? 0 : 1 - days / 14;
}

/// A small repeatable value in [-1, 1] from [seed] and [id].
double _jitter(int seed, String id) {
  var hash = 0x811c9dc5 ^ seed;
  for (final unit in id.codeUnits) {
    hash = ((hash ^ unit) * 0x01000193) & 0x7fffffff;
  }
  return (hash % 2001) / 1000 - 1;
}

double _score(
  SuggestCandidate c, {
  required LogicalDate today,
  required int? energy,
  required int contextBit,
  required int seed,
}) {
  var score = weightDeadline * _deadlineShare(c.deadline, today);
  final p = c.priority;
  if (p != null) score += weightPriority * (4 - p.clamp(1, 4)) / 3;
  if (c.routineDue) score += weightRoutine;
  if (c.paceBehind) score += weightPace;
  final idle = c.idleDays;
  if (idle != null && idle > idleAfterDays) score += weightBalance;
  if (energy != null && c.energy == energy) score += weightEnergy;
  final mask = c.contextMask;
  if (mask == null || mask == 0) {
    score += weightContext / 2;
  } else if (mask & contextBit != 0) {
    score += weightContext;
  }
  return score + randomSpan * _jitter(seed, c.id);
}

List<SuggestReason> _reasons(
  SuggestCandidate c, {
  required LogicalDate today,
  required int? energy,
}) {
  final out = <SuggestReason>[];
  void add(SuggestReason r) {
    if (out.length < 2) out.add(r);
  }

  final d = c.deadline;
  if (d != null && d.daysSince(today) <= 7) {
    add(SuggestReason(SuggestReasonKind.deadline, value: d.daysSince(today)));
  }
  if (c.paceBehind) {
    add(SuggestReason(SuggestReasonKind.paceBehind, name: c.projectName));
  }
  if (c.routineDue) add(const SuggestReason(SuggestReasonKind.routineDue));
  if (c.priority != null && c.priority! <= 2) {
    add(const SuggestReason(SuggestReasonKind.highPriority));
  }
  final idle = c.idleDays;
  if (idle != null && idle > idleAfterDays) {
    add(SuggestReason(SuggestReasonKind.projectIdle, value: idle));
  }
  if (energy != null && c.energy == energy) {
    add(const SuggestReason(SuggestReasonKind.energyFit));
  }
  if (c.pool) add(const SuggestReason(SuggestReasonKind.ifTimeAllows));
  return out;
}

/// Ranks what to do now (ENGINES §10).
///
/// Hard filters: the item fits [availableMin], is meant for this device, not
/// waiting, not in [snoozed]. Pool items join only when [planComplete] or
/// nothing else is left.
SuggestResult suggest({
  required int availableMin,
  required LogicalDate today,
  required Iterable<SuggestCandidate> candidates,
  Set<String> snoozed = const {},
  int? energy,
  int contextBit = 1,
  int seed = 0,
  bool planComplete = false,
}) {
  final open = [
    for (final c in candidates)
      if (c.visible && !c.waiting && !snoozed.contains(c.id)) c,
  ];
  final fits = [
    for (final c in open)
      if (_fits(c, availableMin)) c,
  ];
  final plan = [
    for (final c in fits)
      if (!c.pool) c,
  ];
  final pool = [
    for (final c in fits)
      if (c.pool) c,
  ];
  final use = planComplete || plan.isEmpty ? [...plan, ...pool] : plan;

  Suggestion build(SuggestCandidate c) => Suggestion(
    candidate: c,
    score: _score(
      c,
      today: today,
      energy: energy,
      contextBit: contextBit,
      seed: seed,
    ),
    reasons: _reasons(c, today: today, energy: energy),
  );
  final ranked = [for (final c in use) build(c)]
    ..sort((a, b) {
      final byScore = b.score.compareTo(a.score);
      return byScore != 0 ? byScore : a.candidate.id.compareTo(b.candidate.id);
    });

  SplitHint? split;
  if (ranked.isEmpty) {
    Suggestion? best;
    for (final c in open) {
      if (_fits(c, availableMin) || c.pool) continue;
      final s = build(c);
      if (s.score >= splitMinScore && (best == null || s.score > best.score)) {
        best = s;
      }
    }
    if (best != null) split = SplitHint(best.candidate);
  }
  return SuggestResult(ranked: ranked, split: split);
}
