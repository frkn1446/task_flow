import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/tasks/domain/task.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// How priority is shown (ENGINES §9); the stored value is always 1–4.
enum PrioritySystem {
  three('three'),
  four('four'),
  eisenhower('eisenhower');

  new(this.storageName);

  final String storageName;

  static PrioritySystem fromStorage(String value) => values.firstWhere(
    (system) => system.storageName == value,
    orElse: () => three,
  );

  /// The canonical values this system offers, best first.
  List<int> get levels => switch (this) {
    three => const [1, 2, 3],
    four || eisenhower => const [1, 2, 3, 4],
  };
}

/// The row marker for a canonical priority (1 high … 3–4 low).
TaskPriority rowPriority(int? canonical) => switch (canonical) {
  1 => TaskPriority.high,
  2 => TaskPriority.medium,
  3 || 4 => TaskPriority.low,
  _ => TaskPriority.none,
};

/// Turkish texts of the task domain.
extension TaskLabels on AppLocalizations {
  /// The label of canonical priority [value] in [system].
  String priorityTitle(PrioritySystem system, int value) => switch (system) {
    PrioritySystem.three => switch (value) {
      1 => priorityHigh,
      2 => priorityMedium,
      _ => priorityLow,
    },
    PrioritySystem.four => 'P$value',
    PrioritySystem.eisenhower => switch (value) {
      1 => priorityUrgentImportant,
      2 => priorityImportantOnly,
      3 => priorityUrgentOnly,
      _ => priorityNeither,
    },
  };

  String energyTitle(TaskEnergy energy) => switch (energy) {
    TaskEnergy.low => energyLow,
    TaskEnergy.medium => energyMedium,
    TaskEnergy.high => energyHigh,
  };

  String contextTitle(TaskContext context) => switch (context) {
    TaskContext.phone => contextPhone,
    TaskContext.computer => contextComputer,
    TaskContext.home => contextHome,
    TaskContext.outside => contextOutside,
  };

  String deviceTitle(DeviceVisibility device) => switch (device) {
    DeviceVisibility.phone => devicePhone,
    DeviceVisibility.tablet => deviceTablet,
    DeviceVisibility.desktop => deviceDesktop,
    DeviceVisibility.web => deviceWeb,
  };
}
