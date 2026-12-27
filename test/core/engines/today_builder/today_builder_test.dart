import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/engines/project_flow/project_flow.dart';
import 'package:task_flow/core/engines/recurrence/recurrence.dart';
import 'package:task_flow/core/engines/recurrence/recurrence_rule.dart';
import 'package:task_flow/core/engines/today_builder/today_builder.dart';

const tabletBit = 2;
const desktopBit = 4;
const webBit = 8;

LogicalDate d(String text) => LogicalDate.parse(text);

final LogicalDate today = d('2026-12-02'); // Wednesday

TodayTask task(
  String id, {
  String? project,
  String? key,
  FlowStatus status = FlowStatus.open,
  String? planned,
  String? deadline,
  String? doneOn,
  int? doneAt,
  int visibleOn = 15,
}) => TodayTask(
  id: id,
  sortKey: key ?? id,
  projectId: project,
  status: status,
  plannedDate: planned == null ? null : d(planned),
  deadline: deadline == null ? null : d(deadline),
  doneOn: doneOn == null ? null : d(doneOn),
  doneAtMs: doneAt,
  visibleOn: visibleOn,
);

TodayProject project(
  String id, {
  TodayProjectType type = TodayProjectType.sequential,
  bool active = true,
  PoolPickMode pick = PoolPickMode.next,
}) => TodayProject(id: id, sortKey: id, type: type, active: active, pick: pick);

TodayRoutine routine(
  String id, {
  TodayRoutineKind kind = TodayRoutineKind.single,
  RecurrenceRule rule = const RecurrenceRule.daily(),
  bool active = true,
  DaySection? dayPart,
  int? exact,
  Map<LogicalDate, RoutineOutcome> logs = const {},
  List<PauseSpan> pauses = const [],
  bool carry = false,
  bool continueOnLocked = false,
  int visibleOn = 15,
  String start = '2026-11-01',
  String? end,
}) => TodayRoutine(
  id: id,
  sortKey: id,
  kind: kind,
  active: active,
  dayPart: dayPart,
  exactMinutes: exact,
  logs: logs,
  pauses: pauses,
  visibleOn: visibleOn,
  schedule: RoutineSchedule(
    rule: rule,
    startDate: d(start),
    endDate: end == null ? null : d(end),
    carryOver: carry,
    continueOnLocked: continueOnLocked,
  ),
);

TodayView build({
  List<TodayProject> projects = const [],
  List<TodayTask> tasks = const [],
  List<TodayRoutine> routines = const [],
  int deviceBit = phoneVisibleBit,
  Set<LogicalDate> locked = const {},
  LogicalDate? date,
}) => buildToday(
  date: date ?? today,
  projects: projects,
  tasks: tasks,
  routines: routines,
  deviceBit: deviceBit,
  lockedDays: locked,
);

List<String> ids(Iterable<TodayRoutineItem> items) => [
  for (final i in items) i.routineId,
];

