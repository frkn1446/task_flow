import 'dart:async';
import 'dart:io' show Platform;

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:task_flow/core/clock/clock_providers.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/db/app_meta_store.dart';
import 'package:task_flow/core/db/db_providers.dart';
import 'package:task_flow/core/engines/timer/timer.dart';
import 'package:task_flow/core/logging/logging_providers.dart';
import 'package:task_flow/core/notifications/timer_notification_port.dart';
import 'package:task_flow/core/settings/settings_providers.dart';
import 'package:task_flow/features/projects/presentation/project_providers.dart';
import 'package:task_flow/features/routines/presentation/routine_providers.dart';
import 'package:task_flow/features/tasks/presentation/task_providers.dart';
import 'package:task_flow/features/timer/data/timer_repository.dart';
import 'package:task_flow/features/timer/data/timer_service.dart';
import 'package:task_flow/features/timer/data/timer_target_resolver.dart';
import 'package:task_flow/features/timer/data/work_service.dart';
import 'package:task_flow/features/timer/domain/timer_record.dart';
import 'package:task_flow/features/timer/domain/timer_target_info.dart';

part 'timer_providers.g.dart';

/// The notification layer: the Android code on Android, nothing elsewhere.
/// Tests override it with a fake.
@Riverpod(keepAlive: true)
TimerNotificationPort timerNotificationPort(Ref ref) => Platform.isAndroid
    ? const ChannelTimerNotificationPort()
    : const NoopTimerNotificationPort();

@Riverpod(keepAlive: true)
TimerRepository timerRepository(Ref ref) {
  final db = ref.watch(appDatabaseProvider);
  final meta = AppMetaStore(db);
  return TimerRepository(
    db,
    ref.watch(clockProvider),
    ref.watch(idGeneratorProvider),
    () async => await meta.get(AppMetaKeys.deviceId) ?? 'unknown-device',
  );
}

@Riverpod(keepAlive: true)
TimerService timerService(Ref ref) => TimerService(
  repository: ref.watch(timerRepositoryProvider),
  port: ref.watch(timerNotificationPortProvider),
  clock: ref.watch(clockProvider),
  settings: ref.watch(settingsStoreProvider),
  logger: ref.watch(appLoggerProvider),
  resolver: TimerTargetResolver(
    tasks: ref.watch(taskRepositoryProvider),
    projects: ref.watch(projectRepositoryProvider),
    routines: ref.watch(routineRepositoryProvider),
  ),
);

/// The one service behind every action on a job (DNT-34 B).
@Riverpod(keepAlive: true)
WorkService workService(Ref ref) {
  final db = ref.watch(appDatabaseProvider);
  final meta = AppMetaStore(db);
  return WorkService(
    db: db,
    clock: ref.watch(clockProvider),
    deviceId: () async =>
        await meta.get(AppMetaKeys.deviceId) ?? 'unknown-device',
    timer: ref.watch(timerServiceProvider),
    tasks: ref.watch(taskRepositoryProvider),
    projects: ref.watch(projectRepositoryProvider),
    routines: ref.watch(routineRepositoryProvider),
    logs: ref.watch(routineLogRepositoryProvider),
    ui: ref.watch(uiStateStoreProvider),
  );
}

/// The timer that counts as running now: the running session, else the most
/// recently paused one.
@Riverpod(keepAlive: true)
Stream<TimerRecord?> activeTimer(Ref ref) =>
    ref.watch(timerRepositoryProvider).watchActive();

/// Every open session (one running, the rest paused).
@riverpod
Stream<List<TimerRecord>> openTimers(Ref ref) async* {
  final repo = ref.watch(timerRepositoryProvider);
  yield await repo.open();
  await for (final _ in repo.watchActive()) {
    yield await repo.open();
  }
}

/// The current instant (UTC epoch ms), once a second while something watches
/// it. Screens show the timer from [elapsedMs] and this value; nothing counts
/// by itself (ENGINES §8, H9).
@riverpod
Stream<int> timerNow(Ref ref) async* {
  final clock = ref.watch(clockProvider);
  int now() => clock.now().toUtc().millisecondsSinceEpoch;
  yield now();
  yield* Stream<int>.periodic(const Duration(seconds: 1), (_) => now());
}

/// Finished sessions of one target, newest first.
@riverpod
Stream<List<TimerRecord>> targetSessions(
  Ref ref,
  TimerTargetType type,
  String targetId,
) => ref.watch(timerRepositoryProvider).watchForTarget(type, targetId);

/// What the system says about notifications now (permission on or off).
/// Invalidate it when the app comes back to the front.
@riverpod
Future<TimerNotificationStatus> notificationStatus(Ref ref) =>
    ref.watch(timerNotificationPortProvider).status();

/// Every finished session, live.
@riverpod
Stream<List<TimerRecord>> finishedSessions(Ref ref) =>
    ref.watch(timerRepositoryProvider).watchFinished();

/// The title and project of what a timer runs on.
@riverpod
Future<TimerTargetInfo> timerTargetInfo(
  Ref ref,
  TimerTargetType type,
  String? targetId,
) => ref.watch(timerServiceProvider).describe(type, targetId);

/// The open timer of each task (by task id), for the ▶ buttons of task rows.
@riverpod
Map<String, TimerRecord> openTaskTimers(Ref ref) {
  final open = ref.watch(openTimersProvider).value ?? const <TimerRecord>[];
  return {
    for (final r in open)
      if (r.targetType == TimerTargetType.task && r.targetId != null)
        r.targetId!: r,
  };
}

/// The open timer of each routine (by routine id).
@riverpod
Map<String, TimerRecord> openRoutineTimers(Ref ref) {
  final open = ref.watch(openTimersProvider).value ?? const <TimerRecord>[];
  return {
    for (final r in open)
      if (r.targetType == TimerTargetType.routine && r.targetId != null)
        r.targetId!: r,
  };
}

/// Whether the app rebuilds the timer notification at start and on resume.
/// Only Android has one; tests override it to check the wiring.
@Riverpod(keepAlive: true)
bool timerResyncEnabled(Ref ref) => Platform.isAndroid;

/// The sessions of one logical day (not cancelled), live.
@riverpod
Stream<List<TimerRecord>> daySessions(Ref ref, LogicalDate date) =>
    ref.watch(timerRepositoryProvider).watchDay(date);

/// The finished time of every task over all days, by task id, live.
@riverpod
Stream<Map<String, int>> finishedTaskWork(Ref ref) =>
    ref.watch(timerRepositoryProvider).watchFinishedTaskWork();
