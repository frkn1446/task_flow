/// An item with a fixed place on the clock (a routine with an exact time).
final class TimelineFixed {
  const new({
    required this.id,
    required this.startMin,
    required this.durationMin,
  });

  final String id;

  /// Minutes after the start of the timeline day.
  final int startMin;
  final int durationMin;

  int get endMin => startMin + durationMin;
}

/// An item that flows from "now" in order.
final class TimelineFlow {
  const new({required this.id, required this.durationMin});

  final String id;
  final int durationMin;
}

/// One placed block.
final class TimelineBlock {
  const new({
    required this.id,
    required this.startMin,
    required this.endMin,
    required this.fixed,
    required this.past,
  });

  final String id;
  final int startMin;
  final int endMin;

  /// A fixed-time block (else it flows).
  final bool fixed;

  /// A fixed block that already ended.
  final bool past;

  int get durationMin => endMin - startMin;
}

/// The placed day (ENGINES §5 spirit, ROADMAP 2.5.1).
final class TimelineResult {
  const new({required this.blocks, required this.endMin});

  /// Blocks in time order.
  final List<TimelineBlock> blocks;

  /// When the last open item ends: the "all done at ~19:40" time; `null`
  /// when nothing is left to do.
  final int? endMin;

  /// The last item ends after the timeline day (past 24:00).
  bool get pastMidnight => (endMin ?? 0) > 24 * 60;
}

/// Places the day: fixed-time blocks stay where they are; the [flow]
/// items follow one another from [nowMin] in the given order. An item that
/// would run into a later fixed block waits until that block is over. A
/// fixed block that is running now pushes the start of the flow to its end.
TimelineResult layoutTimeline({
  required Iterable<TimelineFixed> fixed,
  required Iterable<TimelineFlow> flow,
  required int nowMin,
}) {
  final fixedSorted = [...fixed]
    ..sort((a, b) {
      final byStart = a.startMin.compareTo(b.startMin);
      return byStart != 0 ? byStart : a.id.compareTo(b.id);
    });
  final blocks = <TimelineBlock>[
    for (final f in fixedSorted)
      TimelineBlock(
        id: f.id,
        startMin: f.startMin,
        endMin: f.endMin,
        fixed: true,
        past: f.endMin <= nowMin,
      ),
  ];
  // Fixed blocks that still matter for placing the flow.
  final ahead = fixedSorted.where((f) => f.endMin > nowMin).toList();
  var cursor = nowMin;
  int? end;
  for (final f in ahead) {
    if (f.startMin <= cursor) {
      if (f.endMin > cursor) cursor = f.endMin;
    }
  }
  for (final item in flow) {
    final length = item.durationMin < 1 ? 1 : item.durationMin;
    // Jump over every fixed block this item would overlap.
    var moved = true;
    while (moved) {
      moved = false;
      for (final f in ahead) {
        if (f.startMin < cursor + length && f.endMin > cursor) {
          cursor = f.endMin;
          moved = true;
        }
      }
    }
    blocks.add(
      TimelineBlock(
        id: item.id,
        startMin: cursor,
        endMin: cursor + length,
        fixed: false,
        past: false,
      ),
    );
    cursor += length;
    end = cursor;
  }
  for (final f in ahead) {
    if (end == null || f.endMin > end) end = f.endMin;
  }
  blocks.sort((a, b) {
    final byStart = a.startMin.compareTo(b.startMin);
    return byStart != 0 ? byStart : (a.fixed ? -1 : 1);
  });
  return TimelineResult(blocks: blocks, endMin: end);
}
