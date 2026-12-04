import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/engines/recurrence/recurrence.dart';
import 'package:task_flow/core/engines/stats/stats.dart';

void main() {
  final today = LogicalDate(2026, 12, 10);
  LogicalDate d(int day) => LogicalDate(2026, 12, day);

  test('ranges', () {
    expect(statsRange(StatsPeriod.day, today).start, today);
    expect(statsRange(StatsPeriod.week, today).start, d(4));
    expect(
      statsRange(StatsPeriod.month, today).start,
      LogicalDate(2026, 11, 11),
    );
    final all = statsRange(StatsPeriod.all, today);
    expect(all.start, isNull);
    expect(all.contains(LogicalDate(2000, 1, 1)), isTrue);
    expect(all.contains(d(11)), isFalse);
    final week = statsRange(StatsPeriod.week, today);
    expect(week.contains(d(4)), isTrue);
    expect(week.contains(d(3)), isFalse);
  });

  group('overview', () {
    final tasks = [
      StatTask(doneOn: d(9), actualMin: 30, estimateMin: 20, projectId: 'a'),
      StatTask(doneOn: d(8), actualMin: 0, estimateMin: 40, projectId: 'b'),
      StatTask(doneOn: d(1), actualMin: 10, estimateMin: 10, projectId: 'a'),
    ];
    final sessions = [
      StatSession(date: d(9), minutes: 30, projectId: 'a'),
      StatSession(date: d(9), minutes: 15, projectId: 'a'),
      StatSession(date: d(8), minutes: 20, projectId: 'b'),
      StatSession(date: d(1), minutes: 99),
    ];
    final week = statsRange(StatsPeriod.week, today);

    test('counts, focus, planned against used, per day', () {
      final o = overview(range: week, tasks: tasks, sessions: sessions);
      expect(o.completed, 2);
      expect(o.focusMin, 65);
      expect(o.plannedMin, 60);
      expect(o.usedMin, 65);
      expect(o.usage, closeTo(65 / 60, 1e-9));
      expect(o.focusByDay.map((e) => (e.date, e.minutes)), [
        (d(8), 20),
        (d(9), 45),
      ]);
    });

    test('a project filter and an empty range', () {
      final o = overview(
        range: week,
        tasks: tasks,
        sessions: sessions,
        projectId: 'a',
      );
      expect((o.completed, o.focusMin), (1, 45));
      final none = overview(
        range: statsRange(StatsPeriod.day, today),
        tasks: tasks,
        sessions: sessions,
      );
      expect(none.usage, isNull);
      expect(none.focusByDay, isEmpty);
    });
  });

  test('project times, the most first; no project is null', () {
    final r = projectTimes(
      range: statsRange(StatsPeriod.all, today),
      sessions: [
        StatSession(date: d(1), minutes: 10, projectId: 'a'),
        StatSession(date: d(2), minutes: 50, projectId: 'b'),
        StatSession(date: d(3), minutes: 10),
        StatSession(date: d(4), minutes: 5, projectId: 'a'),
        StatSession(date: d(20), minutes: 500, projectId: 'z'),
      ],
    );
    expect(
      [for (final e in r) (e.projectId, e.minutes)],
      [('b', 50), ('a', 15), (null, 10)],
    );
  });

  test('equal project times fall back to the id', () {
    final r = projectTimes(
      range: statsRange(StatsPeriod.all, today),
      sessions: [
        StatSession(date: d(1), minutes: 10, projectId: 'b'),
        StatSession(date: d(1), minutes: 10, projectId: 'a'),
      ],
    );
    expect([for (final e in r) e.projectId], ['a', 'b']);
  });

  test('pace series: straight line against logged progress', () {
    final s = paceSeries(
      total: 10,
      start: d(1),
      deadline: d(11),
      today: d(4),
      logs: [(date: d(2), amount: 3), (date: d(4), amount: 2)],
    );
    expect(s.length, 4);
    expect([for (final p in s) p.actual], [0, 3, 3, 5]);
    expect(s.last.expected, 3);
    final past = paceSeries(
      total: 10,
      start: d(1),
      deadline: d(3),
      today: d(9),
      logs: const [],
    );
    expect(past.length, 3);
    expect(past.last.expected, 10);
    final same = paceSeries(
      total: 4,
      start: d(1),
      deadline: d(1),
      today: d(1),
      logs: const [],
    );
    expect(same.single.expected, 4);
  });

  group('estimate accuracy', () {
    final all = statsRange(StatsPeriod.all, today);
    test('mean relative error, ratio, filter', () {
      final a = estimateAccuracy(
        range: all,
        tasks: [
          StatTask(
            doneOn: d(1),
            actualMin: 15,
            estimateMin: 10,
            projectId: 'a',
          ),
          StatTask(
            doneOn: d(2),
            actualMin: 10,
            estimateMin: 10,
            projectId: 'a',
          ),
          StatTask(doneOn: d(3), actualMin: 5, estimateMin: 10, projectId: 'b'),
          StatTask(doneOn: d(4), actualMin: 0, estimateMin: 10),
          StatTask(doneOn: d(5), actualMin: 9),
        ],
      );
      expect(a.count, 3);
      expect(a.percent, 67);
      expect((a.estimatedMin, a.actualMin), (30, 30));
      expect(a.ratio, 1);
      expect(
        estimateAccuracy(
          range: all,
          tasks: [
            StatTask(
              doneOn: d(1),
              actualMin: 15,
              estimateMin: 10,
              projectId: 'a',
            ),
          ],
          projectId: 'b',
        ).percent,
        isNull,
      );
    });

    test('a wild miss bottoms out at 0 and no data has no ratio', () {
      final a = estimateAccuracy(
        range: all,
        tasks: [StatTask(doneOn: d(1), actualMin: 100, estimateMin: 10)],
      );
      expect(a.percent, 0);
      expect(estimateAccuracy(range: all, tasks: const []).ratio, isNull);
    });
  });

  test('routine rates leave "not needed" out and sort by rate', () {
    final r = routineRates(
      range: statsRange(StatsPeriod.all, today),
      results: [
        (routineId: 'a', date: d(1), outcome: RoutineOutcome.done),
        (routineId: 'a', date: d(2), outcome: RoutineOutcome.missed),
        (routineId: 'b', date: d(1), outcome: RoutineOutcome.done),
        (routineId: 'b', date: d(2), outcome: RoutineOutcome.notNeeded),
        (routineId: 'c', date: d(1), outcome: RoutineOutcome.skipped),
        (routineId: 'a', date: d(30), outcome: RoutineOutcome.done),
      ],
    );
    expect(
      [for (final e in r) (e.routineId, e.done, e.total)],
      [('b', 1, 1), ('a', 1, 2), ('c', 0, 1)],
    );
    expect(r[1].rate, 0.5);
    expect(const RoutineRate(routineId: 'x', done: 0, total: 0).rate, 0);
  });

  test('best per day keeps the highest value', () {
    final r = bestPerDay([
      (date: d(3), value: 50),
      (date: d(1), value: 40),
      (date: d(3), value: 60),
      (date: d(1), value: 30),
    ]);
    expect(
      [for (final e in r) (e.date, e.value)],
      [(d(1), 40.0), (d(3), 60.0)],
    );
  });

  group('3.4 extras', () {
    final all = statsRange(StatsPeriod.all, today);

    test('hour heat by weekday and starting hour', () {
      final g = hourHeat(
        range: all,
        sessions: [
          StatSession(date: d(7), minutes: 30, startHour: 9), // Monday
          StatSession(date: d(7), minutes: 20, startHour: 9),
          StatSession(date: d(9), minutes: 10, startHour: 23), // Wednesday
          StatSession(date: d(9), minutes: 99),
          StatSession(date: d(9), minutes: 5, startHour: 30),
          StatSession(date: d(20), minutes: 5, startHour: 1),
        ],
      );
      expect(g.length, 7);
      expect(g[0][9], 50);
      expect(g[2][23], 10);
      expect(g.expand((r) => r).fold<int>(0, (a, b) => a + b), 60);
    });

    test('week compare', () {
      final r = weekCompare(
        today: today,
        tasks: [
          StatTask(doneOn: d(9), actualMin: 0, projectId: 'a'),
          StatTask(doneOn: d(2), actualMin: 0, projectId: 'a'),
        ],
        sessions: [
          StatSession(date: d(9), minutes: 30, projectId: 'a'),
          StatSession(date: d(2), minutes: 10, projectId: 'a'),
        ],
        projectId: 'a',
      );
      expect((r.current.completed, r.current.focusMin), (1, 30));
      expect((r.previous.completed, r.previous.focusMin), (1, 10));
    });

    test('most postponed', () {
      final r = topPostponed([
        (id: 'a', title: 'B', count: 2),
        (id: 'b', title: 'A', count: 2),
        (id: 'c', title: 'C', count: 5),
        (id: 'd', title: 'D', count: 0),
      ], limit: 3);
      expect([for (final e in r) e.id], ['c', 'b', 'a']);
      expect(topPostponed(const []), isEmpty);
    });

    test('average interval of a check item', () {
      expect(averageIntervalDays([d(1), d(4), d(7)]), 3);
      expect(averageIntervalDays([d(1), d(1)]), isNull);
      expect(averageIntervalDays(const []), isNull);
      expect(averageIntervalDays([d(10), d(1), d(4)]), 4.5);
    });

    test('csv rows per day', () {
      final rows = statsCsvRows(
        range: all,
        tasks: [
          StatTask(doneOn: d(2), actualMin: 0, projectId: 'a'),
          StatTask(doneOn: d(2), actualMin: 0, projectId: 'a'),
          StatTask(doneOn: d(3), actualMin: 0, projectId: 'b'),
        ],
        sessions: [
          StatSession(date: d(3), minutes: 15, projectId: 'a'),
          StatSession(date: d(5), minutes: 10, projectId: 'a'),
        ],
        projectId: 'a',
      );
      expect(rows, [
        ['2026-12-02', 2, 0],
        ['2026-12-03', 0, 15],
        ['2026-12-05', 0, 10],
      ]);
    });
  });
}
