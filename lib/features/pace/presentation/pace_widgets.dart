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
}) async {
  final l10n = AppLocalizations.of(context);
  final unit = project.targetUnit ?? '';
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
    ownerType: 'project',
    ownerId: project.id,
    date: today,
    amount: amount,
    sessionId: sessionId,
  );
}

/// "Bugün: 3 sayfa (1/3)" with the status badge (ROADMAP 2.3.4). Draws
/// nothing for a project without target and deadline.
class PaceLine extends ConsumerWidget {
  const new({required this.project, this.withActions = false, super.key});

  final Project project;

  /// The detail page adds the left-over line and the "İlerleme ekle" button.
  final bool withActions;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pace = ref.watch(projectPaceProvider(project));
    if (pace == null) return const SizedBox.shrink();
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    final unit = project.targetUnit ?? '';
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
      padding: EdgeInsets.fromLTRB(
        tokens.space.pageGutter + tokens.space.xs,
        0,
        tokens.space.pageGutter,
        tokens.space.xs,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Flexible(child: Text(main, style: tokens.typography.bodyStrong)),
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
                onPressed: () => unawaited(
                  showProgressSheet(
                    context,
                    ref.read(progressLogRepositoryProvider),
                    ref.read(todayProvider),
                    project,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
