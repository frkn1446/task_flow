// Prints ROADMAP progress: `dart run tool/progress.dart [path]`.
import 'dart:convert';
import 'dart:io';

import 'src/roadmap_progress.dart';

void main(List<String> args) {
  final path = args.isEmpty ? 'docs/ROADMAP.md' : args.first;
  final file = File(path);
  if (!file.existsSync()) {
    stderr.writeln('$path not found');
    exitCode = 1;
    return;
  }
  final report = formatProgressReport(parseRoadmap(file.readAsStringSync()));
  // Windows consoles may not default to UTF-8; write raw UTF-8 bytes.
  stdout
    ..add(utf8.encode(report))
    ..writeln();
}
