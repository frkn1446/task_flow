import 'dart:io' show Platform;

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:task_flow/app/locale.dart';
import 'package:task_flow/core/clock/today_provider.dart';
import 'package:task_flow/core/engines/budget/budget.dart';
import 'package:task_flow/core/engines/day_boundary/day_boundary.dart';
import 'package:task_flow/core/engines/timer/timer.dart';
import 'package:task_flow/core/format/format.dart';
import 'package:task_flow/core/notifications/widget_port.dart';
import 'package:task_flow/core/platform/device_bit_provider.dart';
import 'package:task_flow/core/settings/settings.dart';
import 'package:task_flow/features/calendar/presentation/calendar_providers.dart';
import 'package:task_flow/features/locked_days/presentation/locked_day_providers.dart';
import 'package:task_flow/features/projects/presentation/project_providers.dart';
import 'package:task_flow/features/routines/domain/routine.dart';
import 'package:task_flow/features/routines/presentation/routine_entries_provider.dart';
import 'package:task_flow/features/routines/presentation/routine_providers.dart';
import 'package:task_flow/features/tasks/presentation/task_providers.dart';
import 'package:task_flow/features/timer/domain/timer_record.dart';
import 'package:task_flow/features/timer/presentation/timer_providers.dart';
import 'package:task_flow/features/today/presentation/budget_providers.dart';
import 'package:task_flow/features/today/presentation/budget_text.dart';
import 'package:task_flow/features/today/presentation/today_providers.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

part 'widget_providers.g.dart';

/// The widgets are kept in step on Android only.
@riverpod
bool widgetSyncEnabled(Ref ref) => Platform.isAndroid;

@riverpod
WidgetPort widgetPort(Ref ref) =>
    Platform.isAndroid ? const ChannelWidgetPort() : const NoopWidgetPort();

/// Most lines the Bugün widget lists (it scrolls).
const widgetJobLimit = 40;

/// Whether everything the widgets are made of has answered. Until then the
/// lists are empty because nothing is loaded, not because nothing is there,
/// and a snapshot would lie (DNT-34 F7).
@riverpod
bool widgetInputsReady(Ref ref) => <AsyncValue<Object?>>[
  ref.watch(allTasksProvider),
  ref.watch(projectsProvider),
  ref.watch(routinesProvider),
  ref.watch(allRoutineStepsProvider),
  ref.watch(routineLogsProvider),
  ref.watch(routinePausesProvider),
  ref.watch(lockedDaysProvider),
  ref.watch(remindersProvider),
  ref.watch(openTimersProvider),
  ref.watch(finishedTaskWorkProvider),
  ref.watch(daySessionsProvider(ref.watch(todayProvider))),
  ref.watch(dayPlanProvider(ref.watch(todayProvider))),
].every((source) => source.hasValue);

