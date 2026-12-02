import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/features/routines/data/routine_log_repository.dart';
import 'package:task_flow/features/routines/data/routine_pause_repository.dart';
import 'package:task_flow/features/routines/domain/routine_pause.dart';

/// A pause just made and the `missed` results it neutralised, so that the
/// pause can be undone completely.
class PauseResult {
  const new({required this.pause, required this.clearedLogIds});

  final RoutinePause pause;
  final List<String> clearedLogIds;
}

/// Pauses routines forward and backward (ROADMAP 1.5.7). A pause that
/// reaches back over days already closed as `missed` makes those days
/// neutral: the `missed` results are removed, so streaks and completion
/// rates do not count them (ENGINES §2, §7).
class RoutinePauseService {
  new(this._pauses, this._logs);

  final RoutinePauseRepository _pauses;
  final RoutineLogRepository _logs;

  /// Adds the pause and neutralises `missed` days inside it. See
  /// [RoutinePauseRepository.add] for the limits (at most
  /// [maxPauseBackDays] days back).
  Future<PauseResult> pause({
    required LogicalDate startDate,
    required LogicalDate endDate,
    required LogicalDate today,
    String? routineId,
    String? note,
  }) async {
    final pause = await _pauses.add(
      startDate: startDate,
      endDate: endDate,
      today: today,
      routineId: routineId,
      note: note,
    );
    // Only past days can hold a `missed` result.
    final lastPast = today.addDays(-1);
    var cleared = <String>[];
    if (!startDate.isAfter(lastPast)) {
      cleared = await _logs.clearMissed(
        from: startDate,
        to: endDate.isBefore(lastPast) ? endDate : lastPast,
        routineId: routineId,
      );
    }
    return PauseResult(pause: pause, clearedLogIds: cleared);
  }

  /// Undoes [pause]: removes the pause and brings back the `missed` results
  /// it neutralised.
  Future<void> undo(PauseResult result) async {
    await _pauses.delete(result.pause.id);
    await _logs.restoreMissed(result.clearedLogIds);
  }
}
