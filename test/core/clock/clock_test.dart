import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/core/clock/clock.dart';

void main() {
  test('FixedClock returns its start time until moved', () {
    final clock = FixedClock(DateTime(2026, 12, 1, 9, 30));
    expect(clock.now(), DateTime(2026, 12, 1, 9, 30));
    clock.advance(const Duration(hours: 2));
    expect(clock.now(), DateTime(2026, 12, 1, 11, 30));
    clock.advance(const Duration(minutes: -30));
    expect(clock.now(), DateTime(2026, 12, 1, 11));
    clock.jumpTo(DateTime(2027));
    expect(clock.now(), DateTime(2027));
  });

  test('SystemClock is close to the real time', () {
    final before = DateTime.now();
    final value = const SystemClock().now();
    expect(value.isBefore(before), isFalse);
    expect(value.difference(before).inSeconds, lessThan(5));
  });
}