/// What the home screen widgets show, or `null` while the data loads. The
/// numbers are those of Bugün: same day, same time budget.
@riverpod
WidgetSnapshot? widgetSnapshot(Ref ref) {
  if (!ref.watch(widgetInputsReadyProvider)) return null;
  final l10n = lookupAppLocalizations(appLocale);
  final bit = ref.watch(deviceBitProvider);
  final data = ref.watch(todayDataProvider(bit));
  final day = ref.watch(dayBudgetProvider(bit));
  final result = day.result;
  final clock12 = ref.watch(settingProvider(AppSettings.clockFormat)) == 'h12';
  final times = ref.watch(taskTimesProvider);
  final entries = {
    for (final e in ref.watch(routineEntriesProvider)) e.routine.id: e,
  };
  final budget = {for (final l in day.lines) l.id: l.item};
  final open = {
    for (final r
        in ref.watch(openTimersProvider).value ?? const <TimerRecord>[])
      '${r.targetType.name}:${r.targetId}': r.session,
  };
  final pomodoro = ref.watch(settingProvider(AppSettings.timerPomodoro));
  final rounds = ref.watch(settingProvider(AppSettings.pomodoroRounds));
  final pomodoroMs =
      (ref.watch(settingProvider(AppSettings.pomodoroWork)) * rounds +
          ref.watch(settingProvider(AppSettings.pomodoroBreak)) *
              (rounds - 1)) *
      minuteMs;
  final fallbackMs =
      ref.watch(settingProvider(AppSettings.defaultDuration)) * minuteMs;

  var runEndAt = 0;
  var runningLeft = 0;
  WidgetJob job({
    required String key,
    required String lineId,
    required String title,
    required int? estimateMin,
    required List<String?> detail,
    bool overdue = false,
  }) {
    final session = open[key];
    final item = budget[lineId];
    final left = item?.remainingMin ?? 0;
    final running = day.runningId == lineId;
    if (running && item?.estimateMin != null && left > 0) {
      runningLeft = left;
      runEndAt = day.atMs + item!.estimateMin! * minuteMs - item.workedMs;
    }
    return WidgetJob(
      key: key,
      title: title,
      detail: [
        if (!running && left > 0) formatMinutes(Minutes(left)),
        ...detail.nonNulls,
      ].join(' · '),
      leftMin: running ? 0 : left,
      overdue: overdue,
      // The same choice as TimerService.begin.
      plannedMs:
          session?.plannedMs ??
          (pomodoro
              ? pomodoroMs
              : left > 0
              ? left * minuteMs
              : item == null && estimateMin != null
              ? estimateMin * minuteMs
              : fallbackMs),
      elapsedMs: session == null || running ? 0 : elapsedMs(session, day.atMs),
    );
  }

  WidgetJob? task(String id) {
    final t = data.tasks[id];
    if (t == null) return null;
    final time = times[id];
    return job(
      key: 'task:$id',
      lineId: 't:$id',
      title: t.title,
      estimateMin: t.estimateMin,
      overdue: data.view.overdue.contains(id),
      detail: [
        if (time != null) timeOfDayText(l10n, time, clock12: clock12),
        data.projects[t.projectId]?.name,
      ],
    );
  }

  final jobs = <WidgetJob>[
    for (final i in data.view.routines)
      if (entries[i.routineId] case final e?)
        job(
          key: 'routine:${e.routine.id}',
          lineId: 'r:${e.routine.id}',
          title: e.routine.title,
          estimateMin: e.minutes,
          detail: [
            if (e.routine.timeMode == TimeMode.exact &&
                e.routine.exactTime != null)
              timeOfDayText(l10n, e.routine.exactTime!, clock12: clock12),
          ],
        ),
    for (final id in data.view.tasks) ?task(id),
  ];
  final shown = jobs.take(widgetJobLimit).toList();
  final next = data.view.next.firstOrNull;
  final listed = {for (final j in shown) j.key};

  final dayStart = ref.watch(settingProvider(AppSettings.dayStart));
  final today = ref.watch(todayProvider);
  final tight = tightFromMinute(
    result,
    limitMinutes: day.limit,
    running: day.runningId != null || _freeTimerRuns(ref),
    runningLeft: runningLeft,
  );
  final still = l10n.budgetHeadline(
    // What the line says when no minutes are left to count.
    BudgetResult(
      routines: 0,
      jobs: 0,
      untimed: result.untimed,
      open: result.open,
      used: result.used,
      remainingTime: 0,
      nowMinute: 0,
      dayEndMinute: 0,
    ),
    hasItems: true,
    clock12: clock12,
  );
  return WidgetSnapshot(
    jobs: shown,
    next: next == null ? null : task(next.taskId),
    restMin: result.remainingWork - runningLeft,
    runEndAt: runEndAt,
    tightAt: tight == null
        ? 0
        : result.mayNotFinish
        // Already so: no instant that moves with the clock.
        ? 1
        : DateTime(
            today.year,
            today.month,
            today.day,
            0,
            tight,
          ).millisecondsSinceEpoch,
    overdueElsewhere: data.view.overdue.any(
      (id) => !listed.contains('task:$id'),
    ),
    dayEndsAt: dayRange(
      today,
      dayStartMinutes: dayStart,
    ).end.millisecondsSinceEpoch,
    clock12: clock12,
    texts: {
      'title': l10n.tabToday,
      'done': l10n.budgetAllDone,
      'still': still ?? l10n.budgetAllDone,
      'left': l10n.widgetLeft('{time}'),
      'finish': l10n.widgetFinish,
      'finishRunning': l10n.widgetFinishRunning('{time}'),
      'nothing': l10n.widgetNothing,
      'paused': l10n.timerNotifPaused,
      'complete': l10n.actionComplete,
      'start': l10n.actionStart,
      'pause': l10n.actionPause,
      'resume': l10n.actionResume,
      'finishAction': l10n.actionFinish,
    },
  );
}

/// A timer without a job, or on one that is not part of today, still uses
/// up the limit of the day.
bool _freeTimerRuns(Ref ref) =>
    (ref.watch(openTimersProvider).value ?? const <TimerRecord>[]).any(
      (r) => r.isRunning,
    );
