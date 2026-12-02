import 'package:freezed_annotation/freezed_annotation.dart';

part 'routine_step.freezed.dart';

/// All seven weekdays (`routine_steps.weekday_mask`; Monday = 1 … Sunday =
/// 64).
const allWeekdaysMask = 127;

/// One step of a chain or workout routine (DATA_MODEL §4).
@freezed
abstract class RoutineStep with _$RoutineStep {
  const factory({
    required String id,
    required String routineId,
    required String title,
    required String sortKey,
    int? durationSec,
    @Default(allWeekdaysMask) int weekdayMask,
    int? sets,
    int? reps,
    double? weight,
    int? restSec,
  }) = _RoutineStep;

  const new _();

  /// Whether the step applies on the ISO weekday [weekday] (Monday = 1).
  bool appliesOn(int weekday) => weekdayMask & (1 << (weekday - 1)) != 0;
}
