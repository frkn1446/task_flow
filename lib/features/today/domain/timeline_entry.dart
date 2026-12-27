/// One block of the Bugün timeline as the screen draws it (ROADMAP 2.5.2).
class TimelineEntry {
  const new({
    required this.id,
    required this.title,
    required this.startMin,
    required this.endMin,
    required this.fixed,
    required this.past,
    this.usedUp = false,
    this.taskId,
    this.colorIndex,
  });

  final String id;
  final String title;
  final int startMin;
  final int endMin;
  final bool fixed;
  final bool past;

  /// Worked on for as long as planned, and still open: no time is left,
  /// which is not the same as having none.
  final bool usedUp;

  /// Opens this task when tapped; `null` for routines.
  final String? taskId;
  final int? colorIndex;

  int get durationMin => endMin - startMin;
}

/// The timeline of the day.
class TimelineData {
  const new({required this.entries, required this.nowMin});

  final List<TimelineEntry> entries;
  final int nowMin;
}