void main() {
  group('sectionOfClockMinutes', () {
    test('uses the same boundaries as the routines list', () {
      expect(sectionOfClockMinutes(0), DaySection.night);
      expect(sectionOfClockMinutes(4 * 60 + 59), DaySection.night);
      expect(sectionOfClockMinutes(5 * 60), DaySection.morning);
      expect(sectionOfClockMinutes(11 * 60 + 59), DaySection.morning);
      expect(sectionOfClockMinutes(12 * 60), DaySection.noon);
      expect(sectionOfClockMinutes(16 * 60 + 59), DaySection.noon);
      expect(sectionOfClockMinutes(17 * 60), DaySection.evening);
      expect(sectionOfClockMinutes(20 * 60 + 59), DaySection.evening);
      expect(sectionOfClockMinutes(21 * 60), DaySection.night);
    });
  });

  group('nothing to show', () {
    test('an empty day has empty sections and a complete plan', () {
      final view = build();
      expect(view.routines, isEmpty);
      expect(view.tasks, isEmpty);
      expect(view.next, isEmpty);
      expect(view.overdue, isEmpty);
      expect(view.completed, isEmpty);
      expect(view.pools, isEmpty);
      expect(view.planComplete, isTrue);
    });
  });

  group('routines (section 1)', () {
    test('come by part of the day, those of any time last', () {
      final view = build(
        routines: [
          routine('anytime'),
          routine('evening', dayPart: DaySection.evening),
          routine('morning', dayPart: DaySection.morning),
          routine('chain', kind: TodayRoutineKind.chain),
          routine('workout', kind: TodayRoutineKind.workout),
        ],
      );
      expect(ids(view.routines), [
        'morning',
        'evening',
        'anytime',
        'chain',
        'workout',
      ]);
    });

    test('exact times sort by time, before the ones without', () {
      final view = build(
        routines: [
          routine('free', dayPart: DaySection.morning),
          routine('late', exact: 11 * 60),
          routine('early', exact: 7 * 60 + 30),
          routine('sameB', exact: 9 * 60),
          routine('sameA', exact: 9 * 60),
        ],
      );
      expect(ids(view.routines), ['early', 'sameA', 'sameB', 'late', 'free']);
      expect(view.routines.first.exactMinutes, 7 * 60 + 30);
    });

    test('an exact time wins over the part of the day', () {
      final view = build(
        routines: [
          routine('noon', dayPart: DaySection.noon),
          routine('r', dayPart: DaySection.morning, exact: 18 * 60),
        ],
      );
      expect(ids(view.routines), ['noon', 'r']);
    });

    test('a routine due on other days is left out', () {
      final view = build(
        routines: [
          routine('monday', rule: RecurrenceRule.weekly([1])),
          routine('wednesday', rule: RecurrenceRule.weekly([3])),
          routine('notStarted', start: '2026-12-03'),
          routine('ended', end: '2026-12-01'),
        ],
      );
      expect(ids(view.routines), ['wednesday']);
    });

    test('switched-off, paused and locked routines are left out', () {
      final view = build(
        routines: [
          routine('off', active: false),
          routine('paused', pauses: [PauseSpan(today, today)]),
          routine('locked'),
          routine('lockedButContinues', continueOnLocked: true),
        ],
        locked: {today},
      );
      expect(ids(view.routines), ['lockedButContinues']);
    });

    test('a closed routine moves to the completed section', () {
      final view = build(
        routines: [
          routine('done', logs: {today: RoutineOutcome.done}),
          routine('skipped', logs: {today: RoutineOutcome.skipped}),
          routine('open'),
        ],
      );
      expect(ids(view.routines), ['open']);
      // Skipped ones stay to be seen and opened again (DNT-34 D3).
      expect(view.completed.map((c) => (c.routineId, c.outcome)), [
        ('done', RoutineOutcome.done),
        ('skipped', RoutineOutcome.skipped),
      ]);
      expect(view.completed.first.taskId, isNull);
    });

    test('ek-haftalik-kapanan: done as often as asked, still among closed', () {
      final view = build(
        routines: [
          routine(
            'twice',
            rule: RecurrenceRule.timesPerWeek(1),
            logs: {today: RoutineOutcome.done},
          ),
          routine('missed', logs: {today: RoutineOutcome.missed}),
        ],
      );
      expect(view.routines, isEmpty);
      expect(view.completed.single.routineId, 'twice');
    });

    test('a carried-over routine shows with the day it was left on', () {
      final view = build(
        routines: [
          routine('carried', rule: RecurrenceRule.weekly([1]), carry: true),
        ],
      );
      final item = view.routines.single;
      expect(item.carriedFrom, d('2026-11-30'));
      expect(item.kind, TodayRoutineKind.single);
    });

    test('only routines for this device show', () {
      final routines = [
        routine('all'),
        routine('phoneOnly', visibleOn: phoneVisibleBit),
        routine('desktopOnly', visibleOn: desktopBit),
      ];
      expect(ids(build(routines: routines).routines), ['all', 'phoneOnly']);
      expect(ids(build(routines: routines, deviceBit: desktopBit).routines), [
        'all',
        'desktopOnly',
      ]);
      expect(ids(build(routines: routines, deviceBit: tabletBit).routines), [
        'all',
      ]);
      expect(ids(build(routines: routines, deviceBit: webBit).routines), [
        'all',
      ]);
    });

    test('around the 04:00 day boundary the date decides', () {
      // 03:59 on the 2nd is still the 1st (Tuesday): the Wednesday routine
      // is not due, the Tuesday one is.
      final routines = [
        routine('tuesday', rule: RecurrenceRule.weekly([2])),
        routine('wednesday', rule: RecurrenceRule.weekly([3])),
      ];
      final tuesday = build(routines: routines, date: d('2026-12-01'));
      expect(ids(tuesday.routines), ['tuesday']);
      final wednesday = build(routines: routines);
      expect(ids(wednesday.routines), ['wednesday']);
    });
  });

  test('the order does not depend on how the routines come in', () {
    final all = [
      routine('a', dayPart: DaySection.noon),
      routine('b', exact: 13 * 60),
      routine('c', exact: 12 * 60 + 30),
      routine('d'),
    ];
    for (final input in [all, all.reversed.toList()]) {
      expect(ids(build(routines: input).routines), ['c', 'b', 'a', 'd']);
    }
  });

  group('checks', () {
    test('stand among the routines, sorted the same way', () {
      final view = build(
        routines: [
          routine('late', kind: TodayRoutineKind.check, exact: 20 * 60),
          routine('early', kind: TodayRoutineKind.check, exact: 8 * 60),
          routine('none', kind: TodayRoutineKind.check),
          routine('single', exact: 9 * 60),
        ],
      );
      expect(ids(view.routines), ['early', 'single', 'late', 'none']);
    });

    test('a closed check goes to completed; not-needed counts too', () {
      final view = build(
        routines: [
          routine(
            'yes',
            kind: TodayRoutineKind.check,
            logs: {today: RoutineOutcome.done},
          ),
          routine(
            'no',
            kind: TodayRoutineKind.check,
            logs: {today: RoutineOutcome.notNeeded},
          ),
        ],
      );
      expect(view.routines, isEmpty);
      expect(view.completed.map((c) => c.outcome), [
        RoutineOutcome.done,
        RoutineOutcome.notNeeded,
      ]);
    });
  });

  group('tasks of today', () {
    test('those planned up to today: by project, the Inbox last', () {
      final view = build(
        projects: [project('q'), project('p')],
        tasks: [
          task('b', planned: '2026-12-02'),
          task('a', planned: '2026-12-01'),
          task('future', planned: '2026-12-03'),
          task('unplanned'),
          task('waiting', planned: '2026-12-02', status: FlowStatus.waiting),
          task('done', planned: '2026-12-02', status: FlowStatus.done),
          task('p2', project: 'p', planned: '2026-12-01'),
          task('p1', project: 'p', planned: '2026-12-02'),
          task('q1', project: 'q', planned: '2026-12-02'),
        ],
      );
      expect(view.tasks, ['p1', 'p2', 'q1', 'a', 'b']);
      expect(view.next, isEmpty);
    });

    test('a pool item planned for today is a task of today', () {
      final view = build(
        projects: [project('p', type: TodayProjectType.pool)],
        tasks: [
          task('a', project: 'p', planned: '2026-12-02'),
          task('b', project: 'p'),
        ],
      );
      expect(view.tasks, ['a']);
      expect(view.pools, [
        ['b'],
      ]);
    });

    test('tasks of held or unknown projects are not shown', () {
      final view = build(
        projects: [project('held', active: false)],
        tasks: [
          task('a', project: 'gone', planned: '2026-12-02'),
          task('b', project: 'held', planned: '2026-12-02'),
        ],
      );
      expect(view.tasks, isEmpty);
      expect(view.next, isEmpty);
    });
  });

  group('next from projects', () {
    List<String> next(TodayView view) => [for (final n in view.next) n.taskId];

    test('the first open task of every project, in project order', () {
      final view = build(
        projects: [
          project('c', type: TodayProjectType.parallel),
          project('a'),
          project('held', active: false),
          project('pool', type: TodayProjectType.pool),
          project('empty'),
        ],
        tasks: [
          task('c1', project: 'c'),
          task('c2', project: 'c'),
          task('a1', project: 'a', status: FlowStatus.done),
          task('a2', project: 'a', status: FlowStatus.waiting),
          task('a3', project: 'a'),
          task('a4', project: 'a'),
          task('h1', project: 'held'),
          task('p1', project: 'pool'),
          task('e1', project: 'empty', status: FlowStatus.done),
        ],
      );
      expect(next(view), ['a3', 'c1']);
      expect(view.next.first.projectId, 'a');
    });

    test('a next task taken into today leaves the section', () {
      final view = build(
        projects: [project('p')],
        tasks: [
          task('a', project: 'p', planned: '2026-12-02'),
          task('b', project: 'p'),
        ],
      );
      expect(view.tasks, ['a']);
      expect(next(view), isEmpty);
    });

    test('a late task of a held, deleted or unknown project is not late', () {
      final view = build(
        projects: [project('held', active: false), project('p')],
        tasks: [
          task('h', project: 'held', deadline: '2026-12-01'),
          task('g', project: 'gone', deadline: '2026-12-01'),
          task('p', project: 'p', deadline: '2026-12-01'),
          task('i', deadline: '2026-12-01'),
        ],
      );
      expect(next(view), ['p', 'i']);
      expect(view.overdue, {'p', 'i'});
    });

    test('an overdue task nobody planned is offered as well', () {
      final view = build(
        projects: [project('p')],
        tasks: [
          task('a', project: 'p', deadline: '2026-12-01'),
          task('b', project: 'p', deadline: '2026-12-01'),
          task('c', deadline: '2026-11-01'),
          task('d', deadline: '2026-11-01', planned: '2026-12-02'),
        ],
      );
      expect(next(view), ['a', 'b', 'c']);
      expect(view.next.last.projectId, isNull);
      expect(view.overdue, {'a', 'b', 'c', 'd'});
    });

    test('only tasks for this device count', () {
      final tasks = [
        task('a', project: 'p', visibleOn: desktopBit),
        task('b', project: 'p'),
      ];
      expect(next(build(projects: [project('p')], tasks: tasks)), ['b']);
      expect(
        next(
          build(projects: [project('p')], tasks: tasks, deviceBit: desktopBit),
        ),
        ['a'],
      );
    });
  });

  group('overdue (section 5)', () {
    test('open tasks with a deadline before today are marked', () {
      final view = build(
        projects: [project('p')],
        tasks: [
          task('late', project: 'p', deadline: '2026-12-01'),
          task('today', project: 'p', deadline: '2026-12-02'),
          task('later', project: 'p', deadline: '2026-12-09'),
          task('doneLate', deadline: '2026-11-01', status: FlowStatus.done),
          task('inboxLate', deadline: '2026-11-30'),
        ],
      );
      expect(view.overdue, {'late', 'inboxLate'});
    });
  });

  group('completed today (section 6)', () {
    test('lists tasks done today, newest first, then routine results', () {
      final view = build(
        tasks: [
          task('old', status: FlowStatus.done, doneOn: '2026-12-01'),
          task(
            'first',
            status: FlowStatus.done,
            doneOn: '2026-12-02',
            doneAt: 1,
          ),
          task(
            'second',
            status: FlowStatus.done,
            doneOn: '2026-12-02',
            doneAt: 5,
          ),
          task('noTime', status: FlowStatus.done, doneOn: '2026-12-02'),
          task('open'),
        ],
        routines: [
          routine('r', logs: {today: RoutineOutcome.done}),
        ],
      );
      expect(view.completed.map((c) => c.taskId ?? c.routineId), [
        'second',
        'first',
        'noTime',
        'r',
      ]);
    });

    test('done tasks hidden on this device are not listed', () {
      final view = build(
        tasks: [
          task(
            'a',
            status: FlowStatus.done,
            doneOn: '2026-12-02',
            visibleOn: desktopBit,
          ),
        ],
      );
      expect(view.completed, isEmpty);
    });
  });

  group('pools', () {
    test('every open item, in its order', () {
      final view = build(
        projects: [
          project('p1', type: TodayProjectType.pool),
          project('p2', type: TodayProjectType.pool),
          project('p3', type: TodayProjectType.pool, active: false),
          project('p4', type: TodayProjectType.pool),
        ],
        tasks: [
          task('a1', project: 'p1'),
          task('a2', project: 'p1'),
          task('b1', project: 'p2'),
          task('closed', project: 'p2', status: FlowStatus.done),
          task('c1', project: 'p3'),
          task('d1', project: 'p4', status: FlowStatus.done),
        ],
      );
      expect(view.pools, [
        ['a1', 'a2'],
        ['b1'],
      ]);
      expect(view.planComplete, isTrue);
    });

    test('a random pool starts at a seeded item that is stable for a day', () {
      final tasks = [for (var i = 0; i < 9; i++) task('t$i', project: 'p1')];
      List<String> pool(LogicalDate day) => build(
        projects: [
          project('p1', type: TodayProjectType.pool, pick: PoolPickMode.random),
        ],
        tasks: tasks,
        date: day,
      ).pools.single;
      expect(pool(today), pool(today));
      expect(pool(today), unorderedEquals([for (final t in tasks) t.id]));
      expect(poolSeed(today, 'p1'), isNot(poolSeed(today, 'p2')));
      expect(poolSeed(today, 'p1'), isNot(poolSeed(d('2026-12-03'), 'p1')));
      // Over many days the choice is not always the first item.
      final picks = {for (var i = 0; i < 20; i++) pool(today.addDays(i)).first};
      expect(picks.length, greaterThan(1));
    });
  });

  group('the plan is complete', () {
    test('only when no routine, check or task of today is open', () {
      expect(build(routines: [routine('r')]).planComplete, isFalse);
      expect(
        build(routines: [routine('c', kind: TodayRoutineKind.check)])
            .planComplete,
        isFalse,
      );
      expect(
        build(tasks: [task('a', planned: '2026-12-02')]).planComplete,
        isFalse,
      );
    });

    test('whatever the projects still hold', () {
      final view = build(
        projects: [project('p')],
        tasks: [task('a', project: 'p')],
      );
      expect(view.next, hasLength(1));
      expect(view.planComplete, isTrue);
    });
  });
}
