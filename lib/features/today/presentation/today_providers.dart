import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:task_flow/core/clock/clock_providers.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/clock/today_provider.dart';
import 'package:task_flow/core/db/app_meta_store.dart';
import 'package:task_flow/core/db/db_providers.dart';
import 'package:task_flow/core/engines/day_boundary/day_boundary.dart';
import 'package:task_flow/core/engines/day_close/day_close.dart';
import 'package:task_flow/core/engines/project_flow/project_flow.dart';
import 'package:task_flow/core/engines/today_builder/today_builder.dart';
import 'package:task_flow/core/logging/logging.dart';
import 'package:task_flow/core/settings/settings.dart';
import 'package:task_flow/features/locked_days/presentation/locked_day_providers.dart';
import 'package:task_flow/features/projects/domain/project.dart';
import 'package:task_flow/features/projects/presentation/project_providers.dart';
import 'package:task_flow/features/routines/domain/routine.dart';
import 'package:task_flow/features/routines/presentation/routine_entries_provider.dart';
import 'package:task_flow/features/routines/presentation/routine_providers.dart';
import 'package:task_flow/features/tasks/domain/task.dart';
import 'package:task_flow/features/tasks/presentation/task_providers.dart';
import 'package:task_flow/features/timer/presentation/timer_providers.dart';
import 'package:task_flow/features/today/data/day_close_service.dart';
import 'package:task_flow/features/today/data/day_plan_repository.dart';
import 'package:task_flow/features/today/domain/day_plan.dart';
import 'package:task_flow/features/today/domain/today_data.dart';

part 'today_providers.g.dart';

Future<String> Function() _deviceIdOf(Ref ref) {
  final meta = AppMetaStore(ref.watch(appDatabaseProvider));
  return () async => await meta.get(AppMetaKeys.deviceId) ?? 'unknown-device';
}

/// The per-day state repository (`day_plans`).
@Riverpod(keepAlive: true)
DayPlanRepository dayPlanRepository(Ref ref) => DayPlanRepository(
  ref.watch(appDatabaseProvider),
  ref.watch(clockProvider),
  ref.watch(idGeneratorProvider),
  _deviceIdOf(ref),
);

/// The state of one day (closing run, carry-over screen).
@riverpod
Stream<DayPlan?> dayPlan(Ref ref, LogicalDate date) =>
    ref.watch(dayPlanRepositoryProvider).watch(date);

/// The closing run of past days.
@Riverpod(keepAlive: true)
DayCloseService dayCloseService(Ref ref) => DayCloseService(
  ref.watch(routineRepositoryProvider),
  ref.watch(routineLogRepositoryProvider),
  ref.watch(routinePauseRepositoryProvider),
  ref.watch(dayPlanRepositoryProvider),
  ref.watch(lockedDayRepositoryProvider),
);

/// Runs the closing run for the current day (ENGINES §11): once when the
/// app opens and again whenever the logical day changes. Failures are
/// logged; the Today screen works without it.
@riverpod
Future<List<LogicalDate>> dayClose(Ref ref) async {
  final today = ref.watch(todayProvider);
  try {
    await ref.read(workServiceProvider).cleanUp();
    // Before the early return for "no routines": tasks have timers too.
    await ref.read(workServiceProvider).closeStale(today);
    return await ref.read(dayCloseServiceProvider).run(today);
  } on Object catch (error, stack) {
    ref
        .read(appLoggerProvider)
        .error(
          'today',
          'Closing the past days failed',
          error: error,
          stackTrace: stack,
        );
    return const [];
  }
}

/// How far "Başka göster" has moved the pool choice of the current day.
@Riverpod(keepAlive: true)
class PoolOffset extends _$PoolOffset {
  String get _key => 'today_pool_offset:${ref.read(todayProvider).toIso()}';

  @override
  int build() {
    // The offset belongs to one day; a new day starts again at 0.
    ref.watch(todayProvider);
    unawaited(_load());
    return 0;
  }

  Future<void> _load() async {
    try {
      final stored = await ref.read(uiStateStoreProvider).get(_key);
      final value = int.tryParse(stored ?? '');
      if (value != null && ref.mounted) state = value;
    } on Object catch (error, stack) {
      ref
          .read(appLoggerProvider)
          .error(
            'today',
            'Reading the pool choice failed',
            error: error,
            stackTrace: stack,
          );
    }
  }

  /// Shows the next candidate.
  Future<void> next() async {
    state = state + 1;
    try {
      await ref.read(uiStateStoreProvider).set(_key, '$state');
    } on Object catch (error, stack) {
      ref
          .read(appLoggerProvider)
          .error(
            'today',
            'Saving the pool choice failed',
            error: error,
            stackTrace: stack,
          );
    }
  }
}

/// The days the carry-over screen has already opened by itself on, so it
/// opens once per day and not on every visit of Bugün.
@Riverpod(keepAlive: true)
class CarryoverShown extends _$CarryoverShown {
  @override
  Set<String> build() => const {};

  /// Records that the screen opens for [day]; `false` when it already did.
  bool markOpened(LogicalDate day) {
    final key = day.toIso();
    if (state.contains(key)) return false;
    state = {...state, key};
    return true;
  }
}

