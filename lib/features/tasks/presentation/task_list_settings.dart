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
    required this.tapStarts,
    required this.swipeRight,
    required this.swipeLeft,
    required this.defaultMinutes,
    required this.prioritySystem,
  });

  /// Tapping a row starts the timer instead of opening the details.
  final bool tapStarts;
  final SwipeAction swipeRight;
  final SwipeAction swipeLeft;
  final int defaultMinutes;
  final PrioritySystem prioritySystem;
}

@riverpod
TaskListSettings taskListSettings(Ref ref) {
  return TaskListSettings(
    tapStarts: ref.watch(settingProvider(AppSettings.rowTap)) == 'start',
    swipeRight: SwipeAction.fromStorage(
      ref.watch(settingProvider(AppSettings.swipeRight)),
    ),
    swipeLeft: SwipeAction.fromStorage(
      ref.watch(settingProvider(AppSettings.swipeLeft)),
    ),
    defaultMinutes: ref.watch(settingProvider(AppSettings.defaultDuration)),
    prioritySystem: PrioritySystem.fromStorage(
      ref.watch(settingProvider(AppSettings.prioritySystem)),
    ),
  );
}
