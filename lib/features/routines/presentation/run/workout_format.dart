import 'package:task_flow/features/routines/domain/routine_step.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// "20" for 20.0, "22,5" for 22.5 (Turkish decimal comma).
String formatWeight(double weight) {
  final text = weight == weight.roundToDouble()
      ? '${weight.round()}'
      : weight.toStringAsFixed(2).replaceFirst(RegExp(r'0+$'), '');
  return text.replaceFirst('.', ',');
}

/// Parses "22,5" or "22.5"; `null` for an empty text, `double.nan` for text
/// that is no number or is negative.
double? parseWeight(String text) {
  final clean = text.trim().replaceAll(',', '.');
  if (clean.isEmpty) return null;
  final value = double.tryParse(clean);
  return value == null || value < 0 ? double.nan : value;
}

/// Texts of the workout screens.
extension WorkoutLabels on AppLocalizations {
  /// "10 × 20 kg", or "10 tekrar" without a weight.
  String workoutValue(int reps, double? weight) => weight == null
      ? workoutValueReps(reps)
      : workoutValueWeighted(reps, formatWeight(weight));

  /// The target of an exercise as a short line ("3 × 10 · 20 kg · 90 sn
  /// dinlenme"); empty when the step has no targets.
  String workoutTargetLine(RoutineStep step) {
    final parts = [
      if (step.sets != null || step.reps != null)
        workoutSetsReps('${step.sets ?? '–'}', '${step.reps ?? '–'}'),
      if (step.weight != null) workoutWeightKg(formatWeight(step.weight!)),
      if (step.restSec != null) workoutRestSec(step.restSec!),
    ];
    return parts.join(' · ');
  }
}
