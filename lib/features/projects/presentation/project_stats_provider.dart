import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:task_flow/core/settings/settings.dart';
import 'package:task_flow/features/projects/domain/project_stats.dart';
import 'package:task_flow/features/tasks/domain/task.dart';
import 'package:task_flow/features/tasks/presentation/task_providers.dart';

part 'project_stats_provider.g.dart';

/// Progress numbers of every project that has tasks, by project id.
@riverpod
Map<String, ProjectStats> projectStatsMap(Ref ref) {
  final tasks = ref.watch(allTasksProvider).value ?? const <Task>[];
  final minutes = ref.watch(settingProvider(AppSettings.defaultDuration));
  final byProject = <String, List<Task>>{};
  for (final task in tasks) {
    final id = task.projectId;
    if (id != null) byProject.putIfAbsent(id, () => []).add(task);
  }
  return {
    for (final MapEntry(:key, :value) in byProject.entries)
      key: ProjectStats.fromTasks(value, defaultMinutes: minutes),
  };
}
