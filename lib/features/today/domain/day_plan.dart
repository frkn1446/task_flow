import 'package:task_flow/core/clock/logical_date.dart';

/// What is recorded about one logical day (`day_plans`, DATA_MODEL §5).
final class DayPlan {
  const new({
    required this.date,
    this.closedAt,
    this.carryoverResolvedAt,
    this.plannedAt,
    this.availableMinOverride,
  });

  final LogicalDate date;

  /// The closing run went through this day.
  final DateTime? closedAt;

  /// The "left over from yesterday" screen was settled on this day.
  final DateTime? carryoverResolvedAt;

  /// The planning screen was confirmed (phase 2).
  final DateTime? plannedAt;

  /// "Today I only have N minutes" (phase 2).
  final int? availableMinOverride;

  bool get isClosed => closedAt != null;

  bool get carryoverResolved => carryoverResolvedAt != null;
}
