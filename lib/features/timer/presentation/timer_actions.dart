import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:task_flow/core/clock/clock_providers.dart';
import 'package:task_flow/core/clock/today_provider.dart';
import 'package:task_flow/core/db/db_providers.dart';
import 'package:task_flow/core/engines/timer/timer.dart';
import 'package:task_flow/core/format/duration_format.dart';
import 'package:task_flow/core/format/minutes.dart';
import 'package:task_flow/core/logging/logging_providers.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/pace/presentation/pace_providers.dart';
import 'package:task_flow/features/pace/presentation/pace_widgets.dart';
import 'package:task_flow/features/tasks/presentation/task_actions.dart';
import 'package:task_flow/features/tasks/presentation/task_providers.dart';
import 'package:task_flow/features/timer/data/work_service.dart';
import 'package:task_flow/features/timer/domain/timer_record.dart';
import 'package:task_flow/features/timer/presentation/timer_providers.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

part 'timer_actions.g.dart';

/// `ui_state` flag: the notification explainer was shown once.
const notificationExplainerKey = 'timer_notification_explainer_shown';

/// What the user can do with the timer from the screens (DNT-34 B1): start,
/// Duraklat/Devam, Bitir, Bırak and Baştan, the last three with "Geri al".
/// Each call is guarded and logged (working guide §8).
class TimerActions {
  const new(this._ref);

  final Ref _ref;

  WorkService get _work => _ref.read(workServiceProvider);

  Future<T?> _guard<T>(String what, Future<T?> Function() action) async {
    try {
      return await action();
    } on Object catch (error, stack) {
      _ref
          .read(appLoggerProvider)
          .error('timer', what, error: error, stackTrace: stack);
      return null;
    }
  }

  void _offerUndo(String message, WorkChange change) => unawaited(
    _ref
        .read(undoSnackbarServiceProvider)
        .show(
          message,
          onUndo: () => _guard<void>('Undoing failed', change.undo),
        ),
  );

  /// Starts a timer for a task, routine or nothing (free), or resumes the
  /// one the target already has. Asks for the notification permission once,
  /// with an explanation first (ROADMAP 1.8.12); the timer starts either way.
  Future<TimerRecord?> start(
    BuildContext context,
    TimerTargetType type, {
    String? targetId,
  }) => _guard('Starting the timer failed', () async {
    await _explainNotifications(
      Navigator.of(context, rootNavigator: true).context,
    );
    return await _work.start(type, targetId);
  });

  /// ▶ on a row: pauses the target's running timer, else starts or resumes
  /// it. Returns whether it runs now.
  Future<bool> startOrToggle(
    BuildContext context,
    TimerTargetType type,
    String targetId,
  ) async {
    final open = await _guard(
      'Reading the timer failed',
      () => _work.timer.repository.openFor(type, targetId),
    );
    if (open != null && open.isRunning) {
      await _guard(
        'Pausing the timer failed',
        () => _work.timer.pause(open.id),
      );
      return false;
    }
    if (!context.mounted) return false;
    return await start(context, type, targetId: targetId) != null;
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

  /// "Bitir": ends the session and completes the job. Only a job with an
  /// amount target asks anything ("Kaç sayfa?").
  Future<void> finish(BuildContext origin, TimerRecord record) async {
    // The button that asked is gone once the timer is: the sheet hangs on
    // the root navigator instead.
    final context = Navigator.of(origin, rootNavigator: true).context;
    final l10n = AppLocalizations.of(context);
    final change = await _guard(
      'Finishing the timer failed',
      () => _work.finish(record.id),
    );
    if (change == null) return;
    if (context.mounted) await _askAmount(context, record);
    final info = await _work.timer.describe(record.targetType, record.targetId);
    _offerUndo(l10n.timerFinished(info.title), change);
    if (record.targetType != TimerTargetType.task || record.targetId == null) {
      return;
    }
    final task = await _ref.read(taskRepositoryProvider).get(record.targetId!);
    if (task != null) {
      await _ref.read(taskActionsProvider).celebrateIfProjectDone(task);
    }
  }

  /// "Bırak": keeps the time, the job stays open.
  Future<void> leave(BuildContext origin, TimerRecord record) async {
    final context = Navigator.of(origin, rootNavigator: true).context;
    final l10n = AppLocalizations.of(context);
    final worked = elapsedMs(record.session, _nowMs);
    final change = await _guard(
      'Leaving the timer failed',
      () => _work.leave(record.id),
    );
    if (change == null) return;
    final kept = worked >= minuteMs;
    if (kept && context.mounted) await _askAmount(context, record);
    _offerUndo(
      kept
          ? l10n.timerLeft(formatMinutes(Minutes(worked ~/ minuteMs)))
          : l10n.timerLeftShort,
      change,
    );
  }

  int get _nowMs =>
      _ref.read(clockProvider).now().toUtc().millisecondsSinceEpoch;

  /// "Baştan": the open session does not count, the job starts from zero.
  Future<void> restart(
    BuildContext context,
    TimerTargetType type,
    String? targetId,
  ) async {
    final l10n = AppLocalizations.of(context);
    final change = await _guard(
      'Restarting failed',
      () => _work.restart(type, targetId),
    );
    if (change != null) _offerUndo(l10n.timerRestarted, change);
  }

  /// "Kaç sayfa?" for a job with a target: its own, else its project's
  /// (DNT-29, ROADMAP 2.3.3).
  Future<void> _askAmount(BuildContext context, TimerRecord record) =>
      _guard<void>('Asking for the amount failed', () async {
        final owner = await _work.amountOwner(record);
        if (owner == null || !context.mounted) return;
        await showProgressSheetFor(
          context,
          _ref.read(progressLogRepositoryProvider),
          _ref.read(todayProvider),
          ownerType: owner.type,
          ownerId: owner.id,
          unit: owner.unit,
          sessionId: record.id,
        );
      });

  /// Asks for the amount of a session that was finished from the
  /// notification or a widget, once the app is open again.
  Future<void> askPendingAmount(BuildContext context) =>
      _guard<void>('Asking for the last amount failed', () async {
        final ui = _ref.read(uiStateStoreProvider);
        final id = await ui.get(pendingAmountKey);
        if (id == null) return;
        await ui.set(pendingAmountKey, null);
        final record = await _work.timer.repository.get(id);
        if (record == null || record.isOpen || !context.mounted) return;
        await _askAmount(context, record);
      });
}

@Riverpod(keepAlive: true)
TimerActions timerActions(Ref ref) => TimerActions(ref);
