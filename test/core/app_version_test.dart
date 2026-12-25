import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/features/backup/presentation/backup_providers.dart';

void main() {
  test('the version written into backups is the one of the app', () {
    expect(
      File('pubspec.yaml').readAsStringSync(),
      contains(
        RegExp(
          '^version: ${RegExp.escape(appVersion)}[+][0-9]+',
          multiLine: true,
        ),
      ),
    );
  });
}
