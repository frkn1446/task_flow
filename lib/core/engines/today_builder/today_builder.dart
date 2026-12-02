import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/engines/fractional_index/fractional_index.dart';
import 'package:task_flow/core/engines/project_flow/project_flow.dart';
import 'package:task_flow/core/engines/recurrence/recurrence.dart';

/// How a project hands out its tasks.
enum TodayProjectType { sequential, parallel, pool }

/// The kinds of routine the builder tells apart: checks have their own
/// section.
enum TodayRoutineKind { single, chain, check, workout }

/// The parts of the day the routines section is grouped by.
enum DaySection { morning, noon, evening, night, anytime }

/// How a pool picks its item.
enum PoolPickMode { next, random }

/// When the "if time allows" section shows.
enum IfTimeAllowsShow { always, afterPlan }

/// The section a time of day (minutes after midnight) belongs to: from
/// 05:00 morning, from 12:00 noon, from 17:00 evening, from 21:00 night.
DaySection sectionOfClockMinutes(int minutes) {
  if (minutes < 5 * 60) return DaySection.night;
  if (minutes < 12 * 60) return DaySection.morning;
  if (minutes < 17 * 60) return DaySection.noon;
  if (minutes < 21 * 60) return DaySection.evening;
  return DaySection.night;
}

/// A task as the builder needs it.
final class TodayTask {
  const new({
    required this.id,
    required this.sortKey,
    this.projectId,
    this.status = FlowStatus.open,
    this.plannedDate,
    this.deadline,
    this.doneOn,
    this.doneAtMs,
    this.estimateMin,
    this.repeatable = false,
    this.visibleOn = 15,
  });

  final String id;
  final String sortKey;

  /// `null` = Inbox.
  final String? projectId;
  final FlowStatus status;

  /// "I will do this today" (a day on or before today brings it in).
  final LogicalDate? plannedDate;
  final LogicalDate? deadline;

  /// The logical day a done task was finished on, and when (epoch ms).
  final LogicalDate? doneOn;
  final int? doneAtMs;
  final int? estimateMin;
  final bool repeatable;
  final int visibleOn;

  bool get isOpen => status == FlowStatus.open;

  FlowTask get flowTask => FlowTask(
    id: id,
    sortKey: sortKey,
    status: status,
    estimateMin: estimateMin,
  );
}

/// A project as the builder needs it. Only projects that are `active` are
/// passed; held, someday and archived ones are filtered out before.
final class TodayProject {
  const new({
    required this.id,
    required this.sortKey,
    this.type = TodayProjectType.sequential,
    this.active = true,
    this.pick = PoolPickMode.next,
  });

  final String id;
  final String sortKey;
  final TodayProjectType type;

  /// Status `active` (not on hold, someday or archived).
  final bool active;

  /// How a pool picks its item.
  final PoolPickMode pick;
}

/// A routine as the builder needs it, with its results and pauses.
final class TodayRoutine {
  const new({
    required this.id,
    required this.sortKey,
    required this.schedule,
    this.kind = TodayRoutineKind.single,
    this.active = true,
    this.dayPart,
    this.exactMinutes,
    this.logs = const {},
    this.pauses = const [],
    this.visibleOn = 15,
  });

  final String id;
  final String sortKey;
  final RoutineSchedule schedule;
  final TodayRoutineKind kind;
  final bool active;

  /// The part of the day when no exact time is set.
  final DaySection? dayPart;

  /// An exact time of day in minutes after midnight (wins over [dayPart]).
  final int? exactMinutes;

  /// The explicit results by day (enough days back to cover the carry-over).
  final Map<LogicalDate, RoutineOutcome> logs;

  /// The pauses that apply to this routine (its own and the global ones).
  final List<PauseSpan> pauses;
  final int visibleOn;

  DaySection get section => exactMinutes != null
      ? sectionOfClockMinutes(exactMinutes!)
      : (dayPart ?? DaySection.anytime);
}

/// What the Today screen is built with: the settings of the builder.
final class TodaySettings {
  const new({
    this.upcoming = UpcomingMode.faded,
    this.dimmedCount = defaultDimmedCount,
    this.showFirstOfFree = true,
    this.ifTimeAllowsCount = 1,
    this.ifTimeAllowsShow = IfTimeAllowsShow.always,
    this.poolOffset = 0,
  });

  final UpcomingMode upcoming;
  final int dimmedCount;

  /// A free project also shows its first open task (not only the ones
  /// planned for today).
  final bool showFirstOfFree;

  /// How many items the "if time allows" section holds; 0 hides it.
  final int ifTimeAllowsCount;
  final IfTimeAllowsShow ifTimeAllowsShow;

  /// "Başka göster": how far the day's choice has moved on.
  final int poolOffset;
}

/// An open routine of today.
final class TodayRoutineItem {
  const new({
    required this.routineId,
    required this.kind,
    this.exactMinutes,
    this.carriedFrom,
  });

  final String routineId;
  final TodayRoutineKind kind;
  final int? exactMinutes;

  /// The day a carried-over routine was left open on.
  final LogicalDate? carriedFrom;
}

