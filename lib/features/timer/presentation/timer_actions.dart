import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:task_flow/core/clock/today_provider.dart';
import 'package:task_flow/core/db/db_providers.dart';
import 'package:task_flow/core/engines/timer/timer.dart';
import 'package:task_flow/core/logging/logging_providers.dart';
import 'package:task_flow/core/settings/settings.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/pace/presentation/pace_providers.dart';
import 'package:task_flow/features/pace/presentation/pace_widgets.dart';
import 'package:task_flow/features/projects/presentation/project_providers.dart';
import 'package:task_flow/features/tasks/domain/task.dart';
import 'package:task_flow/features/tasks/presentation/task_providers.dart';
import 'package:task_flow/features/timer/domain/timer_record.dart';
import 'package:task_flow/features/timer/presentation/timer_providers.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

part 'timer_actions.g.dart';

/// `ui_state` flag: the notification explainer was shown once.
const notificationExplainerKey = 'timer_notification_explainer_shown';

/// What the user can do with the timer from the screens: start one (with the
/// first-time notification explainer), finish one (complete the task? what is
/// next?). Each call is guarded and logged (working guide §8).
class TimerActions {
  const new(this._ref);

  final Ref _ref;

  /// Starts a timer for a task, routine, step or nothing (free). Asks for the
  /// notification permission once, with an explanation first (ROADMAP 1.8.12);
  /// the timer starts either way.
  Future<TimerRecord?> start(
    BuildContext context,
    TimerTargetType type, {
    String? targetId,
  }) async {
    try {
      await _explainNotifications(
        Navigator.of(context, rootNavigator: true).context,
      );
      return await _ref
          .read(timerServiceProvider)
          .start(type, targetId: targetId);
    } on Object catch (error, stack) {
      _ref
          .read(appLoggerProvider)
          .error(
            'timer',
            'Starting the timer failed',
            error: error,
            stackTrace: stack,
          );
      return null;
    }
  }

  /// ▶ on a row: pauses or resumes the target's own timer, else starts one.
  Future<void> startOrToggle(
    BuildContext context,
    TimerTargetType type,
    String targetId,
  ) async {
    final open = _ref
        .read(openTimersProvider)
        .value
        ?.where((r) => r.targetType == type && r.targetId == targetId)
        .firstOrNull;
    if (open == null) {
      await start(context, type, targetId: targetId);
    } else {
      await _ref.read(timerServiceProvider).toggle(open.id);
    }
  }

