import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/engines/stats/stats.dart';
import 'package:task_flow/core/format/format.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/pace/presentation/pace_providers.dart';
import 'package:task_flow/features/pace/presentation/pace_widgets.dart';
import 'package:task_flow/features/projects/domain/project.dart';
import 'package:task_flow/features/projects/presentation/project_providers.dart';
import 'package:task_flow/features/routines/domain/routine.dart';
import 'package:task_flow/features/routines/domain/routine_step.dart';
import 'package:task_flow/features/routines/presentation/routine_entries_provider.dart';
import 'package:task_flow/features/routines/presentation/routine_providers.dart';
import 'package:task_flow/features/stats/presentation/stats_charts.dart';
import 'package:task_flow/features/stats/presentation/stats_providers.dart';
import 'package:task_flow/features/today/presentation/today_header.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

String _mins(int m) => formatMinutes(Minutes(m));

Widget _empty(BuildContext context) => Padding(
  padding: EdgeInsets.symmetric(vertical: context.tokens.space.md),
  child: Text(
    AppLocalizations.of(context).statsNoData,
    key: const ValueKey('stats-empty'),
    style: context.tokens.typography.meta,
  ),
);

/// "Genel": completed, focus, budget use and focus per day (ROADMAP 3.3.2).
class OverviewTab extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    final o = ref.watch(statsOverviewProvider);
    final peak = o.focusByDay.fold<int>(
      0,
      (a, e) => e.minutes > a ? e.minutes : a,
    );
    final use = o.usage;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: tokens.space.xs,
          runSpacing: tokens.space.xs,
          children: [
            StatTile(label: l10n.statsCompleted, value: '${o.completed}'),
            StatTile(label: l10n.statsFocus, value: _mins(o.focusMin)),
            StatTile(
              label: l10n.statsBudgetUse,
              value: use == null
                  ? l10n.statsNoPlanned
                  : l10n.statsBudgetUseValue(
                      '${(use * 100).round()}',
                      _mins(o.usedMin),
                      _mins(o.plannedMin),
                    ),
            ),
          ],
        ),
        SectionHeader(l10n.statsFocusByDay),
        if (o.focusByDay.isEmpty) _empty(context),
        for (final e in o.focusByDay.reversed.take(14))
          BarRow(
            label: todayDateText(l10n, e.date),
            value: _mins(e.minutes),
            fraction: peak == 0 ? 0 : e.minutes / peak,
          ),
      ],
    );
  }
}

/// "Projeler": time per project and the pace charts (ROADMAP 3.3.3).
class ProjectsTab extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final times = ref.watch(statsProjectTimesProvider);
    final names = {
      for (final p in ref.watch(projectsProvider).value ?? const <Project>[])
        p.id: p.name,
    };
    final peak = times.fold<int>(0, (a, e) => e.minutes > a ? e.minutes : a);
    final paced = ref.watch(statsPaceProjectsProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(l10n.statsProjectTime),
        if (times.isEmpty) _empty(context),
        for (final e in times)
          BarRow(
            label: names[e.projectId] ?? l10n.statsNoProject,
            value: _mins(e.minutes),
            fraction: peak == 0 ? 0 : e.minutes / peak,
          ),
        if (paced.isNotEmpty) SectionHeader(l10n.statsPaceCharts),
        for (final id in paced) _PaceChart(projectId: id),
      ],
    );
  }
}

class _PaceChart extends ConsumerWidget {
  const new({required this.projectId});

  final String projectId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    final project = ref
        .watch(projectsProvider)
        .value
        ?.where((p) => p.id == projectId)
        .firstOrNull;
    if (project == null) return const SizedBox.shrink();
    final series = ref.watch(projectPaceSeriesProvider(project));
    if (series.isEmpty) return const SizedBox.shrink();
    return Padding(
      key: ValueKey('stats-pace-$projectId'),
      padding: EdgeInsets.symmetric(vertical: tokens.space.xs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.statsPaceLegend(
              project.name,
              amountText(series.last.actual),
              amountText(project.targetTotal!),
              project.targetUnit ?? '',
            ),
            style: tokens.typography.bodyStrong,
          ),
          LineChart(
            strong: [for (final p in series) p.actual],
            faint: [for (final p in series) p.expected],
          ),
        ],
      ),
    );
  }
}

/// "Zaman": estimate against real time (ROADMAP 3.3.4).
class TimeTab extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    final a = ref.watch(statsAccuracyProvider);
    final ratio = a.ratio;
    final off = ratio == null ? 0 : ((ratio - 1) * 100).round();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(l10n.statsAccuracy),
        if (a.percent == null)
          Text(
            l10n.statsAccuracyNone,
            key: const ValueKey('stats-empty'),
            style: tokens.typography.meta,
          )
        else ...[
          Text(
            l10n.statsAccuracyValue('${a.percent}', '${a.count}'),
            key: const ValueKey('stats-accuracy'),
            style: tokens.typography.heading,
          ),
          Text(
            off > 0
                ? l10n.statsLonger('$off')
                : off < 0
                ? l10n.statsShorter('${-off}')
                : l10n.statsOnTarget,
            style: tokens.typography.body,
          ),
          Text(
            '${_mins(a.estimatedMin)} → ${_mins(a.actualMin)}',
            style: tokens.typography.meta,
          ),
        ],
        SectionHeader(l10n.statsHeat),
        const HeatMap(),
        if (ref.watch(statsPostponedProvider).isNotEmpty)
          SectionHeader(l10n.statsPostponed),
        for (final p in ref.watch(statsPostponedProvider))
          BarRow(
            label: p.title,
            value: l10n.statsPostponedCount('${p.count}'),
            fraction: 1,
          ),
      ],
    );
  }
}

