/// Injectable time source (ENGINES §0). Engines and repositories never call
/// `DateTime.now()` directly; production code uses [SystemClock], tests use
/// [FixedClock].
abstract interface class Clock {
  /// Current instant. Wall-clock fields (hour, minute, ...) are the device's
  /// local time, so day calculations use local values (ENGINES §0).
  DateTime now();
}

/// Production clock backed by the system time.
class SystemClock implements Clock {
  const new();

  @override
  DateTime now() => DateTime.now();
}

/// Test clock that only moves when told to.
class FixedClock implements Clock {
  new(DateTime start) : _now = start;

  DateTime _now;

  @override
  DateTime now() => _now;

  /// Jumps to [value].
  // ignore: use_setters_to_change_properties
  void jumpTo(DateTime value) => _now = value;

  /// Moves the clock forward (or backwards for a negative [delta]).
  void advance(Duration delta) => _now = _now.add(delta);
}
