import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/app/close_screen.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/clock/today_provider.dart';
import 'package:task_flow/core/format/format.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/planning/presentation/plan_screen.dart';
import 'package:task_flow/features/projects/domain/project.dart';
import 'package:task_flow/features/projects/presentation/project_providers.dart';
import 'package:task_flow/features/tasks/presentation/task_providers.dart';
import 'package:task_flow/features/today/presentation/today_header.dart';
import 'package:task_flow/features/weekly_review/presentation/weekly_providers.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// Location of the weekly review.
const weeklyLocation = '/weekly';

/// "Haftalık değerlendirme" (ROADMAP 2.7.1): last week's numbers, the
/// deadlines of the week ahead and a note.
class WeeklyScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<WeeklyScreen> createState() => _WeeklyScreenState();
}

class _WeeklyScreenState extends ConsumerState<WeeklyScreen> {
  final _note = TextEditingController();
  bool _loaded = false;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _loadNote(LogicalDate start) async {
    final saved = await ref.read(weeklyReviewRepositoryProvider).note(start);
    if (!mounted) return;
    setState(() {
      _note.text = saved ?? '';
      _loaded = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    final today = ref.watch(todayProvider);
    final week = ref.watch(reviewWeekProvider);
    final s = ref.watch(weekSummaryProvider);
    if (!_loaded) unawaited(_loadNote(week.start));
    final until = week.end.addDays(7);
    final projects = ref.watch(projectsProvider).value ?? const <Project>[];
    final tasks = ref.watch(allTasksProvider).value ?? const [];
    final upcoming = <({LogicalDate date, String title, String path})>[
      for (final p in projects)
        if (p.status == ProjectStatus.active &&
            p.deadline != null &&
            !p.deadline!.isBefore(today) &&
            !p.deadline!.isAfter(until))
          (date: p.deadline!, title: p.name, path: '/projects/${p.id}'),
      for (final t in tasks)
        if (t.isOpen &&
            t.deadline != null &&
            !t.deadline!.isBefore(today) &&
            !t.deadline!.isAfter(until))
          (date: t.deadline!, title: t.title, path: '/task/${t.id}'),
    ]..sort((a, b) => a.date.compareTo(b.date));
    final gutter = tokens.space.pageGutter;
    final peak = s.focusPerDay.fold<int>(0, (a, b) => a > b ? a : b);
    final percent = ((s.routineRate ?? 0) * 100).round();
    return Scaffold(
      backgroundColor: tokens.colors.background,
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.fromLTRB(gutter, 0, gutter, tokens.space.xxl),
          children: [
            Row(
              children: [
                Tappable(
                  onTap: context.closeScreen,
                  semanticLabel: l10n.runClose,
                  minSize: 44,
                  child: AppIcon(AppIcons.close, color: tokens.colors.text),
                ),
                Expanded(
                  child: Text(
                    l10n.weeklyTitle,
                    style: tokens.typography.heading,
                  ),
                ),
              ],
            ),
            SectionHeader(
              today.weekday == DateTime.sunday
                  ? l10n.weeklyThisWeek
                  : l10n.weeklyLastWeek,
            ),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.weeklyCompleted('${s.completedTasks}'),
                    key: const ValueKey('weekly-completed'),
                    style: tokens.typography.bodyStrong,
                  ),
                  Text(
                    l10n.weeklyFocus(formatMinutes(Minutes(s.focusMinutes))),
                    key: const ValueKey('weekly-focus'),
                    style: tokens.typography.bodyStrong,
                  ),
                  Text(
                    s.routineRate == null
                        ? l10n.weeklyNoRoutines
                        : l10n.weeklyRoutines(
                            '${s.routinesDone}',
                            '${s.routinesTotal}',
                            '$percent',
                          ),
                    key: const ValueKey('weekly-routines'),
                    style: tokens.typography.bodyStrong,
                  ),
                  SizedBox(height: tokens.space.sm),
                  SizedBox(
                    height: 56,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        for (var i = 0; i < 7; i++)
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 3,
                              ),
                              child: FractionallySizedBox(
                                heightFactor: peak == 0
                                    ? 0.06
                                    : (s.focusPerDay[i] / peak).clamp(0.06, 1),
                                child: DecoratedBox(
                                  key: ValueKey('weekly-bar-$i'),
                                  decoration: BoxDecoration(
                                    color: s.focusPerDay[i] == 0
                                        ? tokens.colors.divider
                                        : tokens.colors.accent,
                                    borderRadius: BorderRadius.circular(3),
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  Row(
                    children: [
                      for (var d = 1; d <= 7; d++)
                        Expanded(
                          child: Center(
                            child: Text(
                              l10n.weekdayShort('$d'),
                              style: tokens.typography.caption,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            SectionHeader(l10n.weeklyUpcoming),
            if (upcoming.isEmpty)
              Text(l10n.weeklyUpcomingEmpty, style: tokens.typography.meta),
            for (final u in upcoming)
              Tappable(
                onTap: () => context.push(u.path),
                minSize: 40,
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: tokens.space.xxs),
                  child: Text(
                    '${todayDateText(l10n, u.date)} — ${u.title}',
                    style: tokens.typography.body,
                  ),
                ),
              ),
            SectionHeader(l10n.weeklyNote),
            AppTextField(
              controller: _note,
              label: l10n.weeklyNote,
              maxLines: 5,
              onChanged: (text) => unawaited(
                ref
                    .read(weeklyReviewRepositoryProvider)
                    .setNote(week.start, text),
              ),
            ),
            SizedBox(height: tokens.space.lg),
            AppButton(
              label: l10n.weeklyPlanWeek,
              expand: true,
              onPressed: () =>
                  unawaited(context.push('$planLocation?day=tomorrow')),
            ),
          ],
        ),
      ),
    );
  }
}
