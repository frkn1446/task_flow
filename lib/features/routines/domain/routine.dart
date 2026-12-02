import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/engines/recurrence/recurrence.dart';
import 'package:task_flow/core/engines/recurrence/recurrence_rule.dart';

part 'routine.freezed.dart';

/// What a routine is (`routines.kind`, DATA_MODEL §4).
enum RoutineKind {
  /// One repeating job.
  single('single'),

  /// Steps done one after the other.
  chain('chain'),

  /// A check item: "did it" or "not needed", both close it.
  check('check'),

  /// A workout (steps with sets and reps).
  workout('workout');

  new(this.storageName);

  final String storageName;

  /// Chains and workouts have steps; the other kinds do not.
  bool get hasSteps => this == chain || this == workout;

  static RoutineKind fromStorage(String value) => values.firstWhere(
    (kind) => kind.storageName == value,
    orElse: () => throw FormatException('Unknown routine kind "$value"'),
  );
}

/// How the time of day is given (`routines.time_mode`).
enum TimeMode {
  none('none'),
  dayPart('day_part'),
  exact('exact');

  new(this.storageName);

  final String storageName;

  static TimeMode fromStorage(String value) => values.firstWhere(
    (mode) => mode.storageName == value,
    orElse: () => throw FormatException('Unknown time mode "$value"'),
  );
}

/// A part of the day (`routines.day_part`), in day order.
enum DayPart {
  morning('morning'),
  noon('noon'),
  evening('evening'),
  night('night');

  new(this.storageName);

  final String storageName;

  static DayPart fromStorage(String value) => values.firstWhere(
    (part) => part.storageName == value,
    orElse: () => throw FormatException('Unknown day part "$value"'),
  );
}

/// How a chain moves to its next step (`routines.advance_mode`).
enum AdvanceMode {
  manual('manual'),
  auto('auto');

  new(this.storageName);

  final String storageName;

  static AdvanceMode fromStorage(String value) => values.firstWhere(
    (mode) => mode.storageName == value,
    orElse: () => throw FormatException('Unknown advance mode "$value"'),
  );
}

/// One routine (DATA_MODEL §4).
@freezed
abstract class Routine with _$Routine {
  const factory({
    required String id,
    required String title,
    required RoutineKind kind,
    required RecurrenceRule rule,
    required LogicalDate startDate,
    required String sortKey,
    required DateTime createdAt,
    required DateTime updatedAt,
    String? notes,
    String? emoji,
    int? color,

    /// A repeating project job: the project it belongs to.
    String? projectId,
    int? estimateMin,
    int? priority,
    LogicalDate? endDate,
    @Default(TimeMode.none) TimeMode timeMode,
    DayPart? dayPart,

    /// Minutes after midnight when [timeMode] is exact.
    int? exactTime,
    @Default(AdvanceMode.manual) AdvanceMode advanceMode,
    @Default(false) bool carryOver,
    @Default(false) bool continueOnLocked,
    @Default(false) bool remind,
    @Default(true) bool active,

    /// `visible_on` bit mask: 1 phone, 2 tablet, 4 desktop, 8 web.
    @Default(15) int visibleOn,
  }) = _Routine;

  const new _();

  /// The facts the recurrence engine needs.
  RoutineSchedule get schedule => RoutineSchedule(
    rule: rule,
    startDate: startDate,
    endDate: endDate,
    carryOver: carryOver,
    continueOnLocked: continueOnLocked,
  );
}