/// The open routines of one part of the day.
final class TodayRoutineGroup {
  const new(this.section, this.items);

  final DaySection section;
  final List<TodayRoutineItem> items;
}

/// What an active project brings to today.
final class TodayProjectBlock {
  const new({
    required this.projectId,
    required this.taskIds,
    required this.dimmedIds,
    required this.hiddenCount,
    required this.progress,
    required this.remainingMinutes,
  });

  final String projectId;

  /// The tasks to do: the active one(s), plus the ones planned for today.
  final List<String> taskIds;

  /// The faded next tasks of a sequential project.
  final List<String> dimmedIds;

  /// How many later tasks are not shown ("+N").
  final int hiddenCount;

  /// Done share of the project (0–1).
  final double progress;
  final int remainingMinutes;
}

/// Something finished today: a task or a routine.
final class TodayCompleted {
  const new({this.taskId, this.routineId, this.outcome});

  final String? taskId;
  final String? routineId;
  final RoutineOutcome? outcome;
}

/// The "if time allows" section.
final class TodayIfTimeAllows {
  const new({required this.taskIds, required this.planComplete});

  final List<String> taskIds;

  /// Everything in the plan is closed: the section is highlighted.
  final bool planComplete;
}

/// The whole Today screen as data (ENGINES §4).
final class TodayView {
  const new({
    required this.routines,
    required this.checks,
    required this.projects,
    required this.inbox,
    required this.overdue,
    required this.completed,
    required this.ifTimeAllows,
  });

  /// Open routines by part of the day (empty parts left out).
  final List<TodayRoutineGroup> routines;

  /// Open check items.
  final List<TodayRoutineItem> checks;
  final List<TodayProjectBlock> projects;

  /// Open Inbox tasks planned for today (or earlier).
  final List<String> inbox;

  /// Open tasks whose deadline has passed.
  final Set<String> overdue;
  final List<TodayCompleted> completed;
  final TodayIfTimeAllows ifTimeAllows;

  /// Nothing is open in the plan (routines, checks, projects, Inbox).
  bool get planComplete => ifTimeAllows.planComplete;
}

/// Seed of the "random" pool pick: the same for one pool on one day.
int poolSeed(LogicalDate date, String poolId) {
  var hash = 0x811c9dc5;
  for (final unit in '${date.toIso()}|$poolId'.codeUnits) {
    hash = ((hash ^ unit) * 0x01000193) & 0x7fffffff;
  }
  return hash;
}

/// The `visible_on` bit of a phone (tablet 2, desktop 4, web 8).
const phoneVisibleBit = 1;

