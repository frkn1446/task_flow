/// Counts ROADMAP steps (`- [ ]` / `- [x]` at line start) per phase.
library;

final _phaseHeading = RegExp(r'^##\s+(Faz\s+\S+.*)$');
final _step = RegExp(r'^- \[([ xX])\]\s+(\S+)\s*(.*)$');

class RoadmapStep {
  new({required this.id, required this.title, required this.done});

  final String id;
  final String title;
  final bool done;
}

class RoadmapPhase {
  new(this.title);

  final String title;
  final List<RoadmapStep> steps = [];

  int get done => steps.where((s) => s.done).length;

  int get total => steps.length;
}

class RoadmapProgress {
  new(this.phases);

  final List<RoadmapPhase> phases;

  Iterable<RoadmapStep> get steps => phases.expand((p) => p.steps);

  int get done => steps.where((s) => s.done).length;

  int get total => steps.length;

  /// First unchecked step in the order the phases are done (Faz 6 before
  /// Faz 5, DNT-27), or null when all are done.
  RoadmapStep? get next {
    final five = phases.indexWhere((p) => p.title.startsWith('Faz 5'));
    final six = phases.indexWhere((p) => p.title.startsWith('Faz 6'));
    final order = [...phases];
    if (five >= 0 && six > five) order.insert(six, order.removeAt(five));
    for (final step in order.expand((p) => p.steps)) {
      if (!step.done) return step;
    }
    return null;
  }
}

/// Parses ROADMAP markdown. Steps before the first `## Faz` heading are
/// grouped under a phase titled `-`.
RoadmapProgress parseRoadmap(String markdown) {
  final phases = <RoadmapPhase>[];
  RoadmapPhase? current;
  for (final raw in markdown.split('\n')) {
    final line = raw.trimRight();
    final heading = _phaseHeading.firstMatch(line);
    if (heading != null) {
      current = RoadmapPhase(heading[1]!.trim());
      phases.add(current);
      continue;
    }
    final step = _step.firstMatch(line);
    if (step == null) continue;
    if (current == null) {
      current = RoadmapPhase('-');
      phases.add(current);
    }
    current.steps.add(
      RoadmapStep(id: step[2]!, title: step[3]!.trim(), done: step[1] != ' '),
    );
  }
  return RoadmapProgress(phases);
}

/// Percentage with one decimal and a Turkish decimal comma, e.g. `%2,3`.
String formatPercent(int done, int total) {
  if (total == 0) return '%0';
  final tenths = (done * 1000 / total).round();
  final whole = tenths ~/ 10;
  final fraction = tenths % 10;
  return fraction == 0 ? '%$whole' : '%$whole,$fraction';
}

/// Human-readable report printed by `dart run tool/progress.dart`.
String formatProgressReport(RoadmapProgress progress) {
  final buffer = StringBuffer()
    ..writeln(
      'Genel ilerleme: ${formatPercent(progress.done, progress.total)} '
      '(${progress.done}/${progress.total} adım)',
    );
  for (final phase in progress.phases) {
    buffer.writeln(
      '  ${phase.title}: ${formatPercent(phase.done, phase.total)} '
      '(${phase.done}/${phase.total})',
    );
  }
  final next = progress.next;
  buffer.write(
    next == null ? 'Sıradaki: yok (tümü tamam)' : 'Sıradaki: ${next.id}',
  );
  return buffer.toString();
}
