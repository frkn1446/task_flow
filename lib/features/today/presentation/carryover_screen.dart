import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/app/close_screen.dart';
import 'package:task_flow/core/clock/today_provider.dart';
import 'package:task_flow/core/engines/day_close/day_close.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/projects/presentation/project_labels.dart';
import 'package:task_flow/features/tasks/domain/task.dart';
import 'package:task_flow/features/tasks/presentation/task_sheets.dart';
import 'package:task_flow/features/today/presentation/today_actions.dart';
import 'package:task_flow/features/today/presentation/today_providers.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// "Dünden kalanlar" (DESIGN §3.2, ENGINES §11, ROADMAP 1.7.6): the open
/// tasks planned for an earlier day. Each one is carried to today (Devret),
/// postponed to a chosen day (Ertele, counted) or let go (Bırak); "Hepsini
/// devret" carries them all. Once the list is empty the day is marked as
/// settled.
class CarryoverScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<CarryoverScreen> createState() => _CarryoverScreenState();
}

class _CarryoverScreenState extends ConsumerState<CarryoverScreen> {
  bool _settled = false;

  Future<void> _postpone(Task task, AppLocalizations l10n) async {
    final date = await showPostponeSheet(
      context,
      today: ref.read(todayProvider),
    );
    if (date == null || !mounted) return;
    await ref
        .read(todayActionsProvider)
        .resolve(task, CarryChoice.postpone, l10n, postponeTo: date);
  }

  /// Marks the day as settled the moment nothing is left.
  void _settleWhenEmpty(List<Task> tasks) {
    if (tasks.isNotEmpty || _settled) return;
    _settled = true;
    unawaited(ref.read(todayActionsProvider).markResolved());
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    final tasks = ref.watch(carryOverTasksProvider);
    final actions = ref.read(todayActionsProvider);
    _settleWhenEmpty(tasks);
    return Scaffold(
      backgroundColor: tokens.colors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                tokens.space.xs,
                tokens.space.xs,
                tokens.space.pageGutter,
                tokens.space.xs,
              ),
              child: Row(
                children: [
                  Tappable(
                    onTap: context.closeScreen,
                    semanticLabel: l10n.runClose,
                    child: AppIcon(AppIcons.close, color: tokens.colors.text),
                  ),
                  Expanded(
                    child: Text(
                      l10n.carryoverTitle,
                      style: tokens.typography.heading,
                    ),
                  ),
                  if (tasks.length > 1)
                    AppButton(
                      label: l10n.carryoverCarryAll,
                      kind: ButtonKind.soft,
                      small: true,
                      onPressed: () => unawaited(actions.carryAll(tasks, l10n)),
                    ),
                ],
              ),
            ),
            Expanded(
              child: tasks.isEmpty
                  ? EmptyState(
                      title: l10n.carryoverEmptyTitle,
                      message: l10n.carryoverEmptyMessage,
                      action: AppButton(
                        label: l10n.runClose,
                        onPressed: context.closeScreen,
                      ),
                    )
                  : ListView(
                      padding: EdgeInsets.fromLTRB(
                        tokens.space.pageGutter,
                        0,
                        tokens.space.pageGutter,
                        tokens.space.xxl,
                      ),
                      children: [
                        Padding(
                          padding: EdgeInsets.only(bottom: tokens.space.sm),
                          child: Text(
                            l10n.carryoverMessage,
                            style: tokens.typography.meta,
                          ),
                        ),
                        for (final task in tasks) _card(context, l10n, task),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _card(BuildContext context, AppLocalizations l10n, Task task) {
    final tokens = context.tokens;
    final actions = ref.read(todayActionsProvider);
    return Container(
      key: ValueKey('carry:${task.id}'),
      margin: EdgeInsets.only(bottom: tokens.space.sm),
      padding: EdgeInsets.all(tokens.space.sm),
      decoration: BoxDecoration(
        color: tokens.colors.surfaceMuted,
        borderRadius: BorderRadius.circular(tokens.radii.control),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(task.title, style: tokens.typography.bodyStrong),
          if (task.plannedDate != null)
            Text(
              l10n.carryoverPlannedOn(l10n.shortDate(task.plannedDate!)),
              style: tokens.typography.meta,
            ),
          SizedBox(height: tokens.space.xs),
          Wrap(
            spacing: tokens.space.xs,
            runSpacing: tokens.space.xs,
            children: [
              AppButton(
                label: l10n.carryoverCarry,
                small: true,
                onPressed: () =>
                    unawaited(actions.resolve(task, CarryChoice.carry, l10n)),
              ),
              AppButton(
                label: l10n.carryoverPostpone,
                kind: ButtonKind.soft,
                small: true,
                onPressed: () => unawaited(_postpone(task, l10n)),
              ),
              AppButton(
                label: l10n.carryoverDrop,
                kind: ButtonKind.soft,
                small: true,
                onPressed: () =>
                    unawaited(actions.resolve(task, CarryChoice.drop, l10n)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
