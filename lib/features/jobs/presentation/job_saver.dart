import 'package:task_flow/core/logging/logging.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/jobs/data/job_form_service.dart';
import 'package:task_flow/features/timer/data/work_service.dart';

/// Saves an edit page once, also while the page is closing: it holds
/// everything it needs, so it does not touch the page any more.
class JobSaver {
  new({required this._service, required this._undo, required this._logger});

  final JobFormService _service;
  final UndoSnackbarService _undo;
  final AppLogger _logger;

  /// Saved, or there is nothing (left) to save.
  bool done = false;

  /// Runs [action]; when the job became the other kind, says [message] with
  /// "Geri al".
  Future<void> save({
    required String what,
    required String message,
    required Future<WorkChange?> Function(JobFormService service) action,
  }) async {
    if (done) return;
    done = true;
    try {
      final change = await action(_service);
      if (change != null) await _undo.show(message, onUndo: change.undo);
    } on Object catch (error, stack) {
      _logger.error(
        'jobs',
        'Saving $what failed',
        error: error,
        stackTrace: stack,
      );
    }
  }
}
