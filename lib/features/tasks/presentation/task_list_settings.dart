import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:task_flow/core/settings/settings.dart';
import 'package:task_flow/features/tasks/presentation/task_labels.dart';

part 'task_list_settings.g.dart';

/// What a swipe on a task row does (DECISIONS D8).
enum SwipeAction {
  complete,
  postpone,
  none;

  static SwipeAction fromStorage(String value) =>
      values.firstWhere((action) => action.name == value, orElse: () => none);
}

/// The settings that shape task lists, read together.
final class TaskListSettings {
  const new({
    required this.swipeRight,
    required this.swipeLeft,
    required this.prioritySystem,
  });

  final SwipeAction swipeRight;
  final SwipeAction swipeLeft;
  final PrioritySystem prioritySystem;
}

@riverpod
TaskListSettings taskListSettings(Ref ref) {
  return TaskListSettings(
    swipeRight: SwipeAction.fromStorage(
      ref.watch(settingProvider(AppSettings.swipeRight)),
    ),
    swipeLeft: SwipeAction.fromStorage(
      ref.watch(settingProvider(AppSettings.swipeLeft)),
    ),
    prioritySystem: PrioritySystem.fromStorage(
      ref.watch(settingProvider(AppSettings.prioritySystem)),
    ),
  );
}
