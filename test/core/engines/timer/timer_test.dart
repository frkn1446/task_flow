import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/engines/timer/timer.dart';

const _min = minuteMs;

void main() {
  final base = DateTime(2026, 12, 1, 10).millisecondsSinceEpoch;
  TimerSession run([int planned = 25 * _min]) =>
      startSession(now: base, plannedMs: planned);

  group('state machine and elapsed formula', () {
    test('a started session counts from its start', () {
      final s = run();
      expect(s.state, TimerState.running);
      expect(s.pomodoroRound, isNull);
      expect(elapsedMs(s, base + 5 * _min), 5 * _min);
      expect(remainingMs(s, base + 5 * _min), 20 * _min);
      expect(isOvertime(s, base + 5 * _min), isFalse);
      expect(displayMs(s, base + 5 * _min), 20 * _min);
    });

    test('pause then resume chain keeps the worked time', () {
      var s = run();
      s = pauseSession(s, base + 10 * _min);
      expect(s.state, TimerState.paused);
      // Time stands still while paused.
      expect(elapsedMs(s, base + 50 * _min), 10 * _min);
      s = resumeSession(s, base + 30 * _min);
      expect(s.state, TimerState.running);
      expect(s.pausedTotalMs, 20 * _min);
      expect(s.pauseStartedAt, isNull);
      expect(elapsedMs(s, base + 35 * _min), 15 * _min);
      s = pauseSession(s, base + 40 * _min);
      s = resumeSession(s, base + 45 * _min);
      expect(s.pausedTotalMs, 25 * _min);
      expect(elapsedMs(s, base + 50 * _min), 25 * _min);
    });

    test('pause and resume ignore the wrong state', () {
      final s = run();
      expect(resumeSession(s, base + _min), s);
      final p = pauseSession(s, base + _min);
      expect(pauseSession(p, base + 2 * _min), p);
      final f = finishSession(s, base + 3 * _min);
      expect(pauseSession(f, base + 4 * _min), f);
      expect(resumeSession(f, base + 4 * _min), f);
    });

    test('resume with a clock that went back adds no negative pause', () {
      final p = pauseSession(run(), base + 10 * _min);
      final r = resumeSession(p, base + 5 * _min);
      expect(r.pausedTotalMs, 0);
    });

    test('a paused session without a pause start falls back to now', () {
      const odd = TimerSession(
        state: TimerState.paused,
        startedAt: 0,
        plannedMs: 10,
      );
      expect(elapsedMs(odd, 7), 7);
      expect(resumeSession(odd, 9).pausedTotalMs, 0);
      expect(finishSession(odd, 9).endedAt, 9);
    });

    test('overtime counts up', () {
      final s = run(10 * _min);
      final now = base + 13 * _min;
      expect(remainingMs(s, now), -3 * _min);
      expect(isOvertime(s, now), isTrue);
      expect(displayMs(s, now), 3 * _min);
      expect(isOvertime(s, base + 10 * _min), isFalse);
    });

    test('+5 dk extends the plan and ends the overtime', () {
      var s = run(10 * _min);
      final now = base + 12 * _min;
      s = plusFive(s);
      expect(s.plannedMs, 15 * _min);
      expect(remainingMs(s, now), 3 * _min);
      s = plusFive(pauseSession(s, now));
      expect(s.plannedMs, 20 * _min);
      final done = finishSession(s, now);
      expect(plusFive(done), done);
    });

    test('finish stops the clock; a paused finish ends at the pause', () {
      final s = run();
      final f = finishSession(s, base + 12 * _min);
      expect(f.state, TimerState.finished);
      expect(f.endedAt, base + 12 * _min);
      expect(elapsedMs(f, base + 99 * _min), 12 * _min);
      final paused = pauseSession(s, base + 8 * _min);
      final fp = finishSession(paused, base + 30 * _min);
      expect(fp.endedAt, base + 8 * _min);
      expect(elapsedMs(fp, base + 99 * _min), 8 * _min);
      expect(finishSession(f, base + 50 * _min), f);
    });

    test('cancel closes an open session only', () {
      final c = cancelSession(run(), base + _min);
      expect(c.state, TimerState.cancelled);
      expect(c.endedAt, base + _min);
      expect(cancelSession(c, base + 2 * _min), c);
    });

    test('a new start pauses the running one (H2)', () {
      final old = run();
      final paused = pauseForNewStart(old, base + 4 * _min);
      expect(paused.state, TimerState.paused);
      expect(paused.pauseStartedAt, base + 4 * _min);
      expect(pauseForNewStart(paused, base + 9 * _min), paused);
    });

    test('a system clock set back never gives negative time', () {
      final s = run();
      expect(elapsedMs(s, base - 5 * _min), 0);
      // The stored pause start is after "now" after a clock change too.
      final p = pauseSession(s, base + 10 * _min);
      expect(elapsedMs(p, base - _min), 10 * _min);
    });

    test('a clock set forward counts the jump as work', () {
      final s = run();
      expect(elapsedMs(s, base + 3 * 60 * _min), 180 * _min);
    });

    test('state helpers', () {
      expect(TimerState.running.isOpen, isTrue);
      expect(TimerState.paused.isOpen, isTrue);
      expect(TimerState.finished.isOpen, isFalse);
      expect(TimerState.cancelled.isOpen, isFalse);
    });
  });

  group('scheduled events', () {
    test('endAt of a running session moves with pauses and +5', () {
      var s = run(10 * _min);
      expect(endAt(s), base + 10 * _min);
      s = pauseSession(s, base + 4 * _min);
      expect(endAt(s), isNull);
      s = resumeSession(s, base + 9 * _min);
      expect(endAt(s), base + 15 * _min);
      s = plusFive(s);
      expect(endAt(s), base + 20 * _min);
      expect(endAt(finishSession(s, base + 11 * _min)), isNull);
    });

    test('chimes: the next twelve every interval of worked time', () {
      final s = run(60 * _min);
      final chimes = chimeTimes(s, base + 25 * _min, intervalMs: 10 * _min);
      expect(chimes, hasLength(12));
      expect(chimes.first, base + 30 * _min);
      expect(chimes.last, base + 140 * _min);
      expect(chimes[1] - chimes[0], 10 * _min);
    });

    test('chimes after a pause follow the worked time', () {
      var s = run(60 * _min);
      s = pauseSession(s, base + 15 * _min);
      expect(chimeTimes(s, base + 20 * _min, intervalMs: 10 * _min), isEmpty);
      s = resumeSession(s, base + 35 * _min);
      final chimes = chimeTimes(s, base + 35 * _min, intervalMs: 10 * _min);
      // 15 min worked: next chime after 5 more minutes of work.
      expect(chimes.first, base + 40 * _min);
    });

    test('exactly on a chime the next one is a full interval away', () {
      final chimes = chimeTimes(
        run(),
        base + 10 * _min,
        intervalMs: 10 * _min,
        count: 2,
      );
      expect(chimes, [base + 20 * _min, base + 30 * _min]);
    });

    test('no chimes without an interval or after the end', () {
      expect(chimeTimes(run(), base, intervalMs: 0), isEmpty);
      final f = finishSession(run(), base + _min);
      expect(chimeTimes(f, base + _min, intervalMs: _min), isEmpty);
    });
  });

  group('pomodoro (H7)', () {
    PomodoroPhase at(int minutes) => pomodoroPhase(
      minutes * _min,
      workMs: 25 * _min,
      breakMs: 5 * _min,
      rounds: 3,
    );

    test('a pomodoro session starts in round 1', () {
      final s = startSession(
        now: base,
        plannedMs: 25 * _min,
        mode: TimerMode.pomodoro,
      );
      expect(s.mode, TimerMode.pomodoro);
      expect(s.pomodoroRound, 1);
    });

    test('work, break and the next round', () {
      expect(at(0).round, 1);
      expect(at(0).onBreak, isFalse);
      expect(at(10).phaseRemainingMs, 15 * _min);
      expect(at(25).onBreak, isTrue);
      expect(at(25).phaseRemainingMs, 5 * _min);
      expect(at(29).phaseRemainingMs, _min);
      expect(at(30).round, 2);
      expect(at(30).onBreak, isFalse);
      expect(at(55).onBreak, isTrue);
      expect(at(60).round, 3);
    });

    test('the last break is skipped and the set is finished', () {
      expect(at(84).finishedAll, isFalse);
      expect(at(85).finishedAll, isTrue);
      expect(at(85).round, 3);
      expect(at(85).phaseRemainingMs, 0);
      expect(at(200).finishedAll, isTrue);
    });

    test('phases compare by value', () {
      expect(at(10), at(10));
      expect(at(10).hashCode, at(10).hashCode);
      expect(at(10) == at(11), isFalse);
    });
  });

  group('days and manual edits', () {
    test('a session belongs to the day it started', () {
      // 23:50 on 1 Dec, ends after midnight: still 1 Dec (day start 04:00).
      final late = DateTime(2026, 12, 1, 23, 50).millisecondsSinceEpoch;
      expect(
        sessionDate(late, dayStartMinutes: 240),
        LogicalDate(2026, 12, 1),
      );
      final early = DateTime(2026, 12, 2, 3, 59).millisecondsSinceEpoch;
      expect(
        sessionDate(early, dayStartMinutes: 240),
        LogicalDate(2026, 12, 1),
      );
      final after = DateTime(2026, 12, 2, 4).millisecondsSinceEpoch;
      expect(
        sessionDate(after, dayStartMinutes: 240),
        LogicalDate(2026, 12, 2),
      );
    });

    test('a manual session is finished, flagged and as long as its span', () {
      final m = manualSession(startedAt: base, endedAt: base + 40 * _min);
      expect(m.manual, isTrue);
      expect(m.state, TimerState.finished);
      expect(elapsedMs(m, base + 999 * _min), 40 * _min);
      expect(m.plannedMs, 40 * _min);
    });

    test('an end before the start gives an empty session', () {
      final m = manualSession(startedAt: base, endedAt: base - _min);
      expect(elapsedMs(m, base), 0);
    });

    test('sessions compare by value and copy', () {
      final a = run();
      expect(a, run());
      expect(a.hashCode, run().hashCode);
      expect(a == a.copyWith(plannedMs: 1), isFalse);
      expect(a.copyWith(pomodoroRound: 2).pomodoroRound, 2);
      expect(manualSession(startedAt: 1, endedAt: 2).copyWith().manual, isTrue);
    });
  });
}
