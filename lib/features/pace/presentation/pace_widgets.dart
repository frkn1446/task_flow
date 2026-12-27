import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/clock/today_provider.dart';
import 'package:task_flow/core/engines/pace/pace.dart';
import 'package:task_flow/core/format/format.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/pace/data/progress_log_repository.dart';
import 'package:task_flow/features/pace/presentation/pace_providers.dart';
import 'package:task_flow/features/projects/domain/project.dart';
import 'package:task_flow/features/tasks/domain/task.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// Amounts offered as quick choices.
const progressChoices = [1, 2, 3, 5, 10];

String amountText(double v) =>
    v == v.roundToDouble() ? '${v.round()}' : v.toStringAsFixed(1);

/// Asks how much was done and logs it for [project] (ROADMAP 2.3.2–2.3.3);
/// [sessionId] links the entry to the timer session it follows, which
/// teaches the time per unit.
Future<void> showProgressSheet(
  BuildContext context,
  ProgressLogRepository repo,
  LogicalDate today,
  Project project, {
  String? sessionId,
}) => showProgressSheetFor(
  context,
  repo,
  today,
  ownerType: 'project',
  ownerId: project.id,
  unit: project.targetUnit ?? '',
  sessionId: sessionId,
);

/// Same for a task with a pace target (DNT-29).
Future<void> showTaskProgressSheet(
  BuildContext context,
  ProgressLogRepository repo,
  LogicalDate today,
  Task task, {
  String? sessionId,
}) => showProgressSheetFor(
  context,
  repo,
  today,
  ownerType: 'task',
  ownerId: task.id,
  unit: task.targetUnit ?? '',
  sessionId: sessionId,
);

/// The shared sheet behind both.
Future<void> showProgressSheetFor(
  BuildContext context,
  ProgressLogRepository repo,
  LogicalDate today, {
  required String ownerType,
  required String ownerId,
  required String unit,
  String? sessionId,
}) async {
  final l10n = AppLocalizations.of(context);
  final controller = TextEditingController();
  final amount = await showAppBottomSheet<double>(
    context,
    title: l10n.paceProgressTitle(unit),
    builder: (sheet) {
      final tokens = sheet.tokens;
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
            Wrap(
              spacing: tokens.space.xs,
              runSpacing: tokens.space.xs,
              children: [
                for (final n in progressChoices)
                  AppChip(
                    '$n',
                    onTap: () => Navigator.of(sheet).pop(n.toDouble()),
                  ),
              ],
            ),
            SizedBox(height: tokens.space.sm),
            AppTextField(
              controller: controller,
              label: l10n.paceProgressCustom,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
            ),
            SizedBox(height: tokens.space.xs),
            AppButton(
              label: l10n.paceProgressSave,
              onPressed: () {
                final v = double.tryParse(controller.text.replaceAll(',', '.'));
                if (v != null && v > 0) Navigator.of(sheet).pop(v);
              },
            ),
          ],
        ),
      );
    },
  );
  controller.dispose();
  if (amount == null) return;
  await repo.add(
    ownerType: ownerType,
    ownerId: ownerId,
    date: today,
    amount: amount,
    sessionId: sessionId,
  );
}

/// "Bugün: 3 sayfa (1/3)" with the status badge (ROADMAP 2.3.4). Draws
/// nothing for a project without target and deadline.
class PaceLine extends ConsumerWidget {
  const new({
    required this.project,
    this.withActions = false,
    this.underRow = false,
    super.key,
  });

  final Project project;

  /// Belongs to the task row above it (Bugün): quiet, under its title.
  final bool underRow;

  /// The detail page adds the left-over line and the "İlerleme ekle" button.
  final bool withActions;

  @override
  Widget build(BuildContext context, WidgetRef ref) => PaceView(
    pace: ref.watch(projectPaceProvider(project)),
    unit: project.targetUnit ?? '',
    withActions: withActions,
    underRow: underRow,
    onAdd: () => unawaited(
      showProgressSheet(
        context,
        ref.read(progressLogRepositoryProvider),
        ref.read(todayProvider),
        project,
      ),
    ),
  );
}

/// The pace line of a task with target and deadline (DNT-29).
class TaskPaceLine extends ConsumerWidget {
  const new({
    required this.task,
    this.withActions = false,
    this.underRow = false,
    super.key,
  });

  final Task task;