/// Weekday × hour grid of focus minutes (ROADMAP 3.4.1).
class HeatMap extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    final grid = ref.watch(statsHeatProvider);
    final peak = grid.expand((r) => r).fold<int>(0, (a, b) => b > a ? b : a);
    return Column(
      key: const ValueKey('stats-heat'),
      children: [
        for (var d = 0; d < 7; d++)
          Row(
            children: [
              SizedBox(
                width: 32,
                child: Text(
                  l10n.weekdayShort('${d + 1}'),
                  style: tokens.typography.caption,
                ),
              ),
              for (var h = 0; h < 24; h++)
                Expanded(
                  child: Container(
                    key: ValueKey('heat-$d-$h'),
                    height: 12,
                    margin: const EdgeInsets.all(0.5),
                    color: grid[d][h] == 0 || peak == 0
                        ? tokens.colors.divider
                        : tokens.colors.accent.withValues(
                            alpha: 0.25 + 0.75 * grid[d][h] / peak,
                          ),
                  ),
                ),
            ],
          ),
      ],
    );
  }
}

/// "Hafta": the last 7 days next to the 7 before (ROADMAP 3.4.2).
class WeekTab extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = ref.watch(statsWeekCompareProvider);
    final focusPeak = c.current.focusMin > c.previous.focusMin
        ? c.current.focusMin
        : c.previous.focusMin;
    final donePeak = c.current.completed > c.previous.completed
        ? c.current.completed
        : c.previous.completed;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(l10n.statsWeekCompare),
        SectionHeader(l10n.statsFocus),
        BarRow(
          label: l10n.statsThisWeek,
          value: _mins(c.current.focusMin),
          fraction: focusPeak == 0 ? 0 : c.current.focusMin / focusPeak,
        ),
        BarRow(
          label: l10n.statsPrevWeek,
          value: _mins(c.previous.focusMin),
          fraction: focusPeak == 0 ? 0 : c.previous.focusMin / focusPeak,
        ),
        SectionHeader(l10n.statsCompleted),
        BarRow(
          label: l10n.statsThisWeek,
          value: '${c.current.completed}',
          fraction: donePeak == 0 ? 0 : c.current.completed / donePeak,
        ),
        BarRow(
          label: l10n.statsPrevWeek,
          value: '${c.previous.completed}',
          fraction: donePeak == 0 ? 0 : c.previous.completed / donePeak,
        ),
      ],
    );
  }
}

/// "Rutinler": completion rate and streak per routine (ROADMAP 3.3.5).
class RoutinesTab extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final rates = ref.watch(statsRoutineRatesProvider);
    final names = {
      for (final e in ref.watch(routineEntriesProvider))
        e.routine.id: e.routine.title,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (rates.isEmpty) _empty(context),
        for (final r in rates)
          Consumer(
            builder: (context, ref, _) {
              final streak = ref.watch(routineStreakProvider(r.routineId));
              final every = ref.watch(statsCheckIntervalsProvider)[r.routineId];
              final extra =
                  (streak == null || streak.current < 2
                      ? ''
                      : ' · ${l10n.statsStreak('${streak.current}')}') +
                  (every == null
                      ? ''
                      : ' · ${l10n.statsCheckEvery(every.round().toString())}');
              return BarRow(
                label: names[r.routineId] ?? r.routineId,
                value:
                    l10n.statsRoutineRate(
                      '${r.done}',
                      '${r.total}',
                      '${(r.rate * 100).round()}',
                    ) +
                    extra,
                fraction: r.rate,
              );
            },
          ),
      ],
    );
  }
}

/// "Spor": the heaviest weight per day of each exercise (ROADMAP 3.3.7).
class WorkoutTab extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final steps = ref.watch(allRoutineStepsProvider).value ?? const {};
    final workouts = [
      for (final e in ref.watch(routineEntriesProvider))
        if (e.routine.kind == RoutineKind.workout) e.routine,
    ];
    final tiles = <Widget>[
      for (final r in workouts)
        for (final s in steps[r.id] ?? const <RoutineStep>[])
          _WorkoutChart(stepId: s.id, name: s.title),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ...tiles,
        if (tiles.isEmpty)
          Text(
            l10n.statsWorkoutNone,
            key: const ValueKey('stats-empty'),
            style: context.tokens.typography.meta,
          ),
      ],
    );
  }
}

class _WorkoutChart extends ConsumerWidget {
  const new({required this.stepId, required this.name});

  final String stepId;
  final String name;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    final history = ref.watch(workoutHistoryProvider(stepId)).value;
    if (history == null) return const SizedBox.shrink();
    final points = bestPerDay([
      for (final s in history)
        if (s.topWeight != null) (date: s.date, value: s.topWeight!),
    ]);
    if (points.isEmpty) return const SizedBox.shrink();
    return Padding(
      key: ValueKey('stats-workout-$stepId'),
      padding: EdgeInsets.symmetric(vertical: tokens.space.xs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.statsWorkoutTop(name, amountText(points.last.value)),
            style: tokens.typography.bodyStrong,
          ),
          LineChart(strong: [for (final p in points) p.value]),
        ],
      ),
    );
  }
}
