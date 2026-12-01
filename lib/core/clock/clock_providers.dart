import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:task_flow/core/clock/clock.dart';

part 'clock_providers.g.dart';

/// The app clock. Tests override it with a `FixedClock`.
@Riverpod(keepAlive: true)
Clock clock(Ref ref) => const SystemClock();