TodayRoutineKind _kind(RoutineKind kind) => switch (kind) {
  RoutineKind.single => TodayRoutineKind.single,
  RoutineKind.chain => TodayRoutineKind.chain,
  RoutineKind.check => TodayRoutineKind.check,
  RoutineKind.workout => TodayRoutineKind.workout,
};

DaySection? _part(DayPart? part) => switch (part) {
  DayPart.morning => DaySection.morning,
  DayPart.noon => DaySection.noon,
  DayPart.evening => DaySection.evening,
  DayPart.night => DaySection.night,
  null => null,
};

TodayProjectType _projectType(ProjectType type) => switch (type) {
  ProjectType.sequential => TodayProjectType.sequential,
  ProjectType.parallel => TodayProjectType.parallel,
  ProjectType.pool => TodayProjectType.pool,
};

/// Everything the Today screen shows, worked out by the builder (ENGINES
/// §4, ROADMAP 1.7.1–1.7.4) for the device whose `visible_on` bit is
/// [deviceBit].
@riverpod
TodayData todayData(Ref ref, int deviceBit) {
  final today = ref.watch(todayProvider);
  final dayStart = ref.watch(settingProvider(AppSettings.dayStart));
  final tasks = ref.watch(allTasksProvider).value ?? const <Task>[];
  final projects = ref.watch(projectsProvider).value ?? const <Project>[];
  final routines = ref.watch(routinesProvider).value ?? const <Routine>[];
  final outcomes = ref.watch(routineOutcomesProvider);
  final pauses = ref.watch(routinePausesProvider).value ?? const [];
  final locked = ref.watch(lockedDaySetProvider);
  final upcoming = ref.watch(settingProvider(AppSettings.upcomingMode));
  final show = ref.watch(settingProvider(AppSettings.ifTimeShow));

  final view = buildToday(
    date: today,
    deviceBit: deviceBit,
    projects: [
      for (final p in projects)
        TodayProject(
          id: p.id,
          sortKey: p.sortKey,
          type: _projectType(p.type),
          active: p.status == ProjectStatus.active,
          pick: p.poolPick == PoolPick.random
              ? PoolPickMode.random
              : PoolPickMode.next,
        ),
    ],
    tasks: [
      for (final t in tasks)
        TodayTask(
          id: t.id,
          sortKey: t.sortKey,
          projectId: t.projectId,
          status: t.status.flow,
          plannedDate: t.plannedDate,
          deadline: t.deadline,
          doneOn: t.doneAt == null
              ? null
              : logicalDateOfInstant(t.doneAt!, dayStartMinutes: dayStart),
          doneAtMs: t.doneAt?.millisecondsSinceEpoch,
          estimateMin: t.estimateMin,
          repeatable: t.repeatable,
          visibleOn: t.visibleOn,
        ),
    ],
    routines: [
      for (final r in routines)
        TodayRoutine(
          id: r.id,
          sortKey: r.sortKey,
          schedule: r.schedule,
          kind: _kind(r.kind),
          active: r.active,
          dayPart: _part(r.dayPart),
          exactMinutes: r.timeMode == TimeMode.exact ? r.exactTime : null,
          logs: outcomes[r.id] ?? const {},
          pauses: [
            for (final p in pauses)
              if (p.isForAll || p.routineId == r.id) p.span,
          ],
          visibleOn: r.visibleOn,
        ),
    ],
    lockedDays: locked,
    settings: TodaySettings(
      upcoming: switch (upcoming) {
        'compact' => UpcomingMode.activeOnly,
        'all' => UpcomingMode.all,
        _ => UpcomingMode.faded,
      },
      dimmedCount: ref.watch(settingProvider(AppSettings.dimmedCount)),
      showFirstOfFree: ref.watch(settingProvider(AppSettings.freeFirst)),
      ifTimeAllowsCount: ref.watch(settingProvider(AppSettings.ifTimeCount)),
      ifTimeAllowsShow: show == 'afterPlan'
          ? IfTimeAllowsShow.afterPlan
          : IfTimeAllowsShow.always,
      poolOffset: ref.watch(poolOffsetProvider),
    ),
  );
  return TodayData(
    view: view,
    tasks: {for (final t in tasks) t.id: t},
    projects: {for (final p in projects) p.id: p},
    routines: {for (final r in routines) r.id: r},
    today: today,
  );
}

/// The ids of the open tasks planned for a day before today, oldest plan
/// first ("dünden kalanlar", ENGINES §11).
@riverpod
List<Task> carryOverTasks(Ref ref) {
  final today = ref.watch(todayProvider);
  final tasks = ref.watch(allTasksProvider).value ?? const <Task>[];
  final byId = {for (final t in tasks) t.id: t};
  final ids = carryOverTaskIds([
    for (final t in tasks)
      CarryTask(
        id: t.id,
        sortKey: t.sortKey,
        plannedDate: t.plannedDate,
        open: t.isOpen,
      ),
  ], today);
  return [for (final id in ids) byId[id]!];
}
