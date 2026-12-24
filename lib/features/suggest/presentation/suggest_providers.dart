import 'dart:math';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:task_flow/core/clock/clock_providers.dart';
import 'package:task_flow/core/clock/today_provider.dart';
import 'package:task_flow/core/db/app_meta_store.dart';
import 'package:task_flow/core/db/db_providers.dart';
import 'package:task_flow/core/engines/budget/budget.dart';
import 'package:task_flow/core/engines/day_boundary/day_boundary.dart';
import 'package:task_flow/core/engines/pace/pace.dart';
import 'package:task_flow/core/engines/suggest/suggest.dart';
import 'package:task_flow/core/settings/settings.dart';
import 'package:task_flow/features/pace/presentation/pace_providers.dart';
import 'package:task_flow/features/projects/domain/project.dart';
import 'package:task_flow/features/projects/presentation/project_providers.dart';
import 'package:task_flow/features/routines/presentation/routine_entries_provider.dart';
import 'package:task_flow/features/suggest/data/snooze_repository.dart';
import 'package:task_flow/features/tasks/domain/task.dart';
import 'package:task_flow/features/today/presentation/budget_providers.dart';
import 'package:task_flow/features/today/presentation/today_providers.dart';

part 'suggest_providers.g.dart';

@Riverpod(keepAlive: true)
SnoozeRepository snoozeRepository(Ref ref) {
  final db = ref.watch(appDatabaseProvider);
  final meta = AppMetaStore(db);
  return SnoozeRepository(
    db,
    ref.watch(clockProvider),
    ref.watch(idGeneratorProvider),
    () async => await meta.get(AppMetaKeys.deviceId) ?? 'unknown-device',
  );
}

/// What was left out of today's suggestions.
@riverpod
Stream<Set<String>> todaySnoozes(Ref ref) =>
    ref.watch(snoozeRepositoryProvider).watch(ref.watch(todayProvider));

/// The time the suggestion starts with (DNT-34 C6).
const suggestDefaultMinutes = 30;

int _energyIndex(TaskEnergy? e) => switch (e) {
  TaskEnergy.low => 0,
  TaskEnergy.medium => 1,
  TaskEnergy.high => 2,
  null => -1,
};

/// The ranked suggestions for [available] minutes and an optional [energy]
/// (0 low, 1 medium, 2 high), over today's open items (ENGINES §10).
@riverpod
SuggestResult suggestions(Ref ref, int deviceBit, int available, int? energy) {
  final today = ref.watch(todayProvider);
  final data = ref.watch(todayDataProvider(deviceBit));
  final entries = {
    for (final e in ref.watch(routineEntriesProvider)) e.routine.id: e,
  };
  final worked = ref.watch(workedTimeProvider);
  // What is left of an item; at least a minute, or an overrun job would
  // always fit first.
  int? left(int? estimate, int? workedMs) => estimate == null
      ? null
      : max(
          1,
          BudgetItem(
            isRoutine: false,
            isOpen: true,
            estimateMin: estimate,
            workedMs: workedMs ?? 0,
          ).remainingMin!,
        );
  final dayStart = ref.watch(settingProvider(AppSettings.dayStart));
  final snoozed = ref.watch(todaySnoozesProvider).value ?? const <String>{};
  final tasks = data.tasks.values.toList();

  int? idleDays(Project? p) {
    if (p == null) return null;
    var last = p.createdAt;
    for (final t in tasks) {
      if (t.projectId == p.id && t.doneAt != null && t.doneAt!.isAfter(last)) {
        last = t.doneAt!;
      }
    }
    return today.daysSince(
      logicalDateOfInstant(last, dayStartMinutes: dayStart),
    );
  }

  final out = <SuggestCandidate>[];
  void task(String id, {bool pool = false}) {
    final t = data.tasks[id];
    if (t == null) return;
    final p = t.projectId == null ? null : data.projects[t.projectId];
    final pace = p == null ? null : ref.watch(projectPaceProvider(p));
    out.add(
      SuggestCandidate(
        id: 't:$id',
        title: t.title,
        durationMin: left(t.estimateMin, worked.tasks[id]),
        projectName: p?.name,
        deadline: t.deadline,
        priority: t.priority,
        energy: t.energy == null ? null : _energyIndex(t.energy),
        contextMask: t.contextMask,
        paceBehind:
            pace != null &&
            (pace.status == PaceStatus.behind ||
                pace.status == PaceStatus.overdue),
        idleDays: idleDays(p),
        pool: pool,
        waiting: t.isWaiting,
      ),
    );
  }

  for (final i in data.view.routines) {
    final e = entries[i.routineId];
    if (e == null) continue;
    out.add(
      SuggestCandidate(
        id: 'r:${i.routineId}',
        title: e.routine.title,
        durationMin: left(e.minutes, worked.routines[i.routineId]),
        priority: e.routine.priority,
        routineDue: true,
      ),
    );
  }
  data.view.tasks.forEach(task);
  for (final n in data.view.next) {
    task(n.taskId);
  }
  for (final pool in data.view.pools) {
    final id = pool.where((id) => !snoozed.contains('t:$id')).firstOrNull;
    if (id != null) task(id, pool: true);
  }

  return suggest(
    availableMin: available,
    today: today,
    candidates: out,
    snoozed: snoozed,
    energy: energy,
    contextBit: deviceBit == 4 ? 2 : 1,
    seed: today.year * 10000 + today.month * 100 + today.day,
    planComplete: data.view.planComplete && data.view.next.isEmpty,
  );
}
