// Value object with final fields; see the other engines.
// ignore_for_file: avoid_equals_and_hash_code_on_mutable_classes

import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/engines/day_boundary/day_boundary.dart';

/// One minute in milliseconds.
const int minuteMs = 60000;

/// The `+5 dk` step.
const int plusFiveMs = 5 * minuteMs;

/// `running ⇄ paused → finished | cancelled` (ENGINES §8).
enum TimerState {
  running,
  paused,
  finished,
  cancelled;

  /// Running or paused: the one open session.
  bool get isOpen => this == running || this == paused;
}

/// Plain count-down, or work/break rounds.
enum TimerMode { normal, pomodoro }

/// What the timer is for (DATA_MODEL `target_type`).
enum TimerTargetType { task, routine, routineStep, free }

/// A timer session; every number derives from these fields and the current
/// instant, there is no counter variable (H9). All instants are UTC epoch ms.
final class TimerSession {
  const new({
    required this.state,
    required this.startedAt,
    required this.plannedMs,
    this.pauseStartedAt,
    this.pausedTotalMs = 0,
    this.endedAt,
    this.mode = TimerMode.normal,
    this.pomodoroRound,
    this.manual = false,
  });

  final TimerState state;
  final int startedAt;
  final int plannedMs;
  final int? pauseStartedAt;
  final int pausedTotalMs;
  final int? endedAt;
  final TimerMode mode;
  final int? pomodoroRound;
  final bool manual;

  TimerSession copyWith({
    TimerState? state,
    int? plannedMs,
    int? pauseStartedAt,
    bool clearPauseStartedAt = false,
    int? pausedTotalMs,
    int? endedAt,
    int? pomodoroRound,
  }) => TimerSession(
    state: state ?? this.state,
    startedAt: startedAt,
    plannedMs: plannedMs ?? this.plannedMs,
    pauseStartedAt: clearPauseStartedAt
        ? null
        : pauseStartedAt ?? this.pauseStartedAt,
    pausedTotalMs: pausedTotalMs ?? this.pausedTotalMs,
    endedAt: endedAt ?? this.endedAt,
    mode: mode,
    pomodoroRound: pomodoroRound ?? this.pomodoroRound,
    manual: manual,
  );

  @override
  bool operator ==(Object other) =>
      other is TimerSession &&
      other.state == state &&
      other.startedAt == startedAt &&
      other.plannedMs == plannedMs &&
      other.pauseStartedAt == pauseStartedAt &&
      other.pausedTotalMs == pausedTotalMs &&
      other.endedAt == endedAt &&
      other.mode == mode &&
      other.pomodoroRound == pomodoroRound &&
      other.manual == manual;

  @override
  int get hashCode => Object.hash(
    state,
    startedAt,
    plannedMs,
    pauseStartedAt,
    pausedTotalMs,
    endedAt,
    mode,
    pomodoroRound,
    manual,
  );
}

/// A new running session.
TimerSession startSession({
  required int now,
  required int plannedMs,
  TimerMode mode = TimerMode.normal,
}) => TimerSession(
  state: TimerState.running,
  startedAt: now,
  plannedMs: plannedMs,
  mode: mode,
  pomodoroRound: mode == TimerMode.pomodoro ? 1 : null,
);

/// Time worked so far:
/// `(endedAt ?? (paused ? pauseStartedAt : now)) − startedAt − pausedTotal`.
/// Never negative, also when the system clock jumped back.
int elapsedMs(TimerSession s, int now) {
  final end =
      s.endedAt ??
      (s.state == TimerState.paused ? s.pauseStartedAt ?? now : now);
  final value = end - s.startedAt - s.pausedTotalMs;
  return value < 0 ? 0 : value;
}

/// `plannedMs − elapsed`; negative while in overtime.
int remainingMs(TimerSession s, int now) => s.plannedMs - elapsedMs(s, now);

/// Past the planned time: the display counts up (H1).
bool isOvertime(TimerSession s, int now) => remainingMs(s, now) < 0;

/// The number a display shows: remaining while counting down, the overtime
/// while counting up.
int displayMs(TimerSession s, int now) => remainingMs(s, now).abs();

/// Pauses a running session; anything else stays as it is.
TimerSession pauseSession(TimerSession s, int now) =>
    s.state == TimerState.running
    ? s.copyWith(state: TimerState.paused, pauseStartedAt: now)
    : s;

/// Resumes a paused session: the pause joins `pausedTotalMs`.
TimerSession resumeSession(TimerSession s, int now) {
  if (s.state != TimerState.paused) return s;
  final paused = now - (s.pauseStartedAt ?? now);
  return s.copyWith(
    state: TimerState.running,
    pausedTotalMs: s.pausedTotalMs + (paused < 0 ? 0 : paused),
    clearPauseStartedAt: true,
  );
}

