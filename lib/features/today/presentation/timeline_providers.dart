import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:task_flow/core/clock/clock_providers.dart';
import 'package:task_flow/core/db/db_providers.dart';
import 'package:task_flow/core/engines/timeline/timeline.dart';
import 'package:task_flow/core/settings/settings.dart';
import 'package:task_flow/core/theme/app_theme_id.dart';
import 'package:task_flow/core/theme/theme_providers.dart';
import 'package:task_flow/features/routines/presentation/routine_entries_provider.dart';
import 'package:task_flow/features/today/domain/timeline_entry.dart';
import 'package:task_flow/features/today/presentation/today_providers.dart';

part 'timeline_providers.g.dart';

/// `ui_state` key of the chosen Bugün view.
const todayViewKey = 'today_view';

/// The remembered Bugün view: `true` = timeline (ROADMAP 2.5.2).
///
/// Until a choice is made the Akış theme opens on the timeline and the others
/// on the list (ROADMAP 4.1.2).
@riverpod
Stream<bool> todayTimelineSelected(Ref ref) {
  final byTheme = ref.watch(selectedThemeIdProvider) == AppThemeId.akis;
  return ref
      .watch(uiStateStoreProvider)
      .watch(todayViewKey)
      .map((value) => value == null ? byTheme : value == 'timeline');
}

/// The Bugün timeline: routines with an exact time keep their hour, every
/// other open item flows from now in the order of the list (ROADMAP 2.5.1).
@riverpod
TimelineData todayTimeline(Ref ref, int deviceBit) {
  final data = ref.watch(todayDataProvider(deviceBit));
  final entries = {
    for (final e in ref.watch(routineEntriesProvider)) e.routine.id: e,
  };
  final defaultMin = ref.watch(settingProvider(AppSettings.defaultDuration));
  final dayStart = ref.watch(settingProvider(AppSettings.dayStart));
  final now = ref.watch(clockProvider).now();
  var nowMin = now.hour * 60 + now.minute;
  // After midnight but before the day starts it is still the old day.
  if (nowMin < dayStart) nowMin += 24 * 60;

  final fixed = <TimelineFixed>[];
  final flow = <TimelineFlow>[];
  final titles = <String, String>{};
  final taskIds = <String, String>{};
  final colors = <String, int?>{};

  void routine(String id, int? exact) {
    final e = entries[id];
    if (e == null) return;
    final key = 'r:$id';
    titles[key] = e.routine.title;
    final minutes = e.minutes ?? defaultMin;
    if (exact != null) {
      fixed.add(
        TimelineFixed(
          id: key,
          startMin: exact < dayStart ? exact + 24 * 60 : exact,
          durationMin: minutes,
        ),
      );
    } else {
      flow.add(TimelineFlow(id: key, durationMin: minutes));
    }
  }

  void task(String id, {int? color}) {
    final t = data.tasks[id];
    if (t == null) return;
    final key = 't:$id';
    titles[key] = t.title;
    taskIds[key] = id;
    colors[key] = color ?? t.color;
    flow.add(TimelineFlow(id: key, durationMin: t.estimateMin ?? defaultMin));
  }

  for (final g in data.view.routines) {
    for (final i in g.items) {
      routine(i.routineId, i.exactMinutes);
    }
  }
  for (final b in data.view.projects) {
    final project = data.projects[b.projectId];
    for (final id in b.taskIds) {
      task(id, color: project?.color);
    }
  }
  data.view.inbox.forEach(task);

  final result = layoutTimeline(fixed: fixed, flow: flow, nowMin: nowMin);
  return TimelineData(
    entries: [
      for (final b in result.blocks)
        TimelineEntry(
          id: b.id,
          title: titles[b.id] ?? '',
          startMin: b.startMin,
          endMin: b.endMin,
          fixed: b.fixed,
          past: b.past,
          taskId: taskIds[b.id],
          colorIndex: colors[b.id],
        ),
    ],
    endMin: result.endMin,
    nowMin: nowMin,
  );
}
