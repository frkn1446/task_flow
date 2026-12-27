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
  final int visibleOn;

  bool get isOpen => status == FlowStatus.open;
}

/// A project as the builder needs it. The tasks of one that is not [active],
/// or that is not passed at all, are left out of everything but
/// [TodayView.completed].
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

/// A task offered under "Sıradaki": the next one of an active project, or
/// one of an active project or the Inbox whose deadline has passed. It is not
/// part of the day's plan until it is taken into today (DNT-34 C1).
final class TodayNext {
  const new({required this.taskId, this.projectId});

  /// `null` = Inbox.
  final String? projectId;
  final String taskId;
}

/// Something finished today: a task or a routine.
final class TodayCompleted {
  const new({this.taskId, this.routineId, this.outcome});

  final String? taskId;
  final String? routineId;
  final RoutineOutcome? outcome;
}

/// The whole Today screen as data (ENGINES §4).
final class TodayView {
  const new({
    required this.routines,
    required this.tasks,
    required this.next,
    required this.pools,
    required this.overdue,
    required this.completed,
  });

  /// Open routines and check items: by part of the day, then by time.
  final List<TodayRoutineItem> routines;

  /// Open tasks planned for today or earlier: the tasks of projects in
  /// project order, then those of the Inbox.
  final List<String> tasks;

  /// The next task of each project and every overdue task, as far as they
  /// are not in [tasks].
  final List<TodayNext> next;

  /// The open items of every pool, each starting at the day's choice; the
  /// suggestion draws on them.
  final List<List<String>> pools;

  /// Open tasks of active projects and the Inbox whose deadline has passed.
  final Set<String> overdue;
  final List<TodayCompleted> completed;

  /// Nothing is open in today's plan: routines and planned tasks.
  bool get planComplete => routines.isEmpty && tasks.isEmpty;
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
    final closed = r.logs[date];
    if (closed != null) {
      if (closed != RoutineOutcome.missed) {
        completed.add(TodayCompleted(routineId: r.id, outcome: closed));
      }
      continue;
    }
    final result = isDue(
      r.schedule,
      date,
      logs: r.logs,
      pauses: r.pauses,
      lockedDays: lockedDays,
    );
    if (!result.isShown) continue;
    openRoutines[r] = TodayRoutineItem(
      routineId: r.id,
      kind: r.kind,
      exactMinutes: r.exactMinutes,
      carriedFrom: result.carriedFrom,
    );
  }
  final open = openRoutines.keys.toList()..sort(_byTimeOfDay);

  // --- projects --------------------------------------------------------
  final projectList = [
    for (final p in projects)
      if (p.active) p,
  ]..sort((a, b) => compareOrder(a.sortKey, a.id, b.sortKey, b.id));
  final planned = <String>[];
  final next = <TodayNext>[];
  final pools = <List<String>>[];
  List<TodayTask> openOf(String? projectId) => [
    for (final t in byProject[projectId] ?? const <TodayTask>[])
      if (t.isOpen) t,
  ]..sort((a, b) => compareOrder(a.sortKey, a.id, b.sortKey, b.id));
  bool isPlanned(TodayTask t) =>
      t.plannedDate != null && !t.plannedDate!.isAfter(date);
  for (final p in projectList) {
    final own = openOf(p.id);
    if (own.isEmpty) continue;
    planned.addAll([
      for (final t in own)
        if (isPlanned(t)) t.id,
    ]);
    if (p.type == TodayProjectType.pool) {
      final start = p.pick == PoolPickMode.random
          ? poolSeed(date, p.id) % own.length
          : 0;
      pools.add([
        for (var i = 0; i < own.length; i++)
          if (!isPlanned(own[(start + i) % own.length]))
            own[(start + i) % own.length].id,
      ]);
    } else if (!isPlanned(own.first)) {
      next.add(TodayNext(projectId: p.id, taskId: own.first.id));
    }
  }
  planned.addAll([
    for (final t in openOf(null))
      if (isPlanned(t)) t.id,
  ]);

  // --- overdue, completed ----------------------------------------
  final late = [
    for (final id in {null, for (final p in projectList) p.id})
      for (final t in openOf(id))
        if (t.deadline != null && t.deadline!.isBefore(date)) t,
  ]..sort((a, b) => compareOrder(a.sortKey, a.id, b.sortKey, b.id));
  final shown = {...planned, for (final n in next) n.taskId};
  next.addAll([
    for (final t in late)
      if (!shown.contains(t.id))
        TodayNext(projectId: t.projectId, taskId: t.id),
  ]);
  final doneToday = [
    for (final t in shownTasks)
      if (t.status == FlowStatus.done && t.doneOn == date) t,
  ]..sort((a, b) => (b.doneAtMs ?? 0).compareTo(a.doneAtMs ?? 0));
  completed.insertAll(0, [
    for (final t in doneToday) TodayCompleted(taskId: t.id),
  ]);

  return TodayView(
    routines: [for (final r in open) openRoutines[r]!],
    tasks: planned,
    next: next,
    pools: [
      for (final p in pools)
        if (p.isNotEmpty) p,
    ],
    overdue: {for (final t in late) t.id},
    completed: completed,
  );
}

/// By part of the day; in one part exact times first, then the own order.
int _byTimeOfDay(TodayRoutine a, TodayRoutine b) {
  final byPart = a.section.index.compareTo(b.section.index);
  return byPart != 0 ? byPart : _byTimeThenOrder(a, b);
}

int _byTimeThenOrder(TodayRoutine a, TodayRoutine b) {
  final at = a.exactMinutes;
  final bt = b.exactMinutes;
  if (at != null && bt != null && at != bt) return at.compareTo(bt);
  if (at != null && bt == null) return -1;
  if (at == null && bt != null) return 1;
  return compareOrder(a.sortKey, a.id, b.sortKey, b.id);
}
