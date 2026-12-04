import 'package:task_flow/core/clock/logical_date.dart';

/// A reminder on a day (DATA_MODEL `reminders`).
class Reminder {
  const new({
    required this.id,
    required this.date,
    required this.title,
    this.timeMin,
    this.taskId,
  });

  final String id;
  final LogicalDate date;
  final String title;

  /// Minutes after the start of the day; `null` = all day.
  final int? timeMin;
  final String? taskId;
}
