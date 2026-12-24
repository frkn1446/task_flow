import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/clock/today_provider.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/jobs/domain/job_draft.dart';
import 'package:task_flow/features/jobs/presentation/job_add_sheet.dart';
import 'package:task_flow/features/routines/domain/routine_entries.dart';
import 'package:task_flow/features/routines/presentation/list/routine_row.dart';
import 'package:task_flow/features/routines/presentation/pause/pause_strip.dart';
import 'package:task_flow/features/routines/presentation/pause/routine_pause_sheet.dart';
import 'package:task_flow/features/routines/presentation/routine_entries_provider.dart';
import 'package:task_flow/features/routines/presentation/routine_labels.dart';
import 'package:task_flow/features/routines/presentation/templates/routine_template_sheet.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// The Rutinler view of the Projeler tab (DESIGN §3.8, ROADMAP 1.5.4): the
/// routines by part of the day with their state today, the pauses in force,
/// and the ways to add one.
class RoutinesView extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    final all = ref.watch(routineEntriesProvider);
    final progress = ref.watch(routineProgressProvider);
    ref.watch(todayProvider);
    final groups = groupBySection(all);

    return ListView(
      padding: EdgeInsets.fromLTRB(
        tokens.space.pageGutter,
        0,
        tokens.space.pageGutter,
        fabClearance(tokens),
      ),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                progress.total == 0
                    ? ''
                    : l10n.routinesProgress(progress.done, progress.total),
                style: tokens.typography.meta,
              ),
            ),
            AppButton(
              label: l10n.routinesNew,
              small: true,
              icon: AppIcons.add,
              onPressed: () =>
                  unawaited(showJobAddSheet(context, when: JobWhen.repeat)),
            ),
          ],
        ),
        SizedBox(height: tokens.space.xs),
        Wrap(
          spacing: tokens.space.xs,
          runSpacing: tokens.space.xxs,
          children: [
            AppButton(
              label: l10n.routinesFromTemplate,
              small: true,
              kind: ButtonKind.soft,
              onPressed: () => unawaited(showRoutineTemplateSheet(context)),
            ),
            AppButton(
              label: l10n.routinesPause,
              small: true,
              kind: ButtonKind.soft,
              icon: AppIcons.pause,
              onPressed: () => unawaited(showRoutinePauseSheet(context)),
            ),
          ],
        ),
        const PauseStrip(),
        if (all.isEmpty)
          Padding(
            padding: EdgeInsets.only(top: tokens.space.xxl),
            child: EmptyState(
              title: l10n.routinesEmptyTitle,
              message: l10n.routinesEmptyMessage,
              action: AppButton(
                label: l10n.routinesNew,
                icon: AppIcons.add,
                onPressed: () =>
                    unawaited(showJobAddSheet(context, when: JobWhen.repeat)),
              ),
            ),
          )
        else
          for (final MapEntry(key: section, value: items)
              in groups.entries) ...[
            SectionHeader(l10n.sectionTitle(section), count: '${items.length}'),
            for (final entry in items) RoutineRow(entry: entry),
          ],
      ],
    );
  }
}
