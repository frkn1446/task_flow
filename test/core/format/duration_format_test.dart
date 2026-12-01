import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/core/format/format.dart';

void main() {
  test('formatMinutes', () {
    expect(formatMinutes(const Minutes(0)), '0 dk');
    expect(formatMinutes(const Minutes(5)), '5 dk');
    expect(formatMinutes(const Minutes(59)), '59 dk');
    expect(formatMinutes(const Minutes(60)), '1 sa');
    expect(formatMinutes(const Minutes(100)), '1 sa 40 dk');
    expect(formatMinutes(const Minutes(120)), '2 sa');
    expect(formatMinutes(const Minutes(26 * 60 + 1)), '26 sa 1 dk');
    expect(formatMinutes(const Minutes(-5)), '-5 dk');
    expect(formatMinutes(const Minutes(-90)), '-1 sa 30 dk');
  });

  test('Minutes arithmetic', () {
    const m = Minutes.hm(1, 40);
    expect(m.value, 100);
    expect(m.hours, 1);
    expect(m.remainder, 40);
    expect((m + const Minutes(20)).value, 120);
    expect((m - const Minutes(100)).value, 0);
  });
}
