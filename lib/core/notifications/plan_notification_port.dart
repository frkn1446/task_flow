import 'package:flutter/services.dart';

/// One scheduled notification with its final text (ROADMAP 2.6.2).
class ScheduledNotification {
  const new({
    required this.id,
    required this.atMs,
    required this.channel,
    required this.title,
    required this.text,
    required this.target,
  });

  final String id;

  /// UTC epoch ms.
  final int atMs;
  final String channel;
  final String title;
  final String text;

  /// The in-app location a tap opens.
  final String target;

  Map<String, Object?> toMap() => {
    'id': id,
    'atMs': atMs,
    'channel': channel,
    'title': title,
    'text': text,
    'target': target,
  };
}

/// The layer that arms the planned notifications: the Android code behind a
/// [MethodChannel], or a fake in tests.
abstract interface class PlanNotificationPort {
  Future<void> schedule(List<ScheduledNotification> items);

  Future<void> cancel(List<String> ids);

  /// The ids armed right now.
  Future<List<String>> pending();
}

/// Talks to `PlanChannel.kt`.
class ChannelPlanNotificationPort implements PlanNotificationPort {
  const new();

  static const _channel = MethodChannel('task_flow/plan_notifications');

  @override
  Future<void> schedule(List<ScheduledNotification> items) =>
      _channel.invokeMethod<void>('schedule', {
        'items': [for (final i in items) i.toMap()],
      });

  @override
  Future<void> cancel(List<String> ids) =>
      _channel.invokeMethod<void>('cancel', {'ids': ids});

  @override
  Future<List<String>> pending() async =>
      (await _channel.invokeListMethod<String>('pending')) ?? const [];

  /// Test hook: posts the item at once, as if its alarm had rung.
  Future<bool> fireNow(String id) async =>
      await _channel.invokeMethod<bool>('fireNow', {'id': id}) ?? false;
}

/// A port that does nothing: platforms without it.
class NoopPlanNotificationPort implements PlanNotificationPort {
  const new();

  @override
  Future<void> schedule(List<ScheduledNotification> items) async {}

  @override
  Future<void> cancel(List<String> ids) async {}

  @override
  Future<List<String>> pending() async => const [];
}
