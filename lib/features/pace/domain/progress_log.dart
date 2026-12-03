import 'package:task_flow/core/clock/logical_date.dart';

/// One logged amount of progress.
class ProgressLog {
  const new({
    required this.id,
    required this.ownerType,
    required this.ownerId,
    required this.date,
    required this.amount,
    this.sessionId,
  });

  final String id;

  /// `project` | `task`.
  final String ownerType;
  final String ownerId;
  final LogicalDate date;
  final double amount;
  final String? sessionId;
}

/// The ready list of units (DECISIONS X3); a free unit is allowed too.
const paceUnits = ['sayfa', 'soru', 'bölüm', 'video', 'ünite', 'km', 'adet'];
