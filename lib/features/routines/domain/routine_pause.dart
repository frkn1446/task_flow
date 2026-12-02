import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/engines/recurrence/recurrence.dart';

part 'routine_pause.freezed.dart';

/// A paused stretch (DATA_MODEL §4). [routineId] `null` pauses every
/// routine.
@freezed
abstract class RoutinePause with _$RoutinePause {
  const factory({
    required String id,
    required LogicalDate startDate,
    required LogicalDate endDate,
    String? routineId,
    String? note,
  }) = _RoutinePause;

  const new _();

  bool get isForAll => routineId == null;

  /// The engine view of this pause.
  PauseSpan get span => PauseSpan(startDate, endDate);
}
