import 'package:task_flow/core/engines/budget/budget.dart';
import 'package:task_flow/core/engines/today_builder/today_builder.dart';

/// The state of the day the status widget shows (DECISIONS C39).
enum DayStatus {
  /// Something of today's plan is still open: a yellow circle.
  open('open'),

  /// Today's plan is done: the circle goes black, only the tick shows.
  done('done'),

  /// A task is past its deadline, or the open work no longer fits in the
  /// time that is left: a red circle.
  tight('tight');

  new(this.storageName);

  /// The name the Android widget reads.
  final String storageName;
}

/// The day's state from what the Today builder and the budget already
/// worked out; nothing is counted again here.
///
/// Tight wins over open: an overdue task, or remaining work longer than the
/// remaining time (`BudgetResult.mayNotFinish`, equal still fits). Otherwise
/// the plan is open until every routine, check, project task and Inbox task
/// of today is closed.
DayStatus dayStatus({required TodayView view, required BudgetResult budget}) {
  if (view.overdue.isNotEmpty || budget.mayNotFinish) return DayStatus.tight;
  return view.planComplete ? DayStatus.done : DayStatus.open;
}
