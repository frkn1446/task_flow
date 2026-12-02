import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:task_flow/core/clock/logical_date.dart';

part 'workout_set_log.freezed.dart';

/// One set of an exercise done on a day (DATA_MODEL §4, ROADMAP 1.6.4).
@freezed
abstract class WorkoutSetLog with _$WorkoutSetLog {
  const factory({
    required String id,
    required String routineId,
    required String stepId,
    required LogicalDate date,
    required int setIndex,
    required int reps,
    required DateTime doneAt,
    double? weight,
  }) = _WorkoutSetLog;
}

/// The sets of one exercise on one day, in set order.
class WorkoutSession {
  const new(this.date, this.sets);

  final LogicalDate date;
  final List<WorkoutSetLog> sets;

  /// Total weight moved: the sum of reps × weight (bodyweight sets count
  /// nothing); `0` when no set has a weight.
  double get volume => sets.fold(0, (sum, s) => sum + s.reps * (s.weight ?? 0));

  /// The heaviest weight of the day, `null` when no set has one.
  double? get topWeight {
    double? top;
    for (final s in sets) {
      final w = s.weight;
      if (w != null && (top == null || w > top)) top = w;
    }
    return top;
  }
}
