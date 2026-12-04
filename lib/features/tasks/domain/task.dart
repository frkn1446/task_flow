import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/engines/project_flow/project_flow.dart';

part 'task.freezed.dart';

/// Where a task is in its life (DATA_MODEL §3).
enum TaskStatus {
  open('open'),
  waiting('waiting'),
  done('done');

  new(this.storageName);

  /// The value stored in `tasks.status`.
  final String storageName;

  static TaskStatus fromStorage(String value) => values.firstWhere(
    (status) => status.storageName == value,
    orElse: () => throw FormatException('Unknown task status "$value"'),
  );

  FlowStatus get flow => switch (this) {
    open => FlowStatus.open,
    waiting => FlowStatus.waiting,
    done => FlowStatus.done,
  };
}

/// How much energy a task asks for (DATA_MODEL §3).
enum TaskEnergy {
  low('low'),
  medium('medium'),
  high('high');

  new(this.storageName);

  /// The value stored in `tasks.energy`.
  final String storageName;

  static TaskEnergy fromStorage(String value) => values.firstWhere(
    (energy) => energy.storageName == value,
    orElse: () => throw FormatException('Unknown task energy "$value"'),
  );
}

/// Where a task can be done: the bits of `tasks.context_mask`.
enum TaskContext {
  phone(1),
  computer(2),
  home(4),
  outside(8);

  new(this.bit);

  final int bit;

  /// The contexts set in [mask].
  static Set<TaskContext> fromMask(int? mask) => {
    for (final context in values)
      if (mask != null && mask & context.bit != 0) context,
  };

  /// The mask of [contexts]; `null` for none (the column stays empty).
  static int? toMask(Iterable<TaskContext> contexts) {
    final mask = contexts.fold(0, (sum, c) => sum | c.bit);
    return mask == 0 ? null : mask;
  }
}

/// The devices a record is shown on: the bits of `visible_on`
/// (DATA_MODEL §2).
enum DeviceVisibility {
  phone(1),
  tablet(2),
  desktop(4),
  web(8);

  new(this.bit);

  final int bit;

  /// Everything visible everywhere.
  static const allDevices = 15;

  static Set<DeviceVisibility> fromMask(int mask) => {
    for (final device in values)
      if (mask & device.bit != 0) device,
  };

  static int toMask(Iterable<DeviceVisibility> devices) =>
      devices.fold(0, (sum, d) => sum | d.bit);
}

/// A task as the UI sees it (never a Drift row, working guide §8).
@freezed
abstract class Task with _$Task {
  const factory({
    required String id,
    required String title,
    required String sortKey,
    required DateTime createdAt,
    required DateTime updatedAt,

    /// `null` = Inbox.
    String? projectId,
    @Default(TaskStatus.open) TaskStatus status,
    String? notes,
    String? url,

    /// Minutes; blank means the default duration applies.
    int? estimateMin,

    /// Canonical 1–4 (ENGINES §9).
    int? priority,
    LogicalDate? deadline,
    LogicalDate? plannedDate,
    TaskEnergy? energy,
    int? contextMask,

    /// Index into the project palette.
    int? color,
    String? emoji,
    DateTime? doneAt,
    String? targetUnit,
    double? targetTotal,

    /// The logical day the target was entered (pace start, DNT-29).
    LogicalDate? targetStart,
    @Default(0) int postponeCount,
    @Default(false) bool repeatable,
    @Default(false) bool localOnly,
    @Default(DeviceVisibility.allDevices) int visibleOn,
  }) = _Task;

  const new _();

  bool get isOpen => status == TaskStatus.open;

  bool get isDone => status == TaskStatus.done;

  bool get isWaiting => status == TaskStatus.waiting;

  Set<TaskContext> get contexts => TaskContext.fromMask(contextMask);

  FlowTask get flowTask => FlowTask(
    id: id,
    sortKey: sortKey,
    status: status.flow,
    estimateMin: estimateMin,
  );
}

/// One sub-step of a task.
@freezed
abstract class ChecklistItem with _$ChecklistItem {
  const factory({
    required String id,
    required String taskId,
    required String title,
    required String sortKey,
    @Default(false) bool done,
    DateTime? doneAt,
  }) = _ChecklistItem;
}

/// A label that can be put on tasks.
@freezed
abstract class Tag with _$Tag {
  const factory({required String id, required String name, int? color}) = _Tag;
}
