import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/src/test_summary.dart';

String _event(Map<String, Object?> e) => jsonEncode(e);

void main() {
  group('classifyTestFile', () {
    test('golden folder wins', () {
      expect(
        classifyTestFile(r'C:\p\test\goldens\today_test.dart', 'testWidgets('),
        TestKind.golden,
      );
    });

    test('testWidgets means widget test', () {
      expect(
        classifyTestFile(
          'test/features/a_test.dart',
          "testWidgets('x', (t) {})",
        ),
        TestKind.widget,
      );
    });

    test('anything else is a unit test', () {
      expect(
        classifyTestFile('test/core/a_test.dart', "test('x', () {})"),
        TestKind.unit,
      );
    });
  });

  test('summarizeTestEvents counts per kind and lists failures', () {
    final lines = [
      _event({'type': 'start'}),
      _event({
        'type': 'suite',
        'suite': {'id': 0, 'path': 'test/unit_test.dart'},
      }),
      _event({
        'type': 'suite',
        'suite': {'id': 1, 'path': 'test/widget_test.dart'},
      }),
      // Hidden "loading" pseudo-test is ignored.
      _event({
        'type': 'testStart',
        'test': {'id': 1, 'name': 'loading test/unit_test.dart', 'suiteID': 0},
      }),
      _event({
        'type': 'testDone',
        'testID': 1,
        'result': 'success',
        'hidden': true,
      }),
      _event({
        'type': 'testStart',
        'test': {'id': 2, 'name': 'adds', 'suiteID': 0},
      }),
      _event({
        'type': 'testDone',
        'testID': 2,
        'result': 'success',
        'hidden': false,
      }),
      _event({
        'type': 'testStart',
        'test': {'id': 3, 'name': 'skips', 'suiteID': 0},
      }),
      _event({
        'type': 'testDone',
        'testID': 3,
        'result': 'success',
        'hidden': false,
        'skipped': true,
      }),
      _event({
        'type': 'testStart',
        'test': {'id': 4, 'name': 'taps', 'suiteID': 1},
      }),
      _event({
        'type': 'testDone',
        'testID': 4,
        'result': 'failure',
        'hidden': false,
      }),
      _event({
        'type': 'testStart',
        'test': {'id': 5, 'name': 'errors', 'suiteID': 1},
      }),
      _event({
        'type': 'testDone',
        'testID': 5,
        'result': 'error',
        'hidden': false,
      }),
      'not json at all',
      '[1, 2]',
      '',
      _event({
        'type': 'testDone',
        'testID': 99,
        'result': 'success',
        'hidden': false,
      }),
      _event({'type': 'done', 'success': false}),
    ];

    final summary = summarizeTestEvents(
      lines,
      (path) => path.contains('widget') ? TestKind.widget : TestKind.unit,
    );

    final unit = summary.counts[TestKind.unit]!;
    expect((unit.passed, unit.failed, unit.skipped, unit.total), (1, 0, 1, 2));
    final widget = summary.counts[TestKind.widget]!;
    expect((widget.passed, widget.failed, widget.total), (0, 2, 2));
    expect(summary.counts[TestKind.golden]!.total, 0);
    expect(summary.total, 4);
    expect(summary.allPassed, isFalse);
    expect(summary.failures, [
      'taps (test/widget_test.dart)',
      'errors (test/widget_test.dart)',
    ]);
  });

  test('an empty stream is an empty, passing summary', () {
    final summary = summarizeTestEvents(const [], (_) => TestKind.unit);
    expect(summary.total, 0);
    expect(summary.allPassed, isTrue);
  });
}
