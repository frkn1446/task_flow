import 'package:flutter_test/flutter_test.dart';

import '../../tool/src/dart_source.dart';

void main() {
  group('stripDartComments', () {
    test('removes line and block comments', () {
      const source = '''
int a = 1; // DateTime.now()
/* HttpClient
   spans lines */
int b = 2;
''';
      final stripped = stripDartComments(source);
      expect(stripped, isNot(contains('DateTime')));
      expect(stripped, isNot(contains('HttpClient')));
      expect(stripped, contains('int a = 1;'));
      expect(stripped, contains('int b = 2;'));
    });

    test('removes doc comments', () {
      expect(
        stripDartComments('/// uses dart:io\nvoid f() {}').trim(),
        '\nvoid f() {}'.trim(),
      );
    });
  });

  group('directiveUris', () {
    test('finds import, export and part with either quote style', () {
      const source = '''
import 'dart:math';
import "package:task_flow/core/clock/clock.dart" as clock;
export 'src/a.dart' show A;
part 'b.g.dart';
// import 'dart:io';
''';
      expect(directiveUris(source), [
        'dart:math',
        'package:task_flow/core/clock/clock.dart',
        'src/a.dart',
        'b.g.dart',
      ]);
    });
  });

  group('resolvePackageUri', () {
    const from = 'lib/core/engines/budget/budget.dart';

    test('package URIs of this package map to lib/', () {
      expect(
        resolvePackageUri(
          'package:task_flow/core/clock/clock.dart',
          from,
          'task_flow',
        ),
        'lib/core/clock/clock.dart',
      );
    });

    test('relative URIs resolve against the importing file', () {
      expect(
        resolvePackageUri('model.dart', from, 'task_flow'),
        'lib/core/engines/budget/model.dart',
      );
      expect(
        resolvePackageUri('../shared/x.dart', from, 'task_flow'),
        'lib/core/engines/shared/x.dart',
      );
      expect(
        resolvePackageUri('./y.dart', from, 'task_flow'),
        'lib/core/engines/budget/y.dart',
      );
    });

    test('external libraries are not resolved', () {
      expect(resolvePackageUri('dart:math', from, 'task_flow'), isNull);
      expect(
        resolvePackageUri('package:meta/meta.dart', from, 'task_flow'),
        isNull,
      );
    });

    test('backslash paths are normalised', () {
      expect(posixPath(r'lib\core\a.dart'), 'lib/core/a.dart');
      expect(
        resolvePackageUri('b.dart', r'lib\core\a.dart', 'task_flow'),
        'lib/core/b.dart',
      );
    });

    test('parent segments never go above the root', () {
      expect(
        resolvePackageUri('../../../x.dart', 'lib/a.dart', 'task_flow'),
        'x.dart',
      );
    });
  });
}
