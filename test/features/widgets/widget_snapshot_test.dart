import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/core/engines/recurrence/recurrence.dart';
import 'package:task_flow/core/notifications/widget_port.dart';
import 'package:task_flow/core/settings/settings.dart';
import 'package:task_flow/features/routines/domain/routine.dart';
import 'package:task_flow/features/widgets/presentation/widget_providers.dart';

import '../../dnt34/work_support.dart';

/// What the home screen widgets are told (DNT-34 F5-F8): facts of the data,
/// from which the hour of the end and the state follow at any moment.
void main() {
  late WorkApp app;

  setUp(() => app = WorkApp());

  Future<WidgetSnapshot> shown() async {
    app.container.listen(widgetSnapshotProvider, (_, _) {});
    await app.settle();
    final snapshot = app.container.read(widgetSnapshotProvider);
    return snapshot!;
  }

  int at(int hour, int minute, {int day = 1}) =>
      DateTime(2026, 12, day, hour, minute).millisecondsSinceEpoch;

  test('nothing is said before the data has answered', () async {
    await app.job(JobKind.gorev);
    final seen = <WidgetSnapshot?>[];
    app.container.listen(
      widgetSnapshotProvider,
      (_, next) => seen.add(next),
      fireImmediately: true,
    );
    expect(seen, [null]);
    await app.settle();
    // The first thing said is the whole truth, never an empty day.
    expect(seen.nonNulls.first.jobs, hasLength(1));
  });

  test('routines and tasks in the order of Bugün, with their time', () async {
    await app.routines.create(
      title: 'Vitamin',
      kind: RoutineKind.check,
      startDate: workDay,
      timeMode: TimeMode.exact,
      exactTime: 8 * 60 + 30,
    );
    await app.job(JobKind.adimli, title: 'Sabah');
    await app.job(JobKind.proje, title: 'Oku');
    await app.job(JobKind.gorev, title: 'Fatura', min: null);
    final s = await shown();
    expect(
      {for (final j in s.jobs) j.title: j.detail},
      {
        'Vitamin': '08:30',
        'Sabah': '30 dk',
        'Oku': '30 dk · Proje',
        'Fatura': '',
      },
    );
    expect(s.jobs.first.key, startsWith('routine:'));
    expect(s.jobs.last.key, startsWith('task:'));
    expect(s.restMin, 60);
    expect(s.remainingAt(app.now), 60);
    // The end moves with the clock while nobody works.
    expect(s.finishAt(at(9, 30)), at(10, 30));
    expect(s.finishAt(at(15, 7)), at(16, 7));
    expect(s.dayEndsAt, at(4, 0, day: 2));
  });

  test('a running timer: the end stands still until it is used up', () async {
    final id = await app.job(JobKind.gorev, title: 'Fatura');
    await app.job(JobKind.rutin);
    await app.start(JobKind.gorev, id);
    app.minutes(10);
    final s = await shown();
    expect(s.jobs.last.leftMin, 0);
    expect(s.runEndAt, at(10, 0));
    expect(s.restMin, 30);
    for (final m in [30, 40, 59]) {
      expect(s.finishAt(at(9, m)), at(10, 30), reason: '9:$m');
    }
    expect(s.remainingAt(at(9, 40)), 50);
    // Overtime: the rest slides again.
    expect(s.finishAt(at(10, 20)), at(10, 50));
    expect(s.remainingAt(at(10, 20)), 30);
    // The same data gives the same snapshot: no needless drawing.
    app.minutes(3);
    app.container.invalidate(widgetSnapshotProvider);
    expect(await shown(), s);
    expect(s.hashCode, (await shown()).hashCode);
  });

  test('a paused timer goes on where it stopped', () async {
    final id = await app.job(JobKind.gorev);
    final session = await app.start(JobKind.gorev, id);
    app.minutes(12);
    await app.work.timer.pause(session.id);
    app.minutes(5);
    final job = (await shown()).jobs.single;
    expect(job.plannedMs, 30 * 60000);
    expect(job.elapsedMs, 12 * 60000);
    expect(job.leftMin, 18);
  });

  test('the plan of a new timer is what TimerService would take', () async {
    final task = await app.job(JobKind.gorev, title: 'a', min: null);
    final timed = await app.job(JobKind.gorev, title: 'b');
    final s = await shown();
    for (final (id, job) in [(task, s.jobs.first), (timed, s.jobs.last)]) {
      final record = await app.start(JobKind.gorev, id);
      expect(job.plannedMs, record.session.plannedMs, reason: job.title);
    }
  });

  test('the next project task waits for an empty day', () async {
    final id = await app.job(JobKind.proje, title: 'Oku');
    await app.work.completeTask(id);
    final s = await shown();
    expect(s.jobs, isEmpty);
    expect(s.next!.title, 'sonraki');
    expect(s.next!.detail, 'Proje');
    expect(s.statusAt(app.now), 'done');
  });

  group('the state of the day', () {
    test('red comes by itself when the work no longer fits', () async {
      await app.job(JobKind.gorev, min: 60);
      final s = await shown();
      expect(s.statusAt(at(9, 30)), 'open');
      // One hour fits until 22:00 (the day ends at 23:00).
      expect(s.tightAt, at(22, 1));
      expect(s.statusAt(at(22, 0)), 'open');
      expect(s.statusAt(at(22, 1)), 'tight');
    });

    test('too much work or a passed deadline is red at once', () async {
      await app.job(JobKind.gorev, min: 15 * 60);
      expect((await shown()).statusAt(app.now), 'tight');

      final other = WorkApp();
      await other.tasks.create(
        title: 'Gecikmiş',
        plannedDate: workDay,
        deadline: workDay.addDays(-1),
      );
      app = other;
      final s = await shown();
      expect(s.jobs.single.overdue, isTrue);
      expect(s.statusAt(app.now), 'tight');
    });

    test('an overdue job that is not on the list counts too', () async {
      await app.tasks.create(title: 'Unutulan', deadline: workDay.addDays(-3));
      final s = await shown();
      expect(s.jobs, isEmpty);
      expect(s.overdueElsewhere, isTrue);
      expect(s.statusAt(app.now), 'tight');
    });

    test('an empty day and a closed one are done', () async {
      expect((await shown()).statusAt(app.now), 'done');
      final id = await app.job(JobKind.rutin);
      expect((await shown()).statusAt(app.now), 'open');
      await app.work.closeRoutines({id}, workDay, RoutineOutcome.skipped);
      expect((await shown()).statusAt(app.now), 'done');
    });
  });

  test('the 12-hour clock reaches the texts', () async {
    app.container.listen(settingProvider(AppSettings.clockFormat), (_, _) {});
    await app.settle();
    await app.container
        .read(settingsStoreProvider)
        .write(AppSettings.clockFormat, 'h12');
    await app.routines.create(
      title: 'Vitamin',
      kind: RoutineKind.check,
      startDate: workDay,
      timeMode: TimeMode.exact,
      exactTime: 20 * 60,
    );
    final s = await shown();
    expect(s.clock12, isTrue);
    expect(s.jobs.single.detail, contains('8:00'));
  });

  test('the noop port does nothing', () async {
    await const NoopWidgetPort().update(
      const WidgetSnapshot(jobs: [], texts: {}),
    );
  });
}
