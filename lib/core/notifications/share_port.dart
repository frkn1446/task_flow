import 'package:flutter/services.dart';

/// What the Android code received from another app, or `null`.
abstract interface class SharePort {
  /// Takes the pending share (and forgets it).
  Future<Map<Object?, Object?>?> take();
}

/// Talks to `ShareChannel.kt`.
class ChannelSharePort implements SharePort {
  const new();

  static const _channel = MethodChannel('task_flow/share');

  @override
  Future<Map<Object?, Object?>?> take() =>
      _channel.invokeMapMethod<Object?, Object?>('take');
}

/// A port with nothing to take: platforms without a share target.
class NoopSharePort implements SharePort {
  const new();

  @override
  Future<Map<Object?, Object?>?> take() async => null;
}
