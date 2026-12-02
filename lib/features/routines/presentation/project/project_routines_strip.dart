import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/routines/presentation/list/routine_row.dart';
import 'package:task_flow/features/routines/presentation/routine_entries_provider.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// The repeating jobs of a project ("rent on the 1st"), shown on its page
/// with their state today (ROADMAP 1.5.10). A job is a `single` routine
/// linked to the project; it keeps its own rule and edit page. Nothing is
/// shown while the project has none; adding one is in the project menu.
class ProjectRoutinesStrip extends ConsumerWidget {
  const new({required this.projectId, super.key});

  final String projectId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    final entries = [
      for (final e in ref.watch(routineEntriesProvider))
        if (e.routine.projectId == projectId) e,
    ];
    if (entries.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: tokens.space.pageGutter),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(l10n.projectRoutinesTitle),
          for (final entry in entries) RoutineRow(entry: entry),
        ],
      ),
    );
  }
}
