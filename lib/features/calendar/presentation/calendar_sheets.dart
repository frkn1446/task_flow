import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/clock/today_provider.dart';
import 'package:task_flow/core/engines/locked_days/locked_days.dart';
import 'package:task_flow/core/format/format.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/calendar/presentation/calendar_providers.dart';
import 'package:task_flow/features/locked_days/domain/locked_day.dart';
import 'package:task_flow/features/locked_days/presentation/locked_day_providers.dart';
import 'package:task_flow/features/locked_days/presentation/locked_days_screen.dart';
import 'package:task_flow/features/tasks/domain/task.dart';
import 'package:task_flow/features/tasks/presentation/task_providers.dart';
import 'package:task_flow/features/tasks/presentation/task_sheets.dart';
import 'package:task_flow/features/today/presentation/today_header.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// Locks [day] (long press, ROADMAP 2.4.4): whole or reduced, up to an end
/// day; a day that is already locked lists its locks to take off.
Future<void> showLockDaySheet(
  BuildContext context,
  WidgetRef ref,
  LogicalDate day,
) async {
  final l10n = AppLocalizations.of(context);
  final today = ref.read(todayProvider);
  final ranges = [
    for (final l in ref.read(lockedDaysProvider).value ?? const <LockedDay>[])
      if (l.range.covers(day)) l,
  ];
  var end = day;
  final kind = await showAppBottomSheet<int>(
    context,
    title: l10n.calendarLockSheetTitle(todayDateText(l10n, day)),
    builder: (sheet) {
      final tokens = sheet.tokens;
      return StatefulBuilder(
        builder: (context, setState) => Padding(
          padding: EdgeInsets.fromLTRB(
            tokens.space.pageGutter,
            0,
            tokens.space.pageGutter,
            tokens.space.lg,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final l in ranges)
                Padding(
                  padding: EdgeInsets.only(bottom: tokens.space.xs),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          l.full
                              ? l10n.lockedFull
                              : l10n.lockedPartialMinutes(
                                  formatMinutes(Minutes(l.availableMin ?? 0)),
                                ),
                          style: tokens.typography.bodyStrong,
                        ),
                      ),
                      AppButton(
                        label: l10n.lockedRemove,
                        small: true,
                        kind: ButtonKind.soft,
                        onPressed: () {
                          unawaited(
                            ref.read(lockedDayRepositoryProvider).remove(l.id),
                          );
                          Navigator.of(sheet).pop();
                        },
                      ),
                    ],
                  ),
                ),
              AppChip(
                l10n.calendarLockUntil(todayDateText(l10n, end)),
                onTap: () async {
                  final pick = await showAppDatePicker(
                    sheet,
                    today: today,
                    initial: end,
                    allowClear: false,
                  );
                  final picked = pick?.date;
                  if (picked != null && !picked.isBefore(day)) {
                    setState(() => end = picked);
                  }
                },
              ),
              SizedBox(height: tokens.space.sm),
              AppButton(
                label: l10n.lockedFull,
                expand: true,
                onPressed: () => Navigator.of(sheet).pop(0),
              ),
              SizedBox(height: tokens.space.sm),
              Text(l10n.lockedMinutesPrompt, style: tokens.typography.meta),
              SizedBox(height: tokens.space.xs),
              Wrap(
                spacing: tokens.space.xs,
                runSpacing: tokens.space.xs,
                children: [
                  for (final m in lockedPartialChoices)
                    AppChip(
                      formatMinutes(Minutes(m)),
                      onTap: () => Navigator.of(sheet).pop(m),
                    ),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );
  if (kind == null) return;
  if (!isValidLockRange(day, end, today)) {
    unawaited(ref.read(undoSnackbarServiceProvider).show(l10n.lockedTooOld));
    return;
  }
  await ref
      .read(lockedDayRepositoryProvider)
      .add(
        start: day,
        end: end,
        full: kind == 0,
        availableMin: kind == 0 ? null : kind,
        today: today,
      );
}

/// Plans an open task for [day] (ROADMAP 2.4.4).
Future<void> showPlanTaskSheet(
  BuildContext context,
  WidgetRef ref,
  LogicalDate day,
) async {
  final l10n = AppLocalizations.of(context);
  final open = [
    for (final t in ref.read(allTasksProvider).value ?? const <Task>[])
      if (t.isOpen && t.plannedDate != day) t,
  ];
  final chosen = await showAppBottomSheet<Task>(
    context,
    title: l10n.calendarPlanTitle,
    builder: (sheet) => _PlanSheet(tasks: open),
  );
  if (chosen == null) return;
  await ref
      .read(taskRepositoryProvider)
      .update(chosen.copyWith(plannedDate: day));
}

class _PlanSheet extends StatefulWidget {
  const new({required this.tasks});

  final List<Task> tasks;

  @override
  State<_PlanSheet> createState() => _PlanSheetState();
}

class _PlanSheetState extends State<_PlanSheet> {
  final _filter = TextEditingController();

  @override
  void dispose() {
    _filter.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    final query = _filter.text.trim().toLowerCase();
    final shown = [
      for (final t in widget.tasks)
        if (query.isEmpty || t.title.toLowerCase().contains(query)) t,
    ].take(40).toList();
    return Padding(
      padding: EdgeInsets.fromLTRB(
        tokens.space.pageGutter,
        0,
        tokens.space.pageGutter,
        tokens.space.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppTextField(
            controller: _filter,
            label: l10n.calendarPlanSearch,
            onChanged: (_) => setState(() {}),
          ),
          SizedBox(height: tokens.space.xs),
          if (shown.isEmpty)
            Text(l10n.calendarPlanEmpty, style: tokens.typography.meta)
          else
            ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(context).height * 0.4,
              ),
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final t in shown)
                    SheetRow(
                      label: t.title,
                      onTap: () => Navigator.of(context).pop(t),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Adds a reminder on [day] (ROADMAP 2.4.4).
Future<void> showReminderSheet(
  BuildContext context,
  WidgetRef ref,
  LogicalDate day,
) async {
  final l10n = AppLocalizations.of(context);
  final result = await showAppBottomSheet<({String title, int? time})>(
    context,
    title: l10n.calendarAddReminder,
    builder: (sheet) => const _ReminderSheet(),
  );
  if (result == null) return;
  await ref
      .read(reminderRepositoryProvider)
      .add(date: day, title: result.title, timeMin: result.time);
}

class _ReminderSheet extends StatefulWidget {
  const new();

  @override
  State<_ReminderSheet> createState() => _ReminderSheetState();
}

class _ReminderSheetState extends State<_ReminderSheet> {
  final _title = TextEditingController();

  /// Minutes after midnight; `null` = all day.
  int? _time;

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    final hour = (_time ?? 9 * 60) ~/ 60;
    final minute = (_time ?? 0) % 60;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        tokens.space.pageGutter,
        0,
        tokens.space.pageGutter,
        tokens.space.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppTextField(
            controller: _title,
            label: l10n.calendarReminderTitle,
            autofocus: true,
          ),
          SizedBox(height: tokens.space.sm),
          Wrap(
            spacing: tokens.space.xs,
            runSpacing: tokens.space.xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              AppChip(
                l10n.calendarReminderAllDay,
                accent: _time == null,
                onTap: () => setState(() => _time = null),
              ),
              AppChip(
                l10n.calendarReminderHour,
                accent: _time != null,
                onTap: () => setState(() => _time ??= 9 * 60),
              ),
              if (_time != null) ...[
                AppChip(
                  '−',
                  onTap: () =>
                      setState(() => _time = ((hour + 23) % 24) * 60 + minute),
                ),
                Text(
                  timeOfDayText(
                    l10n,
                    hour * 60 + minute,
                    clock12: context.clock12,
                  ),
                  key: const ValueKey('reminder-time'),
                  style: tokens.typography.bodyStrong,
                ),
                AppChip(
                  '+',
                  onTap: () =>
                      setState(() => _time = ((hour + 1) % 24) * 60 + minute),
                ),
                for (final m in const [0, 15, 30, 45])
                  AppChip(
                    m.toString().padLeft(2, '0'),
                    accent: minute == m,
                    onTap: () => setState(() => _time = hour * 60 + m),
                  ),
              ],
            ],
          ),
          SizedBox(height: tokens.space.md),
          AppButton(
            label: l10n.calendarReminderSave,
            expand: true,
            onPressed: () {
              if (_title.text.trim().isEmpty) return;
              Navigator.of(context).pop((title: _title.text, time: _time));
            },
          ),
        ],
      ),
    );
  }
}
