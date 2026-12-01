import 'dart:convert';

/// Test categories reported in the RAPOR block (working guide §6).
enum TestKind { unit, widget, golden }

/// Classifies a test file: `test/goldens/**` is golden, files using
/// `testWidgets` are widget tests, everything else is a unit test.
TestKind classifyTestFile(String path, String content) {
  if (path.replaceAll(r'\', '/').contains('test/goldens/')) {
    return TestKind.golden;
  }
  if (content.contains('testWidgets(')) return TestKind.widget;
  return TestKind.unit;
}

class TestCounts {
  int passed = 0;
  int failed = 0;
  int skipped = 0;

  int get total => passed + failed + skipped;
}

class TestSummary {
  final Map<TestKind, TestCounts> counts = {
    for (final kind in TestKind.values) kind: TestCounts(),
  };

  /// "name (file)" of every failed test.
  final List<String> failures = [];

  bool get allPassed => failures.isEmpty;

  int get total => counts.values.fold(0, (sum, c) => sum + c.total);
}

/// Summarises a `flutter test --file-reporter json:<file>` event stream.
///
/// [classify] maps a suite path to its kind (usually by reading the file).
TestSummary summarizeTestEvents(
  Iterable<String> jsonLines,
  TestKind Function(String suitePath) classify,
) {
  final summary = TestSummary();
  final suiteKinds = <int, TestKind>{};
  final suitePaths = <int, String>{};
  final tests = <int, ({String name, int suite})>{};

  for (final line in jsonLines) {
    final event = _decode(line);
    if (event == null) continue;
    switch (event['type']) {
      case 'suite':
        final suite = event['suite'] as Map<String, dynamic>;
        final id = suite['id'] as int;
        final path = suite['path'] as String? ?? '';
        suitePaths[id] = path;
        suiteKinds[id] = classify(path);
      case 'testStart':
        final test = event['test'] as Map<String, dynamic>;
        tests[test['id'] as int] = (
          name: test['name'] as String? ?? '',
          suite: test['suiteID'] as int,
        );
      case 'testDone':
        final test = tests[event['testID'] as int];
        if (event['hidden'] == true || test == null) continue;
        final counts = summary.counts[suiteKinds[test.suite]]!;
        if (event['skipped'] == true) {
          counts.skipped++;
        } else if (event['result'] == 'success') {
          counts.passed++;
        } else {
          counts.failed++;
          summary.failures.add('${test.name} (${suitePaths[test.suite]})');
        }
    }
  }
  return summary;
}

Map<String, dynamic>? _decode(String line) {
  if (line.trim().isEmpty) return null;
  try {
    final decoded = jsonDecode(line);
    return decoded is Map<String, dynamic> ? decoded : null;
  } on FormatException {
    return null; // plain text lines may be interleaved
  }
}
