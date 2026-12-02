import 'package:task_flow/core/engines/recurrence/recurrence_rule.dart';
import 'package:task_flow/features/routines/domain/routine.dart';
import 'package:task_flow/features/routines/domain/routine_payload.dart';
import 'package:task_flow/features/routines/domain/routine_template.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// Step lengths in seconds, in step order; `0` means no length.
typedef _Plan = ({
  String id,
  String name,
  String steps,
  RoutineKind kind,
  RecurrenceRule rule,
  TimeMode timeMode,
  DayPart? dayPart,
  List<int> seconds,
});

/// The five ready-made Turkish routine templates (ROADMAP 1.5.9). They live
/// in code; the texts come from the ARB file.
List<Template> builtinRoutineTemplates(AppLocalizations l10n) {
  final plans = <_Plan>[
    (
      id: 'builtin:morning',
      name: l10n.tplMorningName,
      steps: l10n.tplMorningSteps,
      kind: RoutineKind.chain,
      rule: const RecurrenceRule.daily(),
      timeMode: TimeMode.dayPart,
      dayPart: DayPart.morning,
      seconds: [120, 180, 60, 180, 300],
    ),
    (
      id: 'builtin:evening',
      name: l10n.tplEveningName,
      steps: l10n.tplEveningSteps,
      kind: RoutineKind.chain,
      rule: const RecurrenceRule.daily(),
      timeMode: TimeMode.dayPart,
      dayPart: DayPart.evening,
      seconds: [300, 300, 180, 180, 60],
    ),
    (
      id: 'builtin:cleaning',
      name: l10n.tplCleaningName,
      steps: l10n.tplCleaningSteps,
      kind: RoutineKind.chain,
      rule: RecurrenceRule.weekly([6]),
      timeMode: TimeMode.none,
      dayPart: null,
      seconds: [600, 900, 900, 900, 600],
    ),
    (
      id: 'builtin:focus',
      name: l10n.tplFocusName,
      steps: l10n.tplFocusSteps,
      kind: RoutineKind.chain,
      rule: const RecurrenceRule.weekdays(),
      timeMode: TimeMode.none,
      dayPart: null,
      seconds: [180, 1500, 300, 1500, 300],
    ),
    (
      id: 'builtin:workout',
      name: l10n.tplWorkoutName,
      steps: l10n.tplWorkoutSteps,
      kind: RoutineKind.workout,
      rule: RecurrenceRule.weekly([1, 3, 5]),
      timeMode: TimeMode.none,
      dayPart: null,
      seconds: [300, 0, 0, 0, 60, 300],
    ),
  ];
  return [for (final plan in plans) _template(plan)];
}

Template _template(_Plan plan) {
  final titles = plan.steps.split('\n');
  final workout = plan.kind == RoutineKind.workout;
  final steps = [
    for (final (i, title) in titles.indexed)
      StepPayload(
        title: title,
        durationSec: plan.seconds[i] == 0 ? null : plan.seconds[i],
        // Strength moves: 3 sets, 10–12 reps, a minute of rest.
        sets: workout && (i == 1 || i == 2 || i == 3) ? 3 : null,
        reps: workout && (i == 1 || i == 2 || i == 3)
            ? (i == 1 ? 12 : 10)
            : null,
        restSec: workout && i >= 1 && i <= 4 ? 60 : null,
      ),
  ];
  final payload = RoutinePayload(
    title: plan.name,
    kind: plan.kind,
    rule: plan.rule,
    timeMode: plan.timeMode,
    dayPart: plan.dayPart,
    steps: steps,
  );
  return Template(
    id: plan.id,
    name: plan.name,
    kind: TemplateKind.routine,
    payload: payload.toJson(),
    builtin: true,
  );
}
