import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/app/close_screen.dart';
import 'package:task_flow/core/clock/clock_providers.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/clock/today_provider.dart';
import 'package:task_flow/core/engines/day_boundary/day_boundary.dart';
import 'package:task_flow/core/format/format.dart';
import 'package:task_flow/core/settings/settings.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/calendar/presentation/calendar_grid.dart';
import 'package:task_flow/features/calendar/presentation/calendar_sheets.dart';
import 'package:task_flow/features/calendar/presentation/day_info_provider.dart';
import 'package:task_flow/features/pace/presentation/pace_providers.dart';
import 'package:task_flow/features/projects/domain/project.dart';
import 'package:task_flow/features/projects/presentation/project_providers.dart';
import 'package:task_flow/features/today/presentation/today_header.dart';
import 'package:task_flow/features/today/presentation/today_providers.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// Location of the planning screen.
const planLocation = '/plan';

/// Available-time choices in minutes (DESIGN §3.3 step 1).
const planAvailableChoices = [60, 120, 180, 240, 360, 480];

/// "Günü planla" (DESIGN §3.3, ROADMAP 2.6.3): the day's available time,
/// what comes by itself, what was added, the budget with an over-planning
/// warning, and "Planı onayla".
class PlanScreen extends ConsumerStatefulWidget {
  const new({this.tomorrow, super.key});

  /// `null` picks by the clock: tomorrow from noon on (the evening
  /// planning), else today.
  final bool? tomorrow;

  @override
  ConsumerState<PlanScreen> createState() => _PlanScreenState();
}

/// From noon on the planning screen opens on tomorrow, and so it does after
/// midnight: the day that is still "today" then is as good as over.
bool plansTomorrowByDefault(DateTime now, {required int dayStartMinutes}) =>
    minuteOfLogicalDay(now, dayStartMinutes: dayStartMinutes) >= 12 * 60;

class _PlanScreenState extends ConsumerState<PlanScreen> {
  bool? _tomorrow;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    final today = ref.watch(todayProvider);
    final tomorrow =
        _tomorrow ??
        widget.tomorrow ??
        plansTomorrowByDefault(
          ref.watch(clockProvider).now(),
          dayStartMinutes: ref.watch(settingProvider(AppSettings.dayStart)),
        );
    final day = tomorrow ? today.addDays(1) : today;
    final info = ref.watch(dayInfoProvider(day));
    final plan = ref.watch(dayPlanProvider(day)).value;
    final projects = ref.watch(projectsProvider).value ?? const <Project>[];
    final over = info.plannedMin - info.availableMin;
    final gutter = tokens.space.pageGutter;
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
                  child: Text(l10n.planTitle, style: tokens.typography.heading),
                ),
              ],
            ),
            Wrap(
              spacing: tokens.space.xs,
              children: [
                AppChip(
                  l10n.planDayToday,
                  accent: !tomorrow,
                  onTap: () => setState(() => _tomorrow = false),
                ),
                AppChip(
                  l10n.planDayTomorrow,
                  accent: tomorrow,
                  onTap: () => setState(() => _tomorrow = true),
                ),
              ],
            ),
            SizedBox(height: tokens.space.xs),
            Text(todayDateText(l10n, day), style: tokens.typography.meta),
            // 1. Available time.
            SectionHeader(l10n.planAvailableTitle),
            Wrap(
              spacing: tokens.space.xs,
              runSpacing: tokens.space.xs,
              children: [
                for (final m in planAvailableChoices)
                  AppChip(
                    formatMinutes(Minutes(m)),
                    accent: info.availableMin == m,
                    onTap: () => unawaited(
                      ref
                          .read(dayPlanRepositoryProvider)
                          .setAvailableOverride(day, m),
                    ),
                  ),
                if (plan?.availableMinOverride != null)
                  AppChip(
                    l10n.planAvailableReset,
                    onTap: () => unawaited(
                      ref
                          .read(dayPlanRepositoryProvider)
                          .setAvailableOverride(day, null),
                    ),
                  ),
              ],
            ),
            // 2. What comes by itself.
            SectionHeader(l10n.planAutoTitle),
            if (info.routines.isEmpty && !_hasPace(projects))
              Text(l10n.planAutoEmpty, style: tokens.typography.meta),
            for (final r in info.routines)
              _Line(
                text: r.minutes == null
                    ? r.routine.title
                    : '${r.routine.title} · '
                          '${formatMinutes(Minutes(r.minutes!))}',
              ),
            for (final p in projects) _PaceLine(project: p),
            // 3. Added by hand.
            SectionHeader(l10n.planAddedTitle),
            for (final t in info.planned)
              _Line(
                text: t.estimateMin == null
                    ? t.title
                    : '${t.title} · ${formatMinutes(Minutes(t.estimateMin!))}',
              ),
            Align(
              alignment: Alignment.centerLeft,
              child: AppButton(
                label: l10n.planAddTask,
                small: true,
                kind: ButtonKind.soft,
                onPressed: () =>
                    unawaited(showPlanTaskSheet(context, ref, day)),
              ),
            ),
            // 4. Budget preview.
            SectionHeader(l10n.planBudgetTitle),
            Text(
              l10n.planBudgetLine(
                formatMinutes(Minutes(info.plannedMin)),
                formatMinutes(Minutes(info.availableMin)),
              ),
              key: const ValueKey('plan-budget'),
              style: tokens.typography.bodyStrong,
            ),
            SizedBox(height: tokens.space.xs),
            FillBar(ratio: info.fill),
            if (over > 0) ...[
              SizedBox(height: tokens.space.xs),
              Text(
                l10n.planOver(formatMinutes(Minutes(over))),
                key: const ValueKey('plan-over'),
                style: tokens.typography.meta.copyWith(
                  color: tokens.colors.danger,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
            SizedBox(height: tokens.space.lg),
            // 5. Confirm.
            AppButton(
              label: l10n.planConfirm,
              expand: true,
              onPressed: () => unawaited(_confirm(day, l10n)),
            ),
          ],
        ),
      ),
    );
  }

  bool _hasPace(List<Project> projects) => projects.any(
    (p) =>
        p.status == ProjectStatus.active &&
        p.targetTotal != null &&
        p.deadline != null,
  );

  Future<void> _confirm(LogicalDate day, AppLocalizations l10n) async {
    await ref.read(dayPlanRepositoryProvider).markPlanned(day);
    if (!mounted) return;
    unawaited(ref.read(undoSnackbarServiceProvider).show(l10n.planConfirmed));
    context.closeScreen();
  }
}

class _Line extends StatelessWidget {
  const new({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.symmetric(vertical: context.tokens.space.xxs),
    child: Text(text, style: context.tokens.typography.body),
  );
}

/// The quota of a project with a pace target, when it still has to do some.
class _PaceLine extends ConsumerWidget {
  const new({required this.project});

  final Project project;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pace = ref.watch(projectPaceProvider(project));
    if (project.status != ProjectStatus.active ||
        pace == null ||
        pace.todayQuota <= 0) {
      return const SizedBox.shrink();
    }
    return _Line(
      text: AppLocalizations.of(context).planPaceLine(
        project.name,
        '${pace.todayQuota}',
        project.targetUnit ?? '',
      ),
    );
  }
}
