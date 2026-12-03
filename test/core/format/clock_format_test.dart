import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/core/format/clock_format.dart';

void main() {
  test('minutes and seconds, hours from one hour on', () {
    expect(formatClock(0), '00:00');
    expect(formatClock(999), '00:00');
    expect(formatClock(1000), '00:01');
    expect(formatClock(18 * 60000 + 42000), '18:42');
    expect(formatClock(60 * 60000), '1:00:00');
    expect(formatClock(3600000 + 5 * 60000 + 9000), '1:05:09');
  });

  test('the sign is dropped', () {
    expect(formatClock(-90000), '01:30');
  });
}
