import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/clock/today_provider.dart';
import 'package:task_flow/core/engines/day_close/day_close.dart';
import 'package:task_flow/core/logging/logging.dart';
import 'package:task_flow/core/widgets/undo_snackbar.dart';
import 'package:task_flow/features/projects/presentation/project_labels.dart';
import 'package:task_flow/features/tasks/domain/task.dart';
import 'package:task_flow/features/tasks/presentation/task_providers.dart';
import 'package:task_flow/features/today/presentation/today_providers.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

part 'today_actions.g.dart';

/// What can be done to tasks from the Today screen and the carry-over
/// screen, each with a "Geri al" bar and a log line when it fails.
class TodayActions {
  const new(this._ref);

  final Ref _ref;

  LogicalDate get _today => _ref.read(todayProvider);

  Future<void> _guard(String what, Future<void> Function() action) async {
    try {
      await action();
    } on Object catch (error, stack) {
      _ref
          .read(appLoggerProvider)
          .error('today', what, error: error, stackTrace: stack);
    }
  }

  /// "Bugün'e ekle": plans [task] for today (ROADMAP 1.7.3).
  Future<void> addToToday(Task task, AppLocalizations l10n) =>
      _guard('Adding task ${task.id} to today failed', () async {
        final repo = _ref.read(taskRepositoryProvider);
        final before = await repo.plan(task.id, _today);
        unawaited(
          _ref
              .read(undoSnackbarServiceProvider)
              .show(
                l10n.taskAddedToToday,
                onUndo: () => repo.restoreState(before),
              ),
        );
      });

  /// "Bugünden çıkar": clears the planned day of [task].
  Future<void> removeFromToday(Task task, AppLocalizations l10n) =>
      _guard('Removing task ${task.id} from today failed', () async {
        final repo = _ref.read(taskRepositoryProvider);
        final before = await repo.plan(task.id, null);
        unawaited(
          _ref
              .read(undoSnackbarServiceProvider)
              .show(
                l10n.taskRemovedFromToday,
                onUndo: () => repo.restoreState(before),
              ),
        );
      });

  /// Applies [choice] to one left-over task (ENGINES §11).
  Future<void> resolve(
    Task task,
    CarryChoice choice,
    AppLocalizations l10n, {
    LogicalDate? postponeTo,
  }) => _guard('Resolving task ${task.id} failed', () async {
    final repo = _ref.read(taskRepositoryProvider);
    final result = resolveCarry(choice, today: _today, postponeTo: postponeTo);
    final Task before;
    if (result.postponeDelta > 0) {
      before = await repo.postpone(task.id, result.plannedDate!);
    } else {
      before = await repo.plan(task.id, result.plannedDate);
    }
    final message = switch (choice) {
      CarryChoice.carry => l10n.carryoverCarried,
      CarryChoice.postpone => l10n.taskPostponed(
        l10n.shortDate(result.plannedDate!),
      ),
      CarryChoice.drop => l10n.carryoverDropped,
    };
    unawaited(
      _ref
          .read(undoSnackbarServiceProvider)
          .show(message, onUndo: () => repo.restoreState(before)),
    );
  });

  /// "Hepsini devret": plans every task in [tasks] for today in one go.
  Future<void> carryAll(List<Task> tasks, AppLocalizations l10n) =>
      _guard('Carrying ${tasks.length} tasks over failed', () async {
        final repo = _ref.read(taskRepositoryProvider);
        final before = <Task>[];
        for (final task in tasks) {
          before.add(await repo.plan(task.id, _today));
        }
        unawaited(
          _ref
              .read(undoSnackbarServiceProvider)
              .show(
                l10n.carryoverCarriedAll(tasks.length),
                onUndo: () async {
                  for (final task in before) {
                    await repo.restoreState(task);
                  }
                },
              ),
        );
      });

  /// Records that the carry-over screen of today was settled.
  Future<void> markResolved() => _guard(
    'Marking the carry-over as settled failed',
    () => _ref.read(dayPlanRepositoryProvider).markCarryoverResolved(_today),
  );
}

@Riverpod(keepAlive: true)
TodayActions todayActions(Ref ref) => TodayActions(ref);
