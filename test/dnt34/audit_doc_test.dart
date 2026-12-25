import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'matrix_test.dart' show matrixCodes;

/// docs/DINAMIK_DENETIM.md promises a test for every line of its tables:
/// the codes there and the tests that carry them are the same.
void main() {
  final doc = File('docs/DINAMIK_DENETIM.md').readAsStringSync();
  final codes = [
    for (final m in RegExp(
      r'^\| `([a-z-]+)` \|',
      multiLine: true,
    ).allMatches(doc))
      m.group(1)!,
  ];
  final matrix = matrixCodes.toSet();

  test('the action table is the matrix', () {
    expect(codes.where(matrix.contains).toSet(), matrix);
    expect(codes.toSet(), hasLength(codes.length));
  });

  test('every other code is in the name of a test', () {
    final tests = StringBuffer();
    for (final file in Directory('test').listSync(recursive: true)) {
      if (file is! File || !file.path.endsWith('_test.dart')) continue;
      if (file.path.endsWith('audit_doc_test.dart')) continue;
      tests.write(file.readAsStringSync());
    }
    final all = tests.toString();
    final others = codes.where((c) => !matrix.contains(c)).toList();
    expect(others, hasLength(21));
    expect(others.where((c) => !all.contains(c)), isEmpty);
  });
}
