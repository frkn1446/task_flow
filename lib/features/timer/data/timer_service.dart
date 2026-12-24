import 'dart:ui' show Locale;

import 'package:task_flow/core/clock/clock.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/engines/day_boundary/day_boundary.dart';
import 'package:task_flow/core/engines/timer/timer.dart';
import 'package:task_flow/core/logging/logging.dart';
import 'package:task_flow/core/notifications/timer_notification_port.dart';
import 'package:task_flow/core/settings/settings_registry.dart';
import 'package:task_flow/core/settings/settings_store.dart';
import 'package:task_flow/features/timer/data/timer_repository.dart';
import 'package:task_flow/features/timer/data/timer_target_resolver.dart';
import 'package:task_flow/features/timer/domain/timer_record.dart';
import 'package:task_flow/features/timer/domain/timer_target_info.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// Runs the timer: changes sessions through [TimerRepository] and keeps the
/// notification, its alarms and Do Not Disturb in step (ROADMAP 1.8.3–1.8.11).
/// Plain constructor dependencies only, so a notification action in a
/// headless engine can build one too.
class TimerService {
  new({
    required TimerRepository repository,
    required this._port,
    required this._clock,
    required this._settings,
    required this._resolver,
    required this._logger,
    AppLocalizations? l10n,
  }) : _repo = repository,
       _l10n = l10n ?? lookupAppLocalizations(const Locale('tr'));

  final TimerRepository _repo;
  final TimerNotificationPort _port;
  final Clock _clock;
  final SettingsStore _settings;
  final TimerTargetResolver _resolver;
  final AppLogger _logger;
  final AppLocalizations _l10n;

  TimerRepository get repository => _repo;

  /// The title of what a timer runs on; a free timer has the generic one.
  Future<TimerTargetInfo> describe(
    TimerTargetType type,
    String? targetId,
  ) async =>
      await _resolver.resolve(
        type,
        targetId,
        weekday: (await today()).weekday,
      ) ??
      TimerTargetInfo(title: _l10n.timerFreeTitle);

  int get _now => _clock.now().toUtc().millisecondsSinceEpoch;

  /// The logical day now.
  Future<LogicalDate> today() async => logicalDate(
    _clock.now(),
    dayStartMinutes: await _settings.read(AppSettings.dayStart),
  );

  /// Starts a timer on a target, or resumes the one that is still open on
  /// it: a job never has two (DNT-34).
  Future<TimerRecord> start(
    TimerTargetType type, {
    String? targetId,
    int? plannedMin,
  }) async {
    final open = targetId == null ? null : await _repo.openFor(type, targetId);
    final record = open == null
        ? await begin(type, targetId: targetId, plannedMin: plannedMin)
        : (await _repo.resume(open.id))!;
    await sync();
    return record;
  }

  /// Writes a new running session without touching the notification.
  /// [plannedMin] defaults to what is left of the target's estimate, else
  /// the default duration setting; in pomodoro mode the plan is all the
  /// rounds.
  Future<TimerRecord> begin(
    TimerTargetType type, {
    String? targetId,
    int? plannedMin,
  }) async {
    final day = await today();
    final info = await _resolver.resolve(type, targetId, weekday: day.weekday);
    final pomodoro = await _settings.read(AppSettings.timerPomodoro);
    final dayStart = await _settings.read(AppSettings.dayStart);
    final TimerMode mode;
    final int plannedMs;
    if (pomodoro) {
      mode = TimerMode.pomodoro;
      final (work, rest, rounds) = await _pomodoroSettings();
      plannedMs = (work * rounds + rest * (rounds - 1)) * minuteMs;
    } else {
      mode = TimerMode.normal;
      final fallback = await _settings.read(AppSettings.defaultDuration);
      final estimate = info?.estimateMin;
      final left = estimate == null || targetId == null
          ? 0
          : estimate * minuteMs -
                await _repo.workedMs(
                  type,
                  targetId,
                  date: type == TimerTargetType.task ? null : day,
                );
      plannedMs = plannedMin != null
          ? plannedMin * minuteMs
          : left >= minuteMs
          ? left
          : fallback * minuteMs;
    }
    return await _repo.start(
      targetType: type,
      targetId: targetId,
      plannedMs: plannedMs,
      dayStartMinutes: dayStart,
      mode: mode,
    );
  }

