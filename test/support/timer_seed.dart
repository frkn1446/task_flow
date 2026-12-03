import 'package:task_flow/core/clock/clock.dart';
import 'package:task_flow/core/db/db.dart';
import 'package:task_flow/core/engines/timer/timer.dart';
import 'package:task_flow/core/ids/ids.dart';
import 'package:task_flow/features/timer/data/timer_repository.dart';

/// A free timer of 25 minutes that started 18 minutes before [clock]'s now:
/// 7 minutes are left (the screenshots and golden images of the timer).
Future<void> seedRunningTimer(AppDatabase db, Clock clock) async {
  final earlier = FixedClock(clock.now().subtract(const Duration(minutes: 18)));
  final repo = TimerRepository(
    db,
    earlier,
    UuidV7Generator(earlier),
    () async => 'device-1',
  );
  await repo.start(
    targetType: TimerTargetType.free,
    plannedMs: 25 * minuteMs,
    dayStartMinutes: 240,
  );
}
