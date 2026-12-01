import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:task_flow/core/clock/logical_date.dart';

part 'project.freezed.dart';

/// How the steps of a project are worked through (DATA_MODEL §3).
enum ProjectType {
  /// One step at a time, in order.
  sequential('sequential'),

  /// Any step in any order.
  parallel('parallel'),

  /// A "vakit kalırsa" pool of things to do some day (DNT-14).
  pool('pool');

  new(this.storageName);

  /// The value stored in `projects.type`.
  final String storageName;

  static ProjectType fromStorage(String value) => values.firstWhere(
    (type) => type.storageName == value,
    orElse: () => throw FormatException('Unknown project type "$value"'),
  );
}

/// Lifecycle state of a project (DATA_MODEL §3).
enum ProjectStatus {
  active('active'),
  onHold('on_hold'),
  someday('someday'),
  archived('archived');

  new(this.storageName);

  /// The value stored in `projects.status`.
  final String storageName;

  static ProjectStatus fromStorage(String value) => values.firstWhere(
    (status) => status.storageName == value,
    orElse: () => throw FormatException('Unknown project status "$value"'),
  );
}

/// How a pool offers its items on Bugün (DNT-14).
enum PoolPick {
  /// The topmost open item.
  next('next'),

  /// A random open item, stable within a day.
  random('random');

  new(this.storageName);

  /// The value stored in `projects.pool_pick`.
  final String storageName;

  static PoolPick fromStorage(String value) => values.firstWhere(
    (pick) => pick.storageName == value,
    orElse: () => throw FormatException('Unknown pool pick "$value"'),
  );
}

/// Number of colours in the project palette (`projectPaletteLight`);
/// `Project.color` is an index below this.
const projectPaletteSize = 8;

/// A project or pool as the UI sees it (never a Drift row, working guide §8).
@freezed
abstract class Project with _$Project {
  const factory({
    required String id,
    required String name,
    required String sortKey,
    required DateTime createdAt,
    required DateTime updatedAt,
    @Default(ProjectType.sequential) ProjectType type,
    @Default(ProjectStatus.active) ProjectStatus status,
    String? description,
    String? category,

    /// Index into the project palette.
    int? color,
    String? emoji,

    /// Only for pools.
    PoolPick? poolPick,
    LogicalDate? deadline,
    String? targetUnit,
    double? targetTotal,
    DateTime? completedAt,
  }) = _Project;

  const new _();

  bool get isPool => type == ProjectType.pool;

  bool get isArchived => status == ProjectStatus.archived;
}
