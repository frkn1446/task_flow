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
  int? minutes,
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
  estimateMin: minutes,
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
  TodaySettings settings = const TodaySettings(),
  LogicalDate? date,
}) => buildToday(
  date: date ?? today,
  projects: projects,
  tasks: tasks,
  routines: routines,
  deviceBit: deviceBit,
  lockedDays: locked,
  settings: settings,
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
      expect(view.checks, isEmpty);
      expect(view.projects, isEmpty);
      expect(view.inbox, isEmpty);
      expect(view.overdue, isEmpty);
      expect(view.completed, isEmpty);
      expect(view.ifTimeAllows.taskIds, isEmpty);
      expect(view.planComplete, isTrue);
    });
  });

  group('routines (section 1)', () {
    test('are grouped by part of the day, empty parts left out', () {
      final view = build(
        routines: [
          routine('anytime'),
          routine('evening', dayPart: DaySection.evening),
          routine('morning', dayPart: DaySection.morning),
          routine('chain', kind: TodayRoutineKind.chain),
          routine('workout', kind: TodayRoutineKind.workout),
        ],
      );
      expect(view.routines.map((g) => g.section), [
        DaySection.morning,
        DaySection.evening,
        DaySection.anytime,
      ]);
      expect(ids(view.routines[2].items), ['anytime', 'chain', 'workout']);
      expect(view.checks, isEmpty);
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
      final morning = view.routines.single;
      expect(morning.section, DaySection.morning);
      expect(ids(morning.items), ['early', 'sameA', 'sameB', 'late', 'free']);
      expect(morning.items.first.exactMinutes, 7 * 60 + 30);
    });

    test('an exact time wins over the part of the day', () {
      final view = build(
        routines: [routine('r', dayPart: DaySection.morning, exact: 18 * 60)],
      );
      expect(view.routines.single.section, DaySection.evening);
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
      expect(ids(view.routines.single.items), ['wednesday']);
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
      expect(ids(view.routines.single.items), ['lockedButContinues']);
    });

    test('a closed routine moves to the completed section', () {
      final view = build(
        routines: [
          routine('done', logs: {today: RoutineOutcome.done}),
          routine('skipped', logs: {today: RoutineOutcome.skipped}),
          routine('open'),
        ],
      );
      expect(ids(view.routines.single.items), ['open']);
      expect(view.completed, hasLength(1));
      expect(view.completed.single.routineId, 'done');
      expect(view.completed.single.outcome, RoutineOutcome.done);
      expect(view.completed.single.taskId, isNull);
    });

    test('a carried-over routine shows with the day it was left on', () {
      final view = build(
        routines: [
          routine('carried', rule: RecurrenceRule.weekly([1]), carry: true),
        ],
      );
      final item = view.routines.single.items.single;
      expect(item.carriedFrom, d('2026-11-30'));
      expect(item.kind, TodayRoutineKind.single);
    });

    test('only routines for this device show', () {
      final routines = [
        routine('all'),
        routine('phoneOnly', visibleOn: phoneVisibleBit),
        routine('desktopOnly', visibleOn: desktopBit),
      ];
      expect(ids(build(routines: routines).routines.single.items), [
        'all',
        'phoneOnly',
      ]);
      expect(
        ids(
          build(
            routines: routines,
            deviceBit: desktopBit,
          ).routines.single.items,
        ),
        ['all', 'desktopOnly'],
      );
      expect(
        ids(
          build(routines: routines, deviceBit: tabletBit).routines.single.items,
        ),
        ['all'],
      );
      expect(
        ids(build(routines: routines, deviceBit: webBit).routines.single.items),
        ['all'],
      );
    });

    test('around the 04:00 day boundary the date decides', () {
      // 03:59 on the 2nd is still the 1st (Tuesday): the Wednesday routine
      // is not due, the Tuesday one is.
      final routines = [
        routine('tuesday', rule: RecurrenceRule.weekly([2])),
        routine('wednesday', rule: RecurrenceRule.weekly([3])),
      ];
      final tuesday = build(routines: routines, date: d('2026-12-01'));
      expect(ids(tuesday.routines.single.items), ['tuesday']);
      final wednesday = build(routines: routines);
      expect(ids(wednesday.routines.single.items), ['wednesday']);
    });
  });

  group('checks (section 2)', () {
    test('check items have their own section, sorted like routines', () {
      final view = build(
        routines: [
          routine('late', kind: TodayRoutineKind.check, exact: 20 * 60),
          routine('early', kind: TodayRoutineKind.check, exact: 8 * 60),
          routine('none', kind: TodayRoutineKind.check),
          routine('single'),
        ],
      );
      expect(ids(view.checks), ['early', 'late', 'none']);
      expect(ids(view.routines.single.items), ['single']);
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
      expect(view.checks, isEmpty);
      expect(view.completed.map((c) => c.outcome), [
        RoutineOutcome.done,
        RoutineOutcome.notNeeded,
      ]);
    });
  });

  group('projects (section 3)', () {
    test('a sequential project shows its active task and faded next ones', () {
      final view = build(
        projects: [project('p')],
        tasks: [
          for (final id in ['a', 'b', 'c', 'd', 'e', 'f'])
            task(id, project: 'p', minutes: 10),
        ],
      );
      final block = view.projects.single;
      expect(block.projectId, 'p');
      expect(block.taskIds, ['a']);
      expect(block.dimmedIds, ['b', 'c', 'd']);
      expect(block.hiddenCount, 2);
      expect(block.remainingMinutes, 60);
      expect(block.progress, 0);
    });

    test('the upcoming mode and count follow the settings', () {
      final tasks = [
        for (final id in ['a', 'b', 'c']) task(id, project: 'p'),
      ];
      final compact = build(
        projects: [project('p')],
        tasks: tasks,
        settings: const TodaySettings(upcoming: UpcomingMode.activeOnly),
      );
      expect(compact.projects.single.dimmedIds, isEmpty);
      expect(compact.projects.single.hiddenCount, 2);
      final one = build(
        projects: [project('p')],
        tasks: tasks,
        settings: const TodaySettings(dimmedCount: 1),
      );
      expect(one.projects.single.dimmedIds, ['b']);
      expect(one.projects.single.hiddenCount, 1);
    });

    test('waiting tasks are passed over; done ones count in progress', () {
      final view = build(
        projects: [project('p')],
        tasks: [
          task('a', project: 'p', status: FlowStatus.done),
          task('b', project: 'p', status: FlowStatus.waiting),
          task('c', project: 'p'),
        ],
      );
      expect(view.projects.single.taskIds, ['c']);
      expect(view.projects.single.progress, closeTo(1 / 3, 1e-9));
    });

    test('a task planned for today also shows, in list order', () {
      final view = build(
        projects: [project('p')],
        tasks: [
          task('a', project: 'p'),
          task('b', project: 'p'),
          task('c', project: 'p', planned: '2026-12-02'),
          task('d', project: 'p', planned: '2026-12-03'),
          task('e', project: 'p', planned: '2026-12-01'),
        ],
      );
      final block = view.projects.single;
      expect(block.taskIds, ['a', 'c', 'e']);
      // A planned task is no longer faded.
      expect(block.dimmedIds, ['b', 'd']);
    });

    test('a free project shows planned tasks and, by setting, the first', () {
      final tasks = [
        task('a', project: 'p'),
        task('b', project: 'p', planned: '2026-12-02'),
        task('c', project: 'p'),
      ];
      final withFirst = build(
        projects: [project('p', type: TodayProjectType.parallel)],
        tasks: tasks,
      );
      expect(withFirst.projects.single.taskIds, ['a', 'b']);
      expect(withFirst.projects.single.dimmedIds, isEmpty);
      final plannedOnly = build(
        projects: [project('p', type: TodayProjectType.parallel)],
        tasks: tasks,
        settings: const TodaySettings(showFirstOfFree: false),
      );
      expect(plannedOnly.projects.single.taskIds, ['b']);
    });

    test('a free project with nothing planned or open leaves no block', () {
      final view = build(
        projects: [project('p', type: TodayProjectType.parallel)],
        tasks: [task('a', project: 'p', status: FlowStatus.done)],
        settings: const TodaySettings(showFirstOfFree: false),
      );
      expect(view.projects, isEmpty);
    });

    test('projects are in project order; held ones and pools are left out', () {
      final view = build(
        projects: [
          project('c'),
          project('a'),
          project('held', active: false),
          project('pool', type: TodayProjectType.pool),
        ],
        tasks: [
          task('c1', project: 'c'),
          task('a1', project: 'a'),
          task('h1', project: 'held'),
          task('p1', project: 'pool'),
        ],
      );
      expect(view.projects.map((b) => b.projectId), ['a', 'c']);
    });

    test('a project without open tasks has no block', () {
      final view = build(
        projects: [project('p')],
        tasks: [task('a', project: 'p', status: FlowStatus.done)],
      );
      expect(view.projects, isEmpty);
    });

    test('tasks of an unknown project are not shown', () {
      final view = build(tasks: [task('a', project: 'gone')]);
      expect(view.projects, isEmpty);
      expect(view.inbox, isEmpty);
    });

    test('only tasks for this device count', () {
      final tasks = [
        task('a', project: 'p', visibleOn: desktopBit),
        task('b', project: 'p'),
      ];
      expect(
        build(projects: [project('p')], tasks: tasks).projects.single.taskIds,
        ['b'],
      );
      expect(
        build(
          projects: [project('p')],
          tasks: tasks,
          deviceBit: desktopBit,
        ).projects.single.taskIds,
        ['a'],
      );
    });
  });

  group('inbox (section 4)', () {
    test('open Inbox tasks planned up to today show, by order', () {
      final view = build(
        tasks: [
          task('b', planned: '2026-12-02'),
          task('a', planned: '2026-12-01'),
          task('future', planned: '2026-12-03'),
          task('unplanned'),
          task('waiting', planned: '2026-12-02', status: FlowStatus.waiting),
          task('done', planned: '2026-12-02', status: FlowStatus.done),
          task('inProject', project: 'p', planned: '2026-12-02'),
        ],
      );
      expect(view.inbox, ['a', 'b']);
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

  group('if time allows (section 7)', () {
    List<TodayProject> pools([
      PoolPickMode a = PoolPickMode.next,
      PoolPickMode b = PoolPickMode.next,
    ]) => [
      project('p1', type: TodayProjectType.pool, pick: a),
      project('p2', type: TodayProjectType.pool, pick: b),
    ];

    final poolTasks = [
      task('a1', project: 'p1'),
      task('a2', project: 'p1'),
      task('a3', project: 'p1'),
      task('b1', project: 'p2'),
      task('b2', project: 'p2'),
      task('closed', project: 'p2', status: FlowStatus.done),
    ];

    test('shows the top item of the first pool by default', () {
      final view = build(projects: pools(), tasks: poolTasks);
      expect(view.ifTimeAllows.taskIds, ['a1']);
      expect(view.ifTimeAllows.planComplete, isTrue);
    });

    test('count N takes the next candidates; 0 hides the section', () {
      final two = build(
        projects: pools(),
        tasks: poolTasks,
        settings: const TodaySettings(ifTimeAllowsCount: 2),
      );
      expect(two.ifTimeAllows.taskIds, ['a1', 'a2']);
      final all = build(
        projects: pools(),
        tasks: poolTasks,
        settings: const TodaySettings(ifTimeAllowsCount: 50),
      );
      expect(all.ifTimeAllows.taskIds, ['a1', 'a2', 'a3', 'b1', 'b2']);
      final none = build(
        projects: pools(),
        tasks: poolTasks,
        settings: const TodaySettings(ifTimeAllowsCount: 0),
      );
      expect(none.ifTimeAllows.taskIds, isEmpty);
    });

    test('"başka göster" moves the choice on and wraps around', () {
      List<String> at(int offset) => build(
        projects: pools(),
        tasks: poolTasks,
        settings: TodaySettings(poolOffset: offset),
      ).ifTimeAllows.taskIds;
      expect(at(1), ['a2']);
      expect(at(3), ['b1']);
      expect(at(5), ['a1']);
      expect(at(-4), ['a1']);
    });

    test('a random pool starts at a seeded item that is stable for a day', () {
      final tasks = [for (var i = 0; i < 9; i++) task('t$i', project: 'p1')];
      List<String> pick(LogicalDate day) => build(
        projects: [
          project('p1', type: TodayProjectType.pool, pick: PoolPickMode.random),
        ],
        tasks: tasks,
        date: day,
      ).ifTimeAllows.taskIds;
      expect(pick(today), pick(today));
      expect(poolSeed(today, 'p1'), poolSeed(today, 'p1'));
      expect(poolSeed(today, 'p1'), isNot(poolSeed(today, 'p2')));
      expect(poolSeed(today, 'p1'), isNot(poolSeed(d('2026-12-03'), 'p1')));
      // Over many days the choice is not always the first item.
      final picks = {
        for (var i = 0; i < 20; i++) pick(today.addDays(i)).single,
      };
      expect(picks.length, greaterThan(1));
    });

    test('pools without open items give nothing', () {
      final view = build(
        projects: pools(),
        tasks: [task('x', project: 'p1', status: FlowStatus.done)],
      );
      expect(view.ifTimeAllows.taskIds, isEmpty);
      expect(build(projects: pools()).ifTimeAllows.taskIds, isEmpty);
    });

    test('a pool of a held project gives nothing', () {
      final view = build(
        projects: [project('p1', type: TodayProjectType.pool, active: false)],
        tasks: [task('a', project: 'p1')],
      );
      expect(view.ifTimeAllows.taskIds, isEmpty);
    });

    test('"only after the plan": hidden while something is open', () {
      const after = TodaySettings(ifTimeAllowsShow: IfTimeAllowsShow.afterPlan);
      final open = build(
        projects: pools(),
        tasks: [
          ...poolTasks,
          task('inbox', planned: '2026-12-02'),
        ],
        settings: after,
      );
      expect(open.ifTimeAllows.taskIds, isEmpty);
      expect(open.planComplete, isFalse);
      final finished = build(
        projects: pools(),
        tasks: [
          ...poolTasks,
          task('inbox', planned: '2026-12-02', status: FlowStatus.done),
        ],
        settings: after,
      );
      expect(finished.ifTimeAllows.taskIds, ['a1']);
      expect(finished.planComplete, isTrue);
    });

    test('"always" shows pool items while the plan is open', () {
      final view = build(
        projects: pools(),
        tasks: [
          ...poolTasks,
          task('inbox', planned: '2026-12-02'),
        ],
      );
      expect(view.ifTimeAllows.taskIds, ['a1']);
      expect(view.ifTimeAllows.planComplete, isFalse);
    });

    test('pool tasks never appear in projects or the inbox', () {
      final view = build(
        projects: pools(),
        tasks: [task('a', project: 'p1', planned: '2026-12-02')],
      );
      expect(view.projects, isEmpty);
      expect(view.inbox, isEmpty);
    });
  });

  group('the plan is complete only when every section is closed', () {
    test(
      'an open routine, check, project task or inbox task keeps it open',
      () {
        expect(build(routines: [routine('r')]).planComplete, isFalse);
        expect(
          build(routines: [routine('c', kind: TodayRoutineKind.check)])
              .planComplete,
          isFalse,
        );
        expect(
          build(
            projects: [project('p')],
            tasks: [task('a', project: 'p')],
          ).planComplete,
          isFalse,
        );
        expect(
          build(tasks: [task('a', planned: '2026-12-02')]).planComplete,
          isFalse,
        );
      },
    );

    test('faded next tasks do not keep it open', () {
      final view = build(
        projects: [project('p')],
        tasks: [
          task('a', project: 'p', status: FlowStatus.done),
          task('b', project: 'p', status: FlowStatus.waiting),
        ],
      );
      expect(view.planComplete, isTrue);
    });
  });
}