/// Builds the Today screen for [date] (ENGINES §4).
///
/// Everything not meant for the device ([deviceBit], `visible_on`),
/// inactive routines and
/// projects that are not active are left out; [lockedDays] hide routines
/// that do not continue on locked days.
TodayView buildToday({
  required LogicalDate date,
  required Iterable<TodayProject> projects,
  required Iterable<TodayTask> tasks,
  required Iterable<TodayRoutine> routines,
  int deviceBit = phoneVisibleBit,
  Set<LogicalDate> lockedDays = const {},
  TodaySettings settings = const TodaySettings(),
}) {
  bool onDevice(int visibleOn) => visibleOn & deviceBit != 0;
  final shownTasks = [
    for (final t in tasks)
      if (onDevice(t.visibleOn)) t,
  ];
  final byProject = <String?, List<TodayTask>>{};
  for (final t in shownTasks) {
    (byProject[t.projectId] ??= []).add(t);
  }

  // --- routines and checks --------------------------------------------
  final openRoutines = <TodayRoutine, TodayRoutineItem>{};
  final completed = <TodayCompleted>[];
  for (final r in routines) {
    if (!r.active || !onDevice(r.visibleOn)) continue;
    final result = isDue(
      r.schedule,
      date,
      logs: r.logs,
      pauses: r.pauses,
      lockedDays: lockedDays,
    );
    if (!result.isShown) continue;
    final closed = r.logs[date];
    if (closed != null) {
      if (closed == RoutineOutcome.done || closed == RoutineOutcome.notNeeded) {
        completed.add(TodayCompleted(routineId: r.id, outcome: closed));
      }
      continue;
    }
    openRoutines[r] = TodayRoutineItem(
      routineId: r.id,
      kind: r.kind,
      exactMinutes: r.exactMinutes,
      carriedFrom: result.carriedFrom,
    );
  }
  final groups = <TodayRoutineGroup>[];
  for (final section in DaySection.values) {
    final members = [
      for (final entry in openRoutines.entries)
        if (entry.key.kind != TodayRoutineKind.check &&
            entry.key.section == section)
          entry.key,
    ]..sort(_byTimeThenOrder);
    if (members.isNotEmpty) {
      groups.add(
        TodayRoutineGroup(section, [for (final r in members) openRoutines[r]!]),
      );
    }
  }
  final checks = [
    for (final r in (openRoutines.keys.where(
      (r) => r.kind == TodayRoutineKind.check,
    )).toList()..sort(_byTimeThenOrder))
      openRoutines[r]!,
  ];

  // --- projects --------------------------------------------------------
  final blocks = <TodayProjectBlock>[];
  final projectList = [
    for (final p in projects)
      if (p.active) p,
  ]..sort((a, b) => compareOrder(a.sortKey, a.id, b.sortKey, b.id));
  bool planned(TodayTask t) =>
      t.isOpen && t.plannedDate != null && !t.plannedDate!.isAfter(date);
  for (final p in projectList) {
    if (p.type == TodayProjectType.pool) continue;
    final own = byProject[p.id] ?? const [];
    final free = p.type == TodayProjectType.parallel;
    final flow = buildFlow(
      [for (final t in own) t.flowTask],
      mode: free ? FlowMode.free : FlowMode.sequential,
      upcoming: settings.upcoming,
      dimmedCount: settings.dimmedCount,
    );
    final plannedIds = {
      for (final t in own)
        if (planned(t)) t.id,
    };
    final base = free
        ? (settings.showFirstOfFree
              ? flow.active.take(1).toSet()
              : const <String>{})
        : flow.active.toSet();
    final ids = {...base, ...plannedIds};
    final ordered = [
      for (final t in own)
        if (ids.contains(t.id)) t,
    ]..sort((a, b) => compareOrder(a.sortKey, a.id, b.sortKey, b.id));
    if (ordered.isEmpty) continue;
    blocks.add(
      TodayProjectBlock(
        projectId: p.id,
        taskIds: [for (final t in ordered) t.id],
        dimmedIds: [
          for (final id in flow.dimmed)
            if (!ids.contains(id)) id,
        ],
        hiddenCount: flow.hiddenCount,
        progress: flow.progress,
        remainingMinutes: flow.remainingMinutes,
      ),
    );
  }

  // --- inbox, overdue, completed ----------------------------------------
  final inbox = [
    for (final t in byProject[null] ?? const <TodayTask>[])
      if (planned(t)) t,
  ]..sort((a, b) => compareOrder(a.sortKey, a.id, b.sortKey, b.id));
  final overdue = {
    for (final t in shownTasks)
      if (t.isOpen && t.deadline != null && t.deadline!.isBefore(date)) t.id,
  };
  final doneToday = [
    for (final t in shownTasks)
      if (t.status == FlowStatus.done && t.doneOn == date) t,
  ]..sort((a, b) => (b.doneAtMs ?? 0).compareTo(a.doneAtMs ?? 0));
  completed.insertAll(0, [
    for (final t in doneToday) TodayCompleted(taskId: t.id),
  ]);

  final planComplete =
      groups.isEmpty && checks.isEmpty && blocks.isEmpty && inbox.isEmpty;

  return TodayView(
    routines: groups,
    checks: checks,
    projects: blocks,
    inbox: [for (final t in inbox) t.id],
    overdue: overdue,
    completed: completed,
    ifTimeAllows: _ifTimeAllows(
      date,
      projectList,
      byProject,
      settings,
      planComplete: planComplete,
    ),
  );
}

int _byTimeThenOrder(TodayRoutine a, TodayRoutine b) {
  final at = a.exactMinutes;
  final bt = b.exactMinutes;
  if (at != null && bt != null && at != bt) return at.compareTo(bt);
  if (at != null && bt == null) return -1;
  if (at == null && bt != null) return 1;
  return compareOrder(a.sortKey, a.id, b.sortKey, b.id);
}

TodayIfTimeAllows _ifTimeAllows(
  LogicalDate date,
  List<TodayProject> projects,
  Map<String?, List<TodayTask>> byProject,
  TodaySettings settings, {
  required bool planComplete,
}) {
  final hidden =
      settings.ifTimeAllowsCount <= 0 ||
      (settings.ifTimeAllowsShow == IfTimeAllowsShow.afterPlan &&
          !planComplete);
  if (hidden) {
    return TodayIfTimeAllows(taskIds: const [], planComplete: planComplete);
  }
  // One list of candidates: every pool in order, each one starting at its
  // own choice (the first item, or a seeded random one).
  final candidates = <String>[];
  for (final p in projects.where((p) => p.type == TodayProjectType.pool)) {
    final open = [
      for (final t in byProject[p.id] ?? const <TodayTask>[])
        if (t.isOpen) t,
    ]..sort((a, b) => compareOrder(a.sortKey, a.id, b.sortKey, b.id));
    if (open.isEmpty) continue;
    final start = p.pick == PoolPickMode.random
        ? poolSeed(date, p.id) % open.length
        : 0;
    for (var i = 0; i < open.length; i++) {
      candidates.add(open[(start + i) % open.length].id);
    }
  }
  if (candidates.isEmpty) {
    return TodayIfTimeAllows(taskIds: const [], planComplete: planComplete);
  }
  final count = settings.ifTimeAllowsCount < candidates.length
      ? settings.ifTimeAllowsCount
      : candidates.length;
  final offset = settings.poolOffset < 0 ? 0 : settings.poolOffset;
  return TodayIfTimeAllows(
    taskIds: [
      for (var i = 0; i < count; i++)
        candidates[(offset + i) % candidates.length],
    ],
    planComplete: planComplete,
  );
}