  Future<void> _explainNotifications(BuildContext context) async {
    final store = _ref.read(uiStateStoreProvider);
    if (await store.get(notificationExplainerKey) != null) return;
    final port = _ref.read(timerNotificationPortProvider);
    if ((await port.status()).enabled) return;
    await store.set(notificationExplainerKey, '1');
    if (!context.mounted) return;
    final l10n = AppLocalizations.of(context);
    final allow = await showAppBottomSheet<bool>(
      context,
      title: l10n.timerPermTitle,
      builder: (sheet) => Padding(
        padding: EdgeInsets.all(sheet.tokens.space.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.timerPermBody, style: sheet.tokens.typography.body),
            SizedBox(height: sheet.tokens.space.md),
            Row(
              children: [
                AppButton(
                  label: l10n.timerPermAllow,
                  onPressed: () => Navigator.of(sheet).pop(true),
                ),
                SizedBox(width: sheet.tokens.space.xs),
                AppButton(
                  label: l10n.timerPermLater,
                  kind: ButtonKind.soft,
                  onPressed: () => Navigator.of(sheet).pop(false),
                ),
              ],
            ),
          ],
        ),
      ),
    );
    if (allow ?? false) {
      await port.requestPermission();
      _ref.invalidate(notificationStatusProvider);
    }
  }

  /// Finishes [record]. For a task that is still open the user is asked
  /// whether it is done too; then the next job is offered (ROADMAP 1.8.7).
  Future<void> finish(BuildContext origin, TimerRecord record) async {
    // The button that asked is gone once the timer is: the sheets hang on
    // the root navigator instead.
    final context = Navigator.of(origin, rootNavigator: true).context;
    final service = _ref.read(timerServiceProvider);
    await service.finish(record.id);
    if (record.targetType != TimerTargetType.task || record.targetId == null) {
      return;
    }
    if (!context.mounted) return;
    final tasks = _ref.read(taskRepositoryProvider);
    final task = await tasks.get(record.targetId!);
    if (task == null || !context.mounted) return;
    // "Kaç [birim]?": progress of the task's own target (DNT-29) and of its
    // project's pace target (ROADMAP 2.3.3).
    if (task.targetTotal != null && task.targetUnit != null) {
      await showTaskProgressSheet(
        context,
        _ref.read(progressLogRepositoryProvider),
        _ref.read(todayProvider),
        task,
        sessionId: record.id,
      );
      if (!context.mounted) return;
    }
    final projectId = task.projectId;
    if (projectId != null) {
      final project = await _ref.read(projectRepositoryProvider).get(projectId);
      if (project != null &&
          project.targetTotal != null &&
          project.targetUnit != null &&
          context.mounted) {
        await showProgressSheet(
          context,
          _ref.read(progressLogRepositoryProvider),
          _ref.read(todayProvider),
          project,
          sessionId: record.id,
        );
      }
    }
    if (!task.isOpen || !context.mounted) return;
    final l10n = AppLocalizations.of(context);
    final complete = await showAppBottomSheet<bool>(
      context,
      title: l10n.timerFinishTitle,
      builder: (sheet) => Padding(
        padding: EdgeInsets.all(sheet.tokens.space.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(task.title, style: sheet.tokens.typography.bodyStrong),
            SizedBox(height: sheet.tokens.space.md),
            Row(
              children: [
                AppButton(
                  label: l10n.timerFinishCompleteTask,
                  onPressed: () => Navigator.of(sheet).pop(true),
                ),
                SizedBox(width: sheet.tokens.space.xs),
                AppButton(
                  label: l10n.timerFinishKeepOpen,
                  kind: ButtonKind.soft,
                  onPressed: () => Navigator.of(sheet).pop(false),
                ),
              ],
            ),
          ],
        ),
      ),
    );
    if (complete ?? false) {
      await tasks.complete(task.id);
      if (context.mounted) await _offerNext(context, task);
    }
  }

  /// "Sıradaki: … Başlat?" — the next open task of the same project.
  Future<void> _offerNext(BuildContext context, Task done) async {
    final suggest = await _ref
        .read(settingsStoreProvider)
        .read(AppSettings.timerSuggestNext);
    final projectId = done.projectId;
    if (!suggest || projectId == null || !context.mounted) return;
    final siblings = await _ref
        .read(taskRepositoryProvider)
        .getForProject(projectId);
    final next = siblings.where((t) => t.isOpen && t.id != done.id).firstOrNull;
    if (next == null || !context.mounted) return;
    final l10n = AppLocalizations.of(context);
    final go = await showAppBottomSheet<bool>(
      context,
      title: l10n.timerNextTitle(next.title),
      builder: (sheet) => Padding(
        padding: EdgeInsets.all(sheet.tokens.space.md),
        child: Row(
          children: [
            AppButton(
              label: l10n.timerNextStart,
              onPressed: () => Navigator.of(sheet).pop(true),
            ),
            SizedBox(width: sheet.tokens.space.xs),
            AppButton(
              label: l10n.timerNextLater,
              kind: ButtonKind.soft,
              onPressed: () => Navigator.of(sheet).pop(false),
            ),
          ],
        ),
      ),
    );
    if ((go ?? false) && context.mounted) {
      await start(context, TimerTargetType.task, targetId: next.id);
    }
  }
}

@Riverpod(keepAlive: true)
TimerActions timerActions(Ref ref) => TimerActions(ref);
