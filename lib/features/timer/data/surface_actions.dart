import 'package:task_flow/core/db/ui_state_store.dart';
import 'package:task_flow/core/engines/recurrence/recurrence.dart';
import 'package:task_flow/core/engines/timer/timer.dart';
import 'package:task_flow/features/timer/data/work_service.dart';

/// The places outside the app that carry actions.
enum Surface { notification, widget, tile }

/// What each surface offers (DNT-34). Anything else sent from it is
/// ignored; docs/DINAMIK_DENETIM.md lists the same table for the user's
/// side of it.
const Map<Surface, Set<String>> surfaceActions = {
  Surface.notification: {'pause', 'resume', 'plus5', 'finish'},
  Surface.widget: {'pause', 'resume', 'finish', 'start', 'complete'},
  Surface.tile: {'pause', 'resume'},
};

/// The stored name of a job's kind on a widget row.
TimerTargetType? targetTypeOf(String kind) => switch (kind) {
  'task' => TimerTargetType.task,
  'routine' => TimerTargetType.routine,
  _ => null,
};

/// Runs one action from outside the app through the same service the app
/// uses. [args] are the session id (`pause`, `resume`, `plus5`, `finish`) or
/// the kind and id of a job (`start`, `complete`). Returns whether anything
/// changed: a second tap, a job that is closed by now or an unknown action
/// leaves the data alone.
Future<bool> runSurfaceAction(
  WorkService work,
  UiStateStore ui,
  Surface surface,
  String action,
  List<String> args,
) async {
  if (!surfaceActions[surface]!.contains(action) || args.isEmpty) return false;
  final sessions = work.timer.repository;
  // A widget starts to show a timer before its session has an id; a tap on
  // that timer means the one that runs by now.
  final id = args.first.isNotEmpty
      ? args.first
      : (await sessions.active())?.id ?? '';
  switch (action) {
    case 'pause' || 'resume' || 'plus5':
      final record = await sessions.get(id);
      if (record == null || !record.isOpen) return false;
      if (action == 'plus5') return await work.timer.plusFive(id) != null;
      if (record.isRunning != (action == 'pause')) return false;
      action == 'pause'
          ? await work.timer.pause(id)
          : await work.timer.resume(id);
      return true;
    case 'finish':
      final record = await sessions.get(id);
      final change = await work.finish(id);
      if (record == null || change == null) return false;
      if (await work.amountOwner(record) != null) {
        await ui.set(pendingAmountKey, id);
      }
      return true;
    default:
      final type = targetTypeOf(id);
      if (type == null || args.length < 2) return false;
      final target = args[1];
      if (action == 'start') return await work.start(type, target) != null;
      if (!await work.isOpen(type, target)) return false;
      if (type == TimerTargetType.task) {
        await work.completeTask(target);
      } else {
        await work.closeRoutines(
          {target},
          await work.timer.today(),
          RoutineOutcome.done,
        );
      }
      return true;
  }
}
