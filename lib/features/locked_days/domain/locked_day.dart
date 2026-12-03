import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/engines/locked_days/locked_days.dart';

/// A locked range of days (DATA_MODEL `locked_days`).
class LockedDay {
  const new({
    required this.id,
    required this.start,
    required this.end,
    required this.full,
    this.availableMin,
    this.note,
  });

  final String id;
  final LogicalDate start;
  final LogicalDate end;
  final bool full;
  final int? availableMin;
  final String? note;

  LockedRange get range => LockedRange(
    start: start,
    end: end,
    full: full,
    availableMin: availableMin,
  );
}
