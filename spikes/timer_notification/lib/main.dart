import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import 'live_update.dart';
import 'spike_db.dart';
import 'timer_notifications.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initNotifications(background: false);
  runApp(const SpikeApp());
}

/// Started by the Kotlin `BootReceiver` in a headless engine after
/// `BOOT_COMPLETED` (ROADMAP 0.2.5): rebuilds the ongoing timer notification
/// from the database.
@pragma('vm:entry-point')
Future<void> bootMain() async {
  WidgetsFlutterBinding.ensureInitialized();
  DartPluginRegistrant.ensureInitialized();
  await initNotifications(background: true);
  await restoreTimer(origin: 'boot');
}

class SpikeApp extends StatelessWidget {
  const SpikeApp({super.key});

  @override
  Widget build(BuildContext context) => const MaterialApp(home: SpikeHome());
}

class SpikeHome extends StatefulWidget {
  const SpikeHome({super.key});

  @override
  State<SpikeHome> createState() => _SpikeHomeState();
}

class _SpikeHomeState extends State<SpikeHome> {
  final SpikeDb _db = SpikeDb();
  String _status = '';
  String _events = '';

  @override
  void initState() {
    super.initState();
    _autostart();
  }

  @override
  void dispose() {
    _db.close();
    super.dispose();
  }

  /// `adb shell am start ... --ez autostart true [--ei alarmIn <s>]` lets
  /// the adb scripts start the timer without touching the UI.
  Future<void> _autostart() async {
    final s = await LiveUpdateBridge.status();
    if (s['autostart'] == true) {
      await _start();
      final alarmIn = s['alarmIn'] as int? ?? 0;
      if (alarmIn > 0) await _alarm(Duration(seconds: alarmIn));
    }
    await _refresh();
  }

  Future<void> _start() async {
    final granted = await androidNotifications.requestNotificationsPermission();
    await startTimer(origin: 'main');
    setState(() => _status = 'permission=$granted');
  }

  Future<void> _live({required bool fallback}) async {
    final r = await LiveUpdateBridge.show(
      title: fallback ? 'Live fallback' : 'Live update',
      progress: 40,
      max: 100,
      endAt: DateTime.now()
          .add(const Duration(minutes: 15))
          .millisecondsSinceEpoch,
      forceFallback: fallback,
    );
    final s = await LiveUpdateBridge.status();
    setState(
      () => _status =
          'mode=${r['mode']} promotable=${r['promotable']} '
          'promoted=${r['promoted']} sdk=${s['sdkIntFull']} '
          'canPost=${s['canPostPromoted']}',
    );
  }

  Future<void> _alarm(Duration after) async {
    final exact = await androidNotifications.canScheduleExactNotifications();
    await scheduleAlarm(after);
    setState(() => _status = 'exact=$exact');
  }

  Future<void> _refresh() async {
    final e = await _db.events();
    setState(() => _events = e.join(','));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ElevatedButton(
            key: const Key('start'),
            onPressed: _start,
            child: const Text('Start timer'),
          ),
          ElevatedButton(
            key: const Key('live'),
            onPressed: () => _live(fallback: false),
            child: const Text('Live update'),
          ),
          ElevatedButton(
            key: const Key('fallback'),
            onPressed: () => _live(fallback: true),
            child: const Text('Live fallback'),
          ),
          ElevatedButton(
            key: const Key('alarm'),
            onPressed: () => _alarm(const Duration(seconds: 5)),
            child: const Text('Alarm in 5 s'),
          ),
          ElevatedButton(
            key: const Key('refresh'),
            onPressed: _refresh,
            child: const Text('Refresh'),
          ),
          Text(_status, key: const Key('status')),
          Text(_events, key: const Key('events')),
        ],
      ),
    ),
  );
}
