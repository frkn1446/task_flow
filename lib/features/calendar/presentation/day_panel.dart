import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/clock/today_provider.dart';
import 'package:task_flow/core/engines/calendar/calendar.dart';
import 'package:task_flow/core/format/format.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/calendar/domain/day_info.dart';
import 'package:task_flow/features/calendar/domain/reminder.dart';
import 'package:task_flow/features/calendar/presentation/calendar_grid.dart';
import 'package:task_flow/features/calendar/presentation/calendar_providers.dart';
import 'package:task_flow/features/calendar/presentation/calendar_sheets.dart';
import 'package:task_flow/features/calendar/presentation/day_info_provider.dart';
import 'package:task_flow/features/pace/presentation/pace_providers.dart';
import 'package:task_flow/features/projects/domain/project.dart';
import 'package:task_flow/features/tasks/domain/task.dart';
import 'package:task_flow/features/tasks/presentation/task_providers.dart';
import 'package:task_flow/features/today/presentation/today_header.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// The selected day under (or beside) the calendar (ROADMAP 2.4.3):
/// deadlines with days left and the daily quota, planned tasks, routines,
/// reminders, and the actions that plan, remind and lock.
class DayPanel extends ConsumerWidget {
  const new({required this.day, super.key});

  final LogicalDate day;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    final info = ref.watch(dayInfoProvider(day));
    final today = ref.watch(todayProvider);
    final empty =
        !info.hasDeadline &&
        info.planned.isEmpty &&
        info.routines.isEmpty &&
        info.reminders.isEmpty;
    return Column(
      key: ValueKey('cal-panel-${day.toIso()}'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(todayDateText(l10n, day), style: tokens.typography.heading),
        Text(
          info.lock == DayLock.full
              ? l10n.lockedFull
              : l10n.calendarLoad(
                  formatMinutes(Minutes(info.plannedMin)),
                  formatMinutes(Minutes(info.availableMin)),
                ),
          key: const ValueKey('cal-load'),
          style: tokens.typography.meta,
        ),
        SizedBox(height: tokens.space.sm),
        Wrap(
          spacing: tokens.space.xs,
          runSpacing: tokens.space.xs,
          children: [
            AppButton(
              label: l10n.calendarPlanTask,
              small: true,
              kind: ButtonKind.soft,
              onPressed: () => unawaited(showPlanTaskSheet(context, ref, day)),
            ),
            AppButton(
              label: l10n.calendarAddReminder,
              small: true,
              kind: ButtonKind.soft,
              onPressed: () => unawaited(showReminderSheet(context, ref, day)),
            ),
            AppButton(
              label: l10n.calendarLockDay,
              small: true,
              kind: ButtonKind.soft,
              onPressed: () => unawaited(showLockDaySheet(context, ref, day)),
            ),
          ],
        ),
        if (empty) ...[
          SizedBox(height: tokens.space.md),
          Text(l10n.calendarNothing, style: tokens.typography.meta),
        ],
        if (info.hasDeadline) ...[
          SectionHeader(l10n.calendarDeadlinesTitle),
          for (final p in info.projectDeadlines)
            _ProjectDeadline(project: p, today: today),
          for (final t in info.taskDeadlines)
            _Line(
              text: _deadlineText(l10n, t.title, daysLeft(today, day)),
              onTap: () => context.push('/task/${t.id}'),
            ),
        ],
        if (info.planned.isNotEmpty) ...[
          SectionHeader(l10n.calendarPlannedTitle),
          for (final t in info.planned) _PlannedLine(task: t),
        ],
        if (info.routines.isNotEmpty) ...[
          SectionHeader(l10n.calendarRoutinesTitle),
          for (final r in info.routines)
            _Line(
              text: r.minutes == null
                  ? r.routine.title
                  : '${r.routine.title} · '
                        '${formatMinutes(Minutes(r.minutes!))}',
            ),
        ],
        if (info.reminders.isNotEmpty) ...[
          SectionHeader(l10n.calendarRemindersTitle),
          for (final r in info.reminders) _ReminderLine(reminder: r),
        ],
      ],
    );
  }
}

String _deadlineText(AppLocalizations l10n, String name, int days) => days > 0
    ? l10n.calendarDeadlineLeft(name, '$days')
    : days == 0
    ? l10n.calendarDeadlineToday(name)
    : l10n.calendarDeadlinePast(name, '${-days}');

class _Line extends StatelessWidget {
  const new({required this.text, this.onTap, this.trailing});

  final String text;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Tappable(
      onTap: onTap,
      minSize: 40,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: tokens.space.xxs),
        child: Row(
          children: [
            Expanded(child: Text(text, style: tokens.typography.body)),
            ?trailing,
          ],
        ),
      ),
    );
  }
}

class _ProjectDeadline extends ConsumerWidget {
  const new({required this.project, required this.today});

  final Project project;
  final LogicalDate today;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final deadline = project.deadline!;
    final pace = ref.watch(projectPaceProvider(project));
    final perDay = pace == null || pace.todayQuota <= 0
        ? ''
        : l10n.calendarPerDay('${pace.todayQuota}', project.targetUnit ?? '');
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          margin: EdgeInsets.only(right: context.tokens.space.xs),
          decoration: BoxDecoration(
            color: paletteColor(context, project.color),
            shape: BoxShape.circle,
          ),
        ),
        Expanded(
          child: _Line(
            text:
                _deadlineText(l10n, project.name, daysLeft(today, deadline)) +
                perDay,
            onTap: () => context.push('/projects/${project.id}'),
          ),
        ),
      ],
    );
  }
}

class _PlannedLine extends ConsumerWidget {
  const new({required this.task});

  final Task task;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return _Line(
      text: task.estimateMin == null
          ? task.title
          : '${task.title} · ${formatMinutes(Minutes(task.estimateMin!))}',
      onTap: () => context.push('/task/${task.id}'),
      trailing: AppButton(
        label: l10n.calendarUnplan,
        small: true,
        kind: ButtonKind.soft,
        onPressed: () => unawaited(
          ref
              .read(taskRepositoryProvider)
              .update(task.copyWith(plannedDate: null)),
        ),
      ),
    );
  }
}

class _ReminderLine extends ConsumerWidget {
  const new({required this.reminder});

  final Reminder reminder;

  String _time(AppLocalizations l10n, bool clock12) =>
      timeOfDayText(l10n, reminder.timeMin!, clock12: clock12);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final time = reminder.timeMin == null
        ? ''
        : '${_time(l10n, context.clock12)} · ';
    return _Line(
      text: '$time${reminder.title}',
      trailing: AppButton(
        label: l10n.calendarReminderRemove,
        small: true,
        kind: ButtonKind.soft,
        onPressed: () =>
            unawaited(ref.read(reminderRepositoryProvider).remove(reminder.id)),
      ),
    );
  }
}