  Future<(int, int, int)> _pomodoroSettings() async => (
    await _settings.read(AppSettings.pomodoroWork),
    await _settings.read(AppSettings.pomodoroBreak),
    await _settings.read(AppSettings.pomodoroRounds),
  );

  Future<TimerRecord?> pause(String id) => _then(_repo.pause(id));

  Future<TimerRecord?> resume(String id) => _then(_repo.resume(id));

  Future<TimerRecord?> toggle(String id) => _then(_repo.togglePause(id));

  Future<TimerRecord?> plusFive(String id) => _then(_repo.plusFiveMinutes(id));

  Future<TimerRecord?> _then(Future<TimerRecord?> change) async {
    final record = await change;
    await sync();
    return record;
  }

  /// Makes the notification, alarms and Do Not Disturb match the database:
  /// run on every change, at app start and after a reboot (ENGINES §8, H9).
  Future<void> sync() async {
    try {
      final record = await _repo.active();
      if (record == null) {
        await _port.clear();
        await _port.dndOff();
        return;
      }
      final dnd = await _settings.read(AppSettings.timerDnd);
      if (record.isRunning && dnd) {
        await _port.dndOn();
      } else {
        await _port.dndOff();
      }
      await _port.show(await _spec(record));
    } on Object catch (error, stack) {
      _logger.error(
        'timer',
        'Could not sync the notification',
        error: error,
        stackTrace: stack,
      );
    }
  }

  Future<TimerNotificationSpec> _spec(TimerRecord record) async {
    final session = record.session;
    final now = _now;
    final info = await describe(record.targetType, record.targetId);
    final chimeOn = await _settings.read(AppSettings.timerChime);
    final intervalMin = await _settings.read(AppSettings.timerChimeInterval);
    final pomodoro = session.mode == TimerMode.pomodoro;
    final chimes = pomodoro
        ? await _pomodoroBoundaries(session, now)
        : (chimeOn
              ? chimeTimes(session, now, intervalMs: intervalMin * minuteMs)
              : const <int>[]);
    return TimerNotificationSpec(
      sessionId: record.id,
      title: info.title,
      text: info.subtitle ?? _l10n.timerFreeTitle,
      running: record.isRunning,
      endAtMs: endAt(session) ?? now,
      plannedMs: session.plannedMs,
      elapsedMs: elapsedMs(session, now),
      pausedText: _l10n.timerNotifPaused,
      overtimeText: _l10n.timerNotifOvertime,
      actionPause: _l10n.actionPause,
      actionResume: _l10n.actionResume,
      actionFinish: _l10n.actionFinish,
      actionPlus5: _l10n.actionPlusFive,
      timeUpTitle: _l10n.timerTimeUpTitle,
      timeUpText: _l10n.timerTimeUpText(info.title),
      alertSound: await _settings.read(AppSettings.timerAlertSound),
      alertVibrate: await _settings.read(AppSettings.timerVibrate),
      chimeText: pomodoro
          ? _l10n.timerPomodoroPhaseChange
          : _l10n.timerChimeText,
      chimes: chimes,
      liveUpdate: await _settings.read(AppSettings.timerLiveUpdate),
      targetKey: switch (record.targetType) {
        TimerTargetType.task => 'task:${record.targetId}',
        TimerTargetType.routine => 'routine:${record.targetId}',
        _ => '',
      },
    );
  }

  /// Pomodoro: the instants a work or break phase ends.
  Future<List<int>> _pomodoroBoundaries(TimerSession s, int now) async {
    if (s.state != TimerState.running) return const [];
    final (work, rest, rounds) = await _pomodoroSettings();
    final origin = s.startedAt + s.pausedTotalMs;
    final worked = elapsedMs(s, now);
    final result = <int>[];
    var at = 0;
    for (var round = 1; round <= rounds; round++) {
      at += work * minuteMs;
      if (at > worked) result.add(origin + at);
      if (round < rounds) {
        at += rest * minuteMs;
        if (at > worked) result.add(origin + at);
      }
    }
    return result.take(chimeLookahead).toList();
  }
}
