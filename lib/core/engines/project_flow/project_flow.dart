import 'package:task_flow/core/engines/fractional_index/fractional_index.dart';

/// State of a task as the flow engine sees it (ENGINES §3).
enum FlowStatus { open, waiting, done }

/// How the tasks of a project are worked through: one at a time in order,
/// or all at once. Pools and parallel projects are both [free].
enum FlowMode { sequential, free }

/// How the tasks after the active one are shown (DECISIONS D2).
enum UpcomingMode {
  /// The next few faded, the rest as "+N" (default).
  faded,

  /// Only the active task; everything else is "+N".
  activeOnly,

  /// All later tasks faded, no "+N".
  all,
}

/// How many later tasks are faded by default (DECISIONS D2).
const defaultDimmedCount = 3;

/// The default duration of a task without an estimate (minutes).
const defaultFlowMinutes = 25;

/// The facts about one task the engine needs.
final class FlowTask {
  const new({
    required this.id,
    required this.sortKey,
    this.status = FlowStatus.open,
    this.estimateMin,
  });

  final String id;
  final String sortKey;
  final FlowStatus status;

  /// Minutes; `null` uses the default duration.
  final int? estimateMin;
}

/// What a project shows (ENGINES §3). Every list is in `(sortKey, id)`
/// order.
final class FlowView {
  const new({
    required this.active,
    required this.dimmed,
    required this.hiddenCount,
    required this.waiting,
    required this.completedCount,
    required this.progress,
    required this.remainingMinutes,
  });

  /// Ids of the tasks to do now: the first open task of a sequential
  /// project, every open task of a free one.
  final List<String> active;

  /// Ids of the faded tasks after the active one (sequential only).
  final List<String> dimmed;

  /// The "+N" of tasks that are not shown (sequential only).
  final int hiddenCount;

  /// Ids of the tasks put on hold ("Beklemede").
  final List<String> waiting;

  /// The "✓ N tamamlandı" of finished tasks.
  final int completedCount;

  /// `done / (done + open + waiting)`, 0 for a project without tasks.
  final double progress;

  /// Sum of the estimates of the open tasks, in minutes.
  final int remainingMinutes;
}

/// [tasks] in the one ordering lists use (DNT-4).
List<FlowTask> sortedTasks(Iterable<FlowTask> tasks) =>
    [...tasks]..sort((a, b) => compareOrder(a.sortKey, a.id, b.sortKey, b.id));

/// Works out what a project shows. [tasks] may come in any order.
///
/// A sequential project has one active task (the first open one; waiting
/// tasks are passed over and sit in their own group); a free project has
/// every open task active. Later tasks are shown according to [upcoming]
/// ([dimmedCount] faded ones in [UpcomingMode.faded]).
FlowView buildFlow(
  Iterable<FlowTask> tasks, {
  required FlowMode mode,
  UpcomingMode upcoming = UpcomingMode.faded,
  int dimmedCount = defaultDimmedCount,
  int defaultMinutes = defaultFlowMinutes,
}) {
  final sorted = sortedTasks(tasks);
  final open = [
    for (final task in sorted)
      if (task.status == FlowStatus.open) task,
  ];
  final waiting = [
    for (final task in sorted)
      if (task.status == FlowStatus.waiting) task.id,
  ];
  final done = sorted.where((t) => t.status == FlowStatus.done).length;

  final List<String> active;
  var dimmed = <String>[];
  var hidden = 0;
  if (mode == FlowMode.free) {
    active = [for (final task in open) task.id];
  } else {
    active = [if (open.isNotEmpty) open.first.id];
    final later = [for (final task in open.skip(1)) task.id];
    switch (upcoming) {
      case UpcomingMode.faded:
        final shown = dimmedCount < 0 ? 0 : dimmedCount;
        dimmed = later.take(shown).toList();
        hidden = later.length - dimmed.length;
      case UpcomingMode.activeOnly:
        hidden = later.length;
      case UpcomingMode.all:
        dimmed = later;
    }
  }

  final total = done + open.length + waiting.length;
  return FlowView(
    active: active,
    dimmed: dimmed,
    hiddenCount: hidden,
    waiting: waiting,
    completedCount: done,
    progress: total == 0 ? 0 : done / total,
    remainingMinutes: open.fold(
      0,
      (sum, task) => sum + (task.estimateMin ?? defaultMinutes),
    ),
  );
}

/// The new sort key for skipping the task [activeId] ("Atla", DECISIONS
/// D5): it moves right behind the next open task. `null` when there is no
/// later open task (nothing to skip to) or [activeId] is unknown or not
/// open.
///
/// Waiting and finished tasks in between stay where they are, so skipping
/// twice in a row alternates the first two open tasks and never reshuffles
/// the rest.
String? skipSortKey(Iterable<FlowTask> tasks, String activeId) {
  final sorted = sortedTasks(tasks);
  final from = sorted.indexWhere(
    (t) => t.id == activeId && t.status == FlowStatus.open,
  );
  if (from < 0) return null;
  final next = sorted.indexWhere((t) => t.status == FlowStatus.open, from + 1);
  if (next < 0) return null;
  final lower = sorted[next].sortKey;
  final upper = next + 1 < sorted.length ? sorted[next + 1].sortKey : null;
  // Equal keys (two devices inserted at the same spot) leave no room
  // between them; going behind everything keeps the order deterministic.
  final room = upper == null || lower.compareTo(upper) < 0;
  return keyBetween(lower, room ? upper : null);
}
