import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/timer/domain/timer_record.dart';
import 'package:task_flow/features/timer/presentation/timer_actions.dart';
import 'package:task_flow/features/timer/presentation/timer_providers.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// The buttons of an open timer, the same on the timer screen and in a
/// stepped routine (DNT-34 B1): Duraklat/Devam, Bitir, and quieter +5 dk,
/// Bırak and Baştan.
class TimerControls extends ConsumerWidget {
  const new({required this.record, super.key});

  final TimerRecord record;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    final service = ref.read(timerServiceProvider);
    final actions = ref.read(timerActionsProvider);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Wrap(
          alignment: WrapAlignment.center,
          spacing: tokens.space.xs,
          runSpacing: tokens.space.xs,
          children: [
            AppButton(
              label: record.isRunning ? l10n.actionPause : l10n.actionResume,
              icon: record.isRunning ? AppIcons.pause : AppIcons.play,
              onPressed: () => unawaited(service.toggle(record.id)),
            ),
            AppButton(
              label: l10n.actionFinish,
              icon: AppIcons.check,
              kind: ButtonKind.soft,
              onPressed: () => unawaited(actions.finish(context, record)),
            ),
          ],
        ),
        SizedBox(height: tokens.space.xs),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: tokens.space.xs,
          runSpacing: tokens.space.xs,
          children: [
            AppButton(
              label: l10n.actionPlusFive,
              small: true,
              kind: ButtonKind.soft,
              onPressed: () => unawaited(service.plusFive(record.id)),
            ),
            AppButton(
              label: l10n.actionLeave,
              small: true,
              kind: ButtonKind.soft,
              onPressed: () => unawaited(actions.leave(context, record)),
            ),
            AppButton(
              label: l10n.actionRestart,
              small: true,
              kind: ButtonKind.soft,
              onPressed: () => unawaited(
                actions.restart(context, record.targetType, record.targetId),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
