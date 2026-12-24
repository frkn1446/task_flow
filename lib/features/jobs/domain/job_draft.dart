import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/engines/recurrence/recurrence_rule.dart';

/// "Ne zaman": the one question that decides what is saved (DNT-34 E).
enum JobWhen {
  /// A task for today.
  today,

  /// A task without a day: in the Inbox or its project.
  later,

  /// A task on another day; only when it already has one.
  onDate,

  /// A routine.
  repeat,
}

/// Every day of the week, 1 = Monday.
const allDays = {1, 2, 3, 4, 5, 6, 7};

/// The weekly rule of [days], in its shortest form.
RecurrenceRule ruleOfDays(Set<int> days) => switch (days.length) {
  7 => const RecurrenceRule.daily(),
  5 when !days.contains(6) && !days.contains(7) =>
    const RecurrenceRule.weekdays(),
  2 when days.contains(6) && days.contains(7) =>
    const RecurrenceRule.weekends(),
  _ => RecurrenceRule.weekly(days),
};

/// The weekdays of [rule], or `null` when it does not go by weekdays.
Set<int>? daysOfRule(RecurrenceRule rule) => switch (rule.type) {
  RuleType.daily => allDays,
  RuleType.weekdays => const {1, 2, 3, 4, 5},
  RuleType.weekends => const {6, 7},
  RuleType.weekly => rule.days.toSet(),
  _ => null,
};

/// The steps typed one per line.
List<String> stepLines(String text) => [
  for (final line in text.split('\n'))
    if (line.trim().isNotEmpty) line.trim(),
];

/// What the add and edit page asks for, for a task and a routine alike. The
/// kind is not asked: it follows from [when] and [steps].
final class JobDraft {
  const new({
    required this.title,
    this.when = JobWhen.today,
    this.date,
    this.rule = const RecurrenceRule.daily(),
    this.minutes,
    this.timeMin,
    this.projectId,
    this.steps = const [],
    this.note,
  });

  final String title;
  final JobWhen when;

  /// The day of [JobWhen.onDate].
  final LogicalDate? date;

  /// How it repeats, with [JobWhen.repeat].
  final RecurrenceRule rule;

  /// `null` = no duration.
  final int? minutes;

  /// Minutes after midnight; `null` = any time.
  final int? timeMin;

  /// `null` = the Inbox.
  final String? projectId;

  /// Steps to add.
  final List<String> steps;
  final String? note;

  bool get repeats => when == JobWhen.repeat;

  /// Whether saving this instead of [other] changes nothing.
  bool sameAs(JobDraft other) =>
      title == other.title &&
      when == other.when &&
      (when != JobWhen.onDate || date == other.date) &&
      (!repeats || rule == other.rule) &&
      minutes == other.minutes &&
      timeMin == other.timeMin &&
      projectId == other.projectId &&
      note == other.note &&
      steps.isEmpty &&
      other.steps.isEmpty;
}
