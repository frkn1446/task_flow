import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/app/close_screen.dart';
import 'package:task_flow/core/engines/timer/timer.dart';
import 'package:task_flow/core/format/clock_format.dart';
import 'package:task_flow/core/format/duration_format.dart';
import 'package:task_flow/core/format/minutes.dart';
import 'package:task_flow/core/settings/settings.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/timer/domain/timer_record.dart';
import 'package:task_flow/features/timer/presentation/notification_banner.dart';
import 'package:task_flow/features/timer/presentation/timer_actions.dart';
import 'package:task_flow/features/timer/presentation/timer_providers.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// The timer screen (DESIGN §3.5, ROADMAP 1.8.3): the running timer large,
/// with Duraklat/Devam · +5 dk · Bitir, the other paused timers and a way to
/// start a free one.
class TimerScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    final active = ref.watch(activeTimerProvider).value;
    final open = ref.watch(openTimersProvider).value ?? const [];
    final paused = [
      for (final r in open)
        if (r.id != active?.id) r,
    ];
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
                      l10n.screenTimerTitle,
                      style: tokens.typography.heading,
                    ),
                  ),
                ],
              ),
            ),
            const NotificationBanner(),
            Expanded(
              child: ListView(
                padding: EdgeInsets.fromLTRB(
                  tokens.space.pageGutter,
                  0,
                  tokens.space.pageGutter,
                  tokens.space.xxl,
                ),
                children: [
                  if (active == null)
                    _Idle(l10n: l10n)
                  else
                    _Running(record: active),
                  if (paused.isNotEmpty) ...[
                    SectionHeader(l10n.timerOtherPaused),
                    for (final r in paused) _PausedRow(record: r),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Idle extends ConsumerWidget {
  const new({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: tokens.space.xxl),
      child: Column(
        children: [
          Text(
            l10n.timerNothingRunning,
            style: tokens.typography.body.copyWith(
              color: tokens.colors.textSecondary,
            ),
          ),
          SizedBox(height: tokens.space.md),
          AppButton(
            label: l10n.timerStartFree,
            icon: AppIcons.play,
            onPressed: () => unawaited(
              ref
                  .read(timerActionsProvider)
                  .start(context, TimerTargetType.free),
            ),
          ),
        ],
      ),
    );
  }
}

class _Running extends ConsumerWidget {
  const new({required this.record});

  final TimerRecord record;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    final now = ref.watch(timerNowProvider).value ?? 0;
    final info = ref
        .watch(timerTargetInfoProvider(record.targetType, record.targetId))
        .value;
    final session = record.session;
    final over = isOvertime(session, now);
    final digits = formatClock(displayMs(session, now));
    final progress = session.plannedMs <= 0
        ? 1.0
        : elapsedMs(session, now) / session.plannedMs;
    final service = ref.read(timerServiceProvider);
    final pomodoro = session.mode == TimerMode.pomodoro;
    String? phaseLine;
    if (pomodoro) {
      final work = ref.watch(settingProvider(AppSettings.pomodoroWork));
      final rest = ref.watch(settingProvider(AppSettings.pomodoroBreak));
      final rounds = ref.watch(settingProvider(AppSettings.pomodoroRounds));
      final phase = pomodoroPhase(
        elapsedMs(session, now),
        workMs: work * minuteMs,
        breakMs: rest * minuteMs,
        rounds: rounds,
      );
      phaseLine =
          '${l10n.timerPomodoroRound(phase.round, rounds)} · '
          '${phase.onBreak ? l10n.timerPomodoroBreak : l10n.timerPomodoroWork}'
          ' · ${formatClock(phase.phaseRemainingMs)}';
    }
    return Padding(
      padding: EdgeInsets.only(top: tokens.space.lg),
      child: Column(
        children: [
          Text(
            info?.title ?? '',
            style: tokens.typography.heading,
            textAlign: TextAlign.center,
          ),
          if (info?.subtitle != null)
            Text(info!.subtitle!, style: tokens.typography.meta),
          SizedBox(height: tokens.space.lg),
          Stack(
            alignment: Alignment.center,
            children: [
              TimerRing(
                progress: progress,
                size: 220,
                strokeWidth: 8,
                color: over ? tokens.colors.accentText : null,
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    over ? '+$digits' : digits,
                    key: const ValueKey('timer-digits'),
                    style: tokens.typography.timerDigits.copyWith(fontSize: 44),
                  ),
                  Text(
                    over
                        ? l10n.timerNotifOvertime
                        : l10n.timerRemaining(
                            formatMinutes(
                              Minutes(
                                (remainingMs(session, now) / minuteMs).ceil(),
                              ),
                            ),
                          ),
                    style: tokens.typography.caption,
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: tokens.space.sm),
          Text(
            [
              l10n.timerPlanned(
                formatMinutes(Minutes((session.plannedMs / minuteMs).round())),
              ),
              if (!record.isRunning) l10n.timerNotifPaused,
            ].join(' · '),
            style: tokens.typography.meta,
          ),
          if (phaseLine != null) Text(phaseLine, style: tokens.typography.meta),
          SizedBox(height: tokens.space.lg),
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
                label: l10n.actionPlusFive,
                kind: ButtonKind.soft,
                onPressed: () => unawaited(service.plusFive(record.id)),
              ),
              AppButton(
                label: l10n.actionFinish,
                kind: ButtonKind.soft,
                icon: AppIcons.check,
                onPressed: () => unawaited(
                  ref.read(timerActionsProvider).finish(context, record),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PausedRow extends ConsumerWidget {
  const new({required this.record});

  final TimerRecord record;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    final now = ref.watch(timerNowProvider).value ?? 0;
    final info = ref
        .watch(timerTargetInfoProvider(record.targetType, record.targetId))
        .value;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: tokens.space.xxs),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(info?.title ?? '', style: tokens.typography.body),
                Text(
                  l10n.timerElapsed(
                    formatClock(elapsedMs(record.session, now)),
                  ),
                  style: tokens.typography.meta,
                ),
              ],
            ),
          ),
          AppButton(
            label: l10n.actionResume,
            small: true,
            kind: ButtonKind.soft,
            onPressed: () =>
                unawaited(ref.read(timerServiceProvider).resume(record.id)),
          ),
        ],
      ),
    );
  }
}
