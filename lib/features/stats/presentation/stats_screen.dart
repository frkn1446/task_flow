import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/app/close_screen.dart';
import 'package:task_flow/core/engines/stats/stats.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/backup/presentation/backup_providers.dart';
import 'package:task_flow/features/gamification/presentation/achievements_screen.dart';
import 'package:task_flow/features/projects/domain/project.dart';
import 'package:task_flow/features/projects/presentation/project_providers.dart';
import 'package:task_flow/features/stats/presentation/stats_providers.dart';
import 'package:task_flow/features/stats/presentation/stats_tabs.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// Location of the statistics.
const statsLocation = '/stats';

/// The statistics (DESIGN §3.11, ROADMAP 3.3): period and project
/// filters over the tabs Genel, Projeler, Zaman, Rutinler and Spor.
class StatsScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends ConsumerState<StatsScreen> {
  int _tab = 0;

  /// Saves the statistics of the chosen range and project as CSV.
  Future<void> _export() async {
    final text = ref.read(statsCsvProvider);
    await ref
        .read(backupFilesProvider)
        .save(
          'task_flow_statistics.csv',
          Uint8List.fromList(utf8.encode(text)),
          mimeType: 'text/csv',
        );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    final period = ref.watch(statsPeriodChoiceProvider);
    final project = ref.watch(statsProjectChoiceProvider);
    final projects = [
      for (final p in ref.watch(projectsProvider).value ?? const <Project>[])
        if (p.status == ProjectStatus.active) p,
    ];
    final labels = [
      l10n.statsTabOverview,
      l10n.statsTabProjects,
      l10n.statsTabTime,
      l10n.statsTabRoutines,
      l10n.statsTabWorkout,
      l10n.statsTabWeek,
    ];
    final gutter = tokens.space.pageGutter;
    return Scaffold(
      backgroundColor: tokens.colors.background,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: EdgeInsets.fromLTRB(gutter, 0, gutter, 96),
          children: [
            PageHeader(
              l10n.tabStats,
              gutter: 0,
              onBack: context.closeScreen,
              actions: [
                AppButton(
                  label: l10n.achievementsEntry,
                  small: true,
                  kind: ButtonKind.soft,
                  onPressed: () =>
                      unawaited(context.push(achievementsLocation)),
                ),
              ],
            ),
            AppTabStrip(
              labels: labels,
              selected: _tab,
              onSelected: (i) => setState(() => _tab = i),
            ),
            SizedBox(height: tokens.space.xs),
            Wrap(
              spacing: tokens.space.xs,
              children: [
                for (final (p, label) in [
                  (StatsPeriod.day, l10n.statsPeriodDay),
                  (StatsPeriod.week, l10n.statsPeriodWeek),
                  (StatsPeriod.month, l10n.statsPeriodMonth),
                  (StatsPeriod.all, l10n.statsPeriodAll),
                ])
                  AppChip(
                    label,
                    accent: period == p,
                    onTap: () =>
                        ref.read(statsPeriodChoiceProvider.notifier).set(p),
                  ),
              ],
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  AppChip(
                    l10n.statsAllProjects,
                    accent: project == null,
                    onTap: () =>
                        ref.read(statsProjectChoiceProvider.notifier).set(null),
                  ),
                  for (final p in projects) ...[
                    SizedBox(width: tokens.space.xs),
                    AppChip(
                      p.name,
                      accent: project == p.id,
                      onTap: () => ref
                          .read(statsProjectChoiceProvider.notifier)
                          .set(p.id),
                    ),
                  ],
                ],
              ),
            ),
            SizedBox(height: tokens.space.sm),
            switch (_tab) {
              0 => const OverviewTab(),
              1 => const ProjectsTab(),
              2 => const TimeTab(),
              3 => const RoutinesTab(),
              4 => const WorkoutTab(),
              _ => const WeekTab(),
            },
            SizedBox(height: tokens.space.md),
            AppButton(
              label: l10n.statsExportCsv,
              kind: ButtonKind.soft,
              onPressed: () => unawaited(_export()),
            ),
          ],
        ),
      ),
    );
  }
}
