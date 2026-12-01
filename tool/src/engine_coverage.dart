import 'dart_source.dart';
import 'engine_imports.dart' show enginesDir;

/// Line coverage of one file from an lcov report.
class FileCoverage {
  new(this.path);

  final String path;

  /// Line number -> hit count, for executable lines.
  final Map<int, int> lines = {};

  int get found => lines.length;

  int get hit => lines.values.where((h) => h > 0).length;

  List<int> get uncovered =>
      lines.entries.where((e) => e.value == 0).map((e) => e.key).toList()
        ..sort();
}

/// Parses an lcov report into per-file coverage keyed by a posix path
/// relative to [root] (e.g. `lib/core/engines/x.dart`).
Map<String, FileCoverage> parseLcov(String lcov, {required String root}) {
  final prefix = '${posixPath(root).replaceAll(RegExp(r'/+$'), '')}/';
  final result = <String, FileCoverage>{};
  FileCoverage? current;
  for (final raw in lcov.split('\n')) {
    final line = raw.trim();
    if (line.startsWith('SF:')) {
      var path = posixPath(line.substring(3));
      if (path.toLowerCase().startsWith(prefix.toLowerCase())) {
        path = path.substring(prefix.length);
      }
      current = result.putIfAbsent(path, () => FileCoverage(path));
    } else if (line.startsWith('DA:') && current != null) {
      final parts = line.substring(3).split(',');
      final lineNo = int.parse(parts[0]);
      final hits = int.parse(parts[1]);
      current.lines[lineNo] = (current.lines[lineNo] ?? 0) + hits;
    } else if (line == 'end_of_record') {
      current = null;
    }
  }
  return result;
}

final _nonCode = RegExp(r'^\s*((library|import|export|part)\b[^;]*;)?\s*$');

/// True if [source] contains anything beyond comments and directives.
bool hasExecutableCode(String source) =>
    stripDartComments(source).split('\n').any((l) => !_nonCode.hasMatch(l));

/// Problems that break the 100% engine coverage rule (working guide §5).
///
/// [engineSources] maps every file under `lib/core/engines/` to its content.
/// Files that never appear in the report count as untested, unless they hold
/// no code at all (skeleton/barrel files).
List<String> engineCoverageProblems({
  required Map<String, FileCoverage> coverage,
  required Map<String, String> engineSources,
}) {
  final problems = <String>[];
  final paths = engineSources.keys.toList()..sort();
  for (final path in paths) {
    final file = coverage[path];
    if (file == null) {
      if (hasExecutableCode(engineSources[path]!)) {
        problems.add('$path: not covered by any test');
      }
      continue;
    }
    if (file.hit < file.found) {
      problems.add(
        '$path: ${file.hit}/${file.found} lines, '
        'uncovered: ${file.uncovered.join(', ')}',
      );
    }
  }
  return problems;
}

/// Total engine coverage as (hit, found) for the summary line.
(int, int) engineTotals(Map<String, FileCoverage> coverage) {
  var hit = 0;
  var found = 0;
  for (final entry in coverage.entries) {
    if (!entry.key.startsWith(enginesDir)) continue;
    hit += entry.value.hit;
    found += entry.value.found;
  }
  return (hit, found);
}
