import 'dart:io' show Platform;

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:task_flow/core/clock/clock_providers.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/clock/today_provider.dart';
import 'package:task_flow/core/db/app_meta_store.dart';
import 'package:task_flow/core/db/db_providers.dart';
import 'package:task_flow/core/engines/gamification/gamification.dart';
import 'package:task_flow/core/engines/recurrence/recurrence.dart';
import 'package:task_flow/core/settings/settings.dart';
import 'package:task_flow/features/gamification/data/gamification_repository.dart';
import 'package:task_flow/features/locked_days/presentation/locked_day_providers.dart';
import 'package:task_flow/features/pace/presentation/pace_providers.dart';
import 'package:task_flow/features/projects/domain/project.dart';
import 'package:task_flow/features/projects/presentation/project_providers.dart';
import 'package:task_flow/features/routines/domain/routine.dart';
import 'package:task_flow/features/routines/domain/routine_log.dart';
import 'package:task_flow/features/routines/presentation/routine_entries_provider.dart';
import 'package:task_flow/features/routines/presentation/routine_providers.dart';
import 'package:task_flow/features/stats/presentation/stats_providers.dart';
import 'package:task_flow/features/tasks/domain/task.dart';
import 'package:task_flow/features/tasks/presentation/task_providers.dart';
import 'package:task_flow/features/timer/presentation/timer_providers.dart';

part 'gamification_providers.g.dart';

/// Whether the game is kept in step with the data (real runs only).
@riverpod
bool gameSyncEnabled(Ref ref) => Platform.isAndroid;

/// Routine results older than this are not looked at when points are
/// taken back (the log window is 400 days).
const ledgerWindowDays = 380;

@Riverpod(keepAlive: true)
GamificationRepository gamificationRepository(Ref ref) {
  final db = ref.watch(appDatabaseProvider);
  final meta = AppMetaStore(db);
  return GamificationRepository(
    db,
    ref.watch(clockProvider),
    ref.watch(idGeneratorProvider),
    () async => await meta.get(AppMetaKeys.deviceId) ?? 'unknown-device',
  );
}

/// The chosen level of the game.
@riverpod
GamificationLevel gamificationLevel(Ref ref) {
  final name = ref.watch(settingProvider(AppSettings.gamificationLevel));
  return GamificationLevel.values.firstWhere(
    (l) => l.name == name,
    orElse: () => GamificationLevel.light,
  );
}

@riverpod
Stream<List<LedgerLine>> ledgerLines(Ref ref) =>
    ref.watch(gamificationRepositoryProvider).watchLedger();

@riverpod
Stream<Set<String>> earnedBadgeCodes(Ref ref) =>
    ref.watch(gamificationRepositoryProvider).watchBadges();

@riverpod
Stream<List<Reward>> rewards(Ref ref) =>
    ref.watch(gamificationRepositoryProvider).watchRewards();

/// The points balance (XP is the same number: the ledger total).
@riverpod
int pointsBalance(Ref ref) =>
    balance(ref.watch(ledgerLinesProvider).value ?? const []);

/// XP = what was earned, never what was spent.
@riverpod
int totalXp(Ref ref) {
  var xp = 0;
  for (final l
      in ref.watch(ledgerLinesProvider).value ?? const <LedgerLine>[]) {
    if (l.points > 0) xp += l.points;
  }
  return xp;
}

/// Whether every stored source of [entitledLedger] and [badgeFacts] has
/// loaded. Until then they are built from empty lists, and a reconciliation
/// would take back every line only to write it again a moment later, with
/// today's date (DNT-33).
@riverpod
bool gameInputsReady(Ref ref) => <AsyncValue<Object?>>[
  ref.watch(allTasksProvider),
  ref.watch(routinesProvider),
  ref.watch(allRoutineStepsProvider),
  ref.watch(routineLogsProvider),
  ref.watch(routinePausesProvider),
  ref.watch(lockedDaysProvider),
  ref.watch(projectsProvider),
  ref.watch(finishedSessionsProvider),
].every((source) => source.hasValue);

