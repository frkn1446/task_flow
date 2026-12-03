import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/engines/timer/timer.dart';

/// A stored timer session: the engine's [session] plus what it belongs to.
class TimerRecord {
  const new({
    required this.id,
    required this.targetType,
    required this.targetId,
    required this.date,
    required this.session,
  });

  final String id;
  final TimerTargetType targetType;
  final String? targetId;
  final LogicalDate date;
  final TimerSession session;

  bool get isOpen => session.state.isOpen;
  bool get isRunning => session.state == TimerState.running;
}

/// Total worked time of finished sessions, in ms.
int totalWorkedMs(Iterable<TimerRecord> records, int now) => records
    .where((r) => r.session.state == TimerState.finished)
    .fold(0, (sum, r) => sum + elapsedMs(r.session, now));
