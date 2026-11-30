import 'package:flutter_test/flutter_test.dart';

import '../../tool/src/engine_imports.dart';

void main() {
  test('pure engines pass', () {
    final problems = engineImportProblems({
      'lib/core/engines/budget/budget.dart': '''
import 'dart:math';
import 'package:task_flow/core/clock/clock.dart';
import 'model.dart';
''',
      'lib/core/engines/budget/model.dart': "import 'package:meta/meta.dart';",
      'lib/core/clock/clock.dart': 'abstract class Clock { DateTime now(); }',
      // Non-engine files may use Flutter freely.
      'lib/app/app.dart': "import 'package:flutter/widgets.dart';",
    });
    expect(problems, isEmpty);
  });

  for (final forbidden in [
    'package:flutter/foundation.dart',
    'package:material_ui/material_ui.dart',
    'package:drift/drift.dart',
    'dart:io',
    'dart:ui',
  ]) {
    test('direct import of $forbidden is reported', () {
      final problems = engineImportProblems({
        'lib/core/engines/x.dart': "import '$forbidden';",
      });
      expect(problems, ['lib/core/engines/x.dart: imports $forbidden']);
    });
  }

  test('forbidden import reached through a package file is reported', () {
    final problems = engineImportProblems({
      'lib/core/engines/x.dart': "import '../format/duration.dart';",
      'lib/core/format/duration.dart':
          "import 'package:task_flow/core/util/ui.dart';",
      'lib/core/util/ui.dart': "import 'package:flutter/widgets.dart';",
    });
    const expected =
        'lib/core/engines/x.dart: imports package:flutter/widgets.dart '
        '(via lib/core/util/ui.dart)';
    expect(problems, [expected]);
  });

  test('import cycles terminate', () {
    final problems = engineImportProblems({
      'lib/core/engines/a.dart': "import 'b.dart';",
      'lib/core/engines/b.dart': "import 'a.dart';",
    });
    expect(problems, isEmpty);
  });

  test('missing imported files are ignored', () {
    expect(
      engineImportProblems({'lib/core/engines/a.dart': "import 'gone.dart';"}),
      isEmpty,
    );
  });

  test('DateTime.now() in an engine is reported, but not in comments', () {
    final problems = engineImportProblems({
      'lib/core/engines/a.dart': 'final t = DateTime.now();',
      'lib/core/engines/b.dart': '// never call DateTime.now() here',
      'lib/core/engines/c.dart': 'final f = DateTime . now;',
    });
    expect(problems, [
      'lib/core/engines/a.dart: uses DateTime.now(); inject a Clock instead',
      'lib/core/engines/c.dart: uses DateTime.now(); inject a Clock instead',
    ]);
  });

  test('forbidden imports in comments are ignored', () {
    expect(
      engineImportProblems({'lib/core/engines/a.dart': "// import 'dart:io';"}),
      isEmpty,
    );
  });
}
