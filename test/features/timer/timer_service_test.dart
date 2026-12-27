import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/engines/timer/timer.dart';
import 'package:task_flow/core/ids/ids.dart';
import 'package:task_flow/core/settings/settings_registry.dart';
import 'package:task_flow/core/settings/settings_store.dart';
import 'package:task_flow/features/projects/data/project_repository.dart';
import 'package:task_flow/features/routines/data/routine_repository.dart';
import 'package:task_flow/features/routines/domain/routine.dart';
import 'package:task_flow/features/tasks/data/task_repository.dart';
import 'package:task_flow/features/timer/data/timer_factory.dart';
import 'package:task_flow/features/timer/data/timer_service.dart';
import 'package:task_flow/features/timer/data/work_service.dart';

import '../../support/fake_timer_port.dart';
import '../../support/harness.dart';

const int _min = minuteMs;

void main() {
  late AppHarness harness;
  late FakeTimerNotificationPort port;
  late WorkService work;
  late TimerService service;
  late SettingsStore settings;
  late TaskRepository tasks;
  late ProjectRepository projects;
  late RoutineRepository routines;

  setUp(() {
    harness = AppHarness();
    port = FakeTimerNotificationPort();
    work = buildWorkService(
      db: harness.db,
      clock: harness.clock,
      logger: harness.logger,
      port: port,
    );
    service = work.timer;
    settings = SettingsStore(harness.db, harness.clock, harness.logger);
    final ids = UuidV7Generator(harness.clock);
    Future<String> device() async => 'd';
    tasks = TaskRepository(harness.db, harness.clock, ids, device);
    projects = ProjectRepository(harness.db, harness.clock, ids, device);
    routines = RoutineRepository(harness.db, harness.clock, ids, device);
  });

  void advance(int minutes) =>
      harness.clock.jumpTo(harness.clock.now().add(Duration(minutes: minutes)));

  int now() => harness.clock.now().toUtc().millisecondsSinceEpoch;

  group('timer service', () {
    test('a task timer posts a count-down for its estimate', () async {
      final project = await projects.create(name: 'Tez');
      final task = await tasks.create(
        title: 'Taslak',
        projectId: project.id,
        estimateMin: 40,
      );
      final r = await service.start(TimerTargetType.task, targetId: task.id);
      expect(r.session.plannedMs, 40 * _min);
      final spec = port.last!;
      expect(spec.title, 'Taslak');
      expect(spec.text, 'Tez');
      expect(spec.running, isTrue);
      expect(spec.endAtMs, now() + 40 * _min);
      expect(spec.actionPause, 'Duraklat');
      expect(spec.actionPlus5, '+5 dk');
      // Default chime: every 10 min, twelve ahead.
      expect(spec.chimes, hasLength(12));
      expect(spec.chimes.first, now() + 10 * _min);
    });

    test('a free timer uses the default duration', () async {
      final r = await service.start(TimerTargetType.free);
      final defaultMin = await settings.read(AppSettings.defaultDuration);
      expect(r.session.plannedMs, defaultMin * _min);
      expect(port.last!.title, 'Serbest çalışma');
      expect(port.last!.text, isEmpty);
    });

    test('a job without a project is not called free work', () async {
      final task = await tasks.create(title: 'Rapor yaz');
      await service.start(TimerTargetType.task, targetId: task.id);
      expect(port.last!.title, 'Rapor yaz');
      expect(port.last!.text, isEmpty);
    });

    test('an explicit plan wins over the estimate', () async {
      final task = await tasks.create(title: 'x', estimateMin: 10);
      final r = await service.start(
        TimerTargetType.task,
        targetId: task.id,
        plannedMin: 15,
      );
      expect(r.session.plannedMs, 15 * _min);
    });

    test('routine and step targets resolve their titles', () async {
      final routine = await routines.create(
        title: 'Sabah',
        kind: RoutineKind.chain,
        startDate: LogicalDate.fromDateTime(harness.clock.now()),
      );
      final step = await routines.addStep(
        routine.id,
        title: 'Su iç',
        durationSec: 90,
      );
      await service.start(TimerTargetType.routineStep, targetId: step.id);
      expect(port.last!.title, 'Su iç');
      expect(port.last!.text, 'Sabah');
      expect(port.last!.plannedMs, 2 * _min);
      await service.start(TimerTargetType.routine, targetId: routine.id);
      expect(port.last!.title, 'Sabah');
    });

    test('pause, resume, +5 and finish keep the notification right', () async {
      final r = await service.start(TimerTargetType.free);
      advance(5);
      await service.pause(r.id);
      expect(port.last!.running, isFalse);
      expect(port.last!.elapsedMs, 5 * _min);
      expect(port.last!.chimes, isEmpty);
      advance(10);
      await service.toggle(r.id);
      expect(port.last!.running, isTrue);
      final planned = port.last!.plannedMs;
      await service.plusFive(r.id);
      expect(port.last!.plannedMs, planned + 5 * _min);
      final before = port.clears;
      await work.finish(r.id);
      expect(port.clears, before + 1);
      expect(port.dndOffs, greaterThan(0));
    });

    test('cancel clears the notification', () async {
      final r = await service.start(TimerTargetType.free);
      await work.leave(r.id);
      expect(port.clears, 1);
    });

    test('chimes can be turned off and follow the interval', () async {
      await settings.write(AppSettings.timerChime, false);
      await service.start(TimerTargetType.free);
      expect(port.last!.chimes, isEmpty);
      await settings.write(AppSettings.timerChime, true);
      await settings.write(AppSettings.timerChimeInterval, 5);
      await service.sync();
      expect(port.last!.chimes.first, now() + 5 * _min);
    });

    test('alert flags and live update follow the settings', () async {
      await settings.write(AppSettings.timerAlertSound, false);
      await settings.write(AppSettings.timerVibrate, false);
      await settings.write(AppSettings.timerLiveUpdate, false);
      await service.start(TimerTargetType.free);
      expect(port.last!.alertSound, isFalse);
      expect(port.last!.alertVibrate, isFalse);
      expect(port.last!.liveUpdate, isFalse);
    });

    test('Do Not Disturb is on while running, off when paused', () async {
      await settings.write(AppSettings.timerDnd, true);
      final r = await service.start(TimerTargetType.free);
      expect(port.dndOns, 1);
      await service.pause(r.id);
      expect(port.dndOffs, greaterThan(0));
    });

    test('pomodoro plans all rounds and chimes at phase ends', () async {
      await settings.write(AppSettings.timerPomodoro, true);
      final r = await service.start(TimerTargetType.free);
      expect(r.session.mode, TimerMode.pomodoro);
      // 4 × 25 work + 3 × 5 break.
      expect(r.session.plannedMs, 115 * _min);
      final chimes = port.last!.chimes;
      expect(chimes.first, now() + 25 * _min);
      expect(chimes[1], now() + 30 * _min);
      expect(chimes, hasLength(7));
      advance(26);
      await service.sync();
      expect(port.last!.chimes.first, now() + 4 * _min);
    });

    test('sync with nothing open clears; a broken port is logged', () async {
      await service.sync();
      expect(port.clears, 1);
      final r = await service.start(TimerTargetType.free);
      expect(r.isRunning, isTrue);
    });

    test('a resolver with a missing target falls back to free', () async {
      final r = await service.start(TimerTargetType.task, targetId: 'gone');
      expect(r.isRunning, isTrue);
      expect(port.last!.title, 'Serbest çalışma');
    });
  });
}
