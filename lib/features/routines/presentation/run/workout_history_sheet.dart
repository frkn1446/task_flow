import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/projects/presentation/project_labels.dart';
import 'package:task_flow/features/routines/domain/workout_set_log.dart';
import 'package:task_flow/features/routines/presentation/routine_providers.dart';
import 'package:task_flow/features/routines/presentation/run/workout_format.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// Opens the history of one exercise: a plain list of the days it was done,
/// newest first, with the sets of each day (ROADMAP 1.6.4; the chart comes
/// in phase 3).
Future<void> showWorkoutHistorySheet(
  BuildContext context, {
  required String stepId,
  required String name,
}) => showAppBottomSheet<void>(
  context,
  title: AppLocalizations.of(context).workoutHistoryTitle(name),
  builder: (_) => _History(stepId: stepId),
);

class _History extends ConsumerWidget {
  const new({required this.stepId});

  final String stepId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    final sessions = ref.watch(workoutHistoryProvider(stepId)).value;
    if (sessions == null) return const SizedBox.shrink();
    if (sessions.isEmpty) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: tokens.space.md),
        child: Text(l10n.workoutHistoryEmpty, style: tokens.typography.meta),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [for (final session in sessions) _day(tokens, l10n, session)],
    );
  }

  Widget _day(ThemeTokens tokens, AppLocalizations l10n, WorkoutSession day) {
    final top = day.topWeight;
    return Padding(
      padding: EdgeInsets.only(bottom: tokens.space.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.shortDate(day.date), style: tokens.typography.heading),
          for (final set in day.sets)
            Text(
              '${l10n.workoutSetName(set.setIndex)}: '
              '${l10n.workoutValue(set.reps, set.weight)}',
              style: tokens.typography.body,
            ),
          if (top != null)
            Text(
              l10n.workoutHistorySummary(
                formatWeight(top),
                formatWeight(day.volume),
              ),
              style: tokens.typography.meta,
            ),
        ],
      ),
    );
  }
}
