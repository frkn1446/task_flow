import 'package:task_flow/core/engines/project_flow/project_flow.dart';
import 'package:task_flow/features/tasks/domain/task.dart';

/// The numbers of a project that cards and headers show (ROADMAP 1.2.3):
/// finished and total tasks, progress and the time that is left.
final class ProjectStats {
  const new({
    required this.done,
    required this.total,
    required this.remainingMinutes,
  });

  /// Stats of the tasks of one project; waiting tasks count as not done.
  factory fromTasks(Iterable<Task> tasks, {required int defaultMinutes}) {
    final view = buildFlow(
      tasks.map((t) => t.flowTask),
      mode: FlowMode.free,
      defaultMinutes: defaultMinutes,
    );
    return ProjectStats(
      done: view.completedCount,
      total: view.active.length + view.waiting.length + view.completedCount,
      remainingMinutes: view.remainingMinutes,
    );
  }

  /// A project without tasks.
  static const none = ProjectStats(done: 0, total: 0, remainingMinutes: 0);

  final int done;
  final int total;
  final int remainingMinutes;

  /// 0–1; 0 for a project without tasks.
  double get progress => total == 0 ? 0 : done / total;

  bool get isEmpty => total == 0;
}
