import 'dart_source.dart';

/// Import prefixes that engines (`lib/core/engines/`) must never reach,
/// directly or through other files of this package (working guide rule 6,
/// DECISIONS §9 C2).
const forbiddenEngineImports = [
  'package:flutter/',
  'package:flutter_riverpod/',
  'package:material_ui/',
  'package:cupertino_ui/',
  'package:drift/',
  'package:drift_flutter/',
  'package:sqlite3/',
  'package:path_provider/',
  'dart:io',
  'dart:ui',
  'dart:html',
  'dart:ffi',
];

const enginesDir = 'lib/core/engines/';

final _systemTime = RegExp(r'\bDateTime\s*\.\s*now\b');

/// Returns human-readable problems; empty means the engines are pure.
///
/// [sources] maps every `lib/...` file (posix path) to its content.
List<String> engineImportProblems(
  Map<String, String> sources, {
  String packageName = 'task_flow',
}) {
  final problems = <String>[];
  final engineFiles =
      sources.keys.where((p) => p.startsWith(enginesDir)).toList()..sort();

  for (final engine in engineFiles) {
    if (_systemTime.hasMatch(stripDartComments(sources[engine]!))) {
      problems.add('$engine: uses DateTime.now(); inject a Clock instead');
    }

    // Depth-first walk over package-internal imports.
    final visited = <String>{};
    final stack = [engine];
    while (stack.isNotEmpty) {
      final file = stack.removeLast();
      if (!visited.add(file)) continue;
      final content = sources[file];
      if (content == null) continue;
      for (final uri in directiveUris(content)) {
        if (forbiddenEngineImports.any(uri.startsWith)) {
          final via = file == engine ? '' : ' (via $file)';
          problems.add('$engine: imports $uri$via');
        }
        final next = resolvePackageUri(uri, file, packageName);
        if (next != null) stack.add(next);
      }
    }
  }
  return problems;
}