/// The points the data entitles the user to right now.
@riverpod
List<LedgerLine> entitledLedger(Ref ref) {
  final today = ref.watch(todayProvider);
  final out = <LedgerLine>[];
  for (final t in ref.watch(allTasksProvider).value ?? const <Task>[]) {
    if (t.isDone) {
      out.add(
        LedgerLine(
          reason: 'task_done',
          refType: 'task',
          refId: t.id,
          points: taskPoints(t.estimateMin),
        ),
      );
    }
  }
  final kinds = {
    for (final e in ref.watch(routineEntriesProvider))
      e.routine.id: e.routine.kind,
  };
  for (final l
      in ref.watch(routineLogsProvider).value ?? const <RoutineLog>[]) {
    if (l.outcome != RoutineOutcome.done) continue;
    final isCheck = kinds[l.routineId] == RoutineKind.check;
    out.add(
      LedgerLine(
        reason: isCheck ? 'check_done' : 'routine_done',
        refType: 'routine',
        refId: '${l.routineId}:${l.date.toIso()}',
        points: isCheck ? checkPoints : routinePoints,
      ),
    );
  }
  for (final id in kinds.keys) {
    final best = ref.watch(routineStreakProvider(id))?.best ?? 0;
    for (final m in streakMilestones.entries) {
      if (best >= m.key) {
        out.add(
          LedgerLine(
            reason: 'streak',
            refType: 'routine',
            refId: '$id:${m.key}',
            points: m.value,
          ),
        );
      }
    }
  }
  for (final p in ref.watch(projectsProvider).value ?? const <Project>[]) {
    final pace = ref.watch(projectPaceProvider(p));
    if (pace != null && pace.todayQuota > 0 && pace.quotaMet) {
      out.add(
        LedgerLine(
          reason: 'pace_quota',
          refType: 'project',
          refId: '${p.id}:${today.toIso()}',
          points: paceQuotaPoints,
        ),
      );
    }
  }
  return out;
}

bool _allDone(List<Task> tasks, String projectId) {
  final own = tasks.where((t) => t.projectId == projectId).toList();
  return own.isNotEmpty && own.every((t) => t.isDone);
}

/// The facts the badges look at.
@riverpod
BadgeFacts badgeFacts(Ref ref) {
  final tasks = ref.watch(allTasksProvider).value ?? const <Task>[];
  var best = 0;
  for (final e in ref.watch(routineEntriesProvider)) {
    final b = ref.watch(routineStreakProvider(e.routine.id))?.best ?? 0;
    if (b > best) best = b;
  }
  var focus = 0;
  for (final s in ref.watch(statSessionsProvider)) {
    focus += s.minutes;
  }
  return BadgeFacts(
    completedProjects: [
      for (final p in ref.watch(projectsProvider).value ?? const <Project>[])
        if (p.completedAt != null || _allDone(tasks, p.id)) p,
    ].length,
    bestStreak: best,
    completedTasks:
        ref.watch(allTasksProvider).value?.where((t) => t.isDone).length ?? 0,
    focusMinutes: focus,
  );
}

/// Brings the ledger and the badges in line with the data; returns the
/// badge codes earned just now. Does nothing when the game is off.
Future<Set<String>> reconcileGame({
  required GamificationRepository repo,
  required GamificationLevel level,
  required LogicalDate today,
  required List<LedgerLine> entitled,
  required BadgeFacts facts,
}) async {
  if (level == GamificationLevel.off) return const {};
  final windowStart = today.addDays(-ledgerWindowDays);
  return await repo.reconcile(
    date: today,
    entitled: entitled,
    keep: const {'reward_redeem', 'pace_quota'},
    inWindow: (l) => !_tooOld(l, windowStart),
    earned: earnedBadges(facts),
  );
}

bool _tooOld(LedgerLine l, LogicalDate windowStart) {
  if (l.reason != 'routine_done' && l.reason != 'check_done') return false;
  final day = l.refId.split(':').last;
  try {
    return LogicalDate.parse(day).isBefore(windowStart);
  } on FormatException {
    return false;
  }
}
