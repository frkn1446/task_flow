import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/core/engines/timeline/timeline.dart';

void main() {
  TimelineFixed fix(String id, int h, int dur) =>
      TimelineFixed(id: id, startMin: h * 60, durationMin: dur);
  TimelineFlow flow(String id, int dur) =>
      TimelineFlow(id: id, durationMin: dur);

  String hm(int m) => '${m ~/ 60}:${(m % 60).toString().padLeft(2, '0')}';

  String line(List<TimelineBlock> r) => r
      .map(
        (b) =>
            '${b.id}:${hm(b.startMin)}-${hm(b.endMin)}'
            '${b.fixed ? 'F' : ''}${b.past ? 'p' : ''}',
      )
      .join(' ');

  test('flow items follow one another from now', () {
    final r = layoutTimeline(
      fixed: const [],
      flow: [flow('a', 30), flow('b', 45)],
      nowMin: 9 * 60,
    );
    expect(line(r), 'a:9:00-9:30 b:9:30-10:15');
  });

  test('a fixed routine keeps its hour; flow waits when it would clash', () {
    final r = layoutTimeline(
      fixed: [fix('gym', 10, 60)],
      flow: [flow('a', 30), flow('b', 45), flow('c', 20)],
      nowMin: 9 * 60,
    );
    // a fits before 10:00; b (9:30–10:15) would clash, so it waits.
    expect(line(r), 'a:9:00-9:30 gym:10:00-11:00F b:11:00-11:45 c:11:45-12:05');
  });

  test('a fixed block running now pushes the flow to its end', () {
    final r = layoutTimeline(
      fixed: [fix('call', 9, 60)],
      flow: [flow('a', 30)],
      nowMin: 9 * 60 + 15,
    );
    expect(line(r), 'call:9:00-10:00F a:10:00-10:30');
  });

  test('past fixed blocks stay visible but do not affect the flow', () {
    final r = layoutTimeline(
      fixed: [fix('early', 7, 30)],
      flow: [flow('a', 30)],
      nowMin: 9 * 60,
    );
    expect(line(r), 'early:7:00-7:30Fp a:9:00-9:30');
  });

  test('an item without a duration takes no time, in the order given', () {
    final r = layoutTimeline(
      fixed: [fix('f', 9, 0)],
      flow: [flow('a', 0), flow('b', 0), flow('c', 20), flow('d', 0)],
      nowMin: 9 * 60,
    );
    expect(
      line(r),
      'f:9:00-9:00Fp a:9:00-9:00 b:9:00-9:00 c:9:00-9:20 d:9:20-9:20',
    );
    expect(r[3].durationMin, 20);
  });

  test('same start: the fixed block comes first and ids break ties', () {
    final r = layoutTimeline(
      fixed: [fix('b', 12, 30), fix('a', 12, 30)],
      flow: const [],
      nowMin: 8 * 60,
    );
    expect(r.map((b) => b.id), ['a', 'b']);
    final tie = layoutTimeline(
      fixed: [fix('x', 9, 30)],
      flow: [flow('y', 30)],
      nowMin: 9 * 60,
    );
    expect(tie.map((b) => b.id), ['x', 'y']);
  });

  test('a block that starts exactly where the cursor is fits after it', () {
    final r = layoutTimeline(
      fixed: [fix('f', 10, 30)],
      flow: [flow('a', 60)],
      nowMin: 9 * 60,
    );
    // a ends at 10:00 exactly when f starts: no clash.
    expect(line(r), 'a:9:00-10:00 f:10:00-10:30F');
  });
}
