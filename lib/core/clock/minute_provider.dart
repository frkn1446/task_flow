import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'minute_provider.g.dart';

/// Moves on once a minute while the app is open, and when it comes back to
/// the front (the app root drives it). What depends on the time of day
/// watches this and then asks the clock, so nothing stays at the time it was
/// first worked out (DNT-34 C6).
@Riverpod(keepAlive: true)
class MinuteTick extends _$MinuteTick {
  @override
  int build() => 0;

  void tick() => state++;
}
