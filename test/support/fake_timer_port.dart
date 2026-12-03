import 'package:task_flow/core/notifications/timer_notification_port.dart';

/// Records what the timer service asks the notification layer to do.
class FakeTimerNotificationPort implements TimerNotificationPort {
  final shown = <TimerNotificationSpec>[];
  int clears = 0;
  int dndOns = 0;
  int dndOffs = 0;
  bool dndGranted = true;
  bool permissionGranted = true;
  int permissionRequests = 0;
  final opened = <SystemSettingsPage>[];
  TimerNotificationStatus current = const TimerNotificationStatus();

  TimerNotificationSpec? get last => shown.isEmpty ? null : shown.last;

  @override
  Future<void> show(TimerNotificationSpec spec) async => shown.add(spec);

  @override
  Future<void> clear() async => clears++;

  @override
  Future<TimerNotificationStatus> status() async => current;

  @override
  Future<bool> requestPermission() async {
    permissionRequests++;
    return permissionGranted;
  }

  @override
  Future<bool> dndAccess() async => dndGranted;

  @override
  Future<bool> dndOn() async {
    dndOns++;
    return dndGranted;
  }

  @override
  Future<void> dndOff() async => dndOffs++;

  @override
  Future<void> openSettings(SystemSettingsPage page) async => opened.add(page);

  @override
  Future<void> done() async {}
}
