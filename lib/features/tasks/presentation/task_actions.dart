import 'dart:async';

import 'package:flutter/services.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/logging/logging.dart';
import 'package:task_flow/core/settings/settings.dart';
import 'package:task_flow/core/widgets/confetti.dart';
import 'package:task_flow/core/widgets/undo_snackbar.dart';
import 'package:task_flow/features/projects/presentation/project_labels.dart';
import 'package:task_flow/features/tasks/domain/task.dart';
import 'package:task_flow/features/tasks/presentation/task_providers.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

part 'task_actions.g.dart';

/// What can be done to a task from a list or its detail page, each with the
/// feedback it needs: vibration, a "Geri al" bar, and a log line when it
/// fails (nothing is swallowed silently, working guide §8).
class TaskActions {
  const new(this._ref);

  final Ref _ref;

  /// A short buzz when a task is done, unless switched off in the settings.
  Future<void> haptic() async {
    if (!_ref.read(settingProvider(AppSettings.haptics))) return;
    await HapticFeedback.mediumImpact();
  }

  Future<void> _guard(String what, Future<void> Function() action) async {
    try {
      await action();
    } on Object catch (error, stack) {
      _ref
          .read(appLoggerProvider)
          .error('tasks', what, error: error, stackTrace: stack);
    }
  }

  /// Ticks [task] and offers "Geri al" for four seconds (DECISIONS D3).
  Future<void> complete(Task task, AppLocalizations l10n) => _guard(
    'Completing task ${task.id} failed',
    () async {
      final repo = _ref.read(taskRepositoryProvider);
      final before = await repo.complete(task.id);
      await _celebrateIfProjectDone(task);
      unawaited(
        _ref
            .read(undoSnackbarServiceProvider)
            .show(l10n.taskCompleted, onUndo: () => repo.restoreState(before)),
      );
    },
  );

  /// Confetti when [task] was the last open one of its project (ROADMAP
  /// 3.5.6); off by the setting.
  Future<void> _celebrateIfProjectDone(Task task) async {
    final projectId = task.projectId;
    if (projectId == null) return;
    if (!_ref.read(settingProvider(AppSettings.confetti))) return;
    final tasks = await _ref
        .read(taskRepositoryProvider)
        .getForProject(projectId);
    if (tasks.isEmpty || tasks.any((t) => !t.isDone)) return;
    final context = _ref.read(rootContextKeyProvider).currentContext;
    if (context != null && context.mounted) showConfetti(context);
  }

  /// Unticks a done task.
  Future<void> reopen(Task task) =>
      _guard('Reopening task ${task.id} failed', () {
        return _ref.read(taskRepositoryProvider).reopen(task.id);
      });

  /// "Atla": the active task goes behind the next one.
  Future<void> skip(Task task, AppLocalizations l10n) =>
      _guard('Skipping task ${task.id} failed', () async {
        final repo = _ref.read(taskRepositoryProvider);
        final before = await repo.skip(task.id);
        if (before == null) return;
        unawaited(
          _ref
              .read(undoSnackbarServiceProvider)
              .show(l10n.taskSkipped, onUndo: () => repo.restoreState(before)),
        );
      });

  /// "Ertele": plans [task] for [date].
  Future<void> postpone(Task task, LogicalDate date, AppLocalizations l10n) =>
      _guard('Postponing task ${task.id} failed', () async {
        final repo = _ref.read(taskRepositoryProvider);
        final before = await repo.postpone(task.id, date);
        unawaited(
          _ref
              .read(undoSnackbarServiceProvider)
              .show(
                l10n.taskPostponed(l10n.shortDate(date)),
                onUndo: () => repo.restoreState(before),
              ),
        );
      });

  /// "Beklemeye al" / "Devam ettir".
  Future<void> setWaiting(Task task, {required bool waiting}) =>
      _guard('Changing the hold of task ${task.id} failed', () {
        return _ref
            .read(taskRepositoryProvider)
            .setWaiting(task.id, waiting: waiting);
      });

  /// Moves tasks to the trash, with "Geri al".
  Future<void> delete(List<Task> tasks, AppLocalizations l10n) =>
      _guard('Deleting ${tasks.length} task(s) failed', () async {
        final repo = _ref.read(taskRepositoryProvider);
        final ids = [for (final task in tasks) task.id];
        await repo.softDeleteMany(ids);
        unawaited(
          _ref
              .read(undoSnackbarServiceProvider)
              .show(
                ids.length == 1
                    ? l10n.taskDeleted
                    : l10n.tasksDeleted(ids.length),
                onUndo: () => repo.restoreMany(ids),
              ),
        );
      });
}

@Riverpod(keepAlive: true)
TaskActions taskActions(Ref ref) => TaskActions(ref);
