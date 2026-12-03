import 'package:flutter/services.dart';

/// What the ongoing timer notification shows; Dart builds it, the Android
/// code posts it and keeps it for its alarms (ROADMAP 1.8.4).
class TimerNotificationSpec {
  const new({
    required this.sessionId,
    required this.title,
    required this.text,
    required this.running,
    required this.endAtMs,
    required this.plannedMs,
    required this.elapsedMs,
    required this.pausedText,
    required this.overtimeText,
    required this.actionPause,
    required this.actionResume,
    required this.actionFinish,
    required this.actionPlus5,
    required this.timeUpTitle,
    required this.timeUpText,
    required this.alertSound,
    required this.alertVibrate,
    required this.chimeText,
    required this.chimes,
    this.liveUpdate = true,
  });

  final String sessionId;
  final String title;
  final String text;
  final bool running;

  /// Running: the instant the planned time is used up (UTC epoch ms).
  final int endAtMs;
  final int plannedMs;
  final int elapsedMs;
  final String pausedText;
  final String overtimeText;
  final String actionPause;
  final String actionResume;
  final String actionFinish;
  final String actionPlus5;
  final String timeUpTitle;
  final String timeUpText;
  final bool alertSound;
  final bool alertVibrate;
  final String chimeText;

  /// Reminder chime instants (UTC epoch ms).
  final List<int> chimes;

  /// Whether the Android 16 Live Update may be used.
  final bool liveUpdate;

  Map<String, Object?> toMap() => {
    'sessionId': sessionId,
    'title': title,
    'text': text,
    'running': running,
    'endAtMs': endAtMs,
    'plannedMs': plannedMs,
    'elapsedMs': elapsedMs,
    'pausedText': pausedText,
    'overtimeText': overtimeText,
    'actionPause': actionPause,
    'actionResume': actionResume,
    'actionFinish': actionFinish,
    'actionPlus5': actionPlus5,
    'timeUpTitle': timeUpTitle,
    'timeUpText': timeUpText,
    'alertSound': alertSound,
    'alertVibrate': alertVibrate,
    'chimeText': chimeText,
    'chimes': chimes,
    'dndFilter': 0,
    'liveUpdate': liveUpdate,
  };
}

/// What the notification layer reports (tests and the settings screen).
class TimerNotificationStatus {
  const new({
    this.posted = false,
    this.promoted = false,
    this.liveSupported = false,
    this.enabled = true,
    this.alertPosted = false,
    this.chimePosted = false,
  });

  final bool posted;
  final bool promoted;
  final bool liveSupported;
  final bool enabled;
  final bool alertPosted;
  final bool chimePosted;
}

/// Settings screens of the system the app can open.
enum SystemSettingsPage { notifications, dnd, promoted, battery }

/// The notification layer: the Android code behind a [MethodChannel], or a
/// fake in tests and on platforms without it.
abstract interface class TimerNotificationPort {
  Future<void> show(TimerNotificationSpec spec);

  Future<void> clear();

  Future<TimerNotificationStatus> status();

  /// Shows the system permission dialog; `true` when granted.
  Future<bool> requestPermission();

  Future<bool> dndAccess();

  /// Turns Do Not Disturb on; `false` when access is missing.
  Future<bool> dndOn();

  Future<void> dndOff();

  Future<void> openSettings(SystemSettingsPage page);

  /// Tells the headless engine it may stop (notification action finished).
  Future<void> done();
}

/// Talks to `TimerChannel.kt`.
class ChannelTimerNotificationPort implements TimerNotificationPort {
  const new();

  static const _channel = MethodChannel('task_flow/timer_notification');

  @override
  Future<void> show(TimerNotificationSpec spec) =>
      _channel.invokeMethod<void>('show', spec.toMap());

  @override
  Future<void> clear() => _channel.invokeMethod<void>('clear');

  @override
  Future<TimerNotificationStatus> status() async {
    final m = await _channel.invokeMapMethod<String, Object?>('status');
    if (m == null) return const TimerNotificationStatus();
    return TimerNotificationStatus(
      posted: m['posted'] == true,
      promoted: m['promoted'] == true,
      liveSupported: m['liveSupported'] == true,
      enabled: m['enabled'] != false,
      alertPosted: m['alertPosted'] == true,
      chimePosted: m['chimePosted'] == true,
    );
  }

  @override
  Future<bool> requestPermission() async =>
      await _channel.invokeMethod<bool>('requestPermission') ?? false;

  @override
  Future<bool> dndAccess() async =>
      await _channel.invokeMethod<bool>('dndAccess') ?? false;

  @override
  Future<bool> dndOn() async =>
      await _channel.invokeMethod<bool>('dndOn') ?? false;

  @override
  Future<void> dndOff() => _channel.invokeMethod<void>('dndOff');

  @override
  Future<void> openSettings(SystemSettingsPage page) =>
      _channel.invokeMethod<void>('openSettings', {'kind': page.name});

  @override
  Future<void> done() => _channel.invokeMethod<void>('done');

  /// Test hook: what the boot receiver does.
  Future<void> testRestore() => _channel.invokeMethod<void>('testRestore');

  /// Test hook: removes the posted notification, keeps the stored one.
  Future<void> testDismiss() => _channel.invokeMethod<void>('testDismiss');

  /// Test hook: fires a notification action like System UI does.
  Future<bool> fireAction(String title) async =>
      await _channel.invokeMethod<bool>('fireAction', {'title': title}) ??
      false;
}

/// A port that does nothing: platforms without timer notifications.
class NoopTimerNotificationPort implements TimerNotificationPort {
  const new();

  @override
  Future<void> show(TimerNotificationSpec spec) async {}

  @override
  Future<void> clear() async {}

  @override
  Future<TimerNotificationStatus> status() async =>
      const TimerNotificationStatus();

  @override
  Future<bool> requestPermission() async => true;

  @override
  Future<bool> dndAccess() async => false;

  @override
  Future<bool> dndOn() async => false;

  @override
  Future<void> dndOff() async {}

  @override
  Future<void> openSettings(SystemSettingsPage page) async {}

  @override
  Future<void> done() async {}
}