  /// Belongs to the task row above it (Bugün): quiet, under its title.
  final bool underRow;
  final bool withActions;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void add() => unawaited(
      showTaskProgressSheet(
        context,
        ref.read(progressLogRepositoryProvider),
        ref.read(todayProvider),
        task,
      ),
    );
    final total = task.targetTotal;
    final pace = ref.watch(taskPaceProvider(task));
    if (pace == null) {
      // No deadline: no pace, only the progress (DNT-29).
      if (total == null || total <= 0) return const SizedBox.shrink();
      final done = (ref.watch(taskProgressProvider(task.id)).value ?? const [])
          .fold<double>(0, (sum, l) => sum + l.amount);
      final tokens = context.tokens;
      final l10n = AppLocalizations.of(context);
      return Padding(
        padding: _padding(tokens, underRow: underRow),
        child: Row(
          children: [
            Flexible(
              child: Text(
                l10n.paceProgressOnly(
                  amountText(done),
                  amountText(total),
                  task.targetUnit ?? '',
                ),
                key: const ValueKey('pace-progress-only'),
                style: _mainStyle(tokens, underRow: underRow),
              ),
            ),
            if (withActions) ...[
              SizedBox(width: tokens.space.xs),
              AppButton(
                label: l10n.paceAddProgress,
                small: true,
                kind: ButtonKind.soft,
                onPressed: add,
              ),
            ],
          ],
        ),
      );
    }
    return PaceView(
      pace: pace,
      unit: task.targetUnit ?? '',
      withActions: withActions,
      underRow: underRow,
      onAdd: add,
    );
  }
}

/// Under a row the line starts where the title of the row does.
EdgeInsets _padding(ThemeTokens tokens, {required bool underRow}) => underRow
    ? EdgeInsets.fromLTRB(
        tokens.space.minTouch + tokens.space.xxs,
        tokens.space.xs,
        0,
        tokens.space.xs,
      )
    : EdgeInsets.fromLTRB(
        tokens.space.pageGutter + tokens.space.xs,
        0,
        tokens.space.pageGutter,
        tokens.space.xs,
      );

TextStyle _mainStyle(ThemeTokens tokens, {required bool underRow}) => underRow
    ? tokens.typography.caption.copyWith(color: tokens.colors.text)
    : tokens.typography.bodyStrong;

/// What both lines draw; nothing while [pace] is `null`.
class PaceView extends StatelessWidget {
  const new({
    required this.pace,
    required this.unit,
    required this.withActions,
    required this.onAdd,
    this.underRow = false,
    super.key,
  });

  final PaceResult? pace;
  final String unit;
  final bool withActions;
  final VoidCallback onAdd;
  final bool underRow;

  @override
  Widget build(BuildContext context) {
    final pace = this.pace;
    if (pace == null) return const SizedBox.shrink();
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    final status = switch (pace.status) {
      PaceStatus.ahead => l10n.paceStatusAhead,
      PaceStatus.onTrack => l10n.paceStatusOnTrack,
      PaceStatus.behind => l10n.paceStatusBehind,
      PaceStatus.overdue => l10n.paceStatusOverdue,
      PaceStatus.done => l10n.paceStatusDone,
    };
    final bad =
        pace.status == PaceStatus.behind || pace.status == PaceStatus.overdue;
    final quota = amountText(pace.todayQuota.toDouble());
    final done = amountText(pace.todayDone);
    final main = pace.status == PaceStatus.done
        ? l10n.paceStatusDone
        : (pace.quotaMet
              ? l10n.paceTodayMet(done, unit)
              : l10n.paceToday(quota, unit, done));
    return Padding(
      padding: _padding(tokens, underRow: underRow),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Flexible(
                child: Text(
                  main,
                  style: _mainStyle(tokens, underRow: underRow),
                ),
              ),
              SizedBox(width: tokens.space.xs),
              Text(
                status,
                key: const ValueKey('pace-status'),
                style: tokens.typography.caption.copyWith(
                  color: bad
                      ? tokens.colors.danger
                      : tokens.colors.textSecondary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (pace.todayEstimateMin != null) ...[
                SizedBox(width: tokens.space.xs),
                Text(
                  l10n.paceEstimate(
                    formatMinutes(Minutes(pace.todayEstimateMin!)),
                  ),
                  style: tokens.typography.caption,
                ),
              ],
            ],
          ),
          if (withActions) ...[
            Text(
              l10n.paceLeft(
                amountText(pace.remaining),
                unit,
                amountText(pace.availableDays),
              ),
              style: tokens.typography.meta,
            ),
            SizedBox(height: tokens.space.xxs),
            Align(
              alignment: Alignment.centerLeft,
              child: AppButton(
                label: l10n.paceAddProgress,
                small: true,
                kind: ButtonKind.soft,
                onPressed: onAdd,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
