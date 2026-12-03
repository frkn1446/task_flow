import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/engines/timer/timer.dart';
import 'package:task_flow/core/ids/ids.dart';
import 'package:task_flow/features/timer/data/timer_repository.dart';
import 'package:task_flow/features/timer/domain/timer_record.dart';

import '../../support/harness.dart';

const int _min = minuteMs;
const _dayStart = 240;

void main() {
  late AppHarness harness;
  late TimerRepository repo;

  setUp(() {
    harness = AppHarness();
    repo = TimerRepository(
      harness.db,
      harness.clock,
      UuidV7Generator(harness.clock),
      () async => 'device-1',
    );
  });

  void advance(int minutes) =>
      harness.clock.jumpTo(harness.clock.now().add(Duration(minutes: minutes)));

  int now() => harness.clock.now().toUtc().millisecondsSinceEpoch;

  Future<TimerRecord> start({String? target = 't1', int minutes = 25}) =>
      repo.start(
        targetType: TimerTargetType.task,
        targetId: target,
        plannedMs: minutes * _min,
        dayStartMinutes: _dayStart,
      );

  group('timer sessions (ROADMAP 1.8.2)', () {
    test('start stores a running session on the logical day', () async {
      final r = await start();
      expect(r.isRunning, isTrue);
      expect(r.isOpen, isTrue);
      expect(r.targetType, TimerTargetType.task);
      expect(r.targetId, 't1');
      expect(r.session.plannedMs, 25 * _min);
      expect(r.date, LogicalDate.fromDateTime(harness.clock.now()));
      expect((await repo.active())!.id, r.id);
      expect((await repo.get(r.id))!.id, r.id);
      expect(await repo.get('nope'), isNull);
    });

    test('pause, resume and the worked time', () async {
      final r = await start();
      advance(10);
      final p = (await repo.pause(r.id))!;
      expect(p.session.state, TimerState.paused);
      advance(20);
      final res = (await repo.resume(r.id))!;
      expect(res.session.pausedTotalMs, 20 * _min);
      advance(5);
      expect(elapsedMs(res.session, now()), 15 * _min);
      final t = (await repo.togglePause(r.id))!;
      expect(t.session.state, TimerState.paused);
      final t2 = (await repo.togglePause(r.id))!;
      expect(t2.isRunning, isTrue);
      expect(await repo.togglePause('nope'), isNull);
    });

    test('starting a new session pauses the running one (H2)', () async {
      final first = await start(target: 'a');
      advance(5);
      final second = await start(target: 'b');
      final open = await repo.open();
      expect(open, hasLength(2));
      expect(open.where((r) => r.isRunning).map((r) => r.id), [second.id]);
      final old = (await repo.get(first.id))!;
      expect(old.session.state, TimerState.paused);
      expect(elapsedMs(old.session, now()), 5 * _min);
      expect((await repo.active())!.id, second.id);
    });

    test('resuming a paused session pauses the running one', () async {
      final first = await start(target: 'a');
      advance(5);
      final second = await start(target: 'b');
      advance(5);
      final back = (await repo.resume(first.id))!;
      expect(back.isRunning, isTrue);
      expect((await repo.get(second.id))!.session.state, TimerState.paused);
      expect(await repo.resume('nope'), isNull);
      // Resuming a running session changes nothing.
      expect((await repo.resume(first.id))!.isRunning, isTrue);
    });

    test('active prefers running, else the latest paused', () async {
      expect(await repo.active(), isNull);
      final a = await start(target: 'a');
      advance(1);
      final b = await start(target: 'b');
      advance(1);
      await repo.pause(b.id);
      expect((await repo.active())!.id, b.id);
      await repo.resume(a.id);
      expect((await repo.active())!.id, a.id);
    });

    test('watchActive follows changes', () async {
      final seen = <String?>[];
      final sub = repo.watchActive().listen((r) => seen.add(r?.id));
      addTearDown(sub.cancel);
      await Future<void>.delayed(Duration.zero);
      final r = await start();
      await Future<void>.delayed(Duration.zero);
      await repo.finish(r.id);
      await Future<void>.delayed(Duration.zero);
      expect(seen.first, isNull);
      expect(seen, contains(r.id));
      expect(seen.last, isNull);
    });

    test('+5 dk, finish and cancel', () async {
      final r = await start(minutes: 10);
      final plus = (await repo.plusFiveMinutes(r.id))!;
      expect(plus.session.plannedMs, 15 * _min);
      advance(7);
      final f = (await repo.finish(r.id))!;
      expect(f.session.state, TimerState.finished);
      expect(elapsedMs(f.session, now() + 99 * _min), 7 * _min);
      expect(await repo.active(), isNull);
      final c = await start(target: 'c');
      expect((await repo.cancel(c.id))!.session.state, TimerState.cancelled);
      expect(await repo.pause('nope'), isNull);
    });

    test('a pomodoro session starts in round 1', () async {
      final r = await repo.start(
        targetType: TimerTargetType.free,
        plannedMs: 25 * _min,
        dayStartMinutes: _dayStart,
        mode: TimerMode.pomodoro,
      );
      expect(r.session.mode, TimerMode.pomodoro);
      expect(r.session.pomodoroRound, 1);
      expect(r.targetId, isNull);
      expect(r.targetType, TimerTargetType.free);
    });

    test('all target types round-trip', () async {
      for (final type in TimerTargetType.values) {
        final r = await repo.start(
          targetType: type,
          targetId: 'x',
          plannedMs: _min,
          dayStartMinutes: _dayStart,
        );
        expect((await repo.get(r.id))!.targetType, type);
      }
    });

    test('sessions of a target and their total', () async {
      final a = await start(target: 'a');
      advance(30);
      await repo.finish(a.id);
      final b = await start(target: 'a');
      advance(15);
      await repo.finish(b.id);
      await start(target: 'other');
      final list = await repo.forTarget(TimerTargetType.task, 'a');
      expect(list.map((r) => r.id), [b.id, a.id]);
      expect(totalWorkedMs(list, now()), 45 * _min);
      expect(await repo.forTarget(TimerTargetType.task, 'zzz'), isEmpty);
      expect(
        (await repo.watchForTarget(TimerTargetType.task, 'a').first).length,
        2,
      );
    });

    test('manual sessions: add, edit bounds, remove', () async {
      final from = DateTime(2026, 12, 1, 9);
      final m = await repo.addManual(
        targetType: TimerTargetType.task,
        targetId: 't9',
        startedAt: from,
        endedAt: from.add(const Duration(minutes: 40)),
        dayStartMinutes: _dayStart,
      );
      expect(m.session.manual, isTrue);
      expect(elapsedMs(m.session, 0), 40 * _min);
      expect(m.date, LogicalDate(2026, 12, 1));
      final e = (await repo.editBounds(
        m.id,
        startedAt: DateTime(2026, 12, 2, 2),
        endedAt: DateTime(2026, 12, 2, 3),
        dayStartMinutes: _dayStart,
      ))!;
      expect(elapsedMs(e.session, 0), 60 * _min);
      // 02:00 is before the 04:00 day start: still 1 Dec.
      expect(e.date, LogicalDate(2026, 12, 1));
      expect(
        await repo.editBounds(
          'nope',
          startedAt: from,
          endedAt: from,
          dayStartMinutes: _dayStart,
        ),
        isNull,
      );
      await repo.remove(m.id);
      expect(await repo.get(m.id), isNull);
      expect(await repo.forTarget(TimerTargetType.task, 't9'), isEmpty);
    });
  });
}
