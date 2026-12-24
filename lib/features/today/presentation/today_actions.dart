import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/clock/today_provider.dart';
import 'package:task_flow/core/engines/day_close/day_close.dart';
import 'package:task_flow/core/logging/logging.dart';
import 'package:task_flow/core/widgets/undo_snackbar.dart';
import 'package:task_flow/features/projects/presentation/project_labels.dart';
import 'package:task_flow/features/tasks/domain/task.dart';
import 'package:task_flow/features/timer/data/work_service.dart';
import 'package:task_flow/features/timer/presentation/timer_providers.dart';
import 'package:task_flow/features/today/presentation/today_providers.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

part 'today_actions.g.dart';

/// What can be done to tasks from the Today screen and the carry-over
/// screen, each with a "Geri al" bar and a log line when it fails.
class TodayActions {
  const new(this._ref);

  final Ref _ref;

  WorkService get _work => _ref.read(workServiceProvider);

  void _offerUndo(String message, WorkChange change) => unawaited(
    _ref
        .read(undoSnackbarServiceProvider)
        .show(message, onUndo: () => _guard('Undoing failed', change.undo)),
  );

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
        final change = await _work.planTasks({task.id}, _today);
        _offerUndo(l10n.taskAddedToToday, change);
      });

  /// "Bugünden çıkar": clears the planned day of [task].
  Future<void> removeFromToday(Task task, AppLocalizations l10n) =>
      _guard('Removing task ${task.id} from today failed', () async {
        final change = await _work.planTasks({task.id}, null);
        _offerUndo(l10n.taskRemovedFromToday, change);
      });

  /// Applies [choice] to one left-over task (ENGINES §11).
  Future<void> resolve(
    Task task,
    CarryChoice choice,
    AppLocalizations l10n, {
    LogicalDate? postponeTo,
  }) => _guard('Resolving task ${task.id} failed', () async {
    final result = resolveCarry(choice, today: _today, postponeTo: postponeTo);
    final change = result.postponeDelta > 0
        ? await _work.postponeTask(task.id, result.plannedDate!)
        : await _work.planTasks({task.id}, result.plannedDate);
    final message = switch (choice) {
      CarryChoice.carry => l10n.carryoverCarried,
      CarryChoice.postpone => l10n.taskPostponed(
        l10n.shortDate(result.plannedDate!),
      ),
      CarryChoice.drop => l10n.carryoverDropped,
    };
    _offerUndo(message, change);
  });

  /// "Hepsini devret": plans every task in [tasks] for today in one go.
  Future<void> carryAll(List<Task> tasks, AppLocalizations l10n) =>
      _guard('Carrying ${tasks.length} tasks over failed', () async {
        final change = await _work.planTasks({
          for (final t in tasks) t.id,
        }, _today);
        _offerUndo(l10n.carryoverCarriedAll(tasks.length), change);
      });

  /// Records that the carry-over screen of today was settled.
  Future<void> markResolved() => _guard(
    'Marking the carry-over as settled failed',
    () => _ref.read(dayPlanRepositoryProvider).markCarryoverResolved(_today),
  );
}

@Riverpod(keepAlive: true)
TodayActions todayActions(Ref ref) => TodayActions(ref);
