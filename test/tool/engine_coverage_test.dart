import 'package:flutter_test/flutter_test.dart';

import '../../tool/src/engine_coverage.dart';

void main() {
  const root = r'C:\dev\task_flow';

  group('parseLcov', () {
    test('reads relative and absolute Windows paths', () {
      const lcov = r'''
SF:lib\core\engines\a.dart
DA:1,1
DA:2,0
LF:2
LH:1
end_of_record
SF:C:\dev\task_flow\lib\core\engines\b.dart
DA:5,3
end_of_record
''';
      final coverage = parseLcov(lcov, root: root);
      expect(coverage.keys, [
        'lib/core/engines/a.dart',
        'lib/core/engines/b.dart',
      ]);
      final a = coverage['lib/core/engines/a.dart']!;
      expect(a.found, 2);
      expect(a.hit, 1);
      expect(a.uncovered, [2]);
      expect(coverage['lib/core/engines/b.dart']!.hit, 1);
    });

    test('root matching ignores case and a trailing slash', () {
      final coverage = parseLcov(
        r'SF:c:\DEV\task_flow\lib\x.dart',
        root: r'C:\dev\task_flow\',
      );
      expect(coverage.keys, ['lib/x.dart']);
    });

    test('merges repeated records of the same file', () {
      const lcov =
          'SF:lib/a.dart\nDA:1,0\nend_of_record\nSF:lib/a.dart\nDA:1,2\nend_of_record\n';
      expect(parseLcov(lcov, root: root)['lib/a.dart']!.hit, 1);
    });

    test('ignores DA lines outside a record', () {
      expect(parseLcov('DA:1,1\n', root: root), isEmpty);
    });
  });

  group('hasExecutableCode', () {
    test('skeleton and barrel files have no code', () {
      expect(hasExecutableCode('/// Docs.\nlibrary;\n'), isFalse);
      expect(
        hasExecutableCode("export 'a.dart';\nimport 'b.dart' show B;\n"),
        isFalse,
      );
      expect(hasExecutableCode('// only a comment\n\n'), isFalse);
    });

    test('declarations count as code', () {
      expect(hasExecutableCode('int f() => 1;'), isTrue);
      expect(hasExecutableCode('library;\nclass A {}'), isTrue);
    });
  });

  group('engineCoverageProblems', () {
    Map<String, FileCoverage> cov(Map<String, List<int>> hits) => {
      for (final e in hits.entries)
        e.key: FileCoverage(e.key)
          ..lines.addAll({
            for (var i = 0; i < e.value.length; i++) i + 1: e.value[i],
          }),
    };

    test('fully covered engines pass', () {
      final problems = engineCoverageProblems(
        coverage: cov({
          'lib/core/engines/a.dart': [1, 2],
        }),
        engineSources: {'lib/core/engines/a.dart': 'int f() => 1;'},
      );
      expect(problems, isEmpty);
    });

    test('partially covered engines list uncovered lines', () {
      final problems = engineCoverageProblems(
        coverage: cov({
          'lib/core/engines/a.dart': [1, 0, 3, 0],
        }),
        engineSources: {'lib/core/engines/a.dart': 'code'},
      );
      expect(problems, ['lib/core/engines/a.dart: 2/4 lines, uncovered: 2, 4']);
    });

    test('engine files missing from the report are untested', () {
      final problems = engineCoverageProblems(
        coverage: {},
        engineSources: {
          'lib/core/engines/a.dart': 'int f() => 1;',
          'lib/core/engines/engines.dart': '/// Docs.\nlibrary;\n',
        },
      );
      expect(problems, ['lib/core/engines/a.dart: not covered by any test']);
    });

    test('no engines at all passes', () {
      expect(engineCoverageProblems(coverage: {}, engineSources: {}), isEmpty);
    });
  });

  test('engineTotals sums only engine files', () {
    final coverage = {
      'lib/core/engines/a.dart': FileCoverage('a')..lines.addAll({1: 1, 2: 0}),
      'lib/core/engines/b.dart': FileCoverage('b')..lines.addAll({1: 4}),
      'lib/app/app.dart': FileCoverage('c')..lines.addAll({1: 0}),
    };
    expect(engineTotals(coverage), (2, 3));
  });
}
