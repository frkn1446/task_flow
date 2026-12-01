import 'package:flutter/services.dart';

/// Dart side of the Kotlin Live Update bridge (ROADMAP 0.2.4).
class LiveUpdateBridge {
  static const _channel = MethodChannel('spike/live_update');

  /// sdkInt, sdkIntFull, canPostPromoted, autostart.
  static Future<Map<String, Object?>> status() async =>
      (await _channel.invokeMapMethod<String, Object?>('status'))!;

  /// Posts the progress-centric notification. Returns mode (`live` or
  /// `fallback`), `promotable` and `promoted` as reported by the system.
  static Future<Map<String, Object?>> show({
    required String title,
    required int progress,
    required int max,
    required int endAt,
    bool forceFallback = false,
  }) async => (await _channel.invokeMapMethod<String, Object?>('show', {
    'title': title,
    'progress': progress,
    'max': max,
    'endAt': endAt,
    'forceFallback': forceFallback,
  }))!;

  /// Test hook: fires a notification action like a System UI tap would.
  static Future<bool> fireAction(int id, String title) async => (await _channel
      .invokeMethod<bool>('fireAction', {'id': id, 'title': title}))!;
}
