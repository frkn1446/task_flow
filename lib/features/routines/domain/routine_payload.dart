import 'package:task_flow/core/engines/recurrence/recurrence_rule.dart';
import 'package:task_flow/features/routines/domain/routine.dart';
import 'package:task_flow/features/routines/domain/routine_step.dart';

/// One step of a routine template payload (DATA_MODEL §4 `templates`).
final class StepPayload {
  const new({
    required this.title,
    this.durationSec,
    this.weekdayMask = allWeekdaysMask,
    this.sets,
    this.reps,
    this.weight,
    this.restSec,
  });

  factory fromJson(Map<String, Object?> json) => StepPayload(
    title: json['title']! as String,
    durationSec: json['durationSec'] as int?,
    weekdayMask: json['weekdayMask'] as int? ?? allWeekdaysMask,
    sets: json['sets'] as int?,
    reps: json['reps'] as int?,
    weight: (json['weight'] as num?)?.toDouble(),
    restSec: json['restSec'] as int?,
  );

  factory fromStep(RoutineStep step) => StepPayload(
    title: step.title,
    durationSec: step.durationSec,
    weekdayMask: step.weekdayMask,
    sets: step.sets,
    reps: step.reps,
    weight: step.weight,
    restSec: step.restSec,
  );

  final String title;
  final int? durationSec;
  final int weekdayMask;
  final int? sets;
  final int? reps;
  final double? weight;
  final int? restSec;

  Map<String, Object?> toJson() => {
    'title': title,
    if (durationSec != null) 'durationSec': durationSec,
    if (weekdayMask != allWeekdaysMask) 'weekdayMask': weekdayMask,
    if (sets != null) 'sets': sets,
    if (reps != null) 'reps': reps,
    if (weight != null) 'weight': weight,
    if (restSec != null) 'restSec': restSec,
  };
}

/// A whole routine as a template payload: everything but the dates, the
/// project link and the on/off state, which belong to the person who uses it.
final class RoutinePayload {
  const new({
    required this.title,
    required this.kind,
    required this.rule,
    this.emoji,
    this.color,
    this.notes,
    this.estimateMin,
    this.priority,
    this.timeMode = TimeMode.none,
    this.dayPart,
    this.exactTime,
    this.advanceMode = AdvanceMode.manual,
    this.carryOver = false,
    this.continueOnLocked = false,
    this.remind = false,
    this.steps = const [],
  });

  factory fromRoutine(Routine routine, List<RoutineStep> steps) =>
      RoutinePayload(
        title: routine.title,
        kind: routine.kind,
        rule: routine.rule,
        emoji: routine.emoji,
        color: routine.color,
        notes: routine.notes,
        estimateMin: routine.estimateMin,
        priority: routine.priority,
        timeMode: routine.timeMode,
        dayPart: routine.dayPart,
        exactTime: routine.exactTime,
        advanceMode: routine.advanceMode,
        carryOver: routine.carryOver,
        continueOnLocked: routine.continueOnLocked,
        remind: routine.remind,
        steps: [for (final s in steps) StepPayload.fromStep(s)],
      );

  /// Reads a stored payload; throws [FormatException] when it is not one.
  factory fromJson(Map<String, Object?> json) {
    try {
      return RoutinePayload(
        title: json['title']! as String,
        kind: RoutineKind.fromStorage(json['kind']! as String),
        rule: RecurrenceRule.fromJson(
          (json['rule']! as Map).cast<String, Object?>(),
        ),
        emoji: json['emoji'] as String?,
        color: json['color'] as int?,
        notes: json['notes'] as String?,
        estimateMin: json['estimateMin'] as int?,
        priority: json['priority'] as int?,
        timeMode: TimeMode.fromStorage(json['timeMode'] as String? ?? 'none'),
        dayPart: json['dayPart'] == null
            ? null
            : DayPart.fromStorage(json['dayPart']! as String),
        exactTime: json['exactTime'] as int?,
        advanceMode: AdvanceMode.fromStorage(
          json['advanceMode'] as String? ?? 'manual',
        ),
        carryOver: json['carryOver'] as bool? ?? false,
        continueOnLocked: json['continueOnLocked'] as bool? ?? false,
        remind: json['remind'] as bool? ?? false,
        steps: [
          for (final s in (json['steps'] as List?) ?? const [])
            StepPayload.fromJson((s as Map).cast<String, Object?>()),
        ],
      );
    } on FormatException {
      rethrow;
    } on Object catch (error) {
      throw FormatException('Invalid routine template: $error', json);
    }
  }

  final String title;
  final RoutineKind kind;
  final RecurrenceRule rule;
  final String? emoji;
  final int? color;
  final String? notes;
  final int? estimateMin;
  final int? priority;
  final TimeMode timeMode;
  final DayPart? dayPart;
  final int? exactTime;
  final AdvanceMode advanceMode;
  final bool carryOver;
  final bool continueOnLocked;
  final bool remind;
  final List<StepPayload> steps;

  Map<String, Object?> toJson() => {
    'title': title,
    'kind': kind.storageName,
    'rule': rule.toJson(),
    if (emoji != null) 'emoji': emoji,
    if (color != null) 'color': color,
    if (notes != null) 'notes': notes,
    if (estimateMin != null) 'estimateMin': estimateMin,
    if (priority != null) 'priority': priority,
    'timeMode': timeMode.storageName,
    if (dayPart != null) 'dayPart': dayPart!.storageName,
    if (exactTime != null) 'exactTime': exactTime,
    'advanceMode': advanceMode.storageName,
    'carryOver': carryOver,
    'continueOnLocked': continueOnLocked,
    'remind': remind,
    'steps': [for (final s in steps) s.toJson()],
  };
}
