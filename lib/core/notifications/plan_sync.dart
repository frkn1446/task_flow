import 'dart:convert';

import 'package:task_flow/core/engines/notification_plan/notification_plan.dart';
import 'package:task_flow/core/logging/logging.dart';
import 'package:task_flow/core/notifications/plan_notification_port.dart';

/// Where the last applied plan is remembered between runs.
abstract interface class PlanBaselineStore {
  Future<String?> read();

  Future<void> write(String json);
}

/// Applies a plan: compares it with what was applied last and only
/// cancels, adds or replaces the difference (ROADMAP 2.6.2, ENGINES §15).
class PlanSync {
  new({
    required this.port,
    required this.store,
    required this.build,
    required this.logger,
  });

  final PlanNotificationPort port;
  final PlanBaselineStore store;

  /// Turns a planned notification into its final text.
  final ScheduledNotification Function(PlannedNotification) build;
  final AppLogger logger;

  Future<List<PlannedNotification>> _baseline() async {
    final raw = await store.read();
    if (raw == null) return const [];
    try {
      return [
        for (final m in jsonDecode(raw) as List<Object?>)
          PlannedNotification.fromJson(m! as Map<String, Object?>),
      ];
    } on Object catch (e, s) {
      logger.error(
        'plan_sync',
        'Unreadable baseline, starting over',
        error: e,
        stackTrace: s,
      );
      return const [];
    }
  }

  /// Brings the scheduled notifications to [wanted]; returns what changed.
  Future<({int cancelled, int scheduled})> apply(
    List<PlannedNotification> wanted,
  ) async {
    final current = await _baseline();
    final diff = diffNotifications(current, wanted);
    if (diff.cancel.isEmpty && diff.schedule.isEmpty) {
      return (cancelled: 0, scheduled: 0);
    }
    try {
      if (diff.cancel.isNotEmpty) await port.cancel(diff.cancel);
      if (diff.schedule.isNotEmpty) {
        await port.schedule([for (final n in diff.schedule) build(n)]);
      }
      await store.write(jsonEncode([for (final n in wanted) n.toJson()]));
    } on Object catch (e, s) {
      // The baseline stays as it was, so the next run tries again.
      logger.error(
        'plan_sync',
        'Could not apply the plan',
        error: e,
        stackTrace: s,
      );
      return (cancelled: 0, scheduled: 0);
    }
    return (cancelled: diff.cancel.length, scheduled: diff.schedule.length);
  }
}