/// `+5 dk` on an open session.
TimerSession plusFive(TimerSession s) =>
    s.state.isOpen ? s.copyWith(plannedMs: s.plannedMs + plusFiveMs) : s;

/// Ends an open session. A pause that is still running is closed first, so
/// the worked time stops at the pause.
TimerSession finishSession(TimerSession s, int now) {
  if (!s.state.isOpen) return s;
  final paused = s.state == TimerState.paused;
  return s.copyWith(
    state: TimerState.finished,
    endedAt: paused ? s.pauseStartedAt ?? now : now,
  );
}

/// Throws an open session away (no worked time is kept).
TimerSession cancelSession(TimerSession s, int now) =>
    s.state.isOpen ? s.copyWith(state: TimerState.cancelled, endedAt: now) : s;

/// "Bırak" (DNT-34): ends an open session and keeps its worked time, unless
/// that is less than a minute; then the session does not count.
TimerSession leaveSession(TimerSession s, int now) {
  final done = finishSession(s, now);
  return s.state.isOpen && elapsedMs(done, now) < minuteMs
      ? cancelSession(s, now)
      : done;
}

/// Starting a new session pauses the one that runs (H2); a paused or closed
/// session is returned unchanged.
TimerSession pauseForNewStart(TimerSession previous, int now) =>
    pauseSession(previous, now);

/// The instant the planned time is used up, for a running session; `null`
/// otherwise. `startedAt + pausedTotal + planned`.
int? endAt(TimerSession s) => s.state == TimerState.running
    ? s.startedAt + s.pausedTotalMs + s.plannedMs
    : null;

/// How many reminder chimes are scheduled ahead (ENGINES §8).
const int chimeLookahead = 12;

/// The next reminder chimes of a running session: one for every
/// [intervalMs] of worked time, after [now]. Empty while paused, closed or
/// with no interval. Pausing cancels them all, resuming rebuilds the list.
List<int> chimeTimes(
  TimerSession s,
  int now, {
  required int intervalMs,
  int count = chimeLookahead,
}) {
  if (s.state != TimerState.running || intervalMs <= 0) return const [];
  final origin = s.startedAt + s.pausedTotalMs;
  final worked = elapsedMs(s, now);
  final next = worked ~/ intervalMs + 1;
  return [for (var i = 0; i < count; i++) origin + (next + i) * intervalMs];
}

/// Where a pomodoro session is: round (1-based), break or work, and the time
/// left of that phase.
final class PomodoroPhase {
  const new({
    required this.round,
    required this.onBreak,
    required this.phaseRemainingMs,
    required this.finishedAll,
  });

  final int round;
  final bool onBreak;
  final int phaseRemainingMs;

  /// All rounds are done (the last break is not waited for).
  final bool finishedAll;

  @override
  bool operator ==(Object other) =>
      other is PomodoroPhase &&
      other.round == round &&
      other.onBreak == onBreak &&
      other.phaseRemainingMs == phaseRemainingMs &&
      other.finishedAll == finishedAll;

  @override
  int get hashCode =>
      Object.hash(round, onBreak, phaseRemainingMs, finishedAll);
}

/// Work/break rounds from the worked time (H7): [workMs] then [breakMs],
/// [rounds] times; the break after the last round is skipped.
PomodoroPhase pomodoroPhase(
  int elapsed, {
  required int workMs,
  required int breakMs,
  required int rounds,
}) {
  final cycle = workMs + breakMs;
  final total = workMs * rounds + breakMs * (rounds - 1);
  if (elapsed >= total) {
    return PomodoroPhase(
      round: rounds,
      onBreak: false,
      phaseRemainingMs: 0,
      finishedAll: true,
    );
  }
  final round = elapsed ~/ cycle + 1;
  final offset = elapsed % cycle;
  return offset < workMs
      ? PomodoroPhase(
          round: round,
          onBreak: false,
          phaseRemainingMs: workMs - offset,
          finishedAll: false,
        )
      : PomodoroPhase(
          round: round,
          onBreak: true,
          phaseRemainingMs: cycle - offset,
          finishedAll: false,
        );
}

/// The logical day a session belongs to: the day it started (ENGINES §8).
LogicalDate sessionDate(int startedAt, {required int dayStartMinutes}) =>
    logicalDate(
      DateTime.fromMillisecondsSinceEpoch(startedAt),
      dayStartMinutes: dayStartMinutes,
    );

/// A hand-edited finished session (H8): [startedAt] and [endedAt] are the
/// edited bounds, the pauses are dropped, `manual` is set.
TimerSession manualSession({
  required int startedAt,
  required int endedAt,
  TimerMode mode = TimerMode.normal,
}) {
  final end = endedAt < startedAt ? startedAt : endedAt;
  return TimerSession(
    state: TimerState.finished,
    startedAt: startedAt,
    plannedMs: end - startedAt,
    endedAt: end,
    mode: mode,
    manual: true,
  );
}
