import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/engines/recurrence/recurrence_rule.dart';
import 'package:task_flow/core/format/format.dart';
import 'package:task_flow/features/projects/presentation/project_labels.dart';
import 'package:task_flow/features/routines/domain/routine.dart';
import 'package:task_flow/features/routines/domain/routine_entries.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// "07:30" for [minutes] after midnight.
String formatClock(int minutes) =>
    '${(minutes ~/ 60).toString().padLeft(2, '0')}:'
    '${(minutes % 60).toString().padLeft(2, '0')}';

/// Parses "7:30" or "07:30" into minutes after midnight; `null` when the
/// text is not a time of day.
int? parseClock(String text) {
  final match = RegExp(r'^\s*(\d{1,2})[:.](\d{2})\s*$').firstMatch(text);
  if (match == null) return null;
  final hours = int.parse(match.group(1)!);
  final minutes = int.parse(match.group(2)!);
  if (hours > 23 || minutes > 59) return null;
  return hours * 60 + minutes;
}

/// Turkish texts for the routine domain enums and rules.
extension RoutineLabels on AppLocalizations {
  String kindTitle(RoutineKind kind) => switch (kind) {
    RoutineKind.single => routineKindSingle,
    RoutineKind.chain => routineKindChain,
    RoutineKind.check => routineKindCheck,
    RoutineKind.workout => routineKindWorkout,
  };

  String kindHint(RoutineKind kind) => switch (kind) {
    RoutineKind.single => routineKindHintSingle,
    RoutineKind.chain => routineKindHintChain,
    RoutineKind.check => routineKindHintCheck,
    RoutineKind.workout => routineKindHintWorkout,
  };

  String dayPartTitle(DayPart part) => switch (part) {
    DayPart.morning => dayPartMorning,
    DayPart.noon => dayPartNoon,
    DayPart.evening => dayPartEvening,
    DayPart.night => dayPartNight,
  };

  String timeModeTitle(TimeMode mode) => switch (mode) {
    TimeMode.none => timeModeNone,
    TimeMode.dayPart => timeModeDayPart,
    TimeMode.exact => timeModeExact,
  };

  String advanceTitle(AdvanceMode mode) => switch (mode) {
    AdvanceMode.manual => routineAdvanceManual,
    AdvanceMode.auto => routineAdvanceAuto,
  };

  String ruleTypeTitle(RuleType type) => switch (type) {
    RuleType.daily => ruleDaily,
    RuleType.weekdays => ruleWeekdays,
    RuleType.weekends => ruleWeekends,
    RuleType.weekly => ruleWeekly,
    RuleType.everyNDays => ruleEveryNDays,
    RuleType.monthlyDay => ruleMonthlyDay,
    RuleType.timesPerWeek => ruleTimesPerWeek,
  };

  /// "Pzt".
  String weekdayName(int isoWeekday) => weekdayShort('$isoWeekday');

  /// The rule in a few words: "Her gün", "Pzt, Çar, Cum", "3 günde bir".
  String ruleSummary(RecurrenceRule rule) => switch (rule.type) {
    RuleType.daily => ruleDaily,
    RuleType.weekdays => ruleWeekdays,
    RuleType.weekends => ruleWeekends,
    RuleType.weekly => ([...rule.days]..sort()).map(weekdayName).join(', '),
    RuleType.everyNDays => ruleSummaryEveryNDays(rule.n),
    RuleType.monthlyDay =>
      rule.value == 31
          ? ruleSummaryMonthlyLast
          : ruleSummaryMonthlyDay(rule.value),
    RuleType.timesPerWeek => ruleSummaryTimesPerWeek(rule.value),
  };

  /// The time of day of [routine]: "Sabah", "07:30", or `null`.
  String? routineTimeText(Routine routine, {bool clock12 = false}) =>
      switch (routine.timeMode) {
        TimeMode.none => null,
        TimeMode.dayPart =>
          routine.dayPart == null ? null : dayPartTitle(routine.dayPart!),
        TimeMode.exact =>
          routine.exactTime == null
              ? null
              : timeOfDayText(this, routine.exactTime!, clock12: clock12),
      };

  /// A step length: "30 sn", "5 dk" or "1 dk 30 sn".
  String stepDurationText(int seconds) {
    final minutes = seconds ~/ 60;
    final rest = seconds % 60;
    if (minutes == 0) return durationSeconds(rest);
    final whole = formatMinutes(Minutes(minutes));
    return rest == 0 ? whole : '$whole ${durationSeconds(rest)}';
  }

  /// "Per 3 Aralık".
  String weekdayDate(LogicalDate date) =>
      '${weekdayName(date.weekday)} ${shortDate(date)}';

  /// Where an entry stands today, in words.
  String statusText(RoutineEntry entry) => switch (entry.status) {
    RoutineStatus.inactive => routineStatusInactive,
    RoutineStatus.paused => routineStatusPaused,
    RoutineStatus.due => routineStatusDue,
    RoutineStatus.carried => routineStatusCarried,
    RoutineStatus.done => routineStatusDone,
    RoutineStatus.notNeeded => routineStatusNotNeeded,
    RoutineStatus.skipped => routineStatusSkipped,
    RoutineStatus.missed => routineStatusMissed,
    RoutineStatus.later =>
      entry.next == null
          ? routineStatusNone
          : routineStatusNext(weekdayDate(entry.next!)),
  };

  String sectionTitle(RoutineSection section) => switch (section) {
    RoutineSection.morning => dayPartMorning,
    RoutineSection.noon => dayPartNoon,
    RoutineSection.evening => dayPartEvening,
    RoutineSection.night => dayPartNight,
    RoutineSection.anytime => routineSectionAnytime,
    RoutineSection.inactive => routineSectionInactive,
  };
}
