import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Guards the feature-first folder layout from DESIGN §1.1.
void main() {
  const coreDirs = [
    'engines',
    'clock',
    'ids',
    'format',
    'result',
    'logging',
    'db',
    'settings',
    'platform',
    'notifications',
    'backup',
    'theme',
    'widgets',
  ];
  const features = [
    'today',
    'calendar',
    'projects',
    'tasks',
    'inbox',
    'jobs',
    'more',
    'routines',
    'workout',
    'timer',
    'suggest',
    'stats',
    'gamification',
    'settings',
    'onboarding',
    'search',
    'trash',
    'logbook',
    'backup',
    'locked_days',
    'pace',
    'import',
    'planning',
    'weekly_review',
    'share',
    'widgets',
  ];

  test('app layer files exist', () {
    for (final path in [
      'lib/main.dart',
      'lib/app/app.dart',
      'lib/app/router.dart',
      'lib/app/shell/shell.dart',
    ]) {
      expect(File(path).existsSync(), isTrue, reason: path);
    }
  });

  test('every core folder has a skeleton file', () {
    for (final dir in coreDirs) {
      final path = 'lib/core/$dir/$dir.dart';
      expect(File(path).existsSync(), isTrue, reason: path);
    }
  });

  test('every feature folder has a skeleton file', () {
    for (final feature in features) {
      final path = 'lib/features/$feature/$feature.dart';
      expect(File(path).existsSync(), isTrue, reason: path);
    }
  });

  test('no unexpected feature folders', () {
    final actual = Directory('lib/features')
        .listSync()
        .whereType<Directory>()
        .map((d) => d.uri.pathSegments.where((s) => s.isNotEmpty).last)
        .toSet();
    expect(actual, features.toSet());
  });
}
